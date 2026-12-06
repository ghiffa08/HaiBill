import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../app_services.dart';
import '../data/database.dart';
import 'format.dart';
import 'l10n.dart';
import 'theme/app_theme.dart';
import 'widgets.dart';
import 'widgets/curved_sheet_scaffold.dart';

/// Layar `Statistics` identik dengan Row 4 Col 1 UI Kit:
/// Kartu putih memanjang proporsional hingga dekat FloatingBottomNav, dilengkapi toggle
/// `Bulan Ini` / `Semua Waktu` agar seluruh riwayat transaksi selalu terlihat utuh.
class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  String _query = '';
  int? _accountFilter;
  int? _categoryFilter;
  bool _allTime = false;
  DateTime? _streamMonth;
  bool? _streamAllTime;
  Stream<List<ExpenseView>>? _expensesStream;

  Stream<List<ExpenseView>> _getStream(AppDatabase db, DateTime month) {
    if (_expensesStream == null || _streamMonth != month || _streamAllTime != _allTime) {
      _streamMonth = month;
      _streamAllTime = _allTime;
      _expensesStream = _allTime ? db.watchAllExpenses() : db.watchExpenses(month, nextMonth(month));
    }
    return _expensesStream!;
  }

  bool _matches(ExpenseView e) {
    if (_accountFilter != null && e.account.id != _accountFilter) return false;
    if (_categoryFilter != null && e.category.id != _categoryFilter) return false;
    if (_query.isEmpty) return true;
    final q = _query.toLowerCase();
    return e.expense.merchant.toLowerCase().contains(q) ||
        e.expense.note.toLowerCase().contains(q) ||
        (e.expense.itemsText?.toLowerCase().contains(q) ?? false) ||
        e.category.name.toLowerCase().contains(q) ||
        categoryLabel(e.category, context.l10n).toLowerCase().contains(q);
  }

  Future<void> _deleteWithUndo(ExpenseView item) async {
    final db = AppServices.of(context).db;
    final e = item.expense;
    await db.deleteExpense(e.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text(context.l10n.expenseDeleted(formatCents(context, e.amountCents))),
        action: SnackBarAction(
          label: context.l10n.undo,
          onPressed: () => db.restoreExpense(e),
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final services = AppServices.of(context);
    final l = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder<DateTime>(
      valueListenable: services.month,
      builder: (context, month, _) => CurvedSheetScaffold(
        title: 'Riwayat',
        subtitle: _allTime ? 'Semua transaksi' : 'Pengeluaran ${formatMonth(context, month)}',
        headerTopPadding: 20,
        headerBottomPadding: 18,
        bottomClearance: 10,
        child: StreamBuilder<List<ExpenseView>>(
          stream: _getStream(services.db, month),
          builder: (context, snap) {
            final all = snap.data ?? const <ExpenseView>[];
            final items = all.where(_matches).toList();
            final accounts = {for (final e in all) e.account.id: e.account}.values.toList();
            final categories = {for (final e in all) e.category.id: e.category}.values.toList();

            final catTotals = <int, (Category, int)>{};
            var grandTotal = 0;
            for (final e in all) {
              grandTotal += e.expense.amountCents;
              final prev = catTotals[e.category.id];
              catTotals[e.category.id] = (e.category, (prev?.$2 ?? 0) + e.expense.amountCents);
            }
            final slices = catTotals.values.toList()..sort((a, b) => b.$2.compareTo(a.$2));

            final groups = <DateTime, List<ExpenseView>>{};
            for (final e in items) {
              final d = e.expense.date;
              groups.putIfAbsent(DateTime(d.year, d.month, d.day), () => []).add(e);
            }

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                    child: Row(
                      children: [
                        if (!_allTime)
                          const Expanded(child: MonthSwitcher(compact: true))
                        else
                          Expanded(
                            child: Text(
                              '${all.length} transaksi',
                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ChoiceChip(
                          shape: const StadiumBorder(),
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            _allTime ? 'Bulanan' : 'Semua',
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                          ),
                          selected: _allTime,
                          selectedColor: AppColors.primaryCoral.withValues(alpha: 0.18),
                          onSelected: (v) => setState(() => _allTime = v),
                        ),
                      ],
                    ),
                  ),
                ),
                if (slices.isNotEmpty)
                  SliverToBoxAdapter(
                    child: _VariableDonutStatsSection(
                      slices: slices,
                      grandTotal: grandTotal,
                      selectedCategoryId: _categoryFilter,
                      onTapCategory: (id) => setState(() => _categoryFilter = _categoryFilter == id ? null : id),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: TextField(
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        hintText: l.searchHint,
                        isDense: true,
                      ),
                      onChanged: (v) => setState(() => _query = v.trim()),
                    ),
                  ),
                ),
                if (accounts.length > 1 || categories.length > 1 || _accountFilter != null || _categoryFilter != null)
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 44,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          if (_accountFilter != null || _categoryFilter != null)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ActionChip(
                                shape: const StadiumBorder(),
                                avatar: const Icon(Icons.filter_alt_off_rounded, size: 15),
                                label: const Text('Reset Filter', style: TextStyle(fontSize: 12)),
                                onPressed: () => setState(() {
                                  _accountFilter = null;
                                  _categoryFilter = null;
                                }),
                              ),
                            ),
                          for (final a in accounts)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                shape: const StadiumBorder(),
                                avatar: Icon(accountIcon(a.kind), size: 15),
                                label: Text(accountLabel(a, l), style: const TextStyle(fontSize: 12)),
                                selected: _accountFilter == a.id,
                                selectedColor: AppColors.primaryCoral.withValues(alpha: 0.16),
                                onSelected: (s) => setState(() => _accountFilter = s ? a.id : null),
                              ),
                            ),
                          for (final c in categories)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                shape: const StadiumBorder(),
                                avatar: Icon(iconOf(c), size: 15, color: pastelForCategory(c).fg),
                                label: Text(categoryLabel(c, l), style: const TextStyle(fontSize: 12)),
                                selected: _categoryFilter == c.id,
                                selectedColor: pastelForCategory(c).bg,
                                onSelected: (s) => setState(() => _categoryFilter = s ? c.id : null),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                if (items.isEmpty && snap.hasData)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      icon: all.isEmpty ? Icons.pie_chart_outline_rounded : Icons.search_off_rounded,
                      title: all.isEmpty ? l.noTransactionsTitle : l.noResultsTitle,
                      message: all.isEmpty ? l.noTransactionsMessage : l.noResultsMessage,
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildListDelegate([
                      for (final entry in groups.entries) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 16, 18, 4),
                          child: Row(
                            children: [
                              Text(
                                formatDay(context, entry.key).toUpperCase(),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                  color: isDark ? Colors.white70 : AppColors.textMuted,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                formatCents(context, entry.value.fold(0, (s, e) => s + e.expense.amountCents)),
                                style: AppTheme.moneyStyle(context, fontSize: 12.5, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                        for (final e in entry.value)
                          Dismissible(
                            key: ValueKey('exp_${e.expense.id}_${e.expense.amountCents}'),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: AppColors.budgetOverRed,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                            ),
                            onDismissed: (_) => _deleteWithUndo(e),
                            child: ExpenseTile(
                              e,
                              key: ValueKey('tile_${e.expense.id}_${e.expense.amountCents}'),
                              showDate: _allTime,
                            ),
                          ),
                      ],
                      const SizedBox(height: 24),
                    ]),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

const _chartSliceColors = <Color>[
  Color(0xFFB39DDB),
  Color(0xFF4DD0E1),
  Color(0xFFFF8A80),
  Color(0xFFF48FB1),
  Color(0xFF82B1FF),
  Color(0xFFFFD54F),
  Color(0xFF69F0AE),
];

class _VariableDonutStatsSection extends StatelessWidget {
  final List<(Category, int)> slices;
  final int grandTotal;
  final int? selectedCategoryId;
  final ValueChanged<int> onTapCategory;

  const _VariableDonutStatsSection({
    required this.slices,
    required this.grandTotal,
    required this.selectedCategoryId,
    required this.onTapCategory,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const radiiPattern = <double>[62, 54, 48, 58, 44, 52, 46];

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 6),
      child: Column(
        children: [
          SizedBox(
            height: 210,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    centerSpaceRadius: 34,
                    sectionsSpace: 0,
                    startDegreeOffset: -110,
                    sections: [
                      for (var i = 0; i < slices.length; i++)
                        () {
                          final (cat, cents) = slices[i];
                          final baseR = radiiPattern[i % radiiPattern.length];
                          final active = selectedCategoryId == cat.id;
                          return PieChartSectionData(
                            value: cents.toDouble(),
                            color: _chartSliceColors[i % _chartSliceColors.length],
                            radius: active ? baseR + 10 : baseR,
                            showTitle: false,
                          );
                        }(),
                    ],
                  ),
                ),
                Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceCardDark : Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(6),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatCents(context, grandTotal),
                      style: AppTheme.moneyStyle(context, fontSize: 13.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: slices.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 14,
              childAspectRatio: 3.1,
            ),
            itemBuilder: (context, i) {
              final (cat, cents) = slices[i];
              final sliceColor = _chartSliceColors[i % _chartSliceColors.length];
              final pct = grandTotal > 0 ? (cents * 100 / grandTotal).round() : 0;
              final active = selectedCategoryId == cat.id;
              return InkWell(
                onTap: () => onTapCategory(cat.id),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  decoration: BoxDecoration(
                    color: active ? sliceColor.withValues(alpha: 0.14) : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 3.5,
                        height: 32,
                        decoration: BoxDecoration(
                          color: sliceColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              categoryLabel(cat, l),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: isDark ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$pct% - ${formatCents(context, cents)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
