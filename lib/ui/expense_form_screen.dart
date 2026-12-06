import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ai/smart_context_extractor.dart';
import '../app_services.dart';
import '../data/budget.dart';
import '../data/database.dart';
import '../receipt/categorizer.dart';
import '../receipt/receipt_parser.dart';
import 'format.dart';
import 'l10n.dart';
import 'theme/app_theme.dart';
import 'widgets/curved_sheet_scaffold.dart';
import 'widgets/pastel_category_badge.dart';
import 'widgets/pill_action_button.dart';

/// Data hasil scan struk / bukti transfer / riwayat perjalanan sebelum disimpan.
class ScanDraft {
  final Uint8List imageBytes;
  final int? amountCents;
  final DateTime? date;
  final String merchant;
  final String ocrText;
  final String itemsText;
  final int? categoryId;
  final String? categoryReason;
  final int? accountId;
  final String note;
  final SmartDocType? docType;
  final String? docTypeLabel;
  final List<String> warnings;

  const ScanDraft({
    required this.imageBytes,
    required this.amountCents,
    required this.date,
    required this.merchant,
    required this.ocrText,
    this.itemsText = '',
    this.categoryId,
    this.categoryReason,
    this.accountId,
    this.note = '',
    this.docType,
    this.docTypeLabel,
    this.warnings = const [],
  });
}

/// Layar konfirmasi hasil scan & catat manual dengan penyimpanan transaksi
/// yang dijamin unik per transaksi (tidak pernah menimpa transaksi lain dari toko yang sama).
class ExpenseFormScreen extends StatefulWidget {
  final int? expenseId;
  final ScanDraft? draft;
  const ExpenseFormScreen({super.key, this.expenseId, this.draft});

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  static const _quickAmountsTwd = [50, 100, 200, 500];

  final _amount = TextEditingController();
  final _merchant = TextEditingController();
  final _note = TextEditingController();
  List<ReceiptItem> _itemsList = [];
  final _merchantFocus = FocusNode();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _merchantFocus.addListener(() {
      if (!_merchantFocus.hasFocus) _resuggestCategory();
    });
    _amount.addListener(() {
      if (mounted) setState(() {});
    });
  }

  late AppDatabase _db;
  Stream<List<Account>>? _accountsStream;
  bool _loaded = false;
  bool _saving = false;
  bool _savedDone = false;
  Expense? _existing;

  DateTime _date = DateTime.now();
  int? _categoryId;
  int? _accountId;
  String? _categoryReason;
  bool _categoryTouched = false;
  List<String> _merchants = const [];
  List<Category> _categories = const [];
  Map<String, int> _rules = const {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    _db = AppServices.of(context).db;
    _accountsStream = _db.watchAccounts();
    _load();
  }

  Future<void> _load() async {
    final merchants = await _db.recentMerchants();
    final categories = await _db.allCategories();
    final rules = await _db.loadMerchantRules();
    final accounts = await _db.watchAccounts().first;
    Expense? existing;
    if (widget.expenseId != null) existing = await _db.expenseById(widget.expenseId!);
    final lastAccount = await _db.setting('last_account');

    if (!mounted) return;
    setState(() {
      _merchants = merchants;
      _categories = categories;
      _rules = rules;
      _existing = existing;
      if (existing != null) {
        _amount.text = centsToInput(context, existing.amountCents);
        _merchant.text = existing.merchant;
        _itemsList = _parseItemsText(existing.itemsText ?? '');
        _note.text = existing.note;
        _date = existing.date;
        _categoryId = existing.categoryId;
        _accountId = existing.accountId;
        _categoryTouched = true;
      } else {
        final d = widget.draft;
        if (d != null) {
          if (d.amountCents != null) _amount.text = centsToInput(context, d.amountCents!);
          _merchant.text = d.merchant;
          _itemsList = _parseItemsText(d.itemsText);
          _note.text = d.note;
          _date = d.date ?? DateTime.now();
          _categoryId = d.categoryId ?? (categories.isNotEmpty ? categories.first.id : null);
          _categoryReason = d.categoryReason;
          _accountId = d.accountId;
        } else if (categories.isNotEmpty) {
          _categoryId = categories.first.id;
        }
        final savedAccId = int.tryParse(lastAccount ?? '');
        _accountId ??= accounts.any((a) => a.id == savedAccId)
            ? savedAccId
            : (accounts.isEmpty ? null : accounts.first.id);
      }
    });
  }

  void _resuggestCategory() {
    if (_categoryTouched) return;
    final s = suggestCategory(
      merchant: _merchant.text,
      ocrText: widget.draft?.ocrText ?? '',
      rules: _rules,
      categories: [
        for (final c in _categories)
          CategoryKeywords.parse(c.id, c.keywords, extraCsv: builtinTaiwanKeywordsFor(c.name)),
      ],
    );
    if (s.categoryId != null) {
      setState(() {
        _categoryId = s.categoryId;
        _categoryReason = describeSuggestion(s, context.l10n, fromReceipt: widget.draft != null);
      });
    }
  }

  static List<ReceiptItem> _parseItemsText(String raw) {
    final out = <ReceiptItem>[];
    for (final line in raw.split('\n')) {
      var t = line.trim();
      if (t.isEmpty) continue;
      if (t.startsWith('•')) t = t.substring(1).trim();
      double? price;
      final pm = RegExp(r'^(.*?)\s*[—–-]\s*NT\$\s*(-?\d+(?:\.\d+)?)\s*$', caseSensitive: false).firstMatch(t);
      if (pm != null) {
        t = pm.group(1)!.trim();
        price = double.tryParse(pm.group(2)!);
      }
      int? qty;
      final qm = RegExp(r'^(.*?)\s+[x×](\d+)\s*$', caseSensitive: false).firstMatch(t);
      if (qm != null) {
        t = qm.group(1)!.trim();
        qty = int.tryParse(qm.group(2)!);
      }
      if (t.isNotEmpty) out.add(ReceiptItem(t, price: price, qty: qty));
    }
    return out;
  }

  static String? _serializeItemsList(List<ReceiptItem> items) {
    if (items.isEmpty) return null;
    return items.map((it) {
      final cleanName = it.name.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
      final qtyPart = (it.qty != null && it.qty! > 0) ? ' x${it.qty}' : '';
      if (it.price == null) return '• $cleanName$qtyPart';
      final pVal = it.price!;
      final pStr = (pVal % 1 == 0) ? '${pVal.round()}' : pVal.toStringAsFixed(2);
      return '• $cleanName$qtyPart — NT\$ $pStr';
    }).join('\n');
  }

  Future<void> _editItemDialog({int? index}) async {
    final existing = index == null ? null : _itemsList[index];
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final qtyCtrl = TextEditingController(text: existing?.qty != null ? '${existing!.qty}' : '');
    final priceCtrl = TextEditingController(
      text: existing?.price != null
          ? ((existing!.price! % 1 == 0) ? '${existing.price!.round()}' : existing.price!.toStringAsFixed(2))
          : '',
    );
    String? nameErr;
    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialog) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            title: Text(existing == null ? 'Tambah Barang' : 'Edit Barang',
                style: const TextStyle(fontWeight: FontWeight.w800)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) {
                    if (nameErr != null) setDialog(() => nameErr = null);
                  },
                  decoration: InputDecoration(
                    labelText: 'Nama Barang',
                    hintText: 'Misal: Onigiri Tuna',
                    errorText: nameErr,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    SizedBox(
                      width: 96,
                      child: TextField(
                        controller: qtyCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(labelText: 'Qty', hintText: '-', prefixText: '×'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: priceCtrl,
                        keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
                        decoration: const InputDecoration(labelText: 'Harga', prefixText: 'NT\$ '),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
              FilledButton(
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty) {
                    setDialog(() => nameErr = 'Nama barang wajib diisi');
                    return;
                  }
                  Navigator.pop(ctx, true);
                },
                child: Text(context.l10n.save),
              ),
            ],
          ),
        ),
      );
      if (ok != true || !mounted) return;
      final name = nameCtrl.text.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
      final rawQty = int.tryParse(qtyCtrl.text.trim());
      final qty = (rawQty != null && rawQty >= 1) ? rawQty.clamp(1, 999) : null;
      final price = double.tryParse(priceCtrl.text.trim().replaceAll(',', ''));
      setState(() {
        final updated = [..._itemsList];
        final item = ReceiptItem(name, price: (price != null && price.isFinite) ? price : null, qty: qty);
        if (index == null) {
          updated.add(item);
        } else {
          updated[index] = item;
        }
        _itemsList = updated;
      });
    } finally {
      nameCtrl.dispose();
      qtyCtrl.dispose();
      priceCtrl.dispose();
    }
  }

  Future<void> _save() async {
    if (_saving || _savedDone) return;
    if (!_formKey.currentState!.validate()) return;
    final l = context.l10n;
    final category = _categories.where((c) => c.id == _categoryId).firstOrNull;
    if (category == null || _accountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.chooseCategory)));
      return;
    }
    setState(() => _saving = true);
    try {
      final isEditingExisting = widget.expenseId != null && _existing != null;
      String? receiptPath = isEditingExisting ? _existing!.receiptPath : null;
      if (widget.draft != null && receiptPath == null) {
        receiptPath = await AppServices.of(context).photos.save(widget.draft!.imageBytes);
      }

      final merchant = _merchant.text.trim();
      final cents = parseCents(_amount.text)!;
      final now = DateTime.now();
      // Pertahankan jam:menit:detik:milidetik unik agar banyak transaksi dari toko yang sama
      // di hari yang sama memiliki urutan kronologis dan ID terpisah yang presisi.
      final timestamp = isEditingExisting
          ? DateTime(
              _date.year,
              _date.month,
              _date.day,
              _existing!.date.hour,
              _existing!.date.minute,
              _existing!.date.second,
              _existing!.date.millisecond,
            )
          : DateTime(
              _date.year,
              _date.month,
              _date.day,
              now.hour,
              now.minute,
              now.second,
              now.millisecond,
            );

      final others = await _db.categorySpent(
        category.id,
        timestamp,
        exceptId: isEditingExisting ? _existing!.id : null,
      );
      final old = _existing;
      final wasHere =
          isEditingExisting && old!.categoryId == category.id && monthOf(old.date) == monthOf(timestamp);
      final alert = budgetAlert(
        category: categoryLabel(category, l),
        limit: category.monthlyLimitCents,
        before: others + (wasHere ? old.amountCents : 0),
        after: others + cents,
      );

      final companion = ExpensesCompanion(
        amountCents: Value(cents),
        date: Value(timestamp),
        merchant: Value(merchant),
        categoryId: Value(_categoryId!),
        accountId: Value(_accountId!),
        note: Value(_note.text.trim()),
        itemsText: Value(_serializeItemsList(_itemsList)),
        receiptPath: Value(receiptPath),
        ocrText: Value(_existing?.ocrText ?? widget.draft?.ocrText),
      );

      if (isEditingExisting) {
        await _db.updateExistingExpense(_existing!.id, companion);
      } else {
        await _db.insertNewExpense(companion);
      }

      await _db.learnMerchant(merchantKey(merchant), _categoryId!);
      await _db.setSetting('last_account', '$_accountId');
      _savedDone = true;
      if (!mounted) return;

      final services = AppServices.of(context);
      final targetMonth = monthOf(_date);
      final previousMonth = services.month.value;
      final moved = previousMonth != targetMonth;
      services.month.value = targetMonth;

      final saved = isEditingExisting ? l.expenseUpdated : (moved ? l.expenseSavedIn(targetMonth) : l.expenseSaved);
      if (alert != null && alert.crossed && alert.level == BudgetLevel.reached) {
        await showBudgetReachedDialog(context, alert);
        if (!mounted) return;
      }
      final note =
          alert == null || (alert.crossed && alert.level == BudgetLevel.reached) ? null : budgetNote(context, alert);
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(
          content: Text(note == null ? saved : '$saved. $note'),
          duration: Duration(seconds: moved || note != null ? 5 : 3),
          action: moved
              ? SnackBarAction(
                  label: 'Kembali',
                  onPressed: () => services.month.value = previousMonth,
                )
              : null,
        ));
      Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text(l.deleteExpenseTitle),
        content: Text(l.deleteExpenseMessage),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.budgetOverRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true || _existing == null) return;
    await _db.deleteExpense(_existing!.id);
    final path = _existing!.receiptPath;
    if (path != null) {
      try {
        final f = File(path);
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  void dispose() {
    _amount.dispose();
    _merchant.dispose();
    _note.dispose();
    _merchantFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    final l = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasReceipt = draft != null || _existing?.receiptPath != null;
    final title = _existing != null
        ? l.editExpense
        : (draft != null ? (draft.docTypeLabel ?? 'Hasil Scan') : 'Catat Manual');
    final parsedCents = parseCents(_amount.text);
    final isDifferentMonthFromToday = _existing == null && monthOf(_date) != monthOf(DateTime.now());
    final isNonReceiptDoc =
        draft?.docType == SmartDocType.transfer || draft?.docType == SmartDocType.transit;

    return CurvedSheetScaffold(
      title: title,
      uppercaseTitle: true,
      bottomClearance: 12,
      actions: [
        if (_existing != null)
          IconButton(
            tooltip: l.delete,
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.budgetOverRed),
            onPressed: _delete,
          ),
      ],
      overlappingBottom: Row(
        children: [
          CircleCloseButton(onTap: () => Navigator.pop(context)),
          const SizedBox(width: 12),
          Expanded(
            child: draft != null
                ? PillActionButton.secondary(
                    label: l.save,
                    height: 48,
                    loading: _saving,
                    onPressed: _save,
                  )
                : PillActionButton(
                    label: l.save,
                    height: 48,
                    loading: _saving,
                    onPressed: _save,
                  ),
          ),
        ],
      ),
      child: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 42),
                children: [
                  if (hasReceipt) ...[
                    _ScanResultHeroRow(
                      bytes: draft?.imageBytes,
                      path: _existing?.receiptPath,
                      ocrText: draft?.ocrText ?? _existing?.ocrText,
                      warnings: draft?.warnings ?? const [],
                      docTypeLabel: draft?.docTypeLabel,
                      merchant: _merchant.text.trim().isEmpty ? 'Foto Struk' : _merchant.text.trim(),
                      itemCount: _itemsList.length,
                      amountLabel: parsedCents != null && parsedCents > 0
                          ? formatCents(context, parsedCents)
                          : 'NT\$ 0',
                    ),
                    const SizedBox(height: 18),
                  ],

                  // Kartu Kategori Besar Pastel
                  SizedBox(
                    height: 128,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, i) {
                        final c = _categories[i];
                        final selected = _categoryId == c.id;
                        final pastel = pastelForCategory(c);
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 116,
                          decoration: BoxDecoration(
                            color: selected
                                ? pastel.cardActive
                                : (isDark ? const Color(0xFF2B3140) : Colors.white),
                            borderRadius: BorderRadius.circular(24),
                            border: selected
                                ? null
                                : Border.all(color: isDark ? Colors.white10 : const Color(0xFFF0F1F5)),
                            boxShadow: AppTheme.subtleTileShadow(isDark: isDark),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(24),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(24),
                              onTap: () => setState(() {
                                _categoryId = c.id;
                                _categoryTouched = true;
                              }),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (selected)
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.28),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(iconOf(c), color: Colors.white, size: 22),
                                      )
                                    else
                                      PastelCategoryBadge(category: c, size: 44),
                                    const SizedBox(height: 10),
                                    Text(
                                      categoryLabel(c, l).toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.6,
                                        color: selected
                                            ? Colors.white
                                            : (isDark ? Colors.white : AppColors.textPrimary),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    (_categoryReason != null && !_categoryTouched)
                        ? _categoryReason!
                        : 'Pilih atau ganti kategori sesukamu',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 20),

                  // Nominal TWD + Quick Chips
                  Text(
                    'Berapa Nominalnya?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _amount,
                    autofocus: draft == null && _existing == null,
                    textAlign: TextAlign.center,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: AppTheme.moneyStyle(context, fontSize: 24),
                    decoration: InputDecoration(
                      hintText: '0',
                      prefixText: 'NT\$ ',
                      prefixStyle: AppTheme.moneyStyle(context, fontSize: 18, color: AppColors.textMuted),
                    ),
                    validator: (v) {
                      final c = parseCents(v ?? '');
                      if (c == null || c == 0) return l.enterAmount;
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (var i = 0; i < _quickAmountsTwd.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: () {
                            final amt = _quickAmountsTwd[i];
                            final active = parsedCents == amt * 100;
                            return Material(
                              color: active
                                  ? AppColors.primaryCoral
                                  : (isDark ? const Color(0xFF2B3140) : AppColors.tileSoft),
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => setState(() => _amount.text = '$amt'),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 9),
                                  child: Text(
                                    'NT\$ $amt',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: active
                                          ? Colors.white
                                          : (isDark ? Colors.white : AppColors.textPrimary),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }(),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Nama Toko / Tujuan Pembayaran / Layanan
                  Text(
                    isNonReceiptDoc ? 'Tujuan / Layanan' : l.merchant,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  RawAutocomplete<String>(
                    textEditingController: _merchant,
                    focusNode: _merchantFocus,
                    optionsBuilder: (v) {
                      final q = v.text.toLowerCase();
                      if (q.isEmpty) return const Iterable<String>.empty();
                      return _merchants.where((m) => m.toLowerCase().contains(q) && m.toLowerCase() != q).take(6);
                    },
                    onSelected: (_) => _resuggestCategory(),
                    fieldViewBuilder: (context, controller, focus, onSubmit) => TextFormField(
                      controller: controller,
                      focusNode: focus,
                      textAlign: TextAlign.center,
                      textCapitalization: TextCapitalization.words,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                      decoration: InputDecoration(hintText: l.merchantHint),
                      onChanged: (_) => setState(() {}),
                      onFieldSubmitted: (_) => onSubmit(),
                    ),
                    optionsViewBuilder: (context, onSelected, options) => Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        elevation: 6,
                        borderRadius: BorderRadius.circular(20),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxHeight: 220, maxWidth: MediaQuery.sizeOf(context).width - 64),
                          child: ListView(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            children: [
                              for (final o in options)
                                ListTile(
                                  dense: true,
                                  title: Text(o, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  onTap: () => onSelected(o),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Metode Bayar & Tanggal
                  StreamBuilder<List<Account>>(
                    stream: _accountsStream,
                    builder: (context, snap) {
                      final accounts = snap.data ?? const <Account>[];
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final a in accounts)
                            ChoiceChip(
                              shape: const StadiumBorder(),
                              avatar: Icon(accountIcon(a.kind), size: 16),
                              label: Text(accountLabel(a, l),
                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                              selected: _accountId == a.id,
                              selectedColor: AppColors.primaryCoral.withValues(alpha: 0.18),
                              onSelected: (_) => setState(() => _accountId = a.id),
                            ),
                          ActionChip(
                            shape: const StadiumBorder(),
                            avatar: const Icon(Icons.calendar_today_rounded, size: 15, color: AppColors.primaryCoral),
                            label: Text(
                              formatShortDate(context, _date),
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                            ),
                            onPressed: () async {
                              final now = DateTime.now();
                              final first = _date.isBefore(DateTime(2000)) ? _date : DateTime(2000);
                              final last = _date.isAfter(now) ? _date : now;
                              final d = await showDatePicker(
                                context: context,
                                initialDate: _date,
                                firstDate: first,
                                lastDate: last,
                              );
                              if (d != null) setState(() => _date = d);
                            },
                          ),
                        ],
                      );
                    },
                  ),
                  if (isDifferentMonthFromToday)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Center(
                        child: ActionChip(
                          shape: const StadiumBorder(),
                          backgroundColor: AppColors.budgetWarnAmber.withValues(alpha: 0.14),
                          avatar: const Icon(Icons.today_rounded, size: 15, color: AppColors.budgetWarnAmber),
                          label: Text(
                            'Tanggal di ${formatMonth(context, _date)} · Pakai Hari Ini?',
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                          ),
                          onPressed: () => setState(() => _date = DateTime.now()),
                        ),
                      ),
                    )
                  else if (draft != null && draft.date == null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        l.dateNotFound,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 11.5, color: AppColors.budgetWarnAmber),
                      ),
                    ),
                  const SizedBox(height: 16),

                  // Catatan / Berita Transfer / Rute YouBike (ditaruh di atas rincian barang bila transfer/transit)
                  if (isNonReceiptDoc || _note.text.isNotEmpty) ...[
                    TextFormField(
                      controller: _note,
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        hintText: isNonReceiptDoc ? 'Berita transfer / detail perjalanan' : l.noteOptional,
                      ),
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Rincian Barang Dinamis (ringkas otomatis bila dokumen transfer/YouBike tanpa item)
                  _ReceiptItemsCard(
                    items: _itemsList,
                    compactWhenEmpty: isNonReceiptDoc,
                    onAdd: () => _editItemDialog(),
                    onEdit: (idx) => _editItemDialog(index: idx),
                    onRemove: (idx) => setState(() => _itemsList = [..._itemsList]..removeAt(idx)),
                  ),

                  if (!isNonReceiptDoc && _note.text.isEmpty) ...[
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _note,
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(hintText: l.noteOptional),
                      textCapitalization: TextCapitalization.sentences,
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

String describeSuggestion(CategorySuggestion s, AppLocalizations l, {bool fromReceipt = true}) => switch (s.source) {
      SuggestionSource.learned => l.suggestedLearned,
      SuggestionSource.keyword => fromReceipt
          ? l.suggestedKeywordReceipt('${s.matched?.toLowerCase()}')
          : l.suggestedKeyword('${s.matched?.toLowerCase()}'),
      SuggestionSource.none => '',
    };

class _ScanResultHeroRow extends StatefulWidget {
  final Uint8List? bytes;
  final String? path;
  final String? ocrText;
  final List<String> warnings;
  final String? docTypeLabel;
  final String merchant;
  final int itemCount;
  final String amountLabel;

  const _ScanResultHeroRow({
    this.bytes,
    this.path,
    this.ocrText,
    this.warnings = const [],
    this.docTypeLabel,
    required this.merchant,
    required this.itemCount,
    required this.amountLabel,
  });

  @override
  State<_ScanResultHeroRow> createState() => _ScanResultHeroRowState();
}

class _ScanResultHeroRowState extends State<_ScanResultHeroRow> {
  bool _showText = false;
  MemoryImage? _stored;
  bool _loading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final path = widget.path;
    if (widget.bytes != null || path == null || _loading) return;
    _loading = true;
    AppServices.of(context).photos.read(path).then((bytes) {
      if (mounted && bytes != null) setState(() => _stored = MemoryImage(bytes));
    });
  }

  ImageProvider? get _image => widget.bytes != null ? MemoryImage(widget.bytes!) : _stored;

  @override
  Widget build(BuildContext context) {
    final image = _image;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: image == null
                  ? null
                  : () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => Scaffold(
                            backgroundColor: Colors.black,
                            appBar: AppBar(
                              foregroundColor: Colors.white,
                              title: Text(context.l10n.receiptTitle, style: const TextStyle(color: Colors.white)),
                            ),
                            body: InteractiveViewer(maxScale: 6, child: Center(child: Image(image: image))),
                          ),
                        ),
                      ),
              child: Container(
                width: 112,
                height: 142,
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6C945),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFF6C945).withValues(alpha: 0.30),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: ColoredBox(
                    color: Colors.black12,
                    child: image != null
                        ? Image(
                            image: ResizeImage(image, width: 420),
                            fit: BoxFit.contain,
                          )
                        : const Icon(Icons.receipt_long_rounded, color: Colors.white, size: 32),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.bytes != null || (widget.docTypeLabel != null && widget.docTypeLabel!.isNotEmpty))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (widget.docTypeLabel != null && widget.docTypeLabel!.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.primaryCoral.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.auto_awesome_rounded, size: 12, color: AppColors.primaryCoral),
                                  const SizedBox(width: 4),
                                  Text(
                                    widget.docTypeLabel!,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryCoral,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (widget.bytes != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.budgetSafeGreen.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.crop_free_rounded, size: 12, color: AppColors.budgetSafeGreen),
                                  SizedBox(width: 4),
                                  Text(
                                    'Auto-crop',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.budgetSafeGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  Text(
                    widget.merchant,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    widget.itemCount > 0
                        ? '${widget.itemCount} item bersih · Ketuk foto untuk zoom'
                        : 'Ketuk foto untuk perbesar',
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.amountLabel,
                    style: AppTheme.moneyStyle(context, fontSize: 21),
                  ),
                  if (widget.ocrText != null && widget.ocrText!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () => setState(() => _showText = !_showText),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              context.l10n.receiptText,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.secondaryBlue,
                              ),
                            ),
                            Icon(
                              _showText ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                              size: 16,
                              color: AppColors.secondaryBlue,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        for (final w in widget.warnings)
          Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.budgetWarnAmber.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, size: 17, color: AppColors.budgetWarnAmber),
                const SizedBox(width: 8),
                Expanded(child: Text(w, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
              ],
            ),
          ),
        if (_showText && widget.ocrText != null)
          Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? Colors.white10 : AppColors.tileSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: SelectableText(
              widget.ocrText!,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5),
            ),
          ),
      ],
    );
  }
}

String budgetNote(BuildContext context, BudgetAlert a) {
  final l = context.l10n;
  return switch (a.level) {
    BudgetLevel.near => l.budgetNear(a.category, (a.spent * 100 / a.limit).floor(), formatCents(context, a.left)),
    BudgetLevel.reached =>
      a.over == 0 ? l.budgetExhausted(a.category) : l.budgetOver(a.category, formatCents(context, a.over)),
    BudgetLevel.ok => '',
  };
}

Future<void> showBudgetReachedDialog(BuildContext context, BudgetAlert a) {
  final l = context.l10n;
  String money(int cents) => formatCents(context, cents);
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      icon: const Icon(Icons.warning_amber_rounded, color: AppColors.budgetOverRed, size: 36),
      title: Text(l.budgetReachedTitle(a.category), style: const TextStyle(fontWeight: FontWeight.w800)),
      content: Text(a.over == 0
          ? l.budgetReachedExact(money(a.limit))
          : l.budgetReachedOver(money(a.spent), money(a.limit), money(a.over))),
      actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(l.gotIt))],
    ),
  );
}

class _ReceiptItemsCard extends StatelessWidget {
  final List<ReceiptItem> items;
  final bool compactWhenEmpty;
  final VoidCallback onAdd;
  final ValueChanged<int> onEdit;
  final ValueChanged<int> onRemove;

  const _ReceiptItemsCard({
    required this.items,
    this.compactWhenEmpty = false,
    required this.onAdd,
    required this.onEdit,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (items.isEmpty && compactWhenEmpty) {
      return Center(
        child: TextButton.icon(
          onPressed: onAdd,
          style: TextButton.styleFrom(foregroundColor: AppColors.primaryCoral),
          icon: const Icon(Icons.add_circle_outline_rounded, size: 17),
          label: const Text('Tambah Rincian Item (Opsional)',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: isDark ? const Color(0xFF2B3140) : AppColors.tileSoft,
        border: Border.all(color: isDark ? Colors.white10 : const Color(0xFFECEEF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 10, 6),
            child: Row(
              children: [
                const Icon(Icons.receipt_long_rounded, size: 18, color: AppColors.primaryCoral),
                const SizedBox(width: 8),
                Text(
                  'Rincian Barang',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
                if (items.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primaryCoral.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${items.length} item',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryCoral,
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                TextButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add_rounded, size: 17),
                  label: const Text('Tambah', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryCoral,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
          ),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Text(
                'Belum ada rincian barang. Ketuk "Tambah" untuk mencatat item.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            )
          else ...[
            Divider(height: 1, color: isDark ? Colors.white10 : AppColors.dividerSoft),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, _) => Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: isDark ? Colors.white10 : AppColors.dividerSoft,
              ),
              itemBuilder: (context, i) {
                final item = items[i];
                final priceText = item.price == null ? null : formatTwd((item.price! * 100).round());
                return ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.only(left: 14, right: 6),
                  onTap: () => onEdit(i),
                  leading: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.primaryCoral.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryCoral,
                      ),
                    ),
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (item.qty != null && item.qty! > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white12 : Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '×${item.qty}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (priceText != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: item.price! < 0
                                ? AppColors.budgetSafeGreen.withValues(alpha: 0.15)
                                : (isDark ? Colors.white12 : Colors.white),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            priceText,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: item.price! < 0
                                  ? AppColors.budgetSafeGreen
                                  : (isDark ? Colors.white : AppColors.textPrimary),
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 17, color: AppColors.textMuted),
                        tooltip: 'Hapus item',
                        onPressed: () => onRemove(i),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
