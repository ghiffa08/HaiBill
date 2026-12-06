import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../app_services.dart';
import '../data/budget.dart';
import '../data/database.dart';
import 'expense_form_screen.dart';
import 'format.dart';
import 'l10n.dart';
import 'theme/app_theme.dart';
import 'widgets/pastel_category_badge.dart';

/// Pemilih bulan bersih (`‹ Desember 2026 ›`).
class MonthSwitcher extends StatelessWidget {
  final bool compact;
  const MonthSwitcher({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final month = AppServices.of(context).month;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ValueListenableBuilder<DateTime>(
      valueListenable: month,
      builder: (context, m, _) {
        final isCurrent = monthOf(DateTime.now()) == m;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
          children: [
            IconButton(
              tooltip: context.l10n.previousMonth,
              visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
              icon: Icon(Icons.chevron_left_rounded, size: compact ? 20 : 22),
              onPressed: () => month.value = DateTime(m.year, m.month - 1),
            ),
            Flexible(
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () async {
                  final picked = await showMonthPicker(context, initial: m);
                  if (picked != null) month.value = picked;
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 12, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          formatMonth(context, m),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: compact ? 13.5 : 14.5,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: isDark ? Colors.white70 : AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: context.l10n.nextMonth,
              visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
              icon: Icon(Icons.chevron_right_rounded, size: compact ? 20 : 22),
              onPressed: isCurrent ? null : () => month.value = nextMonth(m),
            ),
          ],
        );
      },
    );
  }
}

Future<DateTime?> showMonthPicker(BuildContext context, {required DateTime initial}) =>
    showDialog<DateTime>(context: context, builder: (_) => _MonthPickerDialog(initial));

class _MonthPickerDialog extends StatefulWidget {
  final DateTime initial;
  const _MonthPickerDialog(this.initial);

  @override
  State<_MonthPickerDialog> createState() => _MonthPickerDialogState();
}

class _MonthPickerDialogState extends State<_MonthPickerDialog> {
  static const firstYear = 2000;
  late int _year = widget.initial.year;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final now = monthOf(DateTime.now());
    final names = DateFormat.MMM(context.localeTag);
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      title: Text(l.chooseMonth, style: const TextStyle(fontWeight: FontWeight.w800)),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: l.previousYear,
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: _year > firstYear ? () => setState(() => _year--) : null,
                ),
                Text('$_year', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                IconButton(
                  tooltip: l.nextYear,
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: _year < now.year ? () => setState(() => _year++) : null,
                ),
              ],
            ),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              childAspectRatio: 2.2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (var i = 1; i <= 12; i++)
                  () {
                    final m = DateTime(_year, i);
                    final label = names.format(m);
                    final text = Text(label[0].toUpperCase() + label.substring(1));
                    final enabled = !m.isAfter(now);
                    if (m == widget.initial) {
                      return FilledButton(onPressed: () => Navigator.pop(context, m), child: text);
                    }
                    return OutlinedButton(
                      onPressed: enabled ? () => Navigator.pop(context, m) : null,
                      style: OutlinedButton.styleFrom(
                        shape: const StadiumBorder(),
                        side: m == now ? BorderSide(color: scheme.primary) : const BorderSide(color: Color(0xFFE4E7EE)),
                      ),
                      child: text,
                    );
                  }(),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, now), child: Text(l.thisMonth)),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
      ],
    );
  }
}

/// Baris transaksi bersih ala UI Kit dengan badge pastel bulat & nominal Coral/Dark tegas.
class ExpenseTile extends StatelessWidget {
  final ExpenseView item;
  final bool showDate;
  const ExpenseTile(this.item, {super.key, this.showDate = false});

  @override
  Widget build(BuildContext context) {
    final e = item.expense;
    final category = categoryLabel(item.category, context.l10n);
    final subtitle = [
      category,
      if (showDate) formatShortDate(context, e.date),
      if (e.note.isNotEmpty) e.note,
    ].join(' · ');
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: PastelCategoryBadge(category: item.category, size: 44),
      title: Text(
        e.merchant.isEmpty ? category : e.merchant,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            formatCents(context, e.amountCents),
            style: AppTheme.moneyStyle(context, fontSize: 14, color: AppColors.primaryCoral),
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (e.receiptPath != null)
                const Padding(
                  padding: EdgeInsets.only(right: 4),
                  child: Icon(Icons.receipt_long_rounded, size: 13, color: AppColors.textMuted),
                ),
              Icon(accountIcon(item.account.kind), size: 13, color: AppColors.textMuted),
            ],
          ),
        ],
      ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ExpenseFormScreen(expenseId: e.id)),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  const EmptyState({super.key, required this.icon, required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.primaryCoral.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 30, color: AppColors.primaryCoral),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted, height: 1.4),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

Color warningColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);

class BudgetBar extends StatelessWidget {
  final int spent, limit;
  final Color color;
  final double height;
  const BudgetBar({super.key, required this.spent, required this.limit, required this.color, this.height = 6});

  @override
  Widget build(BuildContext context) {
    final barColor = switch (budgetLevel(spent, limit)) {
      BudgetLevel.ok => color,
      BudgetLevel.near => AppColors.budgetWarnAmber,
      BudgetLevel.reached => AppColors.budgetOverRed,
    };
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: (spent / limit).clamp(0, 1).toDouble(),
        minHeight: height,
        color: barColor,
        backgroundColor: AppColors.barInactive,
      ),
    );
  }
}
