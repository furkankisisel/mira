import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/personality_report.dart';
import 'onboarding_landscape.dart';
import 'onboarding_story_widgets.dart';

/// The five sides as a flower: the longer a petal, the clearer that side.
/// A touch on a petal or its name picks that side.
class PersonalityFlower extends StatelessWidget {
  const PersonalityFlower({
    super.key,
    required this.sides,
    required this.selected,
    required this.onSelected,
    required this.height,
  });
  final List<SideReading> sides;
  final PersonalitySide? selected;
  final ValueChanged<PersonalitySide?> onSelected;
  final double height;

  static double _angle(PersonalitySide side) =>
      -math.pi / 2 + side.index * 2 * math.pi / 5;

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalette(context);
    final still = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(builder: (context, box) {
      final radius = math.min(height / 2.6, box.maxWidth / 3.3);
      final centre = Offset(box.maxWidth / 2, radius + 34);

      void pick(Offset at) {
        final from = at - centre;
        if (from.distance < radius * .2) return onSelected(null);
        if (from.distance > radius * 1.15) return;
        final side = PersonalitySide.values.reduce((a, b) =>
            math.cos(from.direction - _angle(a)) >=
                    math.cos(from.direction - _angle(b))
                ? a
                : b);
        onSelected(side == selected ? null : side);
      }

      return SizedBox(
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: ExcludeSemantics(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (details) => pick(details.localPosition),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: still ? 1 : 0, end: 1),
                    duration: Duration(milliseconds: still ? 0 : 1300),
                    builder: (context, grown, _) => Stack(
                      fit: StackFit.expand,
                      children: [
                        CustomPaint(
                          painter: _StemPainter(
                            centre: centre,
                            radius: radius,
                            color: SideColors(palette, null).strong,
                          ),
                        ),
                        for (final reading in sides)
                          TweenAnimationBuilder<double>(
                            tween: Tween(
                                end:
                                    selected == null || selected == reading.side
                                        ? 1
                                        : 0),
                            duration: Duration(milliseconds: still ? 0 : 220),
                            builder: (context, lit, _) => CustomPaint(
                              painter: _PetalPainter(
                                centre: centre,
                                radius: radius,
                                angle: _angle(reading.side),
                                value: reading.mean / 4,
                                grown: Interval(
                                  reading.side.index * .1,
                                  .6 + reading.side.index * .1,
                                  curve: Curves.easeOutBack,
                                ).transform(grown),
                                lit: lit,
                                color: SideColors(palette, reading.side).strong,
                                room: palette.dark
                                    ? Colors.white.withValues(alpha: .07)
                                    : Colors.white.withValues(alpha: .5),
                              ),
                            ),
                          ),
                        CustomPaint(
                          painter: _HeartPainter(
                            centre: centre,
                            radius: radius * .15,
                            color: palette.dark
                                ? palette.background
                                : const Color(0xFFFFFAF0),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            for (final reading in sides)
              _label(context, reading, palette, centre, radius, box.maxWidth),
          ],
        ),
      );
    });
  }

  Widget _label(BuildContext context, SideReading reading,
      OnboardingPalette palette, Offset centre, double radius, double width) {
    final at = centre +
        Offset.fromDirection(_angle(reading.side), radius) +
        switch (reading.side.index) {
          0 => const Offset(0, -18),
          1 => const Offset(34, -8),
          2 => const Offset(36, 8),
          3 => const Offset(-36, 8),
          _ => const Offset(-34, -8),
        };
    final half = math.min(58.0, math.min(at.dx, width - at.dx));
    final on = selected == reading.side;
    return Positioned(
      left: at.dx - half,
      width: half * 2,
      top: at.dy - 22,
      height: 44,
      child: Semantics(
        button: true,
        selected: on,
        label: '${reading.name}, ${reading.levelLabel}',
        onTap: () => onSelected(on ? null : reading.side),
        child: ExcludeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelected(on ? null : reading.side),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  reading.name,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                    color: palette.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Path _petal(double length, double half) => Path()
  ..moveTo(0, 0)
  ..cubicTo(length * .22, -half * .5, length * .42, -half, length * .7, -half)
  ..cubicTo(length * .9, -half, length, -half * .5, length, 0)
  ..cubicTo(length, half * .5, length * .9, half, length * .7, half)
  ..cubicTo(length * .42, half, length * .22, half * .5, 0, 0)
  ..close();

class _PetalPainter extends CustomPainter {
  _PetalPainter({
    required this.centre,
    required this.radius,
    required this.angle,
    required this.value,
    required this.grown,
    required this.lit,
    required this.color,
    required this.room,
  });
  final Offset centre;
  final double radius;
  final double angle;

  /// 0 to 1; a petal never disappears completely.
  final double value;
  final double grown;
  final double lit;
  final Color color;
  final Color room;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(centre.dx, centre.dy);
    canvas.rotate(angle);
    canvas.drawPath(_petal(radius, radius * .36), Paint()..color = room);
    final length = radius * (.38 + .62 * value) * math.max(0, grown);
    if (length > 0) {
      final alpha = .3 + .7 * lit;
      canvas.drawPath(_petal(length, length * .36),
          Paint()..color = color.withValues(alpha: alpha));
      canvas.drawLine(
          Offset(length * .34, 0),
          Offset(length * .72, 0),
          Paint()
            ..color = Colors.white.withValues(alpha: .4 * alpha)
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PetalPainter old) =>
      old.grown != grown ||
      old.lit != lit ||
      old.value != value ||
      old.radius != radius ||
      old.centre != centre ||
      old.color != color;
}

class _StemPainter extends CustomPainter {
  _StemPainter(
      {required this.centre, required this.radius, required this.color});
  final Offset centre;
  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final foot = Offset(centre.dx - 4, size.height);
    canvas.drawPath(
        Path()
          ..moveTo(centre.dx, centre.dy)
          ..quadraticBezierTo(
              centre.dx + 7, (centre.dy + foot.dy) / 2, foot.dx, foot.dy),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round);
    for (final (y, angle, length) in [
      (1.2, -.5, .3),
      (1.36, math.pi + .45, .34),
    ]) {
      canvas.save();
      canvas.translate(centre.dx + 2, centre.dy + radius * y);
      canvas.rotate(angle);
      canvas.drawPath(_petal(radius * length, radius * length * .3),
          Paint()..color = color);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_StemPainter old) =>
      old.centre != centre || old.radius != radius || old.color != color;
}

class _HeartPainter extends CustomPainter {
  _HeartPainter(
      {required this.centre, required this.radius, required this.color});
  final Offset centre;
  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawCircle(centre, radius, Paint()..color = color);

  @override
  bool shouldRepaint(_HeartPainter old) =>
      old.centre != centre || old.radius != radius || old.color != color;
}
