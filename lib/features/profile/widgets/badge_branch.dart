import 'package:flutter/material.dart';

import '../../../design_system/nature/nature.dart';
import '../../../design_system/nature/nature_form.dart';
import '../../../design_system/nature/nature_sheet.dart';
import '../../gamification/gamification_repository.dart';

int _reached(BadgeMetric metric) {
  final game = GamificationRepository.instance;
  return switch (metric) {
    BadgeMetric.totalHabitCompletions => game.totalHabitCompletions,
    BadgeMetric.activeDays => game.activeDays,
    BadgeMetric.totalTransactions => game.totalTransactions,
    BadgeMetric.totalVisions => game.totalVisions,
    BadgeMetric.level => game.level,
    BadgeMetric.xp => game.xp,
  };
}

/// The badges of one kind on a branch: it grows towards the next goal and
/// carries a flower for each one that was reached. A tap tells what they are.
class BadgeBranch extends StatelessWidget {
  const BadgeBranch({
    super.key,
    required this.title,
    required this.badges,
    required this.color,
  });
  final String title;
  final List<BadgeDef> badges;
  final Color color;

  /// Linked habits are no amount that grows, so that badge is only in the list.
  static const _special = 'vision_habits_3';

  /// How far along a branch with buds at the middle of [goals.length] equal
  /// parts a [value] has come, 0 to 1.
  static double grown(int value, List<int> goals) {
    if (goals.isEmpty) return 0;
    double at(int i) => (i + .5) / goals.length;
    for (var i = 0; i < goals.length; i++) {
      if (value >= goals[i]) continue;
      final from = i == 0 ? 0 : goals[i - 1];
      final start = i == 0 ? 0.0 : at(i - 1);
      return start + (at(i) - start) * ((value - from) / (goals[i] - from));
    }
    return 1;
  }

  void _open(BuildContext context) {
    final unlocked = GamificationRepository.instance.unlockedBadges;
    showNatureSheet<void>(
      context,
      title: title,
      builder: (context, _) {
        final p = NaturePalette(context);
        final isTr = Localizations.localeOf(context).languageCode == 'tr';
        return Column(
          children: [
            for (final badge in badges)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GrowthMark(
                      size: 42,
                      grown: unlocked.contains(badge.id) ? 1 : .35,
                      color: unlocked.contains(badge.id) ? p.leaf : p.muted,
                      seed: p.muted,
                      bloom: unlocked.contains(badge.id) ? color : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(badge.title, style: FormText.option(p)),
                          const SizedBox(height: 2),
                          Text(badge.description, style: FormText.detail(p)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      unlocked.contains(badge.id)
                          ? (isTr ? 'Kazanıldı' : 'Earned')
                          : badge.id == _special
                              ? ''
                              : '${_reached(badge.metric)} / ${badge.goal}',
                      style: FormText.detail(p).copyWith(
                          fontWeight: FontWeight.w600,
                          color: unlocked.contains(badge.id)
                              ? p.text(p.leaf)
                              : p.muted),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final steps = [
      for (final b in badges)
        if (b.id != _special) b
    ];
    final value = _reached(steps.first.metric);
    final next = [
      for (final b in steps)
        if (value < b.goal) b.goal
    ];
    final String state;
    if (next.isEmpty) {
      state = isTr ? 'Hepsi açtı' : 'All in flower';
    } else {
      state = '$value / ${next.first}';
    }
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: Text(title, style: FormText.option(p))),
                  Text(state, style: FormText.detail(p)),
                ],
              ),
              TweenAnimationBuilder<double>(
                tween: Tween(
                    begin: 0,
                    end: grown(value, [for (final b in steps) b.goal])),
                duration: growTime(context, 1200),
                curve: Curves.easeOutCubic,
                builder: (context, grown, _) => CustomPaint(
                  size: const Size(double.infinity, 44),
                  painter: _BranchPainter(
                    grown: grown,
                    count: steps.length,
                    stem: p.leaf,
                    bloom: color == p.leaf ? p.clay : color,
                    empty: p.empty,
                    heart: p.card,
                    page: p.background,
                  ),
                ),
              ),
              Row(
                children: [
                  for (final b in steps)
                    Expanded(
                      child: Text('${b.goal}',
                          textAlign: TextAlign.center,
                          style: FormText.detail(p)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BranchPainter extends CustomPainter {
  _BranchPainter({
    required this.grown,
    required this.count,
    required this.stem,
    required this.bloom,
    required this.empty,
    required this.heart,
    required this.page,
  });
  final double grown;
  final int count;
  final Color stem;
  final Color bloom;
  final Color empty;
  final Color heart;
  final Color page;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final line = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        Offset(2, y), Offset(size.width - 2, y), line..color = empty);
    final tip = size.width * grown;
    if (tip > 4) {
      canvas.drawLine(Offset(2, y), Offset(tip - 2, y), line..color = stem);
      for (var i = 1; i * 19 < tip - 4; i++) {
        drawLeaf(canvas, Offset(i * 19.0, y), i.isEven ? .8 : -.8, 12, stem,
            width: 6);
      }
    }
    for (var i = 0; i < count; i++) {
      final at = Offset(size.width * (i + .5) / count, y);
      if (tip >= at.dx - .5) {
        canvas.drawCircle(at, 14, Paint()..color = page);
        drawBloom(canvas, at, 16, bloom, heart);
      } else {
        canvas
          ..drawCircle(at, 11, Paint()..color = page)
          ..drawCircle(at, 7, Paint()..color = empty);
      }
    }
  }

  @override
  bool shouldRepaint(_BranchPainter old) =>
      old.grown != grown || old.stem != stem || old.page != page;
}
