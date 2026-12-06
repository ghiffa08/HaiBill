import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';

import '../app_services.dart';
import '../data/budget.dart';
import '../data/database.dart';
import '../island/island_ui.dart';
import 'color_wheel.dart';
import 'format.dart';
import 'l10n.dart';
import 'theme/app_theme.dart';
import 'widgets.dart';
import 'widgets/curved_sheet_scaffold.dart';
import 'widgets/pastel_category_badge.dart';
import 'widgets/pill_action_button.dart';

/// Layar `All Categories` identik dengan Row 2 Col 1 UI Kit:
/// Header Warm Beige + bawah Dark Slate + kartu putih 34px melayang berisi
/// daftar kategori (`NAMA • NT$ ...` dalam warna Coral) + pill CTA melayang di bawah.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = AppServices.of(context);
    final l = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder<DateTime>(
      valueListenable: services.month,
      builder: (context, month, _) => CurvedSheetScaffold(
        title: l.navCategories,
        subtitle: 'Pengeluaran ${formatMonth(context, month)}',
        headerTopPadding: 20,
        headerBottomPadding: 18,
        bottomClearance: 10,
        actions: [
          IconButton(
            tooltip: l.newCategory,
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => showCategoryEditor(context),
          ),
        ],
        overlappingBottom: Center(
          child: SizedBox(
            width: 210,
            child: PillActionButton(
              label: l.newCategory,
              height: 46,
              onPressed: () => showCategoryEditor(context),
            ),
          ),
        ),
        child: StreamBuilder<List<ExpenseView>>(
          stream: services.db.watchExpenses(month, nextMonth(month)),
          builder: (context, expSnap) {
            final totals = <int, int>{};
            final counts = <int, int>{};
            for (final e in expSnap.data ?? const <ExpenseView>[]) {
              totals[e.category.id] = (totals[e.category.id] ?? 0) + e.expense.amountCents;
              counts[e.category.id] = (counts[e.category.id] ?? 0) + 1;
            }
            return StreamBuilder<List<Category>>(
              stream: services.db.watchCategories(),
              builder: (context, snap) {
                final cats = snap.data ?? const <Category>[];
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 44),
                  children: [
                    const MonthSwitcher(compact: true),
                    const SizedBox(height: 10),
                    for (var i = 0; i < cats.length; i++) ...[
                      _CategorySheetRow(
                        category: cats[i],
                        spent: totals[cats[i].id] ?? 0,
                        count: counts[cats[i].id] ?? 0,
                        onTap: () => showCategoryEditor(context, category: cats[i]),
                      ),
                      if (i < cats.length - 1)
                        Divider(
                          height: 1,
                          indent: 62,
                          color: isDark ? Colors.white10 : AppColors.dividerSoft,
                        ),
                    ],
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _CategorySheetRow extends StatelessWidget {
  final Category category;
  final int spent;
  final int count;
  final VoidCallback onTap;

  const _CategorySheetRow({
    required this.category,
    required this.spent,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final limit = category.monthlyLimitCents;
    final barColor = limit == null
        ? AppColors.primaryCoral
        : switch (budgetLevel(spent, limit)) {
            BudgetLevel.ok => AppColors.budgetSafeGreen,
            BudgetLevel.near => AppColors.budgetWarnAmber,
            BudgetLevel.reached => AppColors.budgetOverRed,
          };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 4),
        child: Row(
          children: [
            PastelCategoryBadge(category: category, size: 46),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Baris judul identik UI Kit: "GROCERY • NT$ 350"
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: categoryLabel(category, l).toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        const TextSpan(
                          text: '  •  ',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textMuted),
                        ),
                        TextSpan(
                          text: formatCents(context, spent),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryCoral,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        limit != null ? Icons.insights_rounded : Icons.receipt_outlined,
                        size: 13,
                        color: limit != null ? barColor : AppColors.textMuted,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          limit != null
                              ? 'Limit ${formatCents(context, limit)} · ${l.expenseCount(count)}'
                              : l.expenseCount(count),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                        ),
                      ),
                    ],
                  ),
                  if (limit != null) ...[
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: (spent / limit).clamp(0.0, 1.0),
                        minHeight: 4.5,
                        backgroundColor: isDark ? Colors.white12 : AppColors.barInactive,
                        valueColor: AlwaysStoppedAnimation(barColor),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, size: 20, color: Color(0xFFC0C6D2)),
          ],
        ),
      ),
    );
  }
}

Future<void> showCategoryEditor(BuildContext context, {Category? category}) {
  final db = AppServices.of(context).db;
  return Navigator.push<void>(
    context,
    MaterialPageRoute(
      builder: (_) => _CategoryEditorScreen(category: category, db: db),
    ),
  );
}

/// Layar `CREATE BUDGET` identik dengan Row 2 Col 3 UI Kit:
/// Kartu putih melayang + quick-select chip nominal TWD (`NT$ 500` .. `NT$ 10,000`)
/// + tombol bulat `×` & pill Coral `SIMPAN` di bibir bawah kartu.
class _CategoryEditorScreen extends StatefulWidget {
  final Category? category;
  final AppDatabase db;
  const _CategoryEditorScreen({this.category, required this.db});

  @override
  State<_CategoryEditorScreen> createState() => _CategoryEditorScreenState();
}

class _CategoryEditorScreenState extends State<_CategoryEditorScreen> {
  static const _quickLimitsTwd = [500, 1000, 2000, 3000, 5000, 10000];

  late final TextEditingController _name;
  late final TextEditingController _keywords;
  late final TextEditingController _limit;
  late String _icon = widget.category?.icon ?? 'other';
  late int _color = widget.category?.color ?? categoryColors.first;
  String? _nameError;
  String? _limitError;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _name = TextEditingController(
      text: widget.category == null ? '' : categoryLabel(widget.category!, context.l10n),
    );
    _keywords = TextEditingController(text: widget.category?.keywords.replaceAll(',', ', ') ?? '');
    _limit = TextEditingController(
      text: widget.category?.monthlyLimitCents == null
          ? ''
          : centsToInput(context, widget.category!.monthlyLimitCents!),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _keywords.dispose();
    _limit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    var name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Nama kategori wajib diisi');
      return;
    }
    final cat = widget.category;
    if (cat != null && name == categoryLabel(cat, context.l10n)) name = cat.name;
    final limit = _limit.text.trim().isEmpty ? null : parseCents(_limit.text);
    if (_limit.text.trim().isNotEmpty && (limit == null || limit <= 0)) {
      setState(() => _limitError = context.l10n.limitInvalid);
      return;
    }
    if (limit != widget.category?.monthlyLimitCents &&
        !await confirmLimitChangeForIsland(context, AppServices.of(context).db.clock())) {
      return;
    }
    if (!mounted) return;
    final keywords = _keywords.text.split(',').map((k) => k.trim().toLowerCase()).where((k) => k.isNotEmpty).join(',');
    await widget.db.saveCategory(CategoriesCompanion(
      id: widget.category == null ? const Value.absent() : Value(widget.category!.id),
      name: Value(name),
      icon: Value(_icon),
      color: Value(_color),
      keywords: Value(keywords),
      monthlyLimitCents: Value(limit),
    ));
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final cat = widget.category!;
    final others = (await widget.db.allCategories()).where((c) => c.id != cat.id).toList();
    final count = await widget.db.categoryExpenseCount(cat.id);
    if (!mounted) return;
    final l = context.l10n;
    final name = categoryLabel(cat, l);
    if (others.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.onlyCategory)));
      return;
    }
    var moveTo = (others.where((c) => c.name == 'Altro').firstOrNull ?? others.firstOrNull)?.id;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          title: Text(l.deleteCategoryTitle(name)),
          content: count == 0
              ? Text(l.categoryEmpty)
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.moveExpensesTo(count, name)),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: moveTo,
                      isExpanded: true,
                      items: [
                        for (final c in others)
                          DropdownMenuItem(
                            value: c.id,
                            child: Row(children: [
                              CategoryAvatar(c, size: 28),
                              const SizedBox(width: 10),
                              Flexible(child: Text(categoryLabel(c, l), overflow: TextOverflow.ellipsis)),
                            ]),
                          ),
                      ],
                      onChanged: (v) => setDialog(() => moveTo = v),
                    ),
                  ],
                ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.budgetOverRed),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(count == 0 ? l.delete : l.moveAndDelete),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    await widget.db.deleteCategory(cat.id, moveTo: count == 0 ? null : moveTo);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedLimit = parseCents(_limit.text);

    return CurvedSheetScaffold(
      title: widget.category == null ? l.newCategory : l.editCategory,
      uppercaseTitle: true,
      bottomClearance: 12,
      actions: [
        if (widget.category != null)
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
            child: PillActionButton(
              label: l.save,
              height: 48,
              onPressed: _save,
            ),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 42),
        children: [
          Text(
            l.name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _name,
            autofocus: widget.category == null,
            textAlign: TextAlign.center,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            onChanged: (_) {
              if (_nameError != null) setState(() => _nameError = null);
            },
            decoration: InputDecoration(hintText: l.name, errorText: _nameError),
          ),
          const SizedBox(height: 22),
          // Bagian "Enter/Select Amount" identik dengan Row 2 Col 3 UI Kit
          Text(
            l.monthlyLimitLabel,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _limit,
            textAlign: TextAlign.center,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: AppTheme.moneyStyle(context, fontSize: 20),
            onChanged: (_) => setState(() => _limitError = null),
            decoration: InputDecoration(
              hintText: 'Kosongkan jika tanpa limit',
              prefixText: 'NT\$ ',
              errorText: _limitError,
            ),
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.15,
            children: [
              for (final amt in _quickLimitsTwd)
                () {
                  final active = selectedLimit == amt * 100;
                  return Material(
                    color: active
                        ? AppColors.primaryCoral
                        : (isDark ? const Color(0xFF2B3140) : AppColors.tileSoft),
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => setState(() {
                        _limit.text = '$amt';
                        _limitError = null;
                      }),
                      child: Center(
                        child: Text(
                          formatTwd(amt * 100),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: active ? Colors.white : (isDark ? Colors.white : AppColors.textPrimary),
                          ),
                        ),
                      ),
                    ),
                  );
                }(),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            l.icon,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in categoryIcons.entries)
                InkWell(
                  onTap: () => setState(() => _icon = e.key),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: _icon == e.key
                          ? AppColors.primaryCoral
                          : (isDark ? Colors.white10 : AppColors.tileSoft),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      e.value,
                      size: 20,
                      color: _icon == e.key ? Colors.white : (isDark ? Colors.white70 : AppColors.textPrimary),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            l.color,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final c in categoryColors)
                InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => setState(() => _color = c),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Color(c),
                      shape: BoxShape.circle,
                      border: Border.all(color: _color == c ? scheme.onSurface : Colors.transparent, width: 2.5),
                    ),
                  ),
                ),
              Tooltip(
                message: l.accentCustom,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () async {
                    final picked = await showColorWheel(context, Color(_color), themePreview: false);
                    if (picked != null && mounted) setState(() => _color = picked.toARGB32());
                  },
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: categoryColors.contains(_color) ? null : Color(_color),
                      gradient: categoryColors.contains(_color)
                          ? SweepGradient(colors: [
                              for (var h = 0; h <= 360; h += 60) HSVColor.fromAHSV(1, h % 360.0, 0.8, 0.9).toColor(),
                            ])
                          : null,
                    ),
                    child: const Icon(Icons.colorize, color: Colors.white, size: 16),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            l.keywords,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _keywords,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: l.keywordsHelper,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(color: isDark ? Colors.white12 : const Color(0xFFE4E7EE)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: AppColors.primaryCoral, width: 1.6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
