import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../ai/smart_context_extractor.dart';
import '../app_services.dart';
import '../data/database.dart';
import '../ocr/receipt_auto_crop.dart';
import '../receipt/categorizer.dart';
import '../receipt/payment_detector.dart';
import '../receipt/receipt_parser.dart';
import '../receipt/receipt_scanner.dart';
import '../receipt/taiwan_translator.dart';
import 'expense_form_screen.dart';
import 'l10n.dart';
import 'receipt_camera_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/curved_sheet_scaffold.dart';
import 'widgets/pill_action_button.dart';
import 'widgets/scanner_graphic.dart';

/// Membuka kamera dengan **Marking Penyesuai Ukuran Kertas** (saat [fromCamera] == true)
/// atau pemilih Galeri (saat [fromCamera] == false), lalu memproses hasil secara cerdas.
Future<void> startScan(BuildContext context, {required bool fromCamera}) async {
  final services = AppServices.of(context);
  final navigator = Navigator.of(context);

  // Mulai pemanasan model AI Qwen2.5 di background selagi pengguna membidik kamera / memilih foto
  services.smartExtractor?.warmUp().ignore();

  Uint8List? bytes;
  if (fromCamera) {
    bytes = await services.lock.whileAway(
      () => navigator.push<Uint8List>(
        MaterialPageRoute(builder: (_) => const ReceiptCameraScreen()),
      ),
    );
  } else {
    final file = await services.lock.whileAway(
      () => ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 2400,
        maxHeight: 2400,
        imageQuality: 92,
      ),
    );
    if (file != null) {
      bytes = await _readAndDelete(file);
    }
  }

  if (bytes == null || !navigator.mounted) return;
  await navigator.push(
    MaterialPageRoute(
      builder: (_) => ScanProcessingScreen(bytes!, preCroppedByGuide: fromCamera),
    ),
  );
}

Future<Uint8List> _readAndDelete(XFile file) async {
  final bytes = await file.readAsBytes();
  try {
    await deletePickerCopies(await getTemporaryDirectory());
  } on FileSystemException {
    // Coba lagi pada scan berikutnya.
  }
  return bytes;
}

final _uuid = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$');

Future<void> deletePickerCopies(Directory cache, {Duration? olderThan}) async {
  final limit = olderThan == null ? null : DateTime.now().subtract(olderThan);
  await for (final e in cache.list()) {
    final name = p.basename(e.path);
    if (limit != null && (await e.stat()).modified.isAfter(limit)) continue;
    if (e is Directory && _uuid.hasMatch(name)) {
      await e.delete(recursive: true);
    } else if (e is File && (name.startsWith('scaled_') || name.startsWith('image_picker'))) {
      await e.delete();
    }
  }
}

Future<void> recoverLostScan(BuildContext context) async {
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final recoveredMsg = context.l10n.scanRecovered;
  final LostDataResponse lost;
  try {
    lost = await ImagePicker().retrieveLostData();
  } catch (_) {
    return;
  }
  final file = lost.file;
  if (lost.isEmpty || file == null) return;
  final bytes = await _readAndDelete(file);
  if (!navigator.mounted) return;
  messenger.showSnackBar(SnackBar(content: Text(recoveredMsg)));
  await navigator.push(MaterialPageRoute(builder: (_) => ScanProcessingScreen(bytes)));
}

/// Layar proses pemindaian yang menggabungkan Auto-Crop + RapidOCR + Qwen2.5-0.5B
/// agar bisa memahami struk belanja, bukti transfer, maupun riwayat YouBike secara dinamis.
class ScanProcessingScreen extends StatefulWidget {
  final Uint8List bytes;
  final bool preCroppedByGuide;
  const ScanProcessingScreen(this.bytes, {super.key, this.preCroppedByGuide = false});

  @override
  State<ScanProcessingScreen> createState() => _ScanProcessingScreenState();
}

class _ScanProcessingScreenState extends State<ScanProcessingScreen> with SingleTickerProviderStateMixin {
  late Uint8List _previewBytes = widget.bytes;
  String _stageText = 'Merapikan foto...';
  String? _error;
  bool _started = false;
  late final AnimationController _laserCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _run();
  }

  @override
  void dispose() {
    _laserCtrl.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final services = AppServices.of(context);
    final l = context.l10n;
    try {
      // Tahap 1: Jika foto dari Galeri, auto-crop area kertas dari latar meja terlebih dahulu.
      // Jika dari Kamera, foto sudah dipotong presisi mengikuti kotak Auto-Framing!
      var workingBytes = widget.bytes;
      if (!widget.preCroppedByGuide) {
        try {
          workingBytes = await ReceiptAutoCrop.preCropReceiptPaper(widget.bytes);
          if (mounted && !identical(workingBytes, widget.bytes)) {
            setState(() => _previewBytes = workingBytes);
          }
        } catch (_) {
          workingBytes = widget.bytes;
        }
      }

      if (!mounted) return;
      setState(() => _stageText = l.scanPreparing);
      final scanner = await services.scanner();
      if (!mounted) return;
      final aiReady = services.aiModelManager?.isReady ?? false;
      setState(() => _stageText = aiReady ? 'Membaca struk dengan AI...' : l.scanReading);

      final lang = await services.db.setting('receipt_lang') ?? 'zh_tw';
      final result = await scanner.scan(workingBytes, lang: lang);
      debugPrint(
        'Scansione: ${result.ocr.lines.length} righe, ocr=${result.ocr.timingsMs}, ai=${result.aiContext?.inferenceMs ?? 0}ms',
      );

      // Tahap 2: Auto-crop presisi & pelurusan kemiringan mengikuti kotak teks OCR + tepi fisik kertas
      // (berjalan cepat di background isolate dengan batas maks 1600px untuk hasil foto struk yang rapi).
      var finalBytes = workingBytes;
      try {
        final skew = ReceiptScanner.estimateSkew(result.ocr.lines);
        finalBytes = await ReceiptAutoCrop.cropReceiptFromOcr(
          workingBytes,
          result.ocr.lines,
          skewRadians: skew,
        );
      } catch (_) {
        finalBytes = workingBytes;
      }

      final db = services.db;
      final categories = await db.allCategories();
      final rules = await db.loadMerchantRules();
      final accounts = await db.watchAccounts().first;
      final ai = result.aiContext;

      final isNonReceiptDoc = ai != null &&
          (ai.docType == SmartDocType.transfer || ai.docType == SmartDocType.transit);
      final isDynamicAiDoc = isNonReceiptDoc ||
          (ai != null &&
              (ai.docType == SmartDocType.other ||
                  (ai.docType == SmartDocType.invoice && displayMerchant(result.parsed.company).isEmpty)));

      final parsedMerchant = displayMerchant(result.parsed.company);
      final rawMerchant = isDynamicAiDoc
          ? (ai.merchant.isNotEmpty ? ai.merchant : parsedMerchant)
          : (ai != null && ai.merchant.isNotEmpty ? ai.merchant : parsedMerchant);
      final merchant = formatBilingualMerchant(rawMerchant);

      final int? amountCents;
      if (isDynamicAiDoc && ai.amountTwd > 0) {
        amountCents = ai.amountTwd * 100;
      } else if (ai != null && ai.amountTwd > 0) {
        amountCents = ai.amountTwd * 100;
      } else if (result.parsed.total > 0) {
        amountCents = (result.parsed.total * 100).round();
      } else {
        amountCents = null;
      }

      // Utamakan hasil item bersih dari Qwen2.5 (tanpa fallback ke parser statis bila Qwen2.5 sudah menjawab)
      final List<ReceiptItem> finalItems;
      if (isNonReceiptDoc) {
        finalItems = const [];
      } else if (ai != null) {
        finalItems = ai.items;
      } else {
        finalItems = [
          for (final it in result.parsed.items)
            if (!SmartContextExtractor.isNonItemNoise(it.name, rawMerchant))
              ReceiptItem(formatIndonesianItem(it.name), price: it.price, qty: it.qty),
        ];
      }

      final itemsText = finalItems
          .map((it) {
            final cleanName = it.name.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
            final qtyPart = (it.qty != null && it.qty! > 0) ? ' x${it.qty}' : '';
            if (it.price == null) return '• $cleanName$qtyPart';
            final priceVal = it.price!;
            final pStr = (priceVal % 1 == 0) ? '${priceVal.round()}' : priceVal.toStringAsFixed(2);
            return '• $cleanName$qtyPart — NT\$ $pStr';
          })
          .join('\n');

      final aiCategoryId = ai == null ? null : _matchAiCategoryId(ai.category, categories, l);
      final suggestion = suggestCategory(
        merchant: rawMerchant,
        ocrText: result.ocr.text,
        rules: rules,
        categories: [
          for (final c in categories)
            CategoryKeywords.parse(c.id, c.keywords, extraCsv: builtinTaiwanKeywordsFor(c.name)),
        ],
      );

      // Untuk dokumen dinamis (transfer/YouBike/catatan bebas) utamakan pemahaman konteks AI Qwen2.5
      final int? categoryId;
      final String? categoryReason;
      if (isDynamicAiDoc && aiCategoryId != null) {
        categoryId = aiCategoryId;
        categoryReason = 'Konteks AI: ${ai.docTypeLabel} · ${ai.category}';
      } else if (suggestion.categoryId != null) {
        categoryId = suggestion.categoryId;
        categoryReason = describeSuggestion(suggestion, l);
      } else if (aiCategoryId != null) {
        categoryId = aiCategoryId;
        categoryReason = 'Konteks AI: ${ai!.docTypeLabel} · ${ai.category}';
      } else {
        categoryId = (categories.where((c) => c.name == 'Altro').firstOrNull ?? categories.firstOrNull)?.id;
        categoryReason = null;
      }

      final kind = _matchAiPaymentKind(ai?.paymentMethod) ?? detectPaymentKind(result.ocr.text);
      final account = kind == null
          ? null
          : (accounts.where((a) => a.kind == kind).firstOrNull ??
              (kind == AccountKind.other
                  ? accounts.where((a) => a.kind == AccountKind.card).firstOrNull
                  : null));

      final warnings = <String>[
        if (result.ocr.lines.isEmpty) l.scanWarnNoText,
        if (result.ocr.lines.isNotEmpty && amountCents == null) l.scanWarnNoTotal,
        if (result.ocr.lines.isNotEmpty && merchant.isEmpty) l.scanWarnNoMerchant,
      ];

      if (!mounted) return;
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ExpenseFormScreen(
            draft: ScanDraft(
              imageBytes: finalBytes,
              amountCents: amountCents,
              date: result.date,
              merchant: merchant,
              ocrText: result.ocr.text,
              itemsText: itemsText,
              categoryId: categoryId,
              categoryReason: categoryReason,
              accountId: account?.id,
              note: ai?.note ?? '',
              docType: ai?.docType,
              docTypeLabel: ai?.docTypeLabel,
              warnings: warnings,
            ),
          ),
        ),
      );
    } catch (_) {
      if (mounted) setState(() => _error = 'Struk belum bisa dibaca. Coba foto ulang atau isi manual.');
    }
  }

  static int? _matchAiCategoryId(String aiCat, List<Category> categories, AppLocalizations l) {
    final q = aiCat.trim().toLowerCase();
    if (q.isEmpty) return null;
    const dbNameMap = <String, String>{
      'belanja harian': 'Spesa',
      'makan & minum': 'Ristoranti e bar',
      'transport & mrt': 'Trasporti',
      'tagihan & kos': 'Casa e bollette',
      'kesehatan': 'Salute',
      'jajan & belanja': 'Shopping',
      'hiburan': 'Svago',
      'lainnya': 'Altro',
    };
    final mappedDbName = dbNameMap[q];
    for (final c in categories) {
      if (mappedDbName != null && c.name == mappedDbName) return c.id;
      if (categoryLabel(c, l).toLowerCase() == q || c.name.toLowerCase() == q) return c.id;
    }
    return null;
  }

  static AccountKind? _matchAiPaymentKind(String? method) {
    final m = (method ?? '').trim().toLowerCase();
    if (m.isEmpty) return null;
    if (m.contains('tunai') || m.contains('cash')) return AccountKind.cash;
    if (m.contains('line pay') ||
        m.contains('jkopay') ||
        m.contains('easycard') ||
        m.contains('ipass') ||
        m.contains('youbike')) {
      return AccountKind.other;
    }
    if (m.contains('kartu') || m.contains('card') || m.contains('transfer') || m.contains('bank')) {
      return AccountKind.card;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return CurvedSheetScaffold(
      title: 'Scan Struk',
      uppercaseTitle: true,
      bottomClearance: 14,
      overlappingBottom: Center(
        child: CircleCloseButton(onTap: () => Navigator.pop(context)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 24, 28, 36),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 104,
              height: 124,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isDark ? Colors.white10 : const Color(0xFFFFF4D9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.memory(
                  _previewBytes,
                  key: ValueKey(identityHashCode(_previewBytes)),
                  fit: BoxFit.cover,
                  cacheHeight: 420,
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (_error == null) ...[
              AnimatedBuilder(
                animation: _laserCtrl,
                builder: (context, _) => BarcodeScannerGraphic(
                  width: 196,
                  height: 126,
                  laserPosition: _laserCtrl.value,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _stageText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l.scanOffline,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ] else ...[
              const Icon(Icons.error_outline_rounded, size: 48, color: AppColors.budgetOverRed),
              const SizedBox(height: 14),
              Text(
                l.scanFailed,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                _error!,
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: AppColors.budgetOverRed),
              ),
              const SizedBox(height: 18),
              PillActionButton(
                label: l.addManualTitle,
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const ExpenseFormScreen()),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
