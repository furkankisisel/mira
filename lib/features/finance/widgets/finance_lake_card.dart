import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../design_system/nature/place_marks.dart';
import '../../../design_system/nature/biome.dart';

import '../../../design_system/nature/nature.dart';
import '../../../design_system/nature/nature_charts.dart';
import '../../../design_system/nature/nature_form.dart';
import '../../../design_system/nature/nature_page.dart';
import '../../../design_system/nature/nature_sheet.dart';
import '../data/transaction_model.dart';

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
    required this.onPickMonth,
    required this.onThisMonth,
    required this.onAnalysis,
    required this.onBudget,
    required this.only,
    required this.onOnly,
  });
  final DateTime month;
  final double income;
  final double expense;
  final double? budget;

  /// Goes back or forward by a month.
  final ValueChanged<int> onMonth;
  final VoidCallback onPickMonth;
  final VoidCallback onThisMonth;
  final VoidCallback onAnalysis;
  final VoidCallback onBudget;

  /// Whether only what came in or only what went out is listed.
  final TransactionType? only;
  final ValueChanged<TransactionType?> onOnly;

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
            height: 312,
            sun: isNow ? (now.day - 1) / (days - 1) : null,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 138),
              child: Column(
                children: [
                  SceneBar(
                    ink: p.ink,
                    leading: isNow
                        ? null
                        : IconButton(
                            tooltip: isTr ? 'Bu aya dön' : 'This month',
                            onPressed: onThisMonth,
                            icon: const Icon(Icons.today_rounded),
                          ),
                    title: PeriodBar(
                      label: toBeginningOfSentenceCase(
                          DateFormat.yMMMM(locale).format(month), locale),
                      onMove: onMonth,
                      onPick: onPickMonth,
                    ),
                    action: IconButton(
                      tooltip: isTr ? 'Analiz' : 'Analysis',
                      onPressed: onAnalysis,
                      icon: const Icon(Icons.insights_rounded),
                    ),
                  ),
                  const SizedBox(height: 18),
                  // The lake says what the number is; the words are read.
                  Semantics(
                    label: isTr ? 'Elinde kalan' : 'What you have left',
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(end: net),
                          duration: growTime(context, 900),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) => Text(
                            '${value < -.5 ? '-' : ''}${money(value)}',
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 50,
                              height: 1.15,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -2,
                              color: p.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        MoneyFlows(
          income: money(income),
          expense: money(expense),
          only: only,
          onOnly: onOnly,
        ),
        InkWell(
          onTap: onBudget,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
            child: hasBudget
                ? BudgetVine(month: month, budget: budget!, expense: expense)
                : Row(
                    children: [
                      PlaceMark(
                          size: 34,
                          grown: .6,
                          color: Biome.of(p.seed).trackOn(p.dark),
                          seed: Biome.of(p.seed).trackOn(p.dark)),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          isTr ? 'Bütçe belirle' : 'Set a budget',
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

/// What came in and what went out, side by side. With [onOnly] a tap on one of
/// them lists only that, and a second tap lists everything again.
class MoneyFlows extends StatelessWidget {
  const MoneyFlows({
    super.key,
    required this.income,
    required this.expense,
    this.only,
    this.onOnly,
  });
  final String income;
  final String expense;
  final TransactionType? only;
  final ValueChanged<TransactionType?>? onOnly;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    Widget flow(TransactionType type, String label, String value, Color color,
            IconData icon) =>
        Expanded(
          child: Semantics(
            button: onOnly != null,
            selected: only == type,
            child: Material(
              color: only == type
                  ? color.withValues(alpha: p.dark ? .22 : .16)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(22),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onOnly == null
                    ? null
                    : () => onOnly!(only == type ? null : type),
                child: Semantics(
                  label: label,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: _MoneyFlow(value: value, color: color, icon: icon),
                  ),
                ),
              ),
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
      child: Row(
        children: [
          flow(TransactionType.income, isTr ? 'Gelir' : 'Income', income,
              p.leaf, Icons.south_west_rounded),
          const SizedBox(width: 4),
          flow(TransactionType.expense, isTr ? 'Gider' : 'Expense', expense,
              p.clay, Icons.north_east_rounded),
        ],
      ),
    );
  }
}

/// Money that came in or went out.
class _MoneyFlow extends StatelessWidget {
  const _MoneyFlow({
    required this.value,
    required this.color,
    required this.icon,
  });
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
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 20,
                height: 1.25,
                fontWeight: FontWeight.w600,
                letterSpacing: -.4,
                color: p.ink,
              ),
            ),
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
            : Biome.of(p.seed).trackOn(p.dark);
    final days = isNow ? daysInMonth - now.day + 1 : daysInMonth;
    final String title;
    if (left < 0) {
      title = isTr
          ? 'Bütçe ${money(left)} aşıldı'
          : 'Over budget by ${money(left)}';
    } else if (isNow) {
      title =
          isTr ? '${money(left / days)} / gün' : '${money(left / days)} a day';
    } else {
      title = isTr ? '${money(left)} kaldı' : '${money(left)} left';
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
            Text('${money(expense)} / ${money(budget)}',
                style: FormText.detail(p)),
          ],
        ),
        const SizedBox(height: 6),
        VineProgress(value: ratio, color: color, alive: true),
      ],
    );
  }
}
