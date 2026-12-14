import 'dart:math' as math;

import 'package:flutter/material.dart';

enum EggPattern { dots, waves, leaves, zigzag, moons }

class EggLook {
  const EggLook(this.shell, this.mark, this.pattern);
  final Color shell;
  final Color mark;
  final EggPattern pattern;

  static const all = [
    EggLook(Color(0xFFE9B8A2), Color(0xFFD08E74), EggPattern.dots),
    EggLook(Color(0xFFEBD08F), Color(0xFFCFA952), EggPattern.zigzag),
    EggLook(Color(0xFFB4CBA6), Color(0xFF86A678), EggPattern.leaves),
    EggLook(Color(0xFFA9C8CF), Color(0xFF77A3AE), EggPattern.waves),
    EggLook(Color(0xFFC3B4D2), Color(0xFF9885B0), EggPattern.moons),
  ];
}

/// A glazed egg. [crack] runs 0..1 while the shell splits, [open] 0..1 while
/// the top half lifts away.
class DecisionEggPainter extends CustomPainter {
  const DecisionEggPainter(this.look, {this.crack = 0, this.open = 0});
  final EggLook look;
  final double crack;
  final double open;

  static Path shape(Size s) {
    final w = s.width, h = s.height;
    return Path()
      ..moveTo(w / 2, 0)
      ..cubicTo(w * .8, 0, w, h * .36, w, h * .61)
      ..cubicTo(w, h * .85, w * .78, h, w / 2, h)
      ..cubicTo(w * .22, h, 0, h * .85, 0, h * .61)
      ..cubicTo(0, h * .36, w * .2, 0, w / 2, 0)
      ..close();
  }

  static List<Offset> _crackLine(Size s) => [
        for (final (i, y) in const [.47, .55, .44, .56, .46, .55, .48].indexed)
          Offset(s.width * i / 6, s.height * y),
      ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w / 2, h * .985), width: w * .86, height: h * .09),
      Paint()..color = const Color(0x22302A20),
    );
    if (open <= 0) {
      _shell(canvas, size);
      if (crack > 0) _drawCrack(canvas, size);
      return;
    }

    final below = Path()..moveTo(0, h * 1.1);
    final above = Path()..moveTo(0, -h * .1);
    for (final p in _crackLine(size)) {
      below.lineTo(p.dx, p.dy);
      above.lineTo(p.dx, p.dy);
    }
    below
      ..lineTo(w, h * 1.1)
      ..close();
    above
      ..lineTo(w, -h * .1)
      ..close();

    // Inside of the lower half
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w / 2, h * .53), width: w * .94, height: h * .2),
      Paint()..color = Color.lerp(look.shell, const Color(0xFF6B5A48), .42)!,
    );
    canvas.save();
    canvas.clipPath(below);
    _shell(canvas, size);
    canvas.restore();

    canvas.save();
    canvas.translate(-w * .24 * open, h * .5 - h * .17 * open);
    canvas.rotate(-.62 * open);
    canvas.translate(0, -h * .5);
    canvas.clipPath(above);
    _shell(canvas, size);
    canvas.restore();
  }

  void _shell(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.save();
    canvas.clipPath(shape(size));
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.35, -.4),
          radius: 1.15,
          colors: [
            Color.lerp(look.shell, Colors.white, .45)!,
            look.shell,
            Color.lerp(look.shell, look.mark, .55)!,
          ],
          stops: const [0, .5, 1],
        ).createShader(Offset.zero & size),
    );
    _pattern(canvas, size);
    canvas.drawOval(
      Rect.fromLTWH(w * .24, h * .15, w * .15, h * .16),
      Paint()..color = Colors.white.withValues(alpha: .5),
    );
    canvas.restore();
  }

  void _pattern(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final fill = Paint()..color = look.mark.withValues(alpha: .8);
    final line = Paint()
      ..color = look.mark.withValues(alpha: .8)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = w * .05;
    switch (look.pattern) {
      case EggPattern.dots:
        for (final (x, y, r) in const [
          (.62, .24, .05),
          (.3, .46, .07),
          (.72, .5, .06),
          (.5, .66, .045),
          (.2, .72, .05),
          (.8, .76, .07),
          (.42, .86, .06),
        ]) {
          canvas.drawCircle(Offset(w * x, h * y), w * r, fill);
        }
      case EggPattern.waves:
        for (final y in const [.4, .56, .72]) {
          final p = Path()..moveTo(-w * .1, h * y);
          for (var i = 0; i < 5; i++) {
            p.relativeQuadraticBezierTo(
                w * .125, (i.isEven ? -1 : 1) * h * .06, w * .25, 0);
          }
          canvas.drawPath(p, line);
        }
      case EggPattern.zigzag:
        for (final y in const [.45, .64]) {
          final p = Path()..moveTo(0, h * y);
          for (var i = 1; i <= 6; i++) {
            p.lineTo(w * i / 6, h * (y + (i.isOdd ? .07 : 0)));
          }
          canvas.drawPath(p, line);
        }
      case EggPattern.leaves:
        for (final (x, y, a) in const [
          (.34, .42, -.6),
          (.66, .38, .6),
          (.24, .68, -.5),
          (.52, .6, .2),
          (.78, .66, .5),
          (.5, .84, -.3),
        ]) {
          canvas.save();
          canvas.translate(w * x, h * y);
          canvas.rotate(a);
          canvas.drawPath(
            Path()
              ..moveTo(0, -h * .075)
              ..quadraticBezierTo(w * .1, 0, 0, h * .075)
              ..quadraticBezierTo(-w * .1, 0, 0, -h * .075),
            fill,
          );
          canvas.restore();
        }
      case EggPattern.moons:
        for (final (x, y, r) in const [
          (.64, .34, .09),
          (.32, .54, .11),
          (.72, .66, .1),
          (.46, .82, .07),
        ]) {
          final c = Offset(w * x, h * y);
          canvas.drawPath(
            Path.combine(
              PathOperation.difference,
              Path()..addOval(Rect.fromCircle(center: c, radius: w * r)),
              Path()
                ..addOval(Rect.fromCircle(
                    center: c + Offset(w * r * .55, -w * r * .3),
                    radius: w * r * .85)),
            ),
            fill,
          );
        }
    }
  }

  void _drawCrack(Canvas canvas, Size size) {
    final path = Path();
    for (final (i, p) in _crackLine(size).indexed) {
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    final metric = path.computeMetrics().first;
    // Opens from the middle towards both sides.
    final half = metric.length / 2;
    canvas.save();
    canvas.clipPath(shape(size));
    canvas.drawPath(
      metric.extractPath(half * (1 - crack), half * (1 + crack)),
      Paint()
        ..color = const Color(0xFF5B4B3F)
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = math.max(1.6, size.width * .035),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(DecisionEggPainter old) =>
      old.look != look || old.crack != crack || old.open != open;
}
