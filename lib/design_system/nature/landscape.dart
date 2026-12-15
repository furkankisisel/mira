import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'biome.dart';

/// A landscape at a certain [hour]: sky, sun or moon, hills and a tree.
///
/// It stands in the place of the theme whose colour is [seed]. The [sun] runs from 0 on the left to 1 on the right, and the tree is a
/// seedling at a [grown] of 0 and has a full crown at 1. [more] trees stand
/// behind it.
void paintLandscape(
  Canvas canvas,
  Rect box, {
  required double hour,
  required Color seed,
  required double sun,
  required double grown,
  required double wind,
  double treeAt = .5,
  double treeSize = 1,
  double horizonAt = .76,
  double arch = 1,
  List<(double at, double grown, double size)> more = const [],
}) {
  final tone = Biome.of(seed).tone(hour);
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
    for (final (x, y, s, way) in const [(.42, .08, .75, 1)]) {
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

  final biome = Biome.of(seed);
  void range(double top, double height, double phase, Color color,
      double Function(double, double, double, double) line) {
    final path = Path()..moveTo(box.left, box.bottom);
    for (var i = 0; i <= 64; i++) {
      path.lineTo(
          box.left + box.width * i / 64, line(i / 64, top, height, phase));
    }
    canvas.drawPath(
        path..lineTo(box.right, box.bottom), Paint()..color = color);
  }

  final far = horizon - 6 * unit;
  range(far, 13 * unit, .9, tone.hillBack, biome.farLine);
  biome.paintFarDetails(
      canvas, box, far, 13 * unit, .9, tone, hour, wind, unit);
  final near = horizon + 11 * unit;
  range(near, 8 * unit, 2.6, tone.hillFront, biome.nearLine);
  biome.paintNearDetails(
      canvas, box, near, 8 * unit, 2.6, tone, hour, wind, unit);

  // The plant of the place starts small and ends full grown.
  void tree(double at, double grown, double scale) {
    final foot = Offset(box.left + box.width * at,
        biome.nearLine(at, near, 8 * unit, 2.6) + 4 * unit);
    final sway = math.sin(t * 2 + (at - treeAt) * 9) * .035;
    biome.paintPlant(canvas, foot, grown, 36 * unit * scale, tone, hour, sway);
  }

  for (final (at, grown, size) in more) {
    tree(at, grown, size);
  }
  tree(treeAt, grown, treeSize);
}
