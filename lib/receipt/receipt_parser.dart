import 'dart:math' as math;

import 'date_normalizer.dart';
import 'taiwan_merchants.dart';

/// Riga OCR nel formato di PyReceipt: testo e box [x0, y0, x1, y1].
class OcrBox {
  final String text;
  final List<int> box;
  final double conf;
  const OcrBox(this.text, this.box, [this.conf = 1.0]);

  factory OcrBox.fromJson(Map<String, dynamic> j) => OcrBox(
        j['text'] as String,
        [for (final v in j['box'] as List) (v as num).toInt()],
        (j['conf'] as num?)?.toDouble() ?? 1.0,
      );
}

/// Item belanja yang diekstrak dari baris struk.
class ReceiptItem {
  final String name;
  final double? price;
  final int? qty;
  const ReceiptItem(this.name, {this.price, this.qty});

  @override
  String toString() {
    final q = qty == null ? '' : ' x$qty';
    return price == null ? '$name$q' : '$name$q ($price)';
  }
}

/// Risultato del parser, come `Receipt` di PyReceipt (senza categoria).
class ParsedReceipt {
  final String company;
  final String date; // stringa trovata sullo scontrino, es. "15/01/2019"
  final double total;
  final List<ReceiptItem> items;
  const ParsedReceipt(this.company, this.date, this.total, {this.items = const []});

  @override
  String toString() => 'ParsedReceipt($company, $date, $total)';
}

/// Configurazione di lingua (config/langs/{it,en}.json di PyReceipt).
class LangConfig {
  final String code;
  final List<String> totalAnchors;
  final List<String> excludeAnchors;
  final List<String> headerExclusions;
  final List<String> datePatterns;
  final List<String> cashKeywords;
  final List<String> changeKeywords;
  final List<String> taxKeywords;
  final List<String> subtotalKeywords;
  final List<String> discountKeywords;

  const LangConfig({
    required this.code,
    this.totalAnchors = const [],
    this.excludeAnchors = const [],
    this.headerExclusions = const [],
    this.datePatterns = const [],
    this.cashKeywords = const [],
    this.changeKeywords = const [],
    this.taxKeywords = const [],
    this.subtotalKeywords = const [],
    this.discountKeywords = const [],
  });

  factory LangConfig.fromJson(Map<String, dynamic> j) {
    List<String> l(String k) => [for (final v in (j[k] as List? ?? const [])) v as String];
    return LangConfig(
      code: j['language'] as String,
      totalAnchors: l('total_anchors'),
      excludeAnchors: l('exclude_anchors'),
      headerExclusions: l('header_exclusions'),
      datePatterns: l('date_patterns'),
      cashKeywords: l('cash_keywords'),
      changeKeywords: l('change_keywords'),
      taxKeywords: l('tax_keywords'),
      subtotalKeywords: l('subtotal_keywords'),
      discountKeywords: l('discount_keywords'),
    );
  }
}

List<String> _dedup(Iterable<String> items) => {...items}.toList();

/// re.escape di Python, sufficiente per le ancore dei JSON.
String _escape(String s) => s.replaceAllMapped(RegExp(r'[.*+?^${}()|[\]\\/\-#&~\s]'), (m) => '\\${m[0]}');

/// Porta di `Spatial2DBoxParser` di PyReceipt: raggruppa i box in righe,
/// cerca le ancore del totale con un punteggio geometrico e verifica
/// l'aritmetica (contanti - resto = totale, subtotale + IVA = totale).
class Spatial2DParser {
  final LangConfig config;
  final double yTol;

  /// true = comportamento identico a PyReceipt (usato dal test di parità).
  /// false = con le correzioni di questa app: le esclusioni dell'intestazione
  /// valgono a parola intera ("tel" non scarta più "HOTEL").
  final bool strict;

  late final RegExp _totalKeyword;
  late final List<String> _taxExclusion;
  late final List<String> _cash;
  late final List<String> _change;
  late final List<String> _subtotal;
  late final List<String> _discount;
  late final RegExp _headerExclusion;
  late final List<RegExp> _datePatterns;

  bool get _isTaiwan => config.code == 'zh_tw';

  static const _defaultTotalAnchors = [
    r'[TO0][O0][TAFLI1][A4][LI1]', 'JUMLAH', 'GRAND TOTAL', 'NETT TOTAL', 'NET TOTAL',
    'AMOUNT DUE', 'AMOUNT PAYABLE', 'BALANCE DUE', 'TOTAL ROUNDED', 'TOTAL INCL',
    'TOTAL RM', 'TOTAL AMOUNT', 'TOTAL SALES', 'TOTAL PAYABLE', 'TOTAL BILL',
    'RINGKASAN', 'TOTAL PAID', 'TOTAL PRICE', 'TOTALE COMPLESSIVO', 'TOTALE EURO',
    'TOTALE €', 'TOTALE', 'IMPORTO COMPLESSIVO', 'IMPORTO NETTO', 'IMPORTO',
  ];

  static const _defaultTaxKeywords = [
    'TAX TOTAL', 'GST TOTAL', 'TOTAL TAX', 'TOTAL GST', 'TAX AMOUNT', 'GST AMOUNT',
    'GST (6%)', 'SR @', 'ZR @', 'SR@', 'ZR@', 'GST SUMMARY', 'TAX (RM)', 'TAX INVOICE',
    'GST REG', 'AMOUNT EXCL', 'TOTAL EXCL', 'TOTAL DISCOUNT', 'TOTAL SAVINGS', 'TOTAL SAVING',
    'TOTAL ITEM', 'TOTAL ITEMS', 'TOTAL QTY', 'TOTAL PIECES', 'TOTAL PCS', 'TOTAL UNIT',
    'SUBTOTAL', 'SUB-TOTAL', 'SUB TOTAL', 'SERVICE TAX', 'TAXABLE AMOUNT', 'EXCLUDING GST',
    'EXCL GST', 'AMOUNT (EXCL', 'GSTANALYSIS', 'GST ANALYSIS', 'TAX/AMT', 'TAXABLE',
    'DI CUI IVA', 'IVA', 'IMPOSTA', 'ESENTE IVA',
  ];

  static const _paymentNegative = [
    'CASH', 'TUNAI', 'CHANGE', 'BAKI', 'KEMBALI', 'ROUNDING', 'ROUNDED ADJ',
    'ROUNDING ADJ', 'VISA', 'MASTER', 'CREDIT CARD', 'DEBIT CARD', 'CARD NO',
    'APPROVAL', 'TEL', 'FAX', 'MEMBER', 'POINTS', 'VOUCHER', 'DISCOUNT',
    'CONTANTE', 'RESTO', 'CARTE DI PAGAMENTO', 'PAGAMENTO ELETTRONICO',
  ];

  static const _defaultCash = [
    'CASH', 'TUNAI', 'CASH TENDERED', 'TENDERED', 'BAYAR', 'CASH RECEIVED',
    'PAID', 'TENDER', 'CONTANTE', 'CONTANTI', 'PAGAMENTO CONTANTE', 'PAGAMENTO CONTANTI',
  ];
  static const _defaultChange = [
    'CHANGE', 'BAKI', 'KEMBALI', 'BALANCE RETURN', 'CHANGE DUE', 'RESTO', 'RESTO DOVUTO',
  ];
  static const _defaultSubtotal = [
    'SUBTOTAL', 'SUB-TOTAL', 'SUB TOTAL', 'AMOUNT EXCL', 'TAXABLE', 'SUBTOTALE', 'PARZIALE', 'IMPONIBILE',
  ];

  static final _fallbackDatePatterns = [
    RegExp(r'(\b\d{1,2}[/-]\d{1,2}[/-](?:20\d{2}|19\d{2}|\d{2}))'),
    RegExp(r'(\b(?:20\d{2}|19\d{2})[/-]\d{1,2}[/-]\d{1,2})'),
    RegExp(r'(\b\d{1,2}\s*[-/]?\s*(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s*[-/]?\s*(?:20\d{2}|19\d{2}|\d{2}))',
        caseSensitive: false),
    RegExp(r'(\b(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{1,2},?\s+(?:20\d{2}|19\d{2}|\d{2}))',
        caseSensitive: false),
    RegExp(r'(\b\d{1,2}[.]\d{1,2}[.](?:20\d{2}|19\d{2}|\d{2}))'),
    RegExp(r'(\b(?:20\d{2}|19\d{2})[.]\d{1,2}[.]\d{1,2})'),
  ];

  /// Forma societaria in fondo o in mezzo al nome: "CONAD S.R.L.", "OJC SDN BHD".
  static final _legalEntity = RegExp(
    r'(?<![A-Za-z])(S\.?\s?R\.?\s?L\.?S?|S\.?\s?P\.?\s?A\.?|S\.?\s?N\.?\s?C\.?|S\.?\s?A\.?\s?S\.?|SOC\.?\s?COOP|'
    r'S[DN][ND]\.?\s?BHD|BHD|S/B|LTD|LIMITED|INC\.?|GMBH|LLC|PLT)(?![A-Za-z])',
    caseSensitive: false,
  );

  /// Righe che sembrano un indirizzo.
  static final _addressLike = RegExp(
    r'^\s*(VIA|V\.\s?LE|VIALE|CORSO|C\.\s?SO|PIAZZA|P\.\s?ZZA|P\.\s?ZA|LARGO|VICOLO|STRADA|LOC\.|LOCALIT|'
    r'JALAN|JLN|LORONG|LOT\s?\d|NO\.?\s?\d|\d+\s*[,/-])',
    caseSensitive: false,
  );

  static final _pricePattern = RegExp(r"(?:^|[^\d])([0-9]{1,5}\s*[\.,:']\s*[0-9]{2})(?=[^\d]|$)");
  static final _priceHyphenPattern = RegExp(r'(?:^|[^\d])([0-9]{1,5}\s*[-–]\s*[0-9]{2})(?=[^\d]|$)');

  // Regex nominal TWD: "NT$ 125", "$ 89", "1,250", "350元", "-15"
  static final _twdTaggedPrice = RegExp(
    r'(?:NT\$|NTD|TWD|\$)\s*(-?\d{1,6}(?:,\d{3})*(?:\.\d{1,2})?)|(-?\d{1,6}(?:,\d{3})*(?:\.\d{1,2})?)\s*(?:元|TWD|NTD)',
    caseSensitive: false,
  );
  static final _twdPlainPrice = RegExp(r'(?:^|[^\d.])(-?\d{1,6}(?:,\d{3})*(?:\.\d{1,2})?)(?=[^\d.]|$)');

  static const _defaultHeaderExclusions = [
    'tax invoice', 'receipt', 'welcome', 'bill', 'tel', 'fax', 'date', 'table',
    'documento commerciale', 'documento di riferimento', 'scontrino fiscale', 'ricevuta fiscale',
    'copia cliente', 'copia esercente', 'emesso per annullamento', 'descrizione', 'prezzo', 'iva',
    'operatore', 'codice fiscale', 'partita iva', 'p.iva', 'p. iva', 'mod. online', 'aut.', 'stan',
    'tml', 'transazione', 'data', 'ora', 'numero', 'cass.', 'grazie', 'arrivederci',
    'n.', 'no.', 'doc.', 'appl.', 'a.id', 'tur', 'iad', 'mod.', 'art.', 'b.c.icc', 'visacredit',
  ];

  Spatial2DParser(this.config, {this.yTol = 0.45, this.strict = false}) {
    final anchors = _dedup([...config.totalAnchors, ..._defaultTotalAnchors]);
    _totalKeyword = RegExp(
      '(?:${anchors.map((a) => a.contains('[') || a.contains(r'\') ? a : _escape(a)).join('|')})',
      caseSensitive: false,
    );
    _taxExclusion = _dedup([...config.taxKeywords, ...config.excludeAnchors, ..._defaultTaxKeywords]);
    _cash = _dedup([...config.cashKeywords, ..._defaultCash]);
    _change = _dedup([...config.changeKeywords, ..._defaultChange]);
    _subtotal = _dedup([...config.subtotalKeywords, ..._defaultSubtotal]);
    _discount = _dedup([...config.discountKeywords, 'DISCOUNT', '折扣', '優惠', '折讓', '點數折抵']);
    final hdr = [...config.headerExclusions, ..._defaultHeaderExclusions];
    String hdrPattern(String h) {
      if (h.contains('[') || h.contains(r'\')) return h;
      final e = _escape(h);
      if (strict) return e;
      // Niente lettere subito prima, né subito dopo se la voce finisce con una lettera.
      final endsWithLetter = RegExp(r'[A-Za-z]$').hasMatch(h);
      return '(?<![A-Za-z])$e${endsWithLetter ? '(?![A-Za-z])' : ''}';
    }

    _headerExclusion = RegExp('(?:${hdr.map(hdrPattern).join('|')})', caseSensitive: false);
    _datePatterns = [for (final p in config.datePatterns) RegExp(p), ..._fallbackDatePatterns];
  }

  static double _cleanPrice(String s) {
    var c = s
        .replaceAll(' ', '')
        .replaceAll(':', '.')
        .replaceAll("'", '.')
        .replaceAll(',', '.')
        .replaceAll('-', '.')
        .replaceAll('–', '.');
    c = c.replaceAll(RegExp(r'[^\d.]'), '');
    return double.tryParse(c) ?? 0.0;
  }

  List<List<OcrBox>> _clusterRows(List<OcrBox> boxes) {
    final sorted = [...boxes]
      ..sort((a, b) => a.box[1] != b.box[1] ? a.box[1].compareTo(b.box[1]) : a.box[0].compareTo(b.box[0]));
    final rows = <List<OcrBox>>[];
    for (final b in sorted) {
      final mid = (b.box[1] + b.box[3]) / 2.0;
      final h = math.max(b.box[3] - b.box[1], 10);
      List<OcrBox>? matched;
      for (final row in rows) {
        final rowMid = row.fold(0.0, (s, it) => s + (it.box[1] + it.box[3]) / 2.0) / row.length;
        final rowH = row.fold(0.0, (s, it) => s + it.box[3] - it.box[1]) / row.length;
        final tol = math.max(h.toDouble(), rowH) * yTol;
        if ((mid - rowMid).abs() <= tol) {
          matched = row;
          break;
        }
      }
      if (matched != null) {
        matched.add(b);
      } else {
        rows.add([b]);
      }
    }
    for (final row in rows) {
      row.sort((a, b) => a.box[0].compareTo(b.box[0]));
    }
    // Ordinamento stabile come sorted() di Python.
    final indexed = rows.asMap().entries.toList()
      ..sort((a, b) {
        final c = a.value[0].box[1].compareTo(b.value[0].box[1]);
        return c != 0 ? c : a.key.compareTo(b.key);
      });
    return [for (final e in indexed) e.value];
  }

  static String _stripTaiwanNoise(String text) {
    return text
        // Nomor Electronic Uniform Invoice: AB-12345678
        .replaceAll(RegExp(r'\b[A-Za-z]{2}\s*[-–]?\s*\d{8}\b'), ' ')
        // Barcode / Carrier: /XXXXXXX
        .replaceAll(RegExp(r'/[A-Za-z0-9.+\-]{6,}'), ' ')
        // Label + angka non-harga (統編, 隨機碼, 機號, 店號, 電話, dst.)
        .replaceAll(
          RegExp(r'(?:統一編號|統編|賣方|買方|隨機碼|序號|機號|店號|電話|TEL)\s*[:：]?\s*[\d\-–]+', caseSensitive: false),
          ' ',
        )
        // Tanggal ROC/Gregorian & periode dwibulanan
        .replaceAll(RegExp(r'(?:中?華?民國\s*)?\d{3,4}\s*[-/.年]\s*\d{1,2}\s*(?:[-~～]\s*\d{1,2}\s*月|[-/.月]\s*\d{1,2}\s*日?)'), ' ')
        // Jam: 14:35:20 atau 14:35
        .replaceAll(RegExp(r'\b\d{1,2}:\d{2}(?::\d{2})?\b'), ' ')
        // Nomor telepon Taiwan
        .replaceAll(RegExp(r'\b0\d{1,2}[-–\s]?\d{6,8}\b'), ' ')
        // Angka 8+ digit (統編 / barcode panjang)
        .replaceAll(RegExp(r'(?<!\d)\d{8,}(?!\d)'), ' ')
        // Jumlah barang (mis. "1個", "3件", "2項") & nomor halaman ("頁:1/1")
        .replaceAll(RegExp(r'\d+\s*(?:個|件|項|筆)'), ' ')
        .replaceAll(RegExp(r'頁\s*[:：]?\s*\d+\s*/\s*\d+'), ' ')
        .replaceAll(RegExp(r'POS#\S+', caseSensitive: false), ' ')
        // Kode transaksi seperti "TX00309" atau kode cabang "002-002-00309"
        .replaceAll(RegExp(r'\bTX\d{3,}\b', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'\b\d{2,4}-\d{2,4}-\d{3,6}\b'), ' ')
        // Ukuran kemasan (500ml, 500m1 hasil OCR, 250g, 1.5L, 600cc, 10入) agar tidak dianggap harga
        .replaceAll(
          RegExp(r'\d+(?:\.\d+)?\s*(?:m[1lI]|ml|L|g|kg|cc|oz|cm|mm|入|包|罐|顆|粒|片|抽|公克|毫升|公升)(?![A-Za-z0-9])',
              caseSensitive: false),
          ' ',
        )
        // Kode item awal seperti "*49", "&74"
        .replaceAll(RegExp(r'(?:^|\s)[*&#]+\d+(?=\s|$)'), ' ');
  }

  List<double> _pricesFromRow(List<OcrBox> row, {bool allowNegative = false}) {
    final prices = <double>[];
    if (_isTaiwan) {
      for (final item in row.reversed) {
        final cleaned = _stripTaiwanNoise(item.text);
        var matches = <String>[];
        for (final m in _twdTaggedPrice.allMatches(cleaned)) {
          final g = m.group(1) ?? m.group(2);
          if (g != null) matches.add(g);
        }
        if (matches.isEmpty) {
          matches = [for (final m in _twdPlainPrice.allMatches(cleaned)) m.group(1)!];
        }
        for (final p in matches.reversed) {
          final v = double.tryParse(p.replaceAll(',', '').trim()) ?? 0.0;
          if (allowNegative && v < 0 && v > -500000) {
            prices.add(v);
          } else if (v > 0 && v < 500000) {
            prices.add(v);
          }
        }
      }
      return prices;
    }

    for (final item in row.reversed) {
      var found = [for (final m in _pricePattern.allMatches(item.text)) m.group(1)!];
      if (found.isEmpty) found = [for (final m in _priceHyphenPattern.allMatches(item.text)) m.group(1)!];
      for (final p in found.reversed) {
        final v = _cleanPrice(p);
        if (v > 0 && v < 50000) prices.add(v);
      }
    }
    return prices;
  }

  bool _isTaxRow(String upper) {
    for (final kw in _taxExclusion) {
      if (upper.contains(kw) && !['INCL', 'INCLUSIVE'].any(upper.contains)) return true;
    }
    return false;
  }

  static String _rowText(List<OcrBox> row) => row.map((i) => i.text).join(' ');

  ParsedReceipt parse(List<OcrBox> boxes) {
    if (boxes.isEmpty) return const ParsedReceipt('UNKNOWN', '', 0.0);
    final rows = _clusterRows(boxes);
    final total = rows.length;

    // 1. Esercente:
    var company = 'UNKNOWN';
    if (_isTaiwan) {
      // Prioritas 1a: alias brand pada baris header atas terlebih dahulu
      final headerLimit = math.min(8, total);
      for (final row in rows.take(headerLimit)) {
        final alias = matchTaiwanMerchantAlias(_rowText(row).trim());
        if (alias != null) {
          company = alias;
          break;
        }
      }
      // Prioritas 1b: jika belum ketemu di header, cek penanda khas di badan struk (misal 印花貼紙 PX Mart)
      if (company == 'UNKNOWN') {
        for (final row in rows.skip(headerLimit)) {
          final alias = matchTaiwanMerchantAlias(_rowText(row).trim());
          if (alias != null) {
            company = alias;
            break;
          }
        }
      }
      // Prioritas 2: baris header paling atas yang bersih (scan hingga 18 baris untuk struk gabungan 銷貨明細表)
      if (company == 'UNKNOWN') {
        final twCompanySuffix = RegExp(r'(?:股份有限公司|有限公司|分公司|企業行|商行|商店|咖啡|小吃店|藥局|診所|蔬果行)$');
        String? firstClean;
        for (final row in rows.take(math.min(18, total))) {
          final text = _rowText(row).trim();
          if (isTaiwanBoilerplateHeader(text) || _headerExclusion.hasMatch(text)) continue;
          final cjkCount = RegExp(r'[\u4E00-\u9FFF]').allMatches(text).length;
          final latinCount = RegExp(r'[A-Za-z]').allMatches(text).length;
          if (cjkCount < 2 && latinCount < 3) continue;
          if (['TOTAL', 'SUBTOTAL', '總計', '合計', '小計'].any(text.toUpperCase().contains)) continue;
          if (_pricesFromRow(row).isEmpty) {
            firstClean ??= text;
            if (twCompanySuffix.hasMatch(text)) {
              company = text;
              break;
            }
          }
        }
        if (company == 'UNKNOWN' && firstClean != null) company = firstClean;
      }
    } else {
      String? legalEntity;
      for (final row in rows.take(math.min(8, total))) {
        final text = _rowText(row).trim();
        final letters = RegExp(r'[A-Za-z]').allMatches(text).length;
        if (letters >= 3 && !_headerExclusion.hasMatch(text)) {
          if (!RegExp(r'^[\d\W*]+$').hasMatch(text) &&
              !['TOTAL', 'SUBTOTAL', 'IMPORTO'].any(text.toUpperCase().contains)) {
            if (_pricesFromRow(row).isEmpty) {
              if (strict) {
                company = text;
                break;
              }
              if (_addressLike.hasMatch(text)) continue;
              if (company == 'UNKNOWN') company = text;
              if (_legalEntity.hasMatch(text)) {
                legalEntity = text;
                break;
              }
            }
          }
        }
      }
      // "CASH TIME / DI SHADA SAS": la riga con "di" è il titolare, non il
      // negozio. Si tiene l'insegna, che è quella che l'utente riconosce.
      final ownerLine = legalEntity != null && RegExp(r'^\s*DI\s', caseSensitive: false).hasMatch(legalEntity);
      if (legalEntity != null && !(ownerLine && company != legalEntity)) company = legalEntity;
    }

    // 2. Data: prima vicino a un'ancora "data", poi ovunque (evitando codici non validi e intestazioni bimestrali).
    var date = '';
    var bimonthlyFallback = '';
    final dateAnchor = RegExp(
      _isTaiwan ? r'(date|time|data|日期|時間|開立日期|交易日期)' : r'(date|tarikh|time|inv\s*date|dated|dt|data)',
      caseSensitive: false,
    );
    for (final row in rows) {
      final text = _rowText(row);
      if (_isTaiwan && (text.contains('有效日期') || text.contains('保存期限'))) continue;
      if (dateAnchor.hasMatch(text)) {
        for (final p in _datePatterns) {
          for (final m in p.allMatches(text)) {
            final cand = m.group(1)!.trim();
            if (!_isTaiwan) {
              date = cand;
              break;
            }
            if (isBimonthlyHeaderDate(cand)) {
              if (bimonthlyFallback.isEmpty) bimonthlyFallback = cand;
              continue;
            }
            if (normalizeReceiptDate(cand, allowBimonthly: false) != null) {
              date = cand;
              break;
            }
          }
          if (date.isNotEmpty) break;
        }
      }
      if (date.isNotEmpty) break;
    }
    if (date.isEmpty) {
      final full = rows
          .where((r) => !_isTaiwan || (!_rowText(r).contains('有效日期') && !_rowText(r).contains('保存期限')))
          .expand((r) => r)
          .map((i) => i.text)
          .join(' ');
      for (final p in _datePatterns) {
        for (final m in p.allMatches(full)) {
          final cand = m.group(1)!.trim();
          if (!_isTaiwan) {
            date = cand;
            break;
          }
          if (isBimonthlyHeaderDate(cand)) {
            if (bimonthlyFallback.isEmpty) bimonthlyFallback = cand;
            continue;
          }
          if (normalizeReceiptDate(cand, allowBimonthly: false) != null) {
            date = cand;
            break;
          }
        }
        if (date.isNotEmpty) break;
      }
    }
    if (date.isEmpty && bimonthlyFallback.isNotEmpty) {
      date = bimonthlyFallback;
    }

    // 3. Importi di contesto per la verifica aritmetica.
    final cashList = <double>[], changeList = <double>[], subtotalList = <double>[], taxList = <double>[];
    final discountList = <double>[];
    for (final row in rows) {
      final text = _rowText(row).toUpperCase();
      final isDisc = _discount.any(text.contains);
      final prices = _pricesFromRow(row, allowNegative: isDisc);
      if (prices.isEmpty) continue;
      final v = prices[0];
      if (_change.any(text.contains)) {
        changeList.add(v);
      } else if (_cash.any(text.contains) && !['TOTAL', 'SUBTOTAL', '總計', '合計', '應付金額', '實付金額'].any(text.contains)) {
        cashList.add(v);
      } else if (isDisc) {
        discountList.add(v.abs());
      } else if (_subtotal.any(text.contains)) {
        subtotalList.add(v);
      } else if (_taxExclusion.any(text.contains) && !['INCL', 'INCLUSIVE'].any(text.contains)) {
        taxList.add(v);
      }
    }

    // 4. Candidati totale con punteggio geometrico.
    final candidates = <(double, double, String)>[];
    for (var i = 0; i < total; i++) {
      final row = rows[i];
      final text = _rowText(row);
      final upper = text.toUpperCase();
      final relY = i / math.max(total, 1);
      final isTax = _isTaxRow(upper);
      final isAnchor = _totalKeyword.hasMatch(upper);
      final hasNegative = _paymentNegative.any(upper.contains);
      if (!isAnchor || isTax) continue;

      final prices = _pricesFromRow(row);
      if (prices.isNotEmpty) {
        var score = 100.0 + relY * 30.0;
        if (['GRAND TOTAL', 'NETT TOTAL', 'NET TOTAL', 'TOTALE COMPLESSIVO', 'TOTALE EURO'].any(upper.contains)) {
          score += 50;
        }
        if (_isTaiwan &&
            ['總計', '合計', '應付金額', '實付金額', '結帳金額', '消費金額', '應收金額', '總金額', '加值金額', '儲值金額', '繳費金額', '代收金額']
                .any(upper.contains)) {
          score += 50;
        }
        if (['ROUNDED', 'TOTAL ROUNDED'].any(upper.contains)) score += 35;
        if (['INCL', 'INCLUSIVE'].any(upper.contains)) score += 25;
        if (['AMOUNT DUE', 'AMOUNT PAYABLE', 'TOTAL PAYABLE', 'TOTALE DOVUTO', 'IMPORTO DOVUTO'].any(upper.contains)) {
          score += 40;
        }
        if (hasNegative && !_isTaiwan) score -= 20;
        candidates.add((score, prices[0], text));
      } else {
        for (final step in [1, 2]) {
          if (i + step < total) {
            final next = rows[i + step];
            final nextPrices = _pricesFromRow(next);
            if (nextPrices.isNotEmpty) {
              candidates.add((85.0 + relY * 10.0 - step * 5.0, nextPrices[0], '$text ${_rowText(next)}'));
              break;
            }
          }
        }
      }
    }

    // 5. Candidati certificati: contanti - resto.
    for (final cash in cashList) {
      for (final change in changeList) {
        final diff = ((cash - change) * 100).round() / 100;
        if (diff > 0 && diff < (_isTaiwan ? 500000 : 50000)) {
          candidates.add((250.0, diff, 'ARITHMETIC_CERTIFIED_CASH_MINUS_CHANGE'));
        }
      }
    }

    // 6. Bonus/penalità dalla verifica aritmetica.
    final tol = _isTaiwan ? 1.0 : 0.02;
    final validated = <(double, double)>[];
    for (final (score, v, _) in candidates) {
      var adj = score;
      for (final cash in cashList) {
        for (final change in changeList) {
          if (((cash - change) - v).abs() <= tol) adj += 150;
        }
      }
      for (final sub in subtotalList) {
        for (final tax in taxList) {
          if (((sub + tax) - v).abs() <= tol) adj += 100;
        }
        for (final disc in discountList) {
          if (((sub - disc) - v).abs() <= tol) adj += 120;
        }
      }
      if (changeList.isNotEmpty &&
          changeList.any((c) => (v - c).abs() < 0.01) &&
          !cashList.any((c) => (v - c).abs() < 0.01)) {
        adj -= 80;
      }
      validated.add((adj, v));
    }

    var totalValue = 0.0;
    if (validated.isNotEmpty) {
      // sort(reverse=True) di Python è stabile: a parità vince il primo.
      var best = validated.first;
      for (final c in validated.skip(1)) {
        if (c.$1 > best.$1) best = c;
      }
      totalValue = best.$2;
    }

    // 7. Fallback: primo prezzo dal basso nella parte inferiore.
    if (totalValue <= 0) {
      for (final row in rows.sublist((total * 0.35).toInt()).reversed) {
        final text = _rowText(row).toUpperCase();
        if ([
          'CASH', 'TUNAI', 'CHANGE', 'BAKI', 'SUBTOTAL', 'TAX', 'GST', 'DISCOUNT',
          '找零', '小計', '稅額', '折扣', '加值前餘額', '加值後金額', '加值後餘額',
          'EC寄件', 'EC取件', 'IC寄件', 'IC取件', '備註', '請洽',
        ].any(text.contains)) {
          continue;
        }
        final found = _pricesFromRow(row);
        if (found.isNotEmpty) {
          totalValue = found[0];
          break;
        }
      }
    }

    final items = _isTaiwan
        ? _extractTaiwanItems(rows, company, totalValue, hasDiscount: discountList.isNotEmpty)
        : const <ReceiptItem>[];
    return ParsedReceipt(company, date, totalValue, items: items);
  }

  List<ReceiptItem> _extractTaiwanItems(
    List<List<OcrBox>> rows,
    String company,
    double totalValue, {
    bool hasDiscount = false,
  }) {
    final items = <ReceiptItem>[];
    const detailMarkers = ['銷貨明細表', '銷貨明細', '交易明細', '消費明細聯', '商品明細'];
    const summaryStop = [
      '總計', '合計', '小計', '應付金額', '實付金額', '結帳金額', '消費金額', '應收金額', '發票金額',
      '加值金額', '加值前餘額', '加值後金額', '加值後餘額', '儲值金額', '備註',
      'EC寄件', 'EC取件', 'IC寄件', 'IC取件',
      '現金', '付現', '找零', '找錢', '找贖', '應稅銷售額', '免稅銷售額', '稅額', '營業稅',
      'TOTAL', 'SUBTOTAL', 'AMOUNT DUE', 'GRAND TOTAL',
    ];
    const skipMeta = [
      '隨機碼', '隨機', '随机', '賣方', '卖方', '寶方', '買方', '买方', '統編', '統编', '统编',
      '統一編號', '统一编号', '發票號碼', '發票', '发票', '載具', '载具',
      '機號', '机号', '序號', '序号', '店號', '店号', '店名', '收銀員', '收銀', '收银',
      'TEL', '電話', '电话', '請妥善保管', '退換貨', '共', '頁:', '頁：',
      '印花貼紙', '貼紙張', 'POS#', '交易序號', '授權碼', '端末機', '卡號', '餘額',
      '加值條碼', '代收款', '代收項目', '繳款證明', '證明單', '顧客聯', '備註',
      '請攜帶', '請描帶', '查詢繳費', '繳費查詢', '交易完成', '恕不接受', '退費', '請洽',
      'EC寄件', 'EC取件', 'IC寄件', 'IC取件', '繳費:', '繳費：',
      '電子發票證明聯', '消費明細', '銷貨明細', '交易明細', '商品明細', '交易成功', '轉帳成功',
      '轉出帳號', '轉入帳號', '借車時間', '還車時間', '騎乘時間', '借車地點', '還車地點', '扣款金額',
      'SERIAL', 'S/N', 'INVOICE', 'RECEIPT NO', 'ORDER NO', 'REF NO', 'APPROVAL',
    ];
    const singleCharBlocklist = {'號', '頁', '共', '元', '小', '大', '計', '稅', '折', '現', '卡', '店', '機', '序'};

    // Zone Detection: jika ada penanda blok rincian barang (銷貨明細表 / 消費明細聯 / 交易明細),
    // mulai scan tepat setelah penanda itu agar seluruh header e-Invoice atas otomatis dilewati.
    var startIdx = 0;
    for (var i = 0; i < rows.length; i++) {
      final compact = _rowText(rows[i]).replaceAll(' ', '');
      if (detailMarkers.any(compact.contains)) {
        startIdx = i + 1;
        break;
      }
    }

    // Untuk nama item, jangan hilangkan ukuran kemasan (500ml, 250g) supaya tetap terbaca jelas.
    String cleanItemName(String s) {
      return s
          // Normalisasi OCR 500m1 -> 500ml
          .replaceAllMapped(RegExp(r'(\d+)\s*m[1lI]\b', caseSensitive: false), (m) => '${m.group(1)}ml')
          // Hapus kode item/nomor urut awal seperti "*49", "&74", "01 ", "#12 "
          .replaceAll(RegExp(r'^\s*(?:[*&#]+\s*\d+|\d{1,2}[.)])\s*'), '')
          // Hapus kode SKU/serial 6+ digit di awal baris sebelum nama barang
          .replaceAll(RegExp(r'^\s*[A-Za-z0-9\-]{6,}\s+(?=[\u4E00-\u9FFFA-Za-z])'), '')
          // Hapus harga dan tanda pajak di akhir baris seperti "45TX", "0TX", "OTX", "$120", "NT$45", "120元"
          .replaceAll(RegExp(r'(?:NT\$|NTD|TWD|\$)\s*-?\d+(?:,\d{3})*(?:\.\d{1,2})?', caseSensitive: false), '')
          .replaceAll(
            RegExp(r'(?:\s+|^)(?:-?\d+(?:,\d{3})*(?:\.\d{1,2})?|O)\s*(?:TX|元|TWD|NTD)?\s*$', caseSensitive: false),
            '',
          )
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
    }

    bool isMetaOrHeader(String raw) {
      final t = raw.trim();
      if (t.isEmpty) return true;
      final compactUpper = t.replaceAll(' ', '').toUpperCase();
      if (t == company || matchTaiwanMerchantAlias(t) != null) return true;
      if (isTaiwanBoilerplateHeader(t) || _headerExclusion.hasMatch(t)) return true;
      if (skipMeta.any((m) => compactUpper.contains(m.toUpperCase()))) return true;
      // Nomor e-Invoice Taiwan (mis. AB-12345678 / AB12345678) atau nomor rekening/serial berangka (****1234, TX00309)
      if (RegExp(r'^[A-Z]{2}[-–]?\d{8}$').hasMatch(compactUpper)) return true;
      if (compactUpper.contains('***') || RegExp(r'^(?=.*\d)[A-Z0-9\-/#*:]{5,}$').hasMatch(compactUpper)) return true;
      // Baris metadata berbentuk "Label: <kode/angka >=3 karakter>" (mis. 統编：89665633, 隨機碼：3449, SN: 9912)
      if (RegExp(r'[:：]\s*[A-Za-z0-9\-*]{3,}$').hasMatch(t)) return true;
      // Alamat Taiwan (市/區/路/街/段/巷/弄/號/樓)
      if (RegExp(r'(?:市|縣).*(?:區|鎮|鄉)|(?:路|街|段)\d+號').hasMatch(compactUpper)) return true;
      if (RegExp(r'^\d+[號樓室F]$', caseSensitive: false).hasMatch(compactUpper)) return true;
      // Tanggal / jam / kode transaksi
      if (RegExp(r'^\d{3,4}[-/.年]\d{1,2}[-/.月]\d{1,2}').hasMatch(t)) return true;
      if (RegExp(r'\b\d{1,2}:\d{2}(?::\d{2})?\b').hasMatch(t)) return true;
      if (RegExp(r'^\d{6,}$').hasMatch(compactUpper)) return true;
      return false;
    }

    bool isItemNameCandidate(String raw, {bool allowSingleCjk = false}) {
      if (isMetaOrHeader(raw)) return false;
      final cleaned = cleanItemName(raw);
      if (cleaned.isEmpty) return false;
      final cjk = RegExp(r'[\u4E00-\u9FFF]').allMatches(cleaned).length;
      final latin = RegExp(r'[A-Za-z]').allMatches(cleaned).length;
      if (cjk >= 2 || latin >= 3) return true;
      if (allowSingleCjk && cjk == 1 && cleaned.length <= 2 && !singleCharBlocklist.contains(cleaned)) {
        return true;
      }
      return false;
    }

    // Spatial 2D price extraction khusus baris item:
    // - Jika baris punya >1 OcrBox, cek box kanan (bukan nama item kiri).
    // - Jika hanya 1 OcrBox, hanya terima harga yang bertanda mata uang/TX atau terpisah spasi di ujung kanan
    //   agar angka di dalam nama produk (mis. "500m1") tidak pernah dianggap harga!
    List<double> itemRowPrices(List<OcrBox> row) {
      if (row.length > 1) {
        final rightBoxes = row.sublist(1);
        final rightPrices = _pricesFromRow(rightBoxes, allowNegative: true);
        if (rightPrices.isNotEmpty) return rightPrices;
      }
      final single = _stripTaiwanNoise(
        row.first.text
            .replaceFirst(RegExp(r'^\s*[*&#]+\s*\d+\s*'), '')
            .replaceFirst(RegExp(r'^\s*\d{1,3}\s+(?=[\u4E00-\u9FFF])'), ''),
      );
      final tagged = <double>[];
      for (final m in _twdTaggedPrice.allMatches(single)) {
        final g = m.group(1) ?? m.group(2);
        final v = g == null ? null : double.tryParse(g.replaceAll(',', ''));
        if (v != null && v != 0 && v.abs() < 500000) tagged.add(v);
      }
      if (tagged.isNotEmpty) return tagged.reversed.toList();

      final txMatch = RegExp(r'(?:^|\s)(-?\d{1,6}(?:,\d{3})*)\s*TX\b', caseSensitive: false).firstMatch(single);
      if (txMatch != null) {
        final v = double.tryParse(txMatch.group(1)!.replaceAll(',', ''));
        if (v != null && v != 0 && v.abs() < 500000) return [v];
      }

      final trailing = RegExp(r'\s+(-?\d{1,6}(?:,\d{3})*(?:\.\d{1,2})?)\s*$').firstMatch(single);
      if (trailing != null) {
        final v = double.tryParse(trailing.group(1)!.replaceAll(',', ''));
        if (v != null && v != 0 && v.abs() < 500000) return [v];
      }
      return const [];
    }

    int? extractQty(String s, {double? price}) {
      if (price != null && price < 0) return null;
      final m = RegExp(r'(?:[*×xX]\s*(\d{1,3})|(\d{1,3})\s*(?:個|件|包|瓶|杯|份))\b').firstMatch(s);
      if (m == null) return null;
      final raw = m.group(1) ?? m.group(2);
      final q = raw == null ? null : int.tryParse(raw);
      return (q != null && q >= 1 && q <= 999) ? q : null;
    }

    for (var i = startIdx; i < rows.length; i++) {
      final text = _rowText(rows[i]).trim();
      final compactUpper = text.replaceAll(' ', '').toUpperCase();

      // Berhenti jika masuk blok ringkasan bawah (sudah menemukan item atau di paruh bawah struk)
      if (summaryStop.any(compactUpper.contains)) {
        if (items.isNotEmpty || i >= (rows.length * 0.55).floor()) {
          break;
        }
        continue;
      }

      // Cek apakah baris berikutnya adalah baris harga/barcode (mendukung item 1-karakter CJK seperti "蛋")
      var nextIsPriceRow = false;
      List<double> nextRowPrices = const [];
      String nextRowText = '';
      if (i + 1 < rows.length) {
        nextRowText = _rowText(rows[i + 1]).trim();
        final nextCompact = nextRowText.replaceAll(' ', '').toUpperCase();
        if (!summaryStop.any(nextCompact.contains) && !isItemNameCandidate(nextRowText)) {
          nextRowPrices = _pricesFromRow(rows[i + 1], allowNegative: true);
          nextIsPriceRow = nextRowPrices.isNotEmpty;
        }
      }

      final sameRowPrices = itemRowPrices(rows[i]);
      final canBeSingleCjk = sameRowPrices.isNotEmpty || nextIsPriceRow;
      if (!isItemNameCandidate(text, allowSingleCjk: canBeSingleCjk)) continue;

      final name = cleanItemName(text);
      if (name.isEmpty) continue;

      double? price;
      int? qty;
      if (sameRowPrices.isNotEmpty) {
        price = sameRowPrices[0];
        qty = extractQty(text, price: price);
      } else if (nextIsPriceRow) {
        price = nextRowPrices[0];
        qty = extractQty(nextRowText, price: price);
        i++;
      } else {
        qty = extractQty(text);
      }

      // Sanity check terhadap totalValue: hindari kode acak 4 digit yang lebih besar dari total struk
      if (price != null && totalValue > 0 && !hasDiscount && price > totalValue + 1.0) {
        continue;
      }

      items.add(ReceiptItem(name, price: price, qty: qty));
    }
    return items;
  }
}
