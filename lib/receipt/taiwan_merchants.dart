/// Normalisasi nama merchant ritel Taiwan & deteksi header non-merchant.
class TaiwanMerchantRule {
  final String brand;
  final List<String> aliases;
  const TaiwanMerchantRule(this.brand, this.aliases);
}

const List<TaiwanMerchantRule> taiwanMerchantRules = [
  TaiwanMerchantRule('7-ELEVEN', ['統一超商', '7-ELEVEN', '7-11', '7ELEVEN', 'SEVEN-ELEVEN', 'T-ELEVEN', 'T-11', 'TELEVEN']),
  TaiwanMerchantRule('FamilyMart', ['全家便利商店', '全家', 'FAMILYMART', 'FAMILY MART']),
  TaiwanMerchantRule('Hi-Life', ['萊爾富', 'HI-LIFE', 'HILIFE']),
  TaiwanMerchantRule('OK Mart', ['來來超商', 'OK超商', 'OK MART', 'OKMART']),
  TaiwanMerchantRule('PX Mart', ['全聯福利中心', '全聯', 'PX MART', 'PXMART', '印花貼紙', '福利卡']),
  TaiwanMerchantRule('Carrefour', ['家樂福', 'CARREFOUR']),
  TaiwanMerchantRule('RT-Mart', ['大潤發', 'RT-MART', 'RTMART']),
  TaiwanMerchantRule('Costco', ['好市多', 'COSTCO']),
  TaiwanMerchantRule('Simple Mart', ['美廉社', 'SIMPLE MART', 'SIMPLEMART']),
  TaiwanMerchantRule('Watsons', ['屈臣氏', 'WATSONS']),
  TaiwanMerchantRule('COSMED', ['康是美', 'COSMED']),
];

/// Mencocokkan teks (misal baris header struk) dengan alias merchant Taiwan.
/// Mengembalikan nama brand bersih (misal `'7-ELEVEN'`, `'PX Mart'`), atau `null` jika tidak cocok.
String? matchTaiwanMerchantAlias(String text) {
  final upper = text.toUpperCase().replaceAll(RegExp(r'\s+'), '');
  if (upper.isEmpty) return null;
  for (final rule in taiwanMerchantRules) {
    for (final alias in rule.aliases) {
      final normAlias = alias.toUpperCase().replaceAll(RegExp(r'\s+'), '');
      if (normAlias == '全家' && RegExp(r'全家[餐桶福合]').hasMatch(upper) && !upper.contains('全家便利')) {
        continue;
      }
      if (upper.contains(normAlias)) return rule.brand;
    }
  }
  return null;
}

/// Mengembalikan true jika baris merupakan teks boilerplate e-Invoice / struk Taiwan
/// yang tidak boleh dianggap sebagai nama toko.
bool isTaiwanBoilerplateHeader(String text) {
  final t = text.trim();
  if (t.isEmpty) return true;
  final upper = t.toUpperCase();
  const boilerplate = [
    '電子發票證明聯',
    '電子發票',
    '消費明細聯',
    '交易明細',
    '銷貨明細表',
    '銷貨明細',
    '紙電',
    '明細聯',
    '(銷售)',
    '統一發票',
    '發票號碼',
    '統一編號',
    '統編',
    '隨機碼',
    '載具',
    '手機條碼',
    '賣方',
    '買方',
    '機號',
    '序號',
    '店號',
    '收銀機',
    '收銀員',
    '顧客聯',
    '存根聯',
    '謝謝惠顧',
    '歡迎再度光臨',
    '退貨憑',
    '正本辦理',
    '銷貨明細表',
    '地址',
    '電話',
    'RECEIPT',
    'INVOICE',
  ];
  if (boilerplate.any(upper.contains)) return true;
  // Kode cabang/POS seperti "二重店002-003-00410" atau "POS#..."
  if (RegExp(r'(?:店\d{2,}|\bPOS#)').hasMatch(upper)) return true;
  // Nomor Electronic Uniform Invoice Taiwan: AB-12345678
  if (RegExp(r'^[A-Za-z]{2}\s*[-–]?\s*\d{8}$').hasMatch(t)) return true;
  // Barcode / Carrier: /XXXXXXX
  if (RegExp(r'^/[A-Z0-9.+\-]{6,}$').hasMatch(upper)) return true;
  // Tanggal ROC atau Masehi saja, atau periode dwibulanan (115年11-12月)
  if (RegExp(r'^(?:中?華?民國\s*)?\d{3,4}\s*[年/.-]\s*\d{1,2}(?:\s*[-~～]\s*\d{1,2}\s*月|\s*[月/.-]\s*\d{1,2}\s*日?)').hasMatch(t)) {
    return true;
  }
  // Alamat Taiwan: dimulai dengan kota/kabupaten + 區/鄉/鎮/路/街/段/號
  if (RegExp(r'^(?:台北市|臺北市|新北市|桃園市|台中市|臺中市|台南市|臺南市|高雄市|基隆市|新竹市|嘉義市|新竹縣|苗栗縣|彰化縣|南投縣|雲林縣|嘉義縣|屏東縣|宜蘭縣|花蓮縣|台東縣|臺東縣|澎湖縣)').hasMatch(t)) {
    return true;
  }
  if (RegExp(r'(?:路|街|段|巷|弄)\d+號').hasMatch(t)) return true;
  return false;
}
