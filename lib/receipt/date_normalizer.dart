/// Mengonversi string tanggal dari struk/dokumen (Gregorian maupun ROC/Minguo) menjadi [DateTime].
///
/// Mendukung:
/// - ROC/Minguo: `115/12/05`, `115-12-05`, `115.12.05`, `115年12月05日`, `民國115年12月5日`
/// - Periode dwibulanan e-Invoice Taiwan (fallback terakhir): `115年11-12月`
/// - Gregorian: `yyyy-mm-dd`, `yyyy-mm-ddHH:MM`, `yyyyMMdd`, `dd/mm/yy(yy)`, `15 Jan 2026`, `2026年12月05日`
/// - Angka/tanda baca full-width CJK (`２０２６／１１／２８`) & format `MM/DD HH:MM`
DateTime? normalizeReceiptDate(String raw, {DateTime? now, bool allowBimonthly = true}) {
  final s = _normalizeFullWidth(raw).trim();
  if (s.isEmpty) return null;
  final today = now ?? DateTime.now();

  DateTime? build(int y, int m, int d, {bool allowTwoDigitYear = false}) {
    if (y >= 100 && y <= 199) {
      // Tahun ROC / Minguo (民國): tahun + 1911 (mis. 115 -> 2026)
      y += 1911;
    } else if (allowTwoDigitYear && y >= 0 && y < 100) {
      y += 2000;
    }
    if (m < 1 || m > 12 || d < 1 || d > 31 || y < 2000) return null;
    final dt = DateTime(y, m, d);
    if (dt.month != m) return null; // mis. 31/02
    // Tolak tanggal masa depan (> +1 hari) atau tahun kode acak terlalu lampau (< 15 tahun lalu)
    if (dt.isAfter(today.add(const Duration(days: 1)))) return null;
    if (y < today.year - 15) return null;
    return dt;
  }

  // Abaikan string yang hanya berupa jam (mis. "14:35:20")
  if (RegExp(r'^\d{1,2}:\d{2}(?::\d{2})?$').hasMatch(s)) return null;

  // 1. ROC / CJK lengkap: "民國115年12月05日", "115年12月5日", "2026年12月05日"
  for (final m in RegExp(r'(?:中?華?民國\s*)?(\d{3,4})\s*年\s*(\d{1,2})\s*月\s*(\d{1,2})\s*日?').allMatches(s)) {
    final rawY = m[1]!;
    if (rawY.length == 3 && rawY.startsWith('0')) continue;
    final dt = build(int.parse(rawY), int.parse(m[2]!), int.parse(m[3]!));
    if (dt != null) return dt;
  }

  // 2. yyyy-mm-dd, yyyy/mm/dd, yyyy.mm.dd, atau ROC yyy/mm/dd (mendukung jam menempel seperti 2026-11-2818:07)
  for (final m in RegExp(
    r'(?:^|[^\d])((?:20\d{2}|19\d{2}|1\d{2}))\s*[-/.]\s*(\d{1,2})\s*[-/.]\s*(\d{1,2})(?=\d{2}:\d{2}|[^\d]|$)',
  ).allMatches(s)) {
    final dt = build(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
    if (dt != null) return dt;
  }

  // 2b. Format dengan 1 pemisah hilang akibat OCR saat diikuti jam: "2026-11 28 18:07" atau "2026/11 28"
  for (final m in RegExp(
    r'(?:^|[^\d])((?:20\d{2}|1\d{2}))\s*[-/.]\s*(\d{1,2})\s+(\d{1,2})(?=\s+\d{1,2}:\d{2}|$)',
  ).allMatches(s)) {
    final dt = build(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
    if (dt != null) return dt;
  }

  // 3. dd/mm/yyyy atau dd/mm/yy (khusus format Barat; tolak kode cabang seperti "002-002-09")
  for (final m in RegExp(
    r'(?:^|[^\d])(\d{1,2})\s*[-/.]\s*(\d{1,2})\s*[-/.]\s*(\d{2}|\d{4})(?=\d{2}:\d{2}|[^\d]|$)',
  ).allMatches(s)) {
    final a = int.parse(m[1]!), b = int.parse(m[2]!), y = int.parse(m[3]!);
    final twoDigit = m[3]!.length == 2;
    final dt = build(y, b, a, allowTwoDigitYear: twoDigit) ??
        (a <= 12 ? build(y, a, b, allowTwoDigitYear: twoDigit) : null);
    if (dt != null) return dt;
  }

  // 4. Bulan dalam huruf (EN/IT): "15 Jan 2026", "Jan 15, 2026"
  final month = _monthNames.keys.join('|');
  for (final m in RegExp(
    '(\\d{1,2})\\s*[-/ ]?\\s*($month)[a-z]*\\.?\\s*[-/ ]?\\s*(\\d{2,4})',
    caseSensitive: false,
  ).allMatches(s)) {
    final dt = build(
      int.parse(m[3]!),
      _monthNames[m[2]!.toLowerCase().substring(0, 3)]!,
      int.parse(m[1]!),
      allowTwoDigitYear: m[3]!.length == 2,
    );
    if (dt != null) return dt;
  }
  for (final m in RegExp(
    '($month)[a-z]*\\.?\\s+(\\d{1,2}),?\\s+(\\d{2,4})',
    caseSensitive: false,
  ).allMatches(s)) {
    final dt = build(
      int.parse(m[3]!),
      _monthNames[m[1]!.toLowerCase().substring(0, 3)]!,
      int.parse(m[2]!),
      allowTwoDigitYear: m[3]!.length == 2,
    );
    if (dt != null) return dt;
  }

  // 4b. Format kompak 8 digit YYYYMMDD (mis. "20261128" pada bukti transfer/POS)
  for (final m in RegExp(r'(?:^|[^\d])(20\d{2})(0[1-9]|1[0-2])(0[1-9]|[12]\d|3[01])(?=[^\d]|$)').allMatches(s)) {
    final dt = build(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
    if (dt != null) return dt;
  }

  // 4c. Format bulan/hari dengan jam (umum di LINE Pay / YouBike / struk POS): "11/28 18:07" atau "11-28 18:07"
  for (final m in RegExp(r'(?:^|[^\d])(0?[1-9]|1[0-2])\s*[-/]\s*(0?[1-9]|[12]\d|3[01])\s+\d{1,2}:\d{2}').allMatches(s)) {
    final mo = int.parse(m[1]!);
    final dy = int.parse(m[2]!);
    final dt = build(today.year, mo, dy) ?? build(today.year - 1, mo, dy);
    if (dt != null) return dt;
  }

  // 5. Fallback periode dwibulanan Electronic Invoice Taiwan: "115年11-12月" atau "115年03-04月"
  if (allowBimonthly) {
    final bm = _bimonthlyRegex.firstMatch(s);
    if (bm != null) {
      final gregY = int.parse(bm[1]!) + 1911;
      final m1 = int.parse(bm[2]!);
      final m2 = int.parse(bm[3]!);
      if (today.year == gregY && (today.month == m1 || today.month == m2)) {
        return DateTime(today.year, today.month, today.day);
      }
      return build(gregY, m2, 1) ?? build(gregY, m1, 1);
    }
  }

  return null;
}

final RegExp _bimonthlyRegex = RegExp(r'(?:中?華?民國\s*)?(1\d{2})\s*年\s*(\d{1,2})\s*[-~～]\s*(\d{1,2})\s*月');

/// Mengembalikan true bila string tanggal hanyalah header periode dwibulanan e-Invoice (`115年11-12月`)
/// tanpa informasi tanggal hari spesifik.
bool isBimonthlyHeaderDate(String raw) {
  final s = _normalizeFullWidth(raw).trim();
  if (s.isEmpty) return false;
  return _bimonthlyRegex.hasMatch(s) && normalizeReceiptDate(s, allowBimonthly: false) == null;
}

/// Memindai seluruh teks OCR baris demi baris untuk menemukan tanggal transaksi eksak
/// (mengabaikan tanggal kedaluwarsa dan selalu mengutamakan tanggal hari spesifik di atas header dwibulanan).
DateTime? extractBestReceiptDate(String fullOcrText, {DateTime? now}) {
  if (fullOcrText.trim().isEmpty) return null;
  final lines = fullOcrText.split('\n');
  final anchorRegex = RegExp(r'(date|time|data|日期|時間|開立日期|交易日期|結帳時間)', caseSensitive: false);

  // Pass 1: baris dengan kata kunci tanggal/jam + tanggal hari eksak
  for (final line in lines) {
    if (line.contains('有效日期') || line.contains('保存期限')) continue;
    if (!anchorRegex.hasMatch(line)) continue;
    final dt = normalizeReceiptDate(line, now: now, allowBimonthly: false);
    if (dt != null) return dt;
  }

  // Pass 2: baris mana pun dengan tanggal hari eksak
  for (final line in lines) {
    if (line.contains('有效日期') || line.contains('保存期限')) continue;
    final dt = normalizeReceiptDate(line, now: now, allowBimonthly: false);
    if (dt != null) return dt;
  }

  // Pass 3: teks gabungan (bila tanggal terpecah antar box OCR)
  final joined = lines
      .where((l) => !l.contains('有效日期') && !l.contains('保存期限'))
      .join(' ');
  return normalizeReceiptDate(joined, now: now, allowBimonthly: false);
}

String _normalizeFullWidth(String input) {
  final sb = StringBuffer();
  for (var i = 0; i < input.length; i++) {
    final cu = input.codeUnitAt(i);
    if (cu >= 0xFF10 && cu <= 0xFF19) {
      sb.writeCharCode(cu - 0xFF10 + 0x30); // ０-９ -> 0-9
    } else if (cu == 0xFF0F) {
      sb.write('/');
    } else if (cu == 0xFF0D || cu == 0x2013 || cu == 0x2014) {
      sb.write('-');
    } else if (cu == 0xFF0E || cu == 0x3002) {
      sb.write('.');
    } else if (cu == 0xFF1A) {
      sb.write(':');
    } else {
      sb.writeCharCode(cu);
    }
  }
  return sb.toString();
}

const _monthNames = {
  'jan': 1, 'gen': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'mag': 5, 'jun': 6, 'giu': 6,
  'jul': 7, 'lug': 7, 'aug': 8, 'ago': 8, 'sep': 9, 'set': 9, 'oct': 10, 'ott': 10,
  'nov': 11, 'dec': 12, 'dic': 12,
};
