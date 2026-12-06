import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../app_services.dart';
import '../data/budget.dart';
import '../data/database.dart';
import '../island/island_ui.dart';
import 'categories_screen.dart';
import 'format.dart';
import 'l10n.dart';
import 'theme/app_theme.dart';
import 'widgets.dart';
import 'widgets/pastel_category_badge.dart';
import 'widgets/pill_action_button.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback onSeeAll;
  final VoidCallback? onSeeCategories;
  const DashboardScreen({super.key, required this.onSeeAll, this.onSeeCategories});

  @override
  Widget build(BuildContext context) {
    final services = AppServices.of(context);
    final l = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomBg = isDark ? const Color(0xFF171A23) : AppColors.canvasDark;
    final topBg = isDark ? AppColors.surfaceCardDark : Colors.white;

    return Scaffold(
      backgroundColor: bottomBg,
      body: Stack(
        children: [
          // Latar atas putih bersih menyatu dengan Hero Deck, bawah Dark Slate untuk kapsul navigasi
          Positioned.fill(
            child: Column(
              children: [
                Expanded(flex: 35, child: ColoredBox(color: topBg, child: const SizedBox.expand())),
                Expanded(flex: 65, child: ColoredBox(color: bottomBg, child: const SizedBox.expand())),
              ],
            ),
          ),
          SafeArea(
            bottom: false,
            child: ValueListenableBuilder<DateTime>(
              valueListenable: services.month,
              builder: (context, month, _) => StreamBuilder<List<ExpenseView>>(
                stream: services.db.watchExpenses(DateTime(month.year, month.month - 1), nextMonth(month)),
                builder: (context, snap) {
                  final all = snap.data ?? const <ExpenseView>[];
                  final prevMonth = DateTime(month.year, month.month - 1);
                  final current = all.where((e) => !e.expense.date.isBefore(month)).toList();
                  final previous =
                      all.where((e) => !e.expense.date.isBefore(prevMonth) && e.expense.date.isBefore(month)).toList();

                  return StreamBuilder<List<Category>>(
                    stream: services.db.watchCategories(),
                    builder: (context, catSnap) {
                      final categories = catSnap.data ?? const <Category>[];
                      return ListView(
                        padding: EdgeInsets.only(bottom: 92 + MediaQuery.paddingOf(context).bottom),
                        children: [
                          // 1. Stacked Layered Hero Card Deck (Identik Row 1 Col 3 UI Kit)
                          _StackedBudgetHeroDeck(
                            month: month,
                            current: current,
                            previous: previous,
                            categories: categories,
                            onTapLimits: onSeeCategories ?? () {},
                          ),
                          const SizedBox(height: 18),
                          // 2. Kartu Pos Budget Teratas 2x2 + Pill LIHAT SEMUA melayang (Identik Row 1 Col 4 UI Kit)
                          if (categories.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              child: _TopCategoriesDeckCard(
                                month: month,
                                categories: categories,
                                current: current,
                                previous: previous,
                                onSeeAll: onSeeCategories ?? () {},
                              ),
                            ),
                          const SizedBox(height: 20),
                          // 3. Kartu Transaksi Terbaru / Empty State
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: current.isEmpty && snap.hasData
                                ? Container(
                                    decoration: BoxDecoration(
                                      color: isDark ? AppColors.surfaceCardDark : Colors.white,
                                      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                                      boxShadow: AppTheme.softCardShadow(isDark: isDark),
                                    ),
                                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                                    child: EmptyState(
                                      icon: Icons.receipt_long_rounded,
                                      title: l.noSpendingTitle,
                                      message: l.noSpendingMessage,
                                    ),
                                  )
                                : (current.isNotEmpty ? _RecentCard(current, onSeeAll: onSeeAll) : const SizedBox()),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

int _sum(Iterable<ExpenseView> xs) => xs.fold(0, (s, e) => s + e.expense.amountCents);

/// Deck kartu berlapis persis Row 1 Col 3 UI Kit:
/// Header Putih -> Kartu Melengkung Hijau (`Sisa Budget`) -> Kartu Putih Grafik Batang -> Bibir Coral `#FF8552`.
class _StackedBudgetHeroDeck extends StatelessWidget {
  final DateTime month;
  final List<ExpenseView> current;
  final List<ExpenseView> previous;
  final List<Category> categories;
  final VoidCallback onTapLimits;

  const _StackedBudgetHeroDeck({
    required this.month,
    required this.current,
    required this.previous,
    required this.categories,
    required this.onTapLimits,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final services = AppServices.of(context);
    final total = _sum(current);

    final limitedCats = categories.where((c) => c.monthlyLimitCents != null).toList();
    final totalLimit = limitedCats.fold<int>(0, (s, c) => s + c.monthlyLimitCents!);
    final spentOnLimited = _sum(
      current.where((e) => limitedCats.any((c) => c.id == e.category.id)),
    );

    Color bannerColor = AppColors.budgetSafeGreen;
    String bannerTitle = 'Sisa Limit Bulan Ini';
    String bannerValue = 'Atur Limit ▸';
    if (totalLimit > 0) {
      final level = budgetLevel(spentOnLimited, totalLimit);
      final remaining = totalLimit - spentOnLimited;
      bannerColor = switch (level) {
        BudgetLevel.ok => AppColors.budgetSafeGreen,
        BudgetLevel.near => AppColors.budgetWarnAmber,
        BudgetLevel.reached => AppColors.budgetOverRed,
      };
      if (remaining >= 0) {
        bannerTitle = 'Sisa Limit Bulan Ini';
        bannerValue = formatCents(context, remaining);
      } else {
        bannerTitle = 'Melebihi Limit';
        bannerValue = '-${formatCents(context, remaining.abs())}';
      }
    }

    // 8 hari terakhir untuk grafik batang vertikal ramping ala UI Kit
    final now = DateTime.now();
    final isCurrentMonth = month.year == now.year && month.month == now.month;
    final anchorDay = isCurrentMonth
        ? DateTime(now.year, now.month, now.day)
        : DateTime(month.year, month.month + 1, 0);
    final days = [for (var i = 7; i >= 0; i--) anchorDay.subtract(Duration(days: i))];
    final dailyTotals = [
      for (final d in days)
        _sum(current.where((e) =>
            e.expense.date.year == d.year && e.expense.date.month == d.month && e.expense.date.day == d.day)),
    ];
    final todayTotal = dailyTotals.last;
    final yesterdayTotal = dailyTotals[dailyTotals.length - 2];

    final cardSurface = isDark ? AppColors.surfaceCardDark : Colors.white;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: cardSurface,
        borderRadius: BorderRadius.circular(36),
        boxShadow: AppTheme.softCardShadow(isDark: isDark),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Top bar: Avatar/Wallet kiri + Pemilih Bulan tengah + Aksi kanan
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 10, 4),
            child: Row(
              children: [
                InkWell(
                  onTap: () async {
                    final picked = await showMonthPicker(context, initial: month);
                    if (picked != null) services.month.value = picked;
                  },
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white10 : AppColors.canvasBeige,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.account_balance_wallet_rounded,
                      size: 19,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ),
                const Expanded(child: MonthSwitcher(compact: true)),
                const IslandButton(),
              ],
            ),
          ),
          // Label "Pengeluaran Bulan ..." + Angka Besar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 22),
            child: Column(
              children: [
                Text(
                  'Pengeluaran ${formatMonth(context, month)}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  formatCents(context, total),
                  style: AppTheme.moneyStyle(context, fontSize: 36),
                ),
              ],
            ),
          ),
          // Layer Hijau Melengkung (`#19C463`) -> Layer Bibir Coral (`#FF8552`) -> Kartu Grafik Putih
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: bannerColor,
              borderRadius: BorderRadius.circular(36),
            ),
            child: Column(
              children: [
                InkWell(
                  onTap: onTapLimits,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                    child: Column(
                      children: [
                        Text(
                          bannerTitle,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.88),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          bannerValue,
                          style: TextStyle(
                            fontSize: totalLimit > 0 ? 24 : 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                            color: Colors.white,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Layer Coral di bawah kartu grafik putih (membentuk bibir aksen oranye persis UI Kit)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: AppColors.primaryCoral,
                    borderRadius: BorderRadius.circular(36),
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
                    decoration: BoxDecoration(
                      color: cardSurface,
                      borderRadius: BorderRadius.circular(36),
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 118,
                          child: _SlimDailyBarChart(days: days, values: dailyTotals),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    isCurrentMonth
                                        ? 'HARI INI'
                                        : DateFormat('d MMM', context.localeTag).format(anchorDay).toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.9,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    formatCents(context, todayTotal),
                                    style: AppTheme.moneyStyle(
                                      context,
                                      fontSize: 19,
                                      color: AppColors.primaryCoral,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 34,
                              color: isDark ? Colors.white12 : AppColors.dividerSoft,
                            ),
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    isCurrentMonth ? 'KEMARIN' : 'SEBELUMNYA',
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.9,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    formatCents(context, yesterdayTotal),
                                    style: AppTheme.moneyStyle(context, fontSize: 19),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Grafik batang vertikal super ramping (`width: 5`) identik dengan Row 1 Col 3 UI Kit.
class _SlimDailyBarChart extends StatelessWidget {
  final List<DateTime> days;
  final List<int> values;
  const _SlimDailyBarChart({required this.days, required this.values});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final maxVal = values.fold<int>(0, math.max);
    final maxY = maxVal == 0 ? 100.0 : maxVal * 1.16;
    // Pola tinggi placeholder lembut saat belum ada transaksi agar ritme visual tetap hidup
    const emptyPattern = [0.42, 0.28, 0.58, 0.34, 0.66, 0.46, 0.74, 0.52];

    return BarChart(
      BarChartData(
        maxY: maxY,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          enabled: maxVal > 0,
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => AppColors.canvasDark,
            getTooltipItem: (group, _, rod, _) => BarTooltipItem(
              formatCents(context, values[group.x]),
              const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11.5),
            ),
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= days.length) return const SizedBox.shrink();
                final isLast = i == days.length - 1;
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    '${days[i].day}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isLast ? FontWeight.w800 : FontWeight.w500,
                      color: isLast ? AppColors.primaryCoral : const Color(0xFFB3BAC7),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < values.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: maxVal == 0
                      ? maxY * emptyPattern[i % emptyPattern.length]
                      : (values[i] == 0 ? maxY * 0.14 : values[i].toDouble()),
                  width: 5.2,
                  borderRadius: BorderRadius.circular(999),
                  color: values[i] == 0
                      ? (isDark ? Colors.white12 : AppColors.barInactive)
                      : (i == values.length - 1
                          ? AppColors.primaryCoral
                          : (isDark ? Colors.white70 : AppColors.barActiveSlate)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Kartu `Top Categories` 2x2 dengan tombol pill Coral `LIHAT SEMUA` melayang di bibir bawah kartu
/// (Identik Row 1 Col 4 UI Kit).
class _TopCategoriesDeckCard extends StatelessWidget {
  final DateTime month;
  final List<Category> categories;
  final List<ExpenseView> current;
  final List<ExpenseView> previous;
  final VoidCallback onSeeAll;

  const _TopCategoriesDeckCard({
    required this.month,
    required this.categories,
    required this.current,
    required this.previous,
    required this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totals = <int, int>{};
    final prevTotals = <int, int>{};
    for (final e in current) {
      totals[e.category.id] = (totals[e.category.id] ?? 0) + e.expense.amountCents;
    }
    for (final e in previous) {
      prevTotals[e.category.id] = (prevTotals[e.category.id] ?? 0) + e.expense.amountCents;
    }
    final grandTotal = _sum(current);
    final sorted = [...categories]..sort((a, b) => (totals[b.id] ?? 0).compareTo(totals[a.id] ?? 0));
    final top4 = sorted.take(4).toList();

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 22),
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 36),
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceCardDark : Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            boxShadow: AppTheme.softCardShadow(isDark: isDark),
          ),
          child: Column(
            children: [
              Text(
                'Kategori Teratas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Pengeluaran ${formatMonth(context, month)}',
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 18),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: top4.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.96,
                ),
                itemBuilder: (context, i) {
                  final c = top4[i];
                  final spent = totals[c.id] ?? 0;
                  final prev = prevTotals[c.id] ?? 0;
                  final pct = grandTotal > 0 ? (spent * 100 / grandTotal).round() : 0;
                  final up = spent > prev && prev > 0;

                  return Container(
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF2B3140) : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: isDark ? Colors.white10 : const Color(0xFFF1F2F6)),
                      boxShadow: AppTheme.subtleTileShadow(isDark: isDark),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(24),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: () => showCategoryEditor(context, category: c),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              PastelCategoryBadge(category: c, size: 52),
                              const SizedBox(height: 12),
                              Text(
                                categoryLabel(c, l).toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                  color: isDark ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Text(
                                      formatCents(context, spent),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textMuted,
                                        fontFeatures: [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                  ),
                                  if (grandTotal > 0) ...[
                                    const SizedBox(width: 4),
                                    Icon(
                                      up ? Icons.north_rounded : Icons.south_rounded,
                                      size: 11,
                                      color: up ? AppColors.primaryCoral : AppColors.budgetSafeGreen,
                                    ),
                                    Text(
                                      '$pct%',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        SizedBox(
          width: 176,
          child: PillActionButton(
            label: l.seeAll,
            height: 46,
            onPressed: onSeeAll,
          ),
        ),
      ],
    );
  }
}

class _RecentCard extends StatelessWidget {
  final List<ExpenseView> items;
  final VoidCallback onSeeAll;
  const _RecentCard(this.items, {required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceCardDark : Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: AppTheme.softCardShadow(isDark: isDark),
      ),
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 12),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 8, 4),
            child: Row(
              children: [
                Text(
                  l.recentTransactions,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onSeeAll,
                  child: Text(
                    l.seeAll.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11.5,
                      letterSpacing: 0.6,
                      color: AppColors.secondaryBlue,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          for (final e in items.take(5))
            ExpenseTile(
              e,
              key: ValueKey('recent_${e.expense.id}_${e.expense.amountCents}'),
              showDate: true,
            ),
        ],
      ),
    );
  }
}
