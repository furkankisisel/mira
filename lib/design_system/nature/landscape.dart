import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../features/rhythm/presentation/widgets/sky_painter.dart';
import 'nature.dart';

/// A landscape at a certain [hour]: sky, sun or moon, hills and a tree.
///
/// The [sun] runs from 0 on the left to 1 on the right, and the tree is a
/// seedling at a [grown] of 0 and has a full crown at 1.
void paintLandscape(
  Canvas canvas,
  Rect box, {
  required double hour,
  required double sun,
  required double grown,
  required double wind,
  double treeAt = .5,
  double treeSize = 1,
  double horizonAt = .76,
  double arch = 1,
}) {
  final tone = SkyTone.at(hour);
  final t = wind * 2 * math.pi;
  final h = hour % 24;
  final night = h >= 20 || h < 6;
  final horizon = box.top + box.height * horizonAt;
  canvas.drawRect(
      box,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tone.top, tone.bottom],
        ).createShader(box));

  if (night) {
    for (final (i, (x, y, r)) in const [
      (.2, .3, 1.2), (.32, .14, .9), (.5, .07, 1.3), (.68, .13, 1.0), //
      (.8, .27, 1.3), (.13, .48, 1.0), (.87, .5, .9), (.42, .6, .8),
      (.6, .63, .9), (.05, .2, 1.1), (.95, .18, 1.1),
    ].indexed) {
      canvas.drawCircle(
          Offset(box.left + box.width * x, box.top + box.height * y),
          r,
          Paint()
            ..color = Colors.white
                .withValues(alpha: .55 + .35 * math.sin(t * (1 + i % 3) + i)));
    }
  }

  // Low on the left, high in the middle, low on the right. The numbers stand
  // under the arch.
  final unit = math.min(box.width, box.height) / 216;
  final angle = math.pi * (1.06 + .88 * sun);
  final body = Offset(
    box.center.dx + math.cos(angle) * box.width * .39,
    horizon + math.sin(angle) * (horizon - box.top - 17 * unit) * arch,
  );
  if (night) {
    canvas.drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addOval(Rect.fromCircle(center: body, radius: 12 * unit)),
          Path()
            ..addOval(Rect.fromCircle(
                center: body + Offset(6 * unit, -4 * unit),
                radius: 10.5 * unit)),
        ),
        Paint()..color = const Color(0xFFF3ECD9));
  } else {
    canvas
      ..drawCircle(body, (23 + math.sin(t * 3) * 1.5) * unit,
          Paint()..color = const Color(0x44FFF0C4))
      ..drawCircle(body, 12 * unit, Paint()..color = const Color(0xFFF5CB73));
    final cloud = Paint()..color = Colors.white.withValues(alpha: .5);
    for (final (x, y, s, way) in const [
      (.42, .08, .75, 1),
      (.66, .1, .55, -1)
    ]) {
      canvas
        ..save()
        ..translate(box.left + box.width * x + math.sin(t) * 7 * way * unit,
            box.top + box.height * y)
        ..scale(s * unit)
        ..drawPath(
            Path()
              ..addRRect(RRect.fromRectAndRadius(
                  const Rect.fromLTWH(-24, 0, 48, 12),
                  const Radius.circular(6)))
              ..addOval(const Rect.fromLTWH(-15, -8, 19, 18))
              ..addOval(const Rect.fromLTWH(-1, -5, 15, 15)),
            cloud)
        ..restore();
    }
  }

  double hill(double u, double top, double height, double phase) =>
      top +
      math.sin(u * 4.4 + phase) * height * .6 +
      math.sin(u * 9 + phase * 2) * height * .22;
  void range(double top, double height, double phase, Color color) {
    final path = Path()..moveTo(box.left, box.bottom);
    for (var i = 0; i <= 48; i++) {
      path.lineTo(
          box.left + box.width * i / 48, hill(i / 48, top, height, phase));
    }
    canvas.drawPath(
        path..lineTo(box.right, box.bottom), Paint()..color = color);
  }

  range(horizon - 6 * unit, 13 * unit, .9, tone.hillBack);
  final near = horizon + 11 * unit;
  range(near, 8 * unit, 2.6, tone.hillFront);

  // The tree starts as a seedling and ends with a full crown.
  final foot = Offset(box.left + box.width * treeAt,
      hill(treeAt, near, 8 * unit, 2.6) + 4 * unit);
  final size = Curves.easeOut.transform(grown.clamp(0.0, 1.0));
  final sway = math.sin(t * 2) * .035;
  final leaf = Color.lerp(tone.hillFront,
      tone.isDark ? const Color(0xFF8FAE86) : const Color(0xFF466A45), .72)!;
  final height = (9 + 27 * size) * unit * treeSize;
  canvas
    ..save()
    ..translate(foot.dx, foot.dy)
    ..rotate(sway);
  if (size < .22) {
    drawSprout(canvas, Offset.zero, 1, height * 1.1, leaf, leaf);
  } else {
    canvas.drawLine(
        Offset.zero,
        Offset(0, -height * .7),
        Paint()
          ..color = Color.lerp(tone.hillFront, const Color(0xFF5B4636), .75)!
          ..strokeWidth = (1.8 + 2.2 * size) * unit * treeSize
          ..strokeCap = StrokeCap.round);
    final crown = height * .36;
    final paint = Paint()..color = leaf;
    canvas
      ..drawCircle(Offset(-crown * .72, -height * .72), crown * .8, paint)
      ..drawCircle(Offset(crown * .74, -height * .74), crown * .76, paint)
      ..drawCircle(Offset(0, -height), crown, paint);
    if (size > .8) {
      final fruit = Paint()..color = const Color(0xFFE0896A);
      for (final (x, y) in const [(-.75, -.68), (.1, -1.05), (.72, -.8)]) {
        canvas.drawCircle(Offset(crown * x, height * y),
            2.6 * unit * treeSize * ((size - .8) / .2), fruit);
      }
    }
  }
  canvas.restore();
}
