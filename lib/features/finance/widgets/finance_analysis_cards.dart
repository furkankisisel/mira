import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../design_system/nature/place_marks.dart';
import '../../../design_system/nature/biome.dart';

import '../../../design_system/nature/landscape.dart';
import '../../../design_system/nature/nature.dart';
import '../../../design_system/nature/nature_charts.dart';
import '../../../design_system/nature/nature_form.dart';
import '../../../design_system/nature/nature_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../../rhythm/presentation/widgets/sky_painter.dart';
import '../data/finance_category.dart';
import '../data/transaction_model.dart';
import 'finance_lake_card.dart';

String _money(BuildContext context, double value) {
  final locale = Localizations.localeOf(context).toString();
  final symbol = NumberFormat.simpleCurrency(locale: locale).currencySymbol;
  return '$symbol${NumberFormat('#,##0', locale).format(value.abs())}';
}

String _percent(BuildContext context, double share) =>
    NumberFormat.percentPattern(Localizations.localeOf(context).toString())
        .format(share);

bool _isTr(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'tr';

/// What stayed of the income: the more, the larger the tree.
class SavingsTreeCard extends StatelessWidget {
  const SavingsTreeCard(
      {super.key,
      required this.income,
      required this.expense,
      required this.header});
  final double income;
  final double expense;

  /// Stands in the sky, in the colour that is readable there.
  final Widget Function(Color ink) header;

  static double _hour(NaturePalette p) => p.dark ? 22.5 : 11.0;
  static SkyTone tone(NaturePalette p) => SkyTone.at(_hour(p)).tinted(p.seed);

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final isTr = _isTr(context);
    final net = income - expense;
    final rate = income <= 0 ? 0.0 : (net / income).clamp(0.0, 1.0);
    final hour = _hour(p);
    final ink = tone(p).ink;
    final percent = _percent(context, rate);
    final caption = income <= 0
        ? (isTr
            ? 'Gelir ekledikçe ağacın büyür'
            : 'Your tree grows as you add income')
        : net < 0
            ? (isTr
                ? 'Bu dönem gelirinden fazla harcadın'
                : 'You spent more than you earned')
            : (isTr
                ? 'Ağacın birikiminle büyüyor, gelirinin $percent kadarı sende kaldı'
                : 'Your tree grows with your savings: you kept $percent of your income');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipPath(
          clipper: const ShoreClipper(),
          child: RepaintBoundary(
            child: NatureClock(
              builder: (context, wind) => TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: rate),
                duration: growTime(context, 1800),
                curve: Curves.easeOutCubic,
                builder: (context, grown, child) => CustomPaint(
                  painter: _SavingsPainter(grown, hour, p.seed, wind),
                  child: child,
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      header(ink),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 120),
                        child: FractionallySizedBox(
                          alignment: Alignment.topLeft,
                          widthFactor: .58,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isTr
                                    ? 'Net bakiye'
                                    : AppLocalizations.of(context).financeNet,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: ink.withValues(alpha: .82),
                                ),
                              ),
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '${net < 0 ? '-' : ''}${_money(context, net)}',
                                  style: TextStyle(
                                    fontSize: 46,
                                    height: 1.15,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -1.8,
                                    color: ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ]),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
          child: Text(caption, style: FormText.detail(p)),
        ),
        MoneyFlows(
            income: _money(context, income), expense: _money(context, expense)),
      ],
    );
  }
}

class _SavingsPainter extends CustomPainter {
  _SavingsPainter(this.grown, this.hour, this.seed, this.wind)
      : super(repaint: wind);
  final double grown;
  final double hour;
  final Color seed;
  final Animation<double> wind;

  @override
  void paint(Canvas canvas, Size size) => paintLandscape(
        canvas,
        Offset.zero & size,
        hour: hour,
        seed: seed,
        sun: .62,
        arch: .24,
        grown: grown,
        wind: wind.value,
        treeAt: .78,
        treeSize: 1.5,
        horizonAt: .72,
      );

  @override
  bool shouldRepaint(_SavingsPainter old) =>
      old.grown != grown || old.hour != hour || old.seed != seed;
}

/// The budget of the month, or the way to set one.
class BudgetPlanCard extends StatelessWidget {
  const BudgetPlanCard({
    super.key,
    required this.month,
    required this.budget,
    required this.expense,
    required this.onEdit,
  });
  final DateTime month;
  final double? budget;
  final double expense;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final isTr = _isTr(context);
    final set = budget != null && budget! > 0;
    return InkWell(
      onTap: onEdit,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: set
                  ? BudgetVine(month: month, budget: budget!, expense: expense)
                  : Text(
                      isTr
                          ? 'Bütçe belirle, günde ne kadar harcayabileceğini gör'
                          : 'Set a budget to see how much you can spend a day',
                      style: FormText.option(p),
                    ),
            ),
            const SizedBox(width: 12),
            Icon(set ? Icons.edit_outlined : Icons.add_rounded,
                size: 22, color: p.muted),
          ],
        ),
      ),
    );
  }
}

/// What came in and went out on every day of a month or month of a year.
class CashFlowMeadow extends StatelessWidget {
  const CashFlowMeadow({
    super.key,
    required this.period,
    required this.yearly,
    required this.transactions,
  });
  final DateTime period;
  final bool yearly;
  final List<FinanceTransaction> transactions;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final locale = Localizations.localeOf(context).toString();
    final isTr = _isTr(context);
    final n = yearly ? 12 : DateUtils.getDaysInMonth(period.year, period.month);
    final values = List.filled(n, 0.0);
    for (final tx in transactions) {
      if (tx.date.year != period.year) continue;
      if (!yearly && tx.date.month != period.month) continue;
      values[(yearly ? tx.date.month : tx.date.day) - 1] +=
          tx.type == TransactionType.expense ? -tx.amount : tx.amount;
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: MeadowChart(
        values: values,
        until: () {
          final now = DateTime.now();
          if (now.year != period.year) return null;
          if (yearly) return now.month - 1;
          return now.month == period.month ? now.day - 1 : null;
        }(),
        titleOf: (i) => yearly
            ? DateFormat.yMMMM(locale).format(DateTime(period.year, i + 1))
            : DateFormat.MMMMd(locale)
                .format(DateTime(period.year, period.month, i + 1)),
        format: (v) => '${v > 0 ? '+' : v < 0 ? '-' : ''}${_money(context, v)}',
        ticks: yearly
            ? {
                for (var i = 0; i < 12; i++)
                  i: DateFormat.MMM(locale).format(DateTime(period.year, i + 1))
              }
            : {
                for (final day in [1, 5, 10, 15, 20, 25, n]) day - 1: '$day'
              },
        hint: Text(
          isTr
              ? 'Tepeler biriken, göl eksiye düşen parayı gösterir'
              : 'Hills are money kept, the lake is where you went below zero',
          style: FormText.detail(p),
        ),
      ),
    );
  }
}

/// A category with its sum and its place in the picture.
class _Part {
  const _Part(this.id, this.name, this.emoji, this.sum, this.share, this.color);
  final String? id;
  final String name;
  final String? emoji;
  final double sum;
  final double share;
  final Color color;
}

/// The largest first; every category gets a colour of its own.
List<_Part> _parts(BuildContext context, List<FinanceTransaction> transactions,
    List<FinanceCategory> categories) {
  // The colours of the theme's place.
  final colors = Biome.at(context).palette;
  final known = {for (final c in categories) c.id: c};
  final sums = <String?, double>{};
  for (final tx in transactions) {
    sums.update(tx.categoryId, (v) => v + tx.amount, ifAbsent: () => tx.amount);
  }
  final total = sums.values.fold<double>(0, (a, b) => a + b);
  final sorted = sums.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return [
    for (final (i, e) in sorted.indexed)
      _Part(
        e.key,
        known[e.key]?.label(context) ?? AppLocalizations.of(context).other,
        known[e.key]?.emoji,
        e.value,
        total <= 0 ? 0 : e.value / total,
        colors[i % colors.length],
      ),
  ];
}

/// Where the money went: a wreath whose leaves are shared between the
/// categories, and the categories below it.
class CategoryWreath extends StatelessWidget {
  const CategoryWreath({
    super.key,
    required this.transactions,
    required this.categories,
    required this.onSelect,
  });
  final List<FinanceTransaction> transactions;
  final List<FinanceCategory> categories;
  final void Function(String? categoryId, Color color) onSelect;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final isTr = _isTr(context);
    final parts = _parts(context, transactions, categories);
    if (parts.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          children: [
            PlaceMark(
                size: 34,
                grown: .6,
                color: Biome.of(p.seed).trackOn(p.dark),
                seed: Biome.of(p.seed).trackOn(p.dark)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                isTr
                    ? 'Bu dönemde harcama yok'
                    : AppLocalizations.of(context).noExpenses,
                style: TextStyle(fontSize: 15, color: p.muted),
              ),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        LeafWreath(
          parts: [
            for (final part in parts)
              WreathPart(value: part.sum, color: part.color)
          ],
          onTap: (i) => onSelect(parts[i].id, parts[i].color),
          size: 236,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isTr ? 'Toplam gider' : 'Total spent',
                style: FormText.detail(p),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _money(
                      context, parts.fold<double>(0, (sum, e) => sum + e.sum)),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.7,
                    color: p.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        for (final part in parts)
          _PartRow(part, onTap: () => onSelect(part.id, part.color)),
      ],
    );
  }
}

/// Categories with how much of the whole they make up.
class CategoryVines extends StatelessWidget {
  const CategoryVines(
      {super.key, required this.transactions, required this.categories});
  final List<FinanceTransaction> transactions;
  final List<FinanceCategory> categories;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (final part in _parts(context, transactions, categories))
            _PartRow(part),
        ],
      );
}

class _PartRow extends StatelessWidget {
  const _PartRow(this.part, {this.onTap});
  final _Part part;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final emoji = part.emoji;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: part.color.withValues(alpha: p.dark ? .28 : .2),
              ),
              child: emoji != null && emoji.isNotEmpty
                  ? Text(emoji, style: const TextStyle(fontSize: 20))
                  : Icon(Icons.category_rounded,
                      size: 20, color: p.text(part.color)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          part.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w500,
                              color: p.ink),
                        ),
                      ),
                      Text(
                        _money(context, part.sum),
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: p.ink),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: VineProgress(
                            value: part.share, color: part.color, height: 22),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _percent(context, part.share),
                        style: FormText.detail(p),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
