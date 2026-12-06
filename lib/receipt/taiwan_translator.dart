/// Kamus offline & penerjemah Mandarin Tradisional (zh-Hant) -> Bahasa Indonesia
/// untuk nama toko dan rincian barang struk Taiwan.
library;

const Map<String, String> _brandDisplayMap = {
  '7-ELEVEN': '7-ELEVEN (Minimarket 統一超商)',
  'FamilyMart': 'FamilyMart (Minimarket 全家)',
  'Hi-Life': 'Hi-Life (Minimarket 萊爾富)',
  'OK Mart': 'OK Mart (Minimarket 來來超商)',
  'PX Mart': 'PX Mart (Supermarket 全聯)',
  'Carrefour': 'Carrefour (Hypermarket 家樂福)',
  'RT-Mart': 'RT-Mart (Hypermarket 大潤發)',
  'Costco': 'Costco (Grosir 好市多)',
  'Simple Mart': 'Simple Mart (Minimarket 美廉社)',
  'Watsons': 'Watsons (Apotek & Kosmetik 屈臣氏)',
  'COSMED': 'COSMED (Apotek & Kosmetik 康是美)',
};

/// Daftar frasa Mandarin -> Indonesia (diurutkan dari yang paling panjang saat pencocokan).
const Map<String, String> _zhToIdGlossary = {
  // Merek & Seri Populer
  '營多': 'Indomie',
  '管多': 'Indomie',
  '統一': 'Uni-President',
  '義美': 'I-Mei',
  '光泉': 'Kuang Chuan',
  '鮮乳坊': 'Fresh Milk',
  '十全': 'Shi Quan',
  '純喫茶': 'Teh Segar',
  '麥香': 'Teh Barley',
  '御飯糰': 'Onigiri',
  '大亨堡': 'Hotdog',
  '關東煮': 'Oden',

  // Makanan, Mi, Nasi, Roti
  '辣牛肉炒麵': 'Mi Goreng Sapi Pedas',
  '辣牛肉炒': 'Mi Goreng Sapi Pedas',
  '辣味拌炒麵': 'Mi Goreng Pedas',
  '青檸牛肉': 'Sapi Jeruk Nipis',
  '青梅牛肉': 'Sapi Jeruk Nipis',
  '牛肉炒麵': 'Mi Goreng Sapi',
  '牛肉麵': 'Mi Daging Sapi',
  '拌炒麵': 'Mi Goreng',
  '拌炒': 'Mi Goreng',
  '拌湯麵': 'Mi Kuah/Kering',
  '拌湯': 'Mi Kuah/Kering',
  '任買': 'Promo Beli',
  '炒麵': 'Mi Goreng',
  '拌麵': 'Mi Kering',
  '湯麵': 'Mi Kuah',
  '泡麵': 'Mi Instan',
  '拉麵': 'Ramen',
  '烏龍麵': 'Udon',
  '炒飯': 'Nasi Goreng',
  '便當': 'Nasi Bento',
  '飯糰': 'Onigiri',
  '水餃': 'Pangsit Rebus',
  '鍋貼': 'Pangsit Goreng',
  '三明治': 'Sandwich',
  '漢堡': 'Burger',
  '蛋餅': 'Crepe Telur',
  '吐司': 'Roti Tawar',
  '麵包': 'Roti',
  '茶葉蛋': 'Telur Rebus Teh',
  '滷味': 'Lauk Rebus Kecap',
  '滷肉飯': 'Nasi Babi Cincang',
  '雞排': 'Ayam Goreng Tepung',
  '炸雞': 'Ayam Goreng',
  '早午餐': 'Brunch',
  '套餐': 'Paket Hemat',

  // Bahan Makanan, Daging, Sayur, Buah
  '梅花肉片': 'Daging Babi Iris',
  '豬梅花': 'Daging Babi',
  '豬肉': 'Daging Babi',
  '牛肉': 'Daging Sapi',
  '雞肉': 'Daging Ayam',
  '雞腿': 'Paha Ayam',
  '雞胸': 'Dada Ayam',
  '鮪魚': 'Tuna',
  '鮭魚': 'Salmon',
  '青江菜': 'Pakcoy',
  '高麗菜': 'Kubis / Kol',
  '地瓜葉': 'Daun Ubi',
  '大白菜': 'Sawi Putih',
  '小白菜': 'Sawi Hijau',
  '蔬菜': 'Sayuran',
  '蔬果': 'Sayur & Buah',
  '水果': 'Buah',
  '蘋果': 'Apel',
  '芭樂': 'Jambu Biji',
  '香蕉': 'Pisang',
  '鳳梨': 'Nanas',
  '草莓': 'Stroberi',
  '番茄': 'Tomat',
  '鮮乳': 'Susu Segar',
  '鮮奶': 'Susu Segar',
  '牛奶': 'Susu Sapi',
  '豆漿': 'Susu Kedelai',
  '優格': 'Yogurt',
  '雞蛋': 'Telur Ayam',
  '蛋': 'Telur',
  '豆腐': 'Tahu',
  '豆干': 'Tahu Kering',
  '泡菜': 'Kimchi',
  '魚': 'Ikan',
  '蝦': 'Udang',
  '蔥': 'Daun Bawang',
  '蒜': 'Bawang Putih',
  '薑': 'Jahe',
  '油': 'Minyak',
  '鹽': 'Garam',
  '糖': 'Gula',
  '米': 'Beras',

  // Bumbu & Rasa
  '辣豆瓣': 'Saus Kacang Pedas',
  '豆瓣': 'Saus Kacang',
  '辣味': 'Rasa Pedas',
  '原味': 'Original',
  '青檸': 'Jeruk Nipis',
  '檸檬': 'Lemon',
  '起司': 'Keju',
  '巧克力': 'Cokelat',
  '醬油': 'Kecap Asin',
  '辣': 'Pedas',

  // Minuman & Camilan
  '手沖單品咖啡': 'Kopi Seduh Manual',
  '美式咖啡': 'Kopi Americano',
  '珍珠奶茶': 'Boba Milk Tea',
  '拿鐵': 'Kopi Latte',
  '咖啡': 'Kopi',
  '無糖綠茶': 'Teh Hijau Tanpa Gula',
  '綠茶': 'Teh Hijau',
  '紅茶': 'Teh Merah',
  '烏龍茶': 'Teh Oolong',
  '奶茶': 'Milk Tea',
  '無糖': 'Tanpa Gula',
  '微糖': 'Sedikit Gula',
  '半糖': 'Setengah Gula',
  '礦泉水': 'Air Mineral',
  '氣泡水': 'Air Soda',
  '暢快瓶': 'Minuman Botol',
  '暢快': 'Minuman Segar',
  '飲料': 'Minuman',
  '瓶': 'Botol',
  '茶': 'Teh',
  '冰塊': 'Es Batu',
  '冰淇淋': 'Es Krim',
  '餅乾': 'Biskuit',
  '洋芋片': 'Keripik Kentang',
  '糖果': 'Permen',
  '零食': 'Camilan',
  '冰': 'Es',
  '熱': 'Panas',

  // Kebutuhan Rumah Tangga & Lainnya
  '印花貼紙張': 'Stiker Poin',
  '印花貼紙': 'Stiker Poin',
  '購物袋': 'Kantong Belanja',
  '衛生紙': 'Tisu',
  '濕紙巾': 'Tisu Basah',
  '洗髮精': 'Sampo',
  '沐浴乳': 'Sabun Mandi',
  '牙膏': 'Pasta Gigi',
  '電池': 'Baterai',

  // Ukuran & Kata Toko
  '企業有限公司': 'Perusahaan',
  '股份有限公司': 'Perusahaan',
  '有限公司': 'Perusahaan',
  '分公司': 'Cabang',
  '手作咖啡': 'Kafe Kopi',
  '蔬果行': 'Toko Sayur & Buah',
  '小吃店': 'Warung Makan',
  '飲料店': 'Kedai Minuman',
  '藥局': 'Apotek',
  '診所': 'Klinik',
  '口罩': 'Masker',
  '大麥克': 'Big Mac',
  '玉米濃湯': 'Sup Jagung',
  '薯條': 'Kentang Goreng',
  '雞塊': 'Nugget Ayam',
  '大': 'Besar',
  '中': 'Sedang',
  '小': 'Kecil',
};

final List<MapEntry<String, String>> _sortedGlossary = _zhToIdGlossary.entries.toList()
  ..sort((a, b) => b.key.length.compareTo(a.key.length));

({String text, int matchedCjk, int totalCjk})? _translateWithCoverage(String raw) {
  final text = raw.trim();
  final cjkMatches = RegExp(r'[\u4E00-\u9FFF]').allMatches(text).length;
  if (text.isEmpty || cjkMatches == 0) return null;

  final tokens = <String>[];
  var matchedCjk = 0;
  var i = 0;
  while (i < text.length) {
    var matched = false;
    for (final entry in _sortedGlossary) {
      final k = entry.key;
      if (i + k.length <= text.length && text.substring(i, i + k.length) == k) {
        tokens.add(entry.value);
        matchedCjk += RegExp(r'[\u4E00-\u9FFF]').allMatches(k).length;
        i += k.length;
        matched = true;
        break;
      }
    }
    if (!matched) i++;
  }

  if (tokens.isEmpty) return null;
  final deduped = <String>[];
  for (final t in tokens) {
    if (deduped.isEmpty || deduped.last != t) deduped.add(t);
  }
  return (text: deduped.join(' '), matchedCjk: matchedCjk, totalCjk: cjkMatches);
}

/// Menerjemahkan teks item/toko berbahasa Mandarin ke Bahasa Indonesia menggunakan kamus frasa offline.
/// Mengembalikan `null` jika tidak ada kata Mandarin yang berhasil diterjemahkan.
String? translateZhTwToIndonesian(String raw) => _translateWithCoverage(raw)?.text;

/// Mengembalikan nama merchant dalam format bilingual (Asli + Terjemahan Indonesia).
String formatBilingualMerchant(String merchant) {
  final m = merchant.trim();
  if (m.isEmpty) return '';
  final known = _brandDisplayMap[m];
  if (known != null) return known;
  if (RegExp(r'\([^)]+\)$').hasMatch(m)) return m;
  if (!RegExp(r'[\u4E00-\u9FFF]').hasMatch(m)) return m;
  final indo = translateZhTwToIndonesian(m);
  return indo != null ? '$m ($indo)' : '$m (Toko Taiwan)';
}

/// Mengembalikan nama barang dalam format bilingual: `"Nama Asli (Terjemahan Indonesia)"`.
String formatBilingualItem(String itemName) {
  final clean = itemName.trim();
  if (clean.isEmpty) return '';
  if (!RegExp(r'[\u4E00-\u9FFF]').hasMatch(clean)) return clean;
  final indo = translateZhTwToIndonesian(clean);
  return indo != null ? '$clean ($indo)' : clean;
}

/// Mengembalikan nama barang dalam Bahasa Indonesia jika cakupan kata memadai,
/// atau mempertahankan teks Mandarin asli bila hanya 1 karakter modifier yang cocok.
String formatIndonesianItem(String itemName) {
  final clean = itemName.trim().replaceAllMapped(
        RegExp(r'(\d+)\s*m[1lI]\b', caseSensitive: false),
        (m) => '${m.group(1)}ml',
      );
  if (clean.isEmpty) return '';
  final cov = _translateWithCoverage(clean);
  if (cov == null) return clean;
  // Cegah penghilangan nama produk bila hanya 1 karakter (misal '大'/'米') yang cocok dari >= 3 huruf CJK
  if (cov.totalCjk >= 3 && cov.matchedCjk <= 1) {
    return '$clean (${cov.text})';
  }
  final indo = cov.text;
  final sizeMatch = RegExp(r'\b(\d+(?:\.\d+)?\s*(?:ml|L|g|kg|cc))\b', caseSensitive: false).firstMatch(clean);
  if (sizeMatch != null && !indo.toLowerCase().contains(sizeMatch.group(1)!.toLowerCase())) {
    return '$indo ${sizeMatch.group(1)}';
  }
  return indo;
}
