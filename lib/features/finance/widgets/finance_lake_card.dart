import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/nature/nature.dart';
import '../../../design_system/nature/nature_charts.dart';
import '../../../design_system/nature/nature_form.dart';
import '../../../design_system/nature/nature_sheet.dart';

/// The month at a glance: a lake that holds what is left, with the balance in
/// the sky, what came in and went out, and how much can be spent per day.
class FinanceLakeCard extends StatelessWidget {
  const FinanceLakeCard({
    super.key,
    required this.month,
    required this.income,
    required this.expense,
    required this.budget,
    required this.onMonth,
    required this.onBudget,
  });
  final DateTime month;
  final double income;
  final double expense;
  final double? budget;

  /// Goes back or forward by a month.
  final ValueChanged<int> onMonth;
  final VoidCallback onBudget;

  /// How full the lake is: what is left of the budget, or of the income when no
  /// budget is set.
  static double level(double income, double expense, double? budget) {
    final whole = budget != null && budget > 0 ? budget : income;
    return whole <= 0 ? 0 : (1 - expense / whole).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final locale = Localizations.localeOf(context).toString();
    final isTr = locale.startsWith('tr');
    final symbol = NumberFormat.simpleCurrency(locale: locale).currencySymbol;
    String money(double v) =>
        '$symbol${NumberFormat('#,##0', locale).format(v.abs())}';
    final net = income - expense;
    final hasBudget = budget != null && budget! > 0;
    final full = level(income, expense, budget);
    final percent = NumberFormat.percentPattern(locale).format(full);

    final now = DateTime.now();
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final isNow = month.year == now.year && month.month == now.month;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipPath(
          clipper: const ShoreClipper(),
          child: LakeScene(
            level: full,
            height: 248,
            sun: isNow ? (now.day - 1) / (days - 1) : null,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 12, 118),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isTr ? 'Elinde kalan' : 'What you have left',
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.3,
                            fontWeight: FontWeight.w500,
                            color: p.ink.withValues(alpha: .78),
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(end: net),
                            duration: growTime(context, 900),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) => Text(
                              '${value < -.5 ? '-' : ''}${money(value)}',
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 46,
                                height: 1.15,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -1.8,
                                color: p.ink,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isTr ? 'Önceki ay' : 'Previous month',
                    onPressed: () => onMonth(-1),
                    icon: Icon(Icons.chevron_left_rounded,
                        size: 28, color: p.ink),
                  ),
                  IconButton(
                    tooltip: isTr ? 'Sonraki ay' : 'Next month',
                    onPressed: () => onMonth(1),
                    icon: Icon(Icons.chevron_right_rounded,
                        size: 28, color: p.ink),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
          child: Text(
            hasBudget
                ? (isTr
                    ? 'Göl bütçeni gösteriyor, $percent dolu'
                    : 'The lake is your budget, $percent full')
                : income > 0
                    ? (isTr
                        ? 'Göl gelirini gösteriyor, $percent dolu'
                        : 'The lake is your income, $percent full')
                    : (isTr
                        ? 'Gelir ekledikçe göl dolar'
                        : 'The lake fills as you add income'),
            style: FormText.detail(p),
          ),
        ),
        MoneyFlows(income: money(income), expense: money(expense)),
        InkWell(
          onTap: onBudget,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
            child: hasBudget
                ? BudgetVine(month: month, budget: budget!, expense: expense)
                : Row(
                    children: [
                      GrowthMark(
                          size: 34, grown: .6, color: p.leaf, seed: p.leaf),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          isTr
                              ? 'Bütçe belirle, günde ne kadar harcayabileceğini gör'
                              : 'Set a budget to see how much you can spend a day',
                          style: FormText.option(p),
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: p.muted),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

/// What came in and what went out, side by side.
class MoneyFlows extends StatelessWidget {
  const MoneyFlows({super.key, required this.income, required this.expense});
  final String income;
  final String expense;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
      child: Row(
        children: [
          Expanded(
            child: MoneyFlow(
              label: isTr ? 'Gelir' : 'Income',
              value: income,
              color: p.leaf,
              icon: Icons.south_west_rounded,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: MoneyFlow(
              label: isTr ? 'Gider' : 'Expense',
              value: expense,
              color: p.clay,
              icon: Icons.north_east_rounded,
            ),
          ),
        ],
      ),
    );
  }
}

/// Money that came in or went out.
class MoneyFlow extends StatelessWidget {
  const MoneyFlow({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: .18),
          ),
          child: Icon(icon, size: 21, color: p.text(color)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: FormText.detail(p)),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 19,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -.4,
                    color: p.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// How much of the budget is spent, as a vine, and what that leaves per day.
class BudgetVine extends StatelessWidget {
  const BudgetVine({
    super.key,
    required this.month,
    required this.budget,
    required this.expense,
  });
  final DateTime month;
  final double budget;
  final double expense;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final locale = Localizations.localeOf(context).toString();
    final isTr = locale.startsWith('tr');
    final symbol = NumberFormat.simpleCurrency(locale: locale).currencySymbol;
    String money(double v) =>
        '$symbol${NumberFormat('#,##0', locale).format(v.abs())}';
    final now = DateTime.now();
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final isNow = month.year == now.year && month.month == now.month;
    final left = budget - expense;
    final ratio = expense / budget;
    final color = ratio > .95
        ? p.clay
        : ratio > .75
            ? p.sun
            : p.leaf;
    final days = isNow ? daysInMonth - now.day + 1 : daysInMonth;
    final String title;
    if (left < 0) {
      title = isTr
          ? 'Bütçe ${money(left)} aşıldı'
          : 'Over budget by ${money(left)}';
    } else if (isNow) {
      title = isTr
          ? 'Günde ${money(left / days)} harcayabilirsin'
          : 'You can spend ${money(left / days)} a day';
    } else {
      title = isTr ? '${money(left)} bütçede kaldı' : '${money(left)} left';
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 17,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -.2,
                  color: left < 0 ? p.text(p.clay) : p.ink,
                ),
              ),
            ),
            if (isNow)
              Text(
                isTr ? '$days gün kaldı' : '$days days left',
                style: FormText.detail(p),
              ),
          ],
        ),
        const SizedBox(height: 6),
        VineProgress(value: ratio, color: color, alive: true),
        const SizedBox(height: 4),
        Text(
          isTr
              ? '${money(budget)} bütçenin ${money(expense)} kadarı harcandı'
              : '${money(expense)} of ${money(budget)} spent',
          style: FormText.detail(p),
        ),
      ],
    );
  }
}
