import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';

import '../receipt/date_normalizer.dart';
import '../receipt/receipt_parser.dart';
import 'ai_model_manager.dart';
import 'qwen_tokenizer.dart';

/// Jenis dokumen yang dikenali secara dinamis oleh AI on-device.
enum SmartDocType { receipt, transfer, transit, invoice, other }

/// Hasil ekstraksi konteks & rincian item terstruktur (Strict JSON) dari LLM Qwen2.5-0.5B.
class SmartContextResult {
  final SmartDocType docType;
  final String merchant;
  final int amountTwd;
  final DateTime? date;
  final String category;
  final String paymentMethod;
  final String note;
  final List<ReceiptItem> items;
  final String rawJson;
  final int inferenceMs;

  const SmartContextResult({
    required this.docType,
    required this.merchant,
    required this.amountTwd,
    required this.date,
    required this.category,
    required this.paymentMethod,
    required this.note,
    this.items = const [],
    required this.rawJson,
    this.inferenceMs = 0,
  });

  String get docTypeLabel => switch (docType) {
        SmartDocType.receipt => 'Struk Belanja',
        SmartDocType.transfer => 'Bukti Transfer',
        SmartDocType.transit => 'Riwayat YouBike / Transit',
        SmartDocType.invoice => 'Tagihan / e-Invoice',
        SmartDocType.other => 'Catatan Transaksi',
      };

  static SmartDocType parseDocType(String? raw) => switch ((raw ?? '').trim().toLowerCase()) {
        'receipt' => SmartDocType.receipt,
        'transfer' => SmartDocType.transfer,
        'transit' || 'ubike' || 'youbike' || 'mrt' => SmartDocType.transit,
        'invoice' => SmartDocType.invoice,
        _ => SmartDocType.other,
      };
}

/// Engine inferensi on-device `Qwen2.5-0.5B-Instruct` (ONNX INT4) yang dioptimalkan
/// dengan **Background Warm-Up**, **Chunked Prefill**, **Batched Parallel OrtValue IPC**,
/// dan filter ketat anti-noise item.
class SmartContextExtractor {
  static const int maxNewTokens = 160;
  static const int prefillChunkSize = 192;
  static const int intraOpThreads = 4;
  static const Duration _idleUnloadAfter = Duration(minutes: 5);

  /// Prompt ringkas & tajam (~95 token) agar prefill & decode Qwen2.5 sangat cepat.
  static const String systemPrompt = '''
Ekstrak teks OCR transaksi Taiwan jadi 1 JSON valid tanpa markdown.
Aturan:
- doc_type: "receipt"|"transfer"|"transit"|"invoice"|"other". Tahun ROC+1911 (115->2026).
- items: HANYA barang/makanan yang dibeli (terjemahkan singkat ke Bahasa Indonesia). DILARANG keras memasukkan nama toko, alamat, telepon, tanggal, nomor invoice/seri/POS/barcode, pajak, stiker/poin, diskon, total/tunai/kembalian! Untuk transfer/transit/YouBike wajib items:[].
Format: {"doc_type":"","merchant":"","amount_twd":0,"date":"YYYY-MM-DD","category":"Makan & Minum|Belanja Harian|Transport & MRT|Tagihan & Kos|Kesehatan|Jajan & Belanja|Hiburan|Lainnya","payment_method":"Tunai|EasyCard / iPASS|LINE Pay / JKOPay|Transfer Bank|Kartu","note":"","items":[{"name":"","qty":1,"price":0}]}''';

  final AiModelManager _modelManager;

  Isolate? _worker;
  SendPort? _workerPort;
  ReceivePort? _responsePort;
  StreamSubscription<dynamic>? _responseSub;
  Future<void>? _starting;
  Completer<void>? _closeAck;
  Timer? _idleTimer;
  int _nextReqId = 1;
  final Map<int, Completer<Map<String, dynamic>>> _pending = {};

  SmartContextExtractor(this._modelManager);

  bool get isReady => _modelManager.isReady;

  void _resetIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = Timer(_idleUnloadAfter, () {
      if (_pending.isEmpty) {
        dispose().ignore();
      }
    });
  }

  /// Memuat tokenizer & sesi ONNX di background isolate saat pengguna membuka kamera/galeri
  /// sehingga saat foto selesai diambil, model sudah siap seketika (0ms cold-start!).
  Future<void> warmUp() async {
    if (!_modelManager.isReady) return;
    final modelPath = await _modelManager.modelPath;
    final tokenizerPath = await _modelManager.tokenizerPath;
    if (modelPath == null || tokenizerPath == null) return;
    _idleTimer?.cancel();
    try {
      await _ensureWorker(modelPath: modelPath, tokenizerPath: tokenizerPath);
      _workerPort?.send({'type': 'warmup'});
    } catch (_) {
      // Abaikan jika warmup gagal; akan dicoba ulang saat extract().
    } finally {
      if (_pending.isEmpty && _workerPort != null) {
        _resetIdleTimer();
      }
    }
  }

  /// Memadatkan teks OCR sebelum dikirim ke Qwen2.5: membuang baris kosong, barcode angka murni,
  /// dan boilerplate hukum e-Invoice agar token prefill minimal & inferensi super cepat.
  static String compactOcrForLlm(String raw) {
    final kept = <String>[];
    for (final line in raw.split('\n')) {
      final t = line.trim();
      if (t.isEmpty) continue;
      if (RegExp(r'^\d{8,}$').hasMatch(t)) continue; // barcode murni
      if (t.contains('退貨憑') || t.contains('歡迎再度光臨') || t.contains('謝謝惠顧') || t.contains('敬請惠存')) {
        continue;
      }
      kept.add(t);
    }
    final joined = kept.join('\n');
    final runes = joined.runes;
    return runes.length > 950 ? String.fromCharCodes(runes.take(950)) : joined;
  }

  /// Menjalankan ekstraksi konteks & item dinamis di background Isolate.
  Future<SmartContextResult?> extract(String ocrText) async {
    final trimmed = ocrText.trim();
    if (trimmed.isEmpty || !_modelManager.isReady) return null;

    final modelPath = await _modelManager.modelPath;
    final tokenizerPath = await _modelManager.tokenizerPath;
    if (modelPath == null || tokenizerPath == null) return null;

    _idleTimer?.cancel();
    await _ensureWorker(modelPath: modelPath, tokenizerPath: tokenizerPath);
    final port = _workerPort;
    if (port == null) return null;

    final clippedOcr = compactOcrForLlm(trimmed);
    if (clippedOcr.isEmpty) return null;

    final id = _nextReqId++;
    final completer = Completer<Map<String, dynamic>>();
    _pending[id] = completer;

    port.send({
      'type': 'extract',
      'id': id,
      'ocrText': clippedOcr,
    });

    try {
      final reply = await completer.future.timeout(
        const Duration(seconds: 24),
        onTimeout: () {
          _pending.remove(id);
          try {
            port.send({'type': 'abort', 'id': id});
          } catch (_) {}
          return {'error': 'Inference timeout'};
        },
      );

      if (reply['error'] != null) return null;
      final rawText = reply['text'] as String? ?? '';
      final elapsedMs = (reply['elapsedMs'] as num?)?.toInt() ?? 0;
      return parseStrictJsonContext(rawText, inferenceMs: elapsedMs);
    } finally {
      if (_pending.isEmpty && _workerPort != null) {
        _resetIdleTimer();
      }
    }
  }

  Future<void> _ensureWorker({
    required String modelPath,
    required String tokenizerPath,
  }) async {
    if (_workerPort != null) return;
    if (_starting != null) return _starting;

    final startCompleter = Completer<void>();
    _starting = startCompleter.future;

    try {
      final rootToken = ServicesBinding.rootIsolateToken;
      if (rootToken == null) {
        throw StateError('RootIsolateToken tidak tersedia.');
      }

      final rx = ReceivePort();
      _responsePort = rx;
      final readyPortCompleter = Completer<SendPort>();

      _responseSub = rx.listen((msg) {
        if (msg is SendPort) {
          if (!readyPortCompleter.isCompleted) readyPortCompleter.complete(msg);
          return;
        }
        if (msg is Map) {
          if (msg['type'] == 'closed') {
            if (_closeAck != null && !_closeAck!.isCompleted) {
              _closeAck!.complete();
            }
            return;
          }
          final id = msg['id'] as int?;
          if (id != null) {
            final c = _pending.remove(id);
            if (c != null && !c.isCompleted) {
              c.complete(Map<String, dynamic>.from(msg));
            }
          }
        }
      });

      _worker = await Isolate.spawn(
        _qwenIsolateEntry,
        {
          'replyPort': rx.sendPort,
          'rootToken': rootToken,
          'modelPath': modelPath,
          'tokenizerPath': tokenizerPath,
        },
        debugName: 'Qwen25ContextIsolate',
      );

      _workerPort = await readyPortCompleter.future.timeout(const Duration(seconds: 15));
      startCompleter.complete();
    } catch (e) {
      startCompleter.completeError(e);
      await dispose();
    } finally {
      _starting = null;
    }
  }

  /// Menutup sesi ONNX di Isolate secara anggun (`session.close()` selesai dulu sebelum `kill()`).
  Future<void> dispose() async {
    _idleTimer?.cancel();
    _idleTimer = null;

    final port = _workerPort;
    _workerPort = null;

    for (final c in _pending.values) {
      if (!c.isCompleted) c.complete({'error': 'Disposed'});
    }
    _pending.clear();

    if (port != null) {
      final ack = Completer<void>();
      _closeAck = ack;
      try {
        port.send({'type': 'close'});
        await ack.future.timeout(const Duration(seconds: 4));
      } catch (_) {}
      _closeAck = null;
    }

    await _responseSub?.cancel();
    _responseSub = null;
    _responsePort?.close();
    _responsePort = null;
    _worker?.kill(priority: Isolate.immediate);
    _worker = null;
  }

  /// Early-stop segera setelah objek JSON utama `{...}` tertutup seimbang.
  static bool hasCompleteJsonObject(String text) {
    final start = text.indexOf('{');
    if (start < 0) return false;
    var depth = 0;
    var inString = false;
    var escaped = false;

    for (var i = start; i < text.length; i++) {
      final ch = text.codeUnitAt(i);
      if (escaped) {
        escaped = false;
        continue;
      }
      if (ch == 92 && inString) {
        escaped = true;
        continue;
      }
      if (ch == 34) {
        inString = !inString;
        continue;
      }
      if (inString) continue;
      if (ch == 123) {
        depth++;
      } else if (ch == 125) {
        depth--;
        if (depth == 0) return true;
      }
    }
    return false;
  }

  /// Mengurai nominal TWD dari output JSON AI secara aman (mendukung pemisah ribuan `.` atau `,`).
  static int _parseAiTwdInt(Object? raw) {
    if (raw is int) return raw;
    if (raw is double) return raw.isFinite ? raw.round() : 0;
    if (raw is! String) return 0;
    var s = raw.replaceAll(RegExp(r'(?:NT\$|NTD|TWD|[€$元\s])', caseSensitive: false), '').trim();
    if (s.isEmpty) return 0;
    if (RegExp(r'^-?\d{1,3}(?:\.\d{3})+$').hasMatch(s)) {
      s = s.replaceAll('.', '');
    } else if (RegExp(r'^-?\d{1,3}(?:,\d{3})+$').hasMatch(s)) {
      s = s.replaceAll(',', '');
    } else if (s.contains(',') && !s.contains('.')) {
      s = s.replaceAll(',', '.');
    } else {
      s = s.replaceAll(',', '');
    }
    final v = double.tryParse(s.replaceAll(RegExp(r'[^\d.-]'), ''));
    if (v == null || !v.isFinite) return 0;
    return v.round().clamp(-99999999, 99999999);
  }

  /// Mengurai output JSON LLM menjadi [SmartContextResult] lengkap beserta `items` bersih.
  static SmartContextResult? parseStrictJsonContext(String rawOutput, {int inferenceMs = 0}) {
    final start = rawOutput.indexOf('{');
    if (start < 0) return null;

    var depth = 0;
    var inString = false;
    var escaped = false;
    var end = -1;

    for (var i = start; i < rawOutput.length; i++) {
      final ch = rawOutput.codeUnitAt(i);
      if (escaped) {
        escaped = false;
        continue;
      }
      if (ch == 92 && inString) {
        escaped = true;
        continue;
      }
      if (ch == 34) {
        inString = !inString;
        continue;
      }
      if (inString) continue;
      if (ch == 123) {
        depth++;
      } else if (ch == 125) {
        depth--;
        if (depth == 0) {
          end = i;
          break;
        }
      }
    }

    if (end <= start) return null;
    final rawSlice = rawOutput.substring(start, end + 1);
    final cleanedSlice = rawSlice.replaceAllMapped(RegExp(r',\s*([}\]])'), (m) => m.group(1)!);

    try {
      final map = jsonDecode(cleanedSlice);
      if (map is! Map<String, dynamic>) return null;

      final docType = SmartContextResult.parseDocType(map['doc_type']?.toString());
      final merchant = (map['merchant']?.toString() ?? '').replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
      final amountTwd = math.max(0, _parseAiTwdInt(map['amount_twd']));

      DateTime? parsedDate;
      final dateStr = (map['date']?.toString() ?? '').trim();
      final dm = RegExp(r'^(\d{3,4})[-/.](\d{1,2})[-/.](\d{1,2})$').firstMatch(dateStr);
      if (dm != null) {
        var y = int.parse(dm.group(1)!);
        if (y >= 100 && y <= 199) y += 1911;
        final m = int.parse(dm.group(2)!);
        final d = int.parse(dm.group(3)!);
        final now = DateTime.now();
        if (y >= now.year - 15 && y <= now.year + 1 && m >= 1 && m <= 12 && d >= 1 && d <= 31) {
          final candidate = DateTime(y, m, d);
          if (candidate.month == m && !candidate.isAfter(now.add(const Duration(days: 1)))) {
            parsedDate = candidate;
          }
        }
      }
      parsedDate ??= normalizeReceiptDate(dateStr);

      final category = (map['category']?.toString() ?? 'Lainnya').replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
      final paymentMethod = (map['payment_method']?.toString() ?? '').replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
      final note = (map['note']?.toString() ?? '').replaceAll(RegExp(r'[\r\n]+'), ' ').trim();

      final parsedItems = <ReceiptItem>[];
      if (docType == SmartDocType.receipt || docType == SmartDocType.invoice) {
        final rawItems = map['items'];
        if (rawItems is List) {
          final seen = <String>{};
          for (final entry in rawItems) {
            if (entry is! Map) continue;
            final name = (entry['name']?.toString() ?? '')
                .replaceAll(RegExp(r'[\r\n]+'), ' ')
                .replaceAll(' — NT\$', ' - NT\$')
                .trim();
            if (name.isEmpty || isNonItemNoise(name, merchant)) continue;
            final rawQty = entry['qty'];
            final qVal = switch (rawQty) {
              int v => v,
              double v => v.isFinite ? v.round() : null,
              String s => int.tryParse(s.replaceAll(RegExp(r'[^\d]'), '')),
              _ => null,
            };
            final qty = (qVal != null && qVal >= 1 && qVal <= 999) ? qVal : null;
            final rawPrice = entry['price'];
            final double? price = switch (rawPrice) {
              int v => v.toDouble(),
              double v => v.isFinite ? v : null,
              String s => () {
                  final pInt = _parseAiTwdInt(s);
                  return pInt != 0 ? pInt.toDouble() : double.tryParse(s.replaceAll(RegExp(r'[^\d.-]'), ''));
                }(),
              _ => null,
            };
            // Tolak jika harga item positif tapi lebih besar dari total transaksi (biasanya nomor seri/kode toko)
            if (price != null && amountTwd > 0 && price > amountTwd * 1.05 && price > 500) continue;
            final dedupKey = '${name.toLowerCase()}|${price?.round() ?? 0}|${qty ?? 1}';
            if (!seen.add(dedupKey)) continue;
            parsedItems.add(
              ReceiptItem(
                name,
                price: (price != null && price.isFinite && price != 0) ? price : null,
                qty: qty,
              ),
            );
          }
        }
      }

      return SmartContextResult(
        docType: docType,
        merchant: merchant,
        amountTwd: amountTwd,
        date: parsedDate,
        category: category.isEmpty ? 'Lainnya' : category,
        paymentMethod: paymentMethod,
        note: note,
        items: parsedItems,
        rawJson: rawSlice,
        inferenceMs: inferenceMs,
      );
    } catch (_) {
      return null;
    }
  }

  /// Filter ketat anti-noise: menolak judul struk, nama cabang/alamat, telepon, tanggal/jam,
  /// nomor seri/invoice/POS/barcode, poin/stiker, pajak, diskon, dan baris pembayaran/total.
  static bool isNonItemNoise(String name, String merchant) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return true;
    final upper = trimmed.replaceAll(' ', '').toUpperCase();
    // Izinkan 1 karakter CJK tunggal yang valid (mis. '蛋'), tolak 1 karakter Latin/simbol
    final isSingleCjk = trimmed.length == 1 && RegExp(r'^[\u4E00-\u9FFF]$').hasMatch(trimmed);
    if (!isSingleCjk && upper.length < 2) return true;
    if (merchant.isNotEmpty) {
      final mNorm = merchant.replaceAll(' ', '').toUpperCase();
      if (upper == mNorm || (mNorm.length >= 4 && upper.contains(mNorm))) return true;
    }
    // Nomor invoice Taiwan (HM-25732567), barcode, kode cabang (002-002-00309), kode alfanumerik murni
    if (RegExp(r'^[A-Z]{2}[-–]?\d{8}$').hasMatch(upper)) return true;
    if (RegExp(r'^\d{2,4}[-/:]\d{1,4}[-/:]\d{1,5}$').hasMatch(upper)) return true;
    if (RegExp(r'^\d{1,2}:\d{2}(:\d{2})?$').hasMatch(upper)) return true;
    if (RegExp(r'^(TEL|FAX|POS|TX|NO|ID|REF|SN)[#:\-\d]+$').hasMatch(upper)) return true;
    if (RegExp(r'^0\d{1,2}[-–]?\d{6,8}$').hasMatch(upper)) return true; // nomor telepon Taiwan
    if (upper.contains('***') || RegExp(r'^(?=.*\d)[A-Z0-9\-/#*:.,$元]+$').hasMatch(upper)) return true;
    // Alamat Taiwan (mengandung 縣/市/區/鎮 + 路/街/段/號)
    if (RegExp(r'(縣|市|區|鎮).*(路|街|段|巷|弄|號|樓)').hasMatch(upper)) return true;
    // Baris jumlah item ("共 20 項", "合計:1個", "頁:1/1")
    if (RegExp(r'^(共\d+項|頁[:：]?\d+/\d+|合計[:：]?\d+個?)$').hasMatch(upper)) return true;

    const blocked = [
      '電子發票', '證明聯', '消費明細', '銷貨明細', '交易明細', '明細聯', '統一發票', '發票號碼',
      '統一編號', '統編', '隨機碼', '載具', '手機條碼', '愛心碼', '賣方', '買方', '退貨憑',
      '序號', '機號', '店號', '店名', '收銀機', '收銀員', '單號', '交易序號', '門市', '分公司', '有限公司',
      '總計', '合計', '小計', '應付', '實付', '結帳金額', '消費金額', '應稅', '免稅', '稅額', '營業稅',
      '現金', '付現', '實收', '找零', '找錢', '找贖', '刷卡', '信用卡', '悠遊卡', '一卡通',
      'LINEPAY', '街口', '轉帳', '帳號', '銀行', '手續費', '餘額', '卡號', '會員', '點數', '印花', '貼紙',
      '福利卡', '折抵', '折扣', '優惠', '滿額', '贈品',
      '加值條碼', '加值前餘額', '加值後金額', '加值後餘額', '代收款', '代收項目', '繳款證明', '證明單',
      '顧客聯', '備註', '請攜帶', '請描帶', '查詢繳費', '繳費查詢', '請妥善保管', '交易完成', '恕不接受',
      '退費', '請洽', 'EC寄件', 'EC取件', 'IC寄件', 'IC取件',
      'SERIAL', 'INVOICE', 'RECEIPT', 'TOTAL', 'SUBTOTAL', 'CASH', 'CHANGE', 'TAX', 'VAT',
      'DISCOUNT', 'MEMBER', 'POINTS', 'TEL:', 'FAX:', 'POS#', 'THANKYOU', 'WELCOME',
    ];
    return blocked.any(upper.contains);
  }
}

/// Entrypoint worker Isolate untuk tokenisasi BPE + sesi inferensi ONNX Runtime.
Future<void> _qwenIsolateEntry(Map<String, dynamic> initArgs) async {
  final replyPort = initArgs['replyPort'] as SendPort;
  final rootToken = initArgs['rootToken'] as RootIsolateToken;
  final modelPath = initArgs['modelPath'] as String;
  final tokenizerPath = initArgs['tokenizerPath'] as String;

  BackgroundIsolateBinaryMessenger.ensureInitialized(rootToken);

  final rx = ReceivePort();
  replyPort.send(rx.sendPort);

  QwenTokenizer? tokenizer;
  OrtSession? session;
  Future<void>? loadingFuture;
  var pastKeyNames = <String>[];
  var pastValueNames = <String>[];
  var needsPositionIds = false;
  var kvIsFloat16 = false;
  var kvHeads = 2;
  var headDim = 64;

  var closing = false;
  var latestReqId = 0;
  final abortedIds = <int>{};
  final queue = <Map<String, dynamic>>[];
  var processingQueue = false;

  Future<void> ensureLoaded() {
    if (session != null && tokenizer != null) return Future<void>.value();
    return loadingFuture ??= () async {
      try {
        // Muat tokenizer JSON dan ONNX session secara paralel untuk memangkas cold-start!
        final tokFuture = tokenizer != null ? Future.value(tokenizer!) : QwenTokenizer.fromFile(tokenizerPath);
        final ort = OnnxRuntime();
        final options = OrtSessionOptions(
          useArena: false,
          intraOpNumThreads: SmartContextExtractor.intraOpThreads,
        );
        final sessFuture = session != null ? Future.value(session!) : ort.createSession(modelPath, options: options);

        final results = await Future.wait<dynamic>([tokFuture, sessFuture]);
        tokenizer = results[0] as QwenTokenizer;
        final loaded = results[1] as OrtSession;
        session = loaded;

        final inputs = loaded.inputNames;
        needsPositionIds = inputs.contains('position_ids');
        pastKeyNames = inputs.where((n) => n.startsWith('past_key_values.') && n.endsWith('.key')).toList()
          ..sort(_layerSort);
        pastValueNames = inputs.where((n) => n.startsWith('past_key_values.') && n.endsWith('.value')).toList()
          ..sort(_layerSort);

        final info = await loaded.getInputInfo();
        for (final entry in info) {
          final name = entry['name']?.toString() ?? '';
          if (name == 'past_key_values.0.key') {
            final typeStr = entry['type']?.toString().toLowerCase() ?? '';
            kvIsFloat16 = typeStr.contains('float16');
            final shape = entry['shape'];
            if (shape is List && shape.length == 4) {
              if (shape[1] is int && (shape[1] as int) > 0) kvHeads = shape[1] as int;
              if (shape[3] is int && (shape[3] as int) > 0) headDim = shape[3] as int;
            }
            break;
          }
        }
      } finally {
        loadingFuture = null;
      }
    }();
  }

  Future<void> disposeAll(Iterable<OrtValue> values) async {
    final list = values.toList(growable: false);
    if (list.isEmpty) return;
    await Future.wait([
      for (final v in list)
        v.dispose().catchError((_) {}),
    ]);
  }

  /// Satu langkah forward ONNX dengan alokasi & disposal paralel (`Future.wait`)
  /// untuk memangkas overhead Pigeon IPC hingga ~3x lebih cepat.
  Future<(int?, Map<String, OrtValue>)> forwardStep({
    required OrtSession sess,
    required List<int> stepIds,
    required int totalLen,
    required Map<String, OrtValue> currentPast,
    required bool extractLastLogits,
  }) async {
    final seqLen = stepIds.length;
    OrtValue? inputIdsTensor;
    OrtValue? attnMaskTensor;
    OrtValue? posTensor;
    Map<String, OrtValue>? outputs;
    final nextPast = <String, OrtValue>{};

    try {
      final startPos = totalLen - seqLen;
      final tensorFutures = <Future<OrtValue>>[
        OrtValue.fromList(Int64List.fromList(stepIds), [1, seqLen]),
        OrtValue.fromList(Int64List.fromList(List<int>.filled(totalLen, 1)), [1, totalLen]),
        if (needsPositionIds)
          OrtValue.fromList(Int64List.fromList([for (var i = 0; i < seqLen; i++) startPos + i]), [1, seqLen]),
      ];
      final created = await Future.wait(tensorFutures);
      inputIdsTensor = created[0];
      attnMaskTensor = created[1];
      if (needsPositionIds) posTensor = created[2];

      final feeds = <String, OrtValue>{
        'input_ids': inputIdsTensor,
        'attention_mask': attnMaskTensor,
        'position_ids': ?posTensor,
        ...currentPast,
      };

      outputs = await sess.run(feeds);

      int? bestId;
      final logitsVal = outputs.remove('logits');
      if (logitsVal != null) {
        if (extractLastLogits) {
          final vocabSize = logitsVal.shape.last;
          final flatLogits = await logitsVal.asFlattenedList();
          final offset = (seqLen - 1) * vocabSize;
          var best = 0;
          var bestLogit = double.negativeInfinity;
          for (var v = 0; v < vocabSize; v++) {
            final val = (flatLogits[offset + v] as num).toDouble();
            if (val > bestLogit) {
              bestLogit = val;
              best = v;
            }
          }
          bestId = best;
        }
        await logitsVal.dispose();
      }

      for (var i = 0; i < pastKeyNames.length; i++) {
        final presentK = outputs.remove('present.$i.key');
        final presentV = outputs.remove('present.$i.value');
        if (presentK != null && presentV != null) {
          nextPast[pastKeyNames[i]] = presentK;
          nextPast[pastValueNames[i]] = presentV;
        } else {
          if (presentK != null) await presentK.dispose();
          if (presentV != null) await presentV.dispose();
        }
      }

      return (bestId, nextPast);
    } catch (_) {
      await disposeAll(nextPast.values);
      rethrow;
    } finally {
      final toClean = <OrtValue>[
        ?inputIdsTensor,
        ?attnMaskTensor,
        ?posTensor,
        if (outputs != null) ...outputs.values,
      ];
      await disposeAll(toClean);
    }
  }

  Future<String> runGreedyExtract(int reqId, String ocrText) async {
    bool isCancelled() => closing || abortedIds.contains(reqId) || reqId < latestReqId;

    await ensureLoaded();
    if (isCancelled()) return '';

    final tok = tokenizer!;
    final sess = session!;

    final promptIds = tok.encodeChatMl(
      systemPrompt: SmartContextExtractor.systemPrompt,
      userPrompt: 'OCR:\n$ocrText',
    );
    if (promptIds.isEmpty) return '';

    final generatedIds = <int>[];
    var pastTensors = <String, OrtValue>{};

    try {
      // Buat seluruh 48 tensor KV kosong secara paralel sekaligus (bukan 48x await berurutan!)
      final layerCount = pastKeyNames.length;
      final emptyF32 = Float32List(0);
      final shape = [1, kvHeads, 0, headDim];
      final rawK = await Future.wait([for (var i = 0; i < layerCount; i++) OrtValue.fromList(emptyF32, shape)]);
      final rawV = await Future.wait([for (var i = 0; i < layerCount; i++) OrtValue.fromList(emptyF32, shape)]);
      if (kvIsFloat16) {
        final f16K = await Future.wait([for (final t in rawK) t.to(OrtDataType.float16)]);
        final f16V = await Future.wait([for (final t in rawV) t.to(OrtDataType.float16)]);
        await disposeAll([...rawK, ...rawV]);
        for (var i = 0; i < layerCount; i++) {
          pastTensors[pastKeyNames[i]] = f16K[i];
          pastTensors[pastValueNames[i]] = f16V[i];
        }
      } else {
        for (var i = 0; i < layerCount; i++) {
          pastTensors[pastKeyNames[i]] = rawK[i];
          pastTensors[pastValueNames[i]] = rawV[i];
        }
      }

      // Tahap 1: Chunked Prefill (chunk 192 token) -> logits dibuang langsung di native C++!
      var cursor = 0;
      final prefixEnd = promptIds.length - 1;
      while (cursor < prefixEnd) {
        if (isCancelled()) return '';
        final end = math.min(cursor + SmartContextExtractor.prefillChunkSize, prefixEnd);
        final chunk = promptIds.sublist(cursor, end);
        final (_, nextPast) = await forwardStep(
          sess: sess,
          stepIds: chunk,
          totalLen: end,
          currentPast: pastTensors,
          extractLastLogits: false,
        );
        await disposeAll(pastTensors.values);
        pastTensors = nextPast;
        cursor = end;
      }

      // Tahap 2: Greedy Decode mulai dari 1 token terakhir prompt (`seqLen == 1` -> logits cuma ~600 KB)
      var totalLen = promptIds.length;
      var stepIds = <int>[promptIds.last];

      for (var step = 0; step < SmartContextExtractor.maxNewTokens; step++) {
        if (isCancelled()) return '';

        final (bestId, nextPast) = await forwardStep(
          sess: sess,
          stepIds: stepIds,
          totalLen: totalLen,
          currentPast: pastTensors,
          extractLastLogits: true,
        );
        await disposeAll(pastTensors.values);
        pastTensors = nextPast;

        if (bestId == null || bestId == QwenTokenizer.imEndId || bestId == QwenTokenizer.endoOfTextId) {
          break;
        }

        generatedIds.add(bestId);
        // Cek early-stop hanya setelah minimal 10 token untuk menghemat decode string tiap step
        if (generatedIds.length >= 10) {
          final decodedNow = tok.decode(generatedIds);
          if (SmartContextExtractor.hasCompleteJsonObject(decodedNow)) {
            return decodedNow;
          }
        }

        stepIds = <int>[bestId];
        totalLen += 1;
      }

      return tok.decode(generatedIds);
    } finally {
      await disposeAll(pastTensors.values);
    }
  }

  Future<void> drainQueue() async {
    if (processingQueue) return;
    processingQueue = true;
    try {
      while (queue.isNotEmpty && !closing) {
        final job = queue.removeAt(0);
        final id = job['id'] as int;
        if (abortedIds.remove(id) || id < latestReqId) {
          replyPort.send({'id': id, 'error': 'Aborted', 'elapsedMs': 0});
          continue;
        }
        final ocrText = job['ocrText'] as String? ?? '';
        final sw = Stopwatch()..start();
        try {
          final text = await runGreedyExtract(id, ocrText);
          if (closing || abortedIds.remove(id)) {
            replyPort.send({'id': id, 'error': 'Aborted', 'elapsedMs': sw.elapsedMilliseconds});
          } else {
            replyPort.send({'id': id, 'text': text, 'elapsedMs': sw.elapsedMilliseconds});
          }
        } catch (e) {
          replyPort.send({'id': id, 'error': '$e', 'elapsedMs': sw.elapsedMilliseconds});
        }
      }
      if (closing) {
        try {
          await session?.close();
        } catch (_) {}
        session = null;
        replyPort.send({'type': 'closed'});
        rx.close();
      }
    } finally {
      processingQueue = false;
    }
  }

  rx.listen((msg) async {
    if (msg is! Map) return;
    final type = msg['type'];
    if (type == 'close') {
      closing = true;
      queue.clear();
      if (!processingQueue) {
        try {
          await session?.close();
        } catch (_) {}
        session = null;
        replyPort.send({'type': 'closed'});
        rx.close();
      }
      return;
    }
    if (type == 'warmup') {
      if (!closing) {
        unawaited(ensureLoaded().catchError((_) {}));
      }
      return;
    }
    if (type == 'abort') {
      final id = msg['id'] as int?;
      if (id != null) abortedIds.add(id);
      return;
    }
    if (type == 'extract') {
      final id = msg['id'] as int;
      if (id > latestReqId) latestReqId = id;
      queue.add(Map<String, dynamic>.from(msg));
      unawaited(drainQueue());
    }
  });
}

int _layerSort(String a, String b) {
  final na = int.tryParse(RegExp(r'\.(\d+)\.').firstMatch(a)?.group(1) ?? '') ?? 0;
  final nb = int.tryParse(RegExp(r'\.(\d+)\.').firstMatch(b)?.group(1) ?? '') ?? 0;
  return na.compareTo(nb);
}
