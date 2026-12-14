import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/mood_models.dart';

extension MoodLevelColor on MoodLevel {
  Color get faceColor => switch (this) {
        MoodLevel.terrible => const Color(0xFFA79BBE),
        MoodLevel.bad => const Color(0xFF9DB5C6),
        MoodLevel.neutral => const Color(0xFFDCCFB2),
        MoodLevel.good => const Color(0xFFEBCB7E),
        MoodLevel.excellent => const Color(0xFFA9C495),
      };
}

/// A drawn face, so moods look the same on every phone.
class MoodFace extends StatelessWidget {
  const MoodFace(this.mood, {super.key, required this.size});
  final MoodLevel mood;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _FacePainter(mood));
}

class _FacePainter extends CustomPainter {
  const _FacePainter(this.mood);
  final MoodLevel mood;

  static const _ink = Color(0xFF3B3A3F);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final c = Offset(s / 2, s / 2);
    canvas.drawCircle(c, s / 2, Paint()..color = mood.faceColor);

    final line = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = s * .055;
    final fill = Paint()..color = _ink;

    for (final side in const [-1, 1]) {
      final eye = Offset(s * (.5 + side * .165), s * .42);
      switch (mood) {
        case MoodLevel.excellent:
          canvas.drawArc(
            Rect.fromCenter(
                center: eye + Offset(0, s * .02),
                width: s * .13,
                height: s * .12),
            math.pi,
            math.pi,
            false,
            line,
          );
        case MoodLevel.terrible:
          canvas.drawArc(
            Rect.fromCenter(center: eye, width: s * .13, height: s * .09),
            0,
            math.pi,
            false,
            line,
          );
        default:
          canvas.drawCircle(eye, s * .043, fill);
      }
      if (mood.index >= MoodLevel.good.index) {
        canvas.drawOval(
          Rect.fromCenter(
              center: Offset(s * (.5 + side * .28), s * .56),
              width: s * .13,
              height: s * .08),
          Paint()..color = const Color(0x55D9785F),
        );
      }
    }

    if (mood == MoodLevel.excellent) {
      canvas.drawPath(
        Path()
          ..moveTo(s * .35, s * .58)
          ..quadraticBezierTo(s * .5, s * .6, s * .65, s * .58)
          ..quadraticBezierTo(s * .62, s * .77, s * .5, s * .77)
          ..quadraticBezierTo(s * .38, s * .77, s * .35, s * .58),
        fill,
      );
      return;
    }
    // -1 is a frown, 1 a smile.
    final curve = (mood.index - 2) / 2;
    final y = s * (.64 - curve * .03);
    final half = s * (.13 + curve.abs() * .02);
    canvas.drawPath(
      Path()
        ..moveTo(s * .5 - half, y - curve * s * .02)
        ..quadraticBezierTo(
            s * .5, y + curve * s * .2, s * .5 + half, y - curve * s * .02),
      line,
    );
  }

  @override
  bool shouldRepaint(_FacePainter old) => old.mood != mood;
}
