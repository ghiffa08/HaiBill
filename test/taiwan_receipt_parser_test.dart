import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:receipt_app/data/database.dart';
import 'package:receipt_app/ocr/geometry.dart';
import 'package:receipt_app/ocr/ocr_pipeline.dart';
import 'package:receipt_app/ocr/receipt_auto_crop.dart';
import 'package:receipt_app/receipt/categorizer.dart';
import 'package:receipt_app/receipt/date_normalizer.dart';
import 'package:receipt_app/receipt/payment_detector.dart';
import 'package:receipt_app/receipt/receipt_parser.dart';
import 'package:receipt_app/receipt/taiwan_translator.dart';
import 'package:receipt_app/ui/format.dart';

OcrBox _box(String text, int x0, int y0, int x1, int y1) => OcrBox(text, [x0, y0, x1, y1]);

void main() {
  late Spatial2DParser parser;
  final now = DateTime(2026, 12, 5);

  setUpAll(() {
    final json = jsonDecode(File('assets/parser/zh_tw.json').readAsStringSync()) as Map<String, dynamic>;
    parser = Spatial2DParser(LangConfig.fromJson(json));
  });

  group('Taiwan Receipt Spatial2DParser (zh_tw)', () {
    test('1. 7-ELEVEN (統一超商) e-Invoice dengan nomor invoice, tongbian, carrier & ROC date', () {
      final boxes = [
        _box('統一超商股份有限公司', 40, 20, 260, 45),
        _box('電子發票證明聯', 60, 55, 240, 80),
        _box('115年11-12月', 80, 88, 220, 110),
        _box('AB-12345678', 80, 118, 220, 140),
        _box('115/12/05 14:35:20', 40, 148, 260, 170),
        _box('統一編號 12345678', 40, 178, 200, 198),
        _box('載具 /AB12CD3', 40, 205, 200, 225),
        _box('美式咖啡(大)', 40, 240, 170, 260),
        _box('45', 240, 240, 280, 260),
        _box('茶葉蛋', 40, 270, 130, 290),
        _box('10', 240, 270, 280, 290),
        _box('御飯糰鮪魚', 40, 300, 160, 320),
        _box('90', 240, 300, 280, 320),
        _box('總計', 40, 340, 110, 365),
        _box('NT\$ 145', 210, 340, 285, 365),
      ];

      final res = parser.parse(boxes);
      expect(res.company, '7-ELEVEN');
      expect(res.total, 145.0);
      expect(normalizeReceiptDate(res.date, now: now), DateTime(2026, 12, 5));
    });

    test('2. PX Mart (全聯福利中心) dengan banyak item, diskon -15, subtotal & total', () {
      final boxes = [
        _box('全聯福利中心 台北大安店', 30, 20, 280, 45),
        _box('交易明細', 90, 52, 200, 74),
        _box('日期: 115-12-04', 30, 82, 210, 102),
        _box('有機青江菜', 30, 120, 150, 142),
        _box('45', 240, 120, 280, 142),
        _box('台灣豬梅花肉片', 30, 150, 180, 172),
        _box('185', 235, 150, 280, 172),
        _box('鮮乳坊嘉明鮮乳', 30, 180, 180, 202),
        _box('115', 235, 180, 280, 202),
        _box('富士蘋果禮盒', 30, 210, 160, 232),
        _box('350', 235, 210, 280, 232),
        _box('小計', 30, 250, 90, 272),
        _box('\$695', 230, 250, 280, 272),
        _box('折扣', 30, 280, 90, 302),
        _box('-15', 235, 280, 280, 302),
        _box('總計', 30, 315, 90, 340),
        _box('\$680', 225, 315, 280, 340),
        _box('信用卡', 30, 350, 100, 372),
        _box('680', 235, 350, 280, 372),
      ];

      final res = parser.parse(boxes);
      expect(res.company, 'PX Mart');
      expect(res.total, 680.0);
      expect(normalizeReceiptDate(res.date, now: now), DateTime(2026, 12, 4));
      expect(detectPaymentKind(boxes.map((b) => b.text).join('\n')), AccountKind.card);
    });

    test('3. Hi-Life (萊爾富) dengan pembayaran tunai (現金) & kembalian (找零)', () {
      final boxes = [
        _box('萊爾富便利商店', 40, 20, 240, 45),
        _box('115.12.01 08:15:00', 40, 55, 240, 75),
        _box('熱拿鐵', 40, 100, 120, 122),
        _box('55', 230, 100, 270, 122),
        _box('火腿起司三明治', 40, 130, 180, 152),
        _box('130', 225, 130, 270, 152),
        _box('合計', 40, 175, 100, 198),
        _box('185', 225, 175, 270, 198),
        _box('現金', 40, 205, 100, 228),
        _box('500', 225, 205, 270, 228),
        _box('找零', 40, 235, 100, 258),
        _box('315', 225, 235, 270, 258),
      ];

      final res = parser.parse(boxes);
      expect(res.company, 'Hi-Life');
      expect(res.total, 185.0);
      expect(normalizeReceiptDate(res.date, now: now), DateTime(2026, 12, 1));
      expect(detectPaymentKind(boxes.map((b) => b.text).join('\n')), AccountKind.cash);
    });

    test('4. FamilyMart (全家) dengan EasyCard (悠遊卡)', () {
      final boxes = [
        _box('全家便利商店 公館店', 40, 20, 250, 45),
        _box('民國115年11月28日', 40, 52, 230, 74),
        _box('無糖綠茶', 40, 100, 140, 122),
        _box('25', 235, 100, 270, 122),
        _box('應付金額', 40, 150, 130, 174),
        _box('NT\$25', 215, 150, 270, 174),
        _box('悠遊卡扣款', 40, 185, 150, 208),
        _box('25', 235, 185, 270, 208),
      ];

      final res = parser.parse(boxes);
      expect(res.company, 'FamilyMart');
      expect(res.total, 25.0);
      expect(normalizeReceiptDate(res.date, now: now), DateTime(2026, 11, 28));
      final fullText = boxes.map((b) => b.text).join('\n');
      expect(detectTaiwanPaymentMethod(fullText), TaiwanPaymentMethod.transitCard);
      expect(detectPaymentKind(fullText), AccountKind.card);
    });

    test('5. Green Grocer / Toko Lokal non-franchise dengan harga akhiran 元', () {
      final boxes = [
        _box('阿嬤新鮮蔬果行', 50, 20, 250, 46),
        _box('115/12/03', 50, 55, 170, 75),
        _box('高麗菜兩顆', 40, 100, 150, 122),
        _box('120元', 215, 100, 270, 122),
        _box('地瓜葉', 40, 130, 120, 152),
        _box('50元', 220, 130, 270, 152),
        _box('芭樂', 40, 160, 100, 182),
        _box('60元', 220, 160, 270, 182),
        _box('合計', 40, 205, 100, 230),
        _box('230元', 210, 205, 270, 230),
      ];

      final res = parser.parse(boxes);
      expect(res.company, '阿嬤新鮮蔬果行');
      expect(res.total, 230.0);
      expect(normalizeReceiptDate(res.date, now: now), DateTime(2026, 12, 3));
    });

    test('6. Kafe / Restoran dengan ribuan (1,250), 實付金額, & LINE Pay', () {
      final boxes = [
        _box('山丘手作咖啡', 40, 20, 240, 46),
        _box('2026/11/30', 40, 52, 180, 74),
        _box('手沖單品咖啡', 40, 100, 170, 122),
        _box('250', 225, 100, 275, 122),
        _box('早午餐套餐', 40, 130, 160, 152),
        _box('1,000', 215, 130, 275, 152),
        _box('實付金額', 40, 175, 130, 200),
        _box('NT\$ 1,250', 190, 175, 280, 200),
        _box('LINE Pay 付款', 40, 210, 170, 232),
      ];

      final res = parser.parse(boxes);
      expect(res.company, '山丘手作咖啡');
      expect(res.total, 1250.0);
      expect(normalizeReceiptDate(res.date, now: now), DateTime(2026, 11, 30));
      final fullText = boxes.map((b) => b.text).join('\n');
      expect(detectTaiwanPaymentMethod(fullText), TaiwanPaymentMethod.eWallet);
      expect(detectPaymentKind(fullText), AccountKind.card);
    });

    test('7. Struk gabungan e-Invoice + 銷貨明細表 (伍聯開發企業有限公司) dengan 找錢 & 合計: 1個', () {
      final boxes = [
        _box('電子發票證明聯', 60, 20, 240, 45),
        _box('115年11-12月', 80, 50, 220, 72),
        _box('HM-25761853', 70, 78, 230, 100),
        _box('2026-11-08 20:52:31', 40, 105, 220, 125),
        _box('隨機碼:0245', 40, 130, 130, 148),
        _box('總計:45', 170, 130, 240, 148),
        _box('賣方:89665633', 40, 152, 160, 170),
        _box('二重店002-003-00410', 40, 200, 210, 218),
        _box('退貨憑電子發票證明聯正本辦理', 40, 222, 260, 240),
        _box('銷貨明細表', 90, 248, 200, 266),
        _box('伍聯開發企業有限公司', 40, 278, 220, 298),
        _box('統編:89665633', 40, 302, 160, 320),
        _box('TEL:03-5828658', 40, 324, 170, 342),
        _box('新竹縣竹東鎮中興路3段29', 40, 346, 250, 364),
        _box('7號', 40, 366, 80, 384),
        _box('POS#二重店002-003-1017', 40, 388, 230, 406),
        _box('十全辣豆瓣', 40, 430, 140, 450),
        _box('4710783088596', 40, 452, 170, 470),
        _box('45TX', 220, 452, 270, 470),
        _box('合計:', 40, 480, 100, 500),
        _box('\$45', 230, 480, 270, 500),
        _box('現金', 40, 505, 100, 525),
        _box('\$50', 230, 505, 270, 525),
        _box('找錢:', 40, 530, 100, 550),
        _box('\$5', 235, 530, 270, 550),
        _box('頁:1/1', 40, 620, 100, 640),
        _box('合計:1個', 170, 620, 250, 640),
      ];

      final res = parser.parse(boxes);
      expect(res.company, '伍聯開發企業有限公司');
      expect(res.total, 45.0);
      expect(res.items.map((e) => e.name), contains('十全辣豆瓣'));
      expect(res.items.firstWhere((e) => e.name == '十全辣豆瓣').price, 45.0);
      expect(normalizeReceiptDate(res.date, now: now), DateTime(2026, 11, 8));
      expect(detectPaymentKind(boxes.map((b) => b.text).join('\n')), AccountKind.cash);
    });

    test('8. Struk PX Mart (紙電) 消費明細聯 dengan item 營多拌炒麵 & 印花貼紙 -> PX Mart + Belanja Harian', () {
      final boxes = [
        _box('(紙電) 消費明細聯 (銷售)', 40, 20, 260, 45),
        _box('TEL:03-5101052 竹東仁愛分公司', 40, 48, 260, 68),
        _box('2026/12/03 20:18 0636 7766', 40, 72, 260, 92),
        _box('*49 營多青檸牛肉', 40, 110, 200, 130),
        _box('\$12 *5', 40, 132, 120, 152),
        _box('60TX', 220, 132, 270, 152),
        _box('*79 營多辣味拌炒麵', 40, 155, 200, 175),
        _box('48TX', 220, 178, 270, 198),
        _box('&74 C印花貼紙張', 40, 240, 190, 260),
        _box('OTX', 230, 240, 270, 260),
        _box('共 20 項 小 計:', 40, 268, 170, 288),
        _box('216', 230, 268, 270, 288),
        _box('總 計:', 90, 295, 160, 318),
        _box('216', 230, 295, 270, 318),
        _box('現金', 40, 345, 100, 365),
        _box('216', 230, 345, 270, 365),
        _box('付現: 500 找零: 284', 40, 370, 270, 390),
      ];

      final res = parser.parse(boxes);
      expect(res.company, 'PX Mart');
      expect(res.total, 216.0);
      expect(normalizeReceiptDate(res.date, now: now), DateTime(2026, 12, 3));
      expect(res.items.map((e) => e.name), containsAll(['營多青檸牛肉', '營多辣味拌炒麵']));
      expect(res.items.length, 2);
      expect(res.items.first.price, 60.0);
      expect(res.items.first.qty, 5);

      final cats = [
        for (var i = 0; i < defaultCategories.length; i++)
          CategoryKeywords.parse(i + 1, defaultCategories[i].keywords, extraCsv: builtinTaiwanKeywordsFor(defaultCategories[i].name)),
      ];
      final sugg = suggestCategory(merchant: res.company, ocrText: boxes.map((b) => b.text).join('\n'), rules: {}, categories: cats);
      expect(sugg.categoryId, defaultCategories.indexWhere((c) => c.name == 'Spesa') + 1);
    });

    test('9. Struk e-Invoice dengan ukuran 500m1 (OCR) & item 1-karakter CJK (蛋) -> 2 item akurat', () {
      final boxes = [
        _box('電子發票證明聯', 60, 20, 240, 45),
        _box('115年11-12月', 80, 50, 220, 72),
        _box('HM-25732567', 70, 78, 230, 100),
        _box('2026-12-01 18:07:31', 40, 105, 220, 125),
        _box('隨機碼:3449', 40, 130, 130, 148),
        _box('總計:137', 170, 130, 240, 148),
        _box('賣方:89665633', 40, 152, 160, 170),
        _box('二重店002-002-00309', 40, 200, 210, 218),
        _box('退貨憑電子發票證明聯正本辦理', 40, 222, 260, 240),
        _box('銷貨明細表', 90, 248, 200, 266),
        _box('伍聯開發企業有限公司', 40, 278, 220, 298),
        _box('統编：89665633', 40, 302, 160, 320),
        _box('TEL:03-5828658', 40, 324, 170, 342),
        _box('新竹縣竹東鎮中興路3段29', 40, 346, 250, 364),
        _box('7號', 40, 366, 80, 384),
        _box('POS#二重店002-002-1028', 40, 388, 230, 406),
        _box('2026-12-01 18:07 TX00309', 40, 410, 240, 428),
        _box('發票號碼:HM25732567', 40, 432, 220, 450),
        _box('腰型暢快瓶500m1', 40, 458, 200, 478),
        _box('4710708136371', 40, 480, 170, 498),
        _box('79TX', 220, 480, 270, 498),
        _box('蛋', 40, 504, 70, 524),
        _box('2000113000582', 40, 526, 170, 544),
        _box('58', 230, 526, 270, 544),
        _box('合計:', 40, 560, 100, 580),
        _box('\$137', 225, 560, 270, 580),
        _box('現金', 40, 585, 100, 605),
        _box('\$150', 225, 585, 270, 605),
        _box('找錢:', 40, 610, 100, 630),
        _box('\$13', 230, 610, 270, 630),
        _box('頁:1/1', 40, 690, 100, 710),
        _box('合計:2個', 170, 690, 250, 710),
      ];

      final res = parser.parse(boxes);
      expect(res.company, '伍聯開發企業有限公司');
      expect(res.total, 137.0);
      expect(res.items.length, 2);
      expect(res.items[0].name, '腰型暢快瓶500ml');
      expect(res.items[0].price, 79.0);
      expect(formatIndonesianItem(res.items[0].name), 'Minuman Botol 500ml');
      expect(res.items[1].name, '蛋');
      expect(res.items[1].price, 58.0);
      expect(formatIndonesianItem(res.items[1].name), 'Telur');
    });
  });

  group('Taiwan Bilingual Translator (Mandarin -> Indonesia)', () {
    test('formatBilingualMerchant & formatBilingualItem menampilkan asli + terjemahan', () {
      expect(formatBilingualMerchant('PX Mart'), 'PX Mart (Supermarket 全聯)');
      expect(formatBilingualMerchant('伍聯開發企業有限公司'), '伍聯開發企業有限公司 (Perusahaan)');
      expect(formatBilingualItem('營多青檸牛肉'), '營多青檸牛肉 (Indomie Sapi Jeruk Nipis)');
      expect(formatBilingualItem('十全辣豆瓣'), '十全辣豆瓣 (Shi Quan Saus Kacang Pedas)');
      expect(formatBilingualItem('美式咖啡(大)'), '美式咖啡(大) (Kopi Americano Besar)');
      expect(formatIndonesianItem('管多青梅牛肉'), 'Indomie Sapi Jeruk Nipis');
      expect(formatIndonesianItem('管多辣牛肉炒'), 'Indomie Mi Goreng Sapi Pedas');
    });
  });

  group('ROC / Minguo Date Normalizer', () {
    test('konversi berbagai format tanggal ROC/Minguo ke Gregorian', () {
      expect(normalizeReceiptDate('115年03月09日', now: now), DateTime(2026, 3, 9));
      expect(normalizeReceiptDate('民國115年12月5日', now: now), DateTime(2026, 12, 5));
      expect(normalizeReceiptDate('115/12/05', now: now), DateTime(2026, 12, 5));
      expect(normalizeReceiptDate('115-11-20', now: now), DateTime(2026, 11, 20));
      expect(normalizeReceiptDate('115.10.15', now: now), DateTime(2026, 10, 15));
      expect(normalizeReceiptDate('115年11-12月', now: now), DateTime(2026, 12, 5));
      expect(normalizeReceiptDate('115年09-10月', now: now), DateTime(2026, 10, 1));
      expect(normalizeReceiptDate('14:35:20', now: now), isNull);
    });
  });

  group('TWD Currency Formatting & Parsing', () {
    test('formatTwd menampilkan bilangan bulat bersih tanpa .00 dan mendukung desimal jika ada', () {
      expect(formatTwd(12500), 'NT\$ 125');
      expect(formatTwd(145000), 'NT\$ 1,450');
      expect(formatTwd(12550), 'NT\$ 125.50');
      expect(formatTwd(-2000), '-NT\$ 20');
    });

    test('parseCents mendukung format NT\$, koma ribuan, dan angka polos', () {
      expect(parseCents('125'), 12500);
      expect(parseCents('NT\$ 1,450'), 145000);
      expect(parseCents('125.50'), 12550);
      expect(parseCents('350元'), 35000);
    });
  });

  group('Taiwan Auto-Categorization', () {
    final cats = [
      for (var i = 0; i < defaultCategories.length; i++) CategoryKeywords.parse(i + 1, defaultCategories[i].keywords),
    ];
    int idOf(String name) => defaultCategories.indexWhere((c) => c.name == name) + 1;

    test('mencocokkan merchant dan kata kunci Taiwan', () {
      expect(suggestCategory(merchant: 'PX Mart', rules: {}, categories: cats).categoryId, idOf('Spesa'));
      expect(suggestCategory(merchant: '7-ELEVEN', rules: {}, categories: cats).categoryId, idOf('Spesa'));
      expect(suggestCategory(merchant: '阿公牛肉麵便當', rules: {}, categories: cats).categoryId, idOf('Ristoranti e bar'));
      expect(suggestCategory(merchant: '台灣高鐵', rules: {}, categories: cats).categoryId, idOf('Trasporti'));
      expect(suggestCategory(merchant: '康是美 COSMED', rules: {}, categories: cats).categoryId, idOf('Salute'));
    });
  });

  group('ReceiptAutoCrop (2-stage receipt cropping)', () {
    test('memotong area meja gelap di sekeliling kertas struk putih secara otomatis', () {
      // Kanvas foto 800x1000 berwarna kayu gelap, struk putih di tengah (220..580, 160..840)
      final canvas = img.Image(width: 800, height: 1000);
      img.fill(canvas, color: img.ColorRgb8(52, 42, 36));
      img.fillRect(canvas, x1: 220, y1: 160, x2: 580, y2: 840, color: img.ColorRgb8(248, 247, 244));
      final rawJpg = Uint8List.fromList(img.encodeJpg(canvas, quality: 92));

      final preCroppedBytes = ReceiptAutoCrop.preCropReceiptPaperSync(rawJpg);
      final preImg = img.decodeImage(preCroppedBytes)!;
      expect(preImg.width, lessThan(520));
      expect(preImg.width, greaterThan(340));
      expect(preImg.height, lessThan(820));
      expect(preImg.height, greaterThan(640));

      // Simulasi garis teks OCR di atas struk asli + 1 teks nyasar jauh di pinggir meja
      final ocrLines = <OcrLine>[
        const OcrLine([Point2(250, 200), Point2(550, 200), Point2(550, 235), Point2(250, 235)], '全聯福利中心', 0.96),
        const OcrLine([Point2(250, 420), Point2(545, 420), Point2(545, 450), Point2(250, 450)], '鮮乳 95', 0.94),
        const OcrLine([Point2(250, 760), Point2(550, 760), Point2(550, 795), Point2(250, 795)], '總計 95', 0.97),
        // Outlier di pojok kiri meja (harus diabaikan oleh _filterReceiptCluster)
        const OcrLine([Point2(20, 920), Point2(70, 920), Point2(70, 940), Point2(20, 940)], 'LOGO', 0.60),
      ];
      final finalBytes = ReceiptAutoCrop.cropReceiptFromOcrSync(rawJpg, ocrLines);
      final finalImg = img.decodeImage(finalBytes)!;
      expect(finalImg.width, lessThan(440));
      expect(finalImg.width, greaterThan(310));
      expect(finalImg.height, lessThan(760));
      expect(finalImg.height, greaterThan(580));
    });
  });

  group('7-ELEVEN EasyCard Top-Up Receipt (T-eleven OCR)', () {
    test('normalisasi T-eleven -> 7-ELEVEN, total 加值金額 100 (bukan 繳費:1), tanpa noise footer', () {
      final boxes = [
        _box('T-eleven', 60, 20, 240, 50),
        _box('統一超商股份有限公司 No:22555003', 30, 55, 270, 75),
        _box('代收款專用繳款證明(顧客聯)', 40, 78, 260, 98),
        _box('請妥善保管此證明單，以利繳費查詢', 30, 100, 270, 120),
        _box('2026-11-25 18:10', 30, 125, 160, 145),
        _box('序號:066899', 180, 125, 270, 145),
        _box('店名:寶山', 30, 150, 140, 170),
        _box('店號:294511 機號:02', 30, 172, 200, 192),
        _box('代收項目:409', 30, 196, 150, 216),
        _box('悠遊卡加值', 180, 196, 270, 216),
        _box('加值條碼', 30, 220, 130, 240),
        _box('151125409', 180, 220, 270, 240),
        _box('00000000000000000811799181036', 40, 245, 260, 265),
        _box('加值前餘額', 30, 300, 140, 320),
        _box('\$0', 230, 300, 270, 320),
        _box('加值金額', 30, 324, 140, 344),
        _box('\$100', 220, 324, 270, 344),
        _box('加值後金額', 30, 348, 140, 368),
        _box('\$100', 220, 348, 270, 368),
        _box('收銀員 0882', 170, 385, 270, 405),
        _box('備註：', 30, 420, 100, 440),
        _box('1查詢繳費狀況時，請攜帶此證明單', 30, 442, 260, 462),
        _box('3繳費查詢請洽412-8880', 30, 466, 240, 486),
        _box('IC寄件：0IC取件：0繳費：1', 30, 500, 260, 520),
      ];

      final res = parser.parse(boxes);
      expect(res.company, '7-ELEVEN');
      expect(res.total, 100.0);
      expect(normalizeReceiptDate(res.date, now: DateTime(2026, 12, 6)), DateTime(2026, 11, 25));
      for (final item in res.items) {
        expect(item.name, isNot(contains('店名')));
        expect(item.name, isNot(contains('加值條碼')));
        expect(item.name, isNot(contains('加值前餘額')));
        expect(item.name, isNot(contains('備註')));
        expect(item.name, isNot(contains('查詢')));
        expect(item.name, isNot(contains('請洽')));
        expect(item.name, isNot(contains('寄件')));
      }
    });
  });
}

