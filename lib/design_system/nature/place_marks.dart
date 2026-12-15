import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'biome.dart';
import 'nature.dart';

/// The colours a place draws its progress with.
extension PlaceTrack on Biome {
  /// What moves along a progress line: sea water, a caravan's track, lava.
  Color trackOn(bool dark) {
    final color = switch (this) {
      Biome.ocean => Color.lerp(water, const Color(0xFF1E3E52), .35)!,
      Biome.volcano => const Color(0xFFD9603C),
      Biome.desert => const Color(0xFFB5724A),
      Biome.dunes => const Color(0xFFB08A5A),
      _ => plant,
    };
    return dark ? Color.lerp(color, Colors.white, .38)! : color;
  }
}

/// Progress in a place that is not the meadow: a sailboat crosses the sea, a
/// camel walks the desert, a kite flies over the dunes, pines grow in the
/// forest, a butterfly crosses the heath, leaves fall in autumn and lava runs
/// down the volcano.
class PlaceTrackPainter extends CustomPainter {
  PlaceTrackPainter({
    required this.place,
    required this.grown,
    required this.time,
    required this.color,
    required this.empty,
    required this.bloom,
    required this.heart,
  }) : super(repaint: time);
  final Biome place;
  final double grown;
  final Animation<double> time;
  final Color color;
  final Color empty;
  final Color bloom;
  final Color heart;

  @override
  void paint(Canvas canvas, Size size) {
    final big = size.height / 26;
    final from = 10 * big;
    final to = size.width - 10 * big;
    if (to <= from) return;
    final t = time.value * 2 * math.pi;
    final calm =
        place == Biome.ocean || place == Biome.desert || place == Biome.dunes;
    double y(double x) =>
        size.height * .66 +
        math.sin(x / ((calm ? 22 : 15) * big)) * (calm ? 1.8 : 2.2) * big;
    Path line(double a, double b) {
      final path = Path()..moveTo(a, y(a));
      for (var x = a + 3; x < b; x += 3) {
        path.lineTo(x, y(x));
      }
      return path..lineTo(math.max(a, b), y(b));
    }

    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width;

    final done = grown > .985;
    final tip = from + (to - from) * grown.clamp(0.0, 1.0);
    canvas.drawPath(line(2, to + 6 * big), stroke(empty, 2.4 * big));
    final light = Color.lerp(heart, Colors.white, .5)!;

    switch (place) {
      case Biome.ocean:
        canvas.drawPath(line(2, tip), stroke(color, 3.2 * big));
        for (var x = 9 * big; x < tip - 9 * big; x += 13 * big) {
          canvas.drawCircle(Offset(x, y(x) - .2 * big), .9 * big,
              Paint()..color = light.withValues(alpha: .8));
        }
        final bob = math.sin(t * 3) * big;
        canvas
          ..save()
          ..translate(tip, y(tip) + bob - .6 * big)
          ..rotate(math.sin(t * 3 + 1) * .08)
          ..drawPath(
              Path()
                ..moveTo(-7 * big, -1 * big)
                ..lineTo(7 * big, -1 * big)
                ..lineTo(4.5 * big, 3 * big)
                ..lineTo(-4.5 * big, 3 * big)
                ..close(),
              Paint()..color = color)
          ..drawLine(Offset(0, -1 * big), Offset(0, -13 * big),
              stroke(color, 1.2 * big))
          ..drawPath(
              Path()
                ..moveTo(.8 * big, -12.5 * big)
                ..lineTo(.8 * big, -2.2 * big)
                ..lineTo(7 * big, -2.2 * big)
                ..close(),
              Paint()..color = light)
          ..drawPath(
              Path()
                ..moveTo(-.8 * big, -10 * big)
                ..lineTo(-.8 * big, -2.2 * big)
                ..lineTo(-5 * big, -2.2 * big)
                ..close(),
              Paint()..color = light.withValues(alpha: .85));
        if (done) {
          canvas.drawPath(
              Path()
                ..moveTo(0, -13 * big)
                ..lineTo(-4.5 * big, -12 * big)
                ..lineTo(0, -11 * big)
                ..close(),
              Paint()..color = bloom);
        }
        canvas.restore();

      case Biome.desert:
        canvas.drawPath(
            line(2, tip), stroke(color.withValues(alpha: .4), 2.4 * big));
        var i = 0;
        for (var x = 5 * big; x < tip - 9 * big; x += 6 * big, i++) {
          canvas.drawOval(
              Rect.fromCenter(
                  center: Offset(x, y(x) + (i.isEven ? 1.6 : -1.6) * big),
                  width: 2 * big,
                  height: 1.3 * big),
              Paint()..color = color.withValues(alpha: .75));
        }
        _camel(canvas, Offset(tip, y(tip)), big, t, stroke);
        if (done) {
          drawBloom(canvas, Offset(tip + 7.5 * big, y(tip) - 3 * big),
              2.6 * big, bloom, light);
        }

      case Biome.dunes:
        canvas.drawPath(line(2, tip), stroke(color, 2.6 * big));
        final sway = math.sin(t * 2);
        final kite = Offset(
            tip - 4 * big + sway * 1.6 * big, 5 * big + math.sin(t * 3) * big);
        canvas.drawPath(
            Path()
              ..moveTo(tip, y(tip))
              ..quadraticBezierTo(
                  tip - big, kite.dy + 6 * big, kite.dx, kite.dy + 4.6 * big),
            stroke(color.withValues(alpha: .6), .8 * big));
        canvas
          ..save()
          ..translate(kite.dx, kite.dy)
          ..rotate(sway * .15)
          ..drawPath(
              Path()
                ..moveTo(0, -4 * big)
                ..lineTo(3 * big, 0)
                ..lineTo(0, 4.6 * big)
                ..lineTo(-3 * big, 0)
                ..close(),
              Paint()..color = done ? bloom : color)
          ..drawLine(Offset(0, -4 * big), Offset(0, 4.6 * big),
              stroke(light.withValues(alpha: .7), .6 * big))
          ..drawLine(Offset(-3 * big, 0), Offset(3 * big, 0),
              stroke(light.withValues(alpha: .7), .6 * big));
        for (var k = 1; k <= 3; k++) {
          final at = Offset(math.sin(t * 4 + k) * big, 4.6 * big + k * 2 * big);
          canvas.drawCircle(
              at, .8 * big, Paint()..color = k.isOdd ? bloom : light);
        }
        canvas.restore();

      case Biome.forest:
        canvas.drawPath(line(2, tip), stroke(color, 2.8 * big));
        var i = 0;
        for (var x = 7 * big; x < tip - 4 * big; x += 10 * big, i++) {
          final open = ((tip - x) / (14 * big)).clamp(0.0, 1.0);
          _pine(
              canvas,
              Offset(x, y(x)),
              9 * big * open,
              3.2 * big * open,
              Color.lerp(color, Colors.black, i.isEven ? 0 : .15)!,
              math.sin(t * 2 + i) * .06);
        }
        _pine(canvas, Offset(tip, y(tip)), 6 * big, 2.4 * big, color,
            math.sin(t * 2) * .08);
        if (done) {
          final glow = .6 + .4 * math.sin(t * 4);
          canvas.drawCircle(Offset(tip + 5 * big, y(tip) - 10 * big), 1.4 * big,
              Paint()..color = bloom.withValues(alpha: glow));
        }

      case Biome.heath:
        canvas.drawPath(line(2, tip), stroke(color, 2.4 * big));
        final flower = Color.lerp(color, bloom, .5)!;
        for (var x = 6 * big; x < tip - 6 * big; x += 8 * big) {
          for (final (dx, len) in const [(-1.2, 4.0), (0, 5.6), (1.2, 4.4)]) {
            final top = Offset(x + dx * big, y(x) - len * big);
            canvas
              ..drawLine(Offset(x, y(x)), top, stroke(color, .7 * big))
              ..drawCircle(top, .95 * big, Paint()..color = flower);
          }
        }
        final at = Offset(tip, y(tip) - 9 * big + math.sin(t * 4) * 1.5 * big);
        final flap = .35 + .65 * math.sin(t * 8).abs();
        final wing = Paint()..color = bloom;
        for (final side in const [-1.0, 1.0]) {
          canvas.drawOval(
              Rect.fromCenter(
                  center: at + Offset(side * 2.2 * big * flap, -.6 * big),
                  width: 4.2 * big * flap,
                  height: 4.4 * big),
              wing);
          canvas.drawOval(
              Rect.fromCenter(
                  center: at + Offset(side * 1.6 * big * flap, 1.8 * big),
                  width: 3 * big * flap,
                  height: 2.6 * big),
              wing);
        }
        canvas.drawLine(at - Offset(0, 2.4 * big), at + Offset(0, 2.6 * big),
            stroke(color, .9 * big));

      case Biome.autumn:
        canvas.drawPath(line(2, tip), stroke(color, 2.2 * big));
        final warm = [color, bloom, const Color(0xFFC9603A)];
        var i = 0;
        for (var x = 8 * big; x < tip - 3 * big; x += 9 * big, i++) {
          final open = ((tip - x) / (12 * big)).clamp(0.0, 1.0);
          drawLeaf(
              canvas,
              Offset(x, y(x)),
              (i.isEven ? -.8 : .8) + math.sin(t * 2 + i) * .15,
              7 * big * open,
              warm[i % 3],
              width: 3.6 * big * open);
        }
        if (tip > 24 * big) {
          for (var k = 0; k < 3; k++) {
            final fall = (time.value * 2 + k / 3) % 1;
            final x = from + (tip - from) * (.2 + .3 * k) + fall * 4 * big;
            final top = y(x);
            drawLeaf(
                canvas,
                Offset(x, top + fall * (size.height - top)),
                fall * 6 + k,
                4 * big * (1 - fall * .4),
                warm[(k + 1) % 3].withValues(alpha: 1 - fall));
          }
        }
        drawLeaf(canvas, Offset(tip, y(tip)), -.3 + math.sin(t * 3) * .2,
            7 * big, done ? bloom : color,
            width: 3.6 * big);

      case Biome.volcano:
        final flow = line(2, tip);
        canvas
          ..drawPath(flow, stroke(color.withValues(alpha: .28), 6 * big))
          ..drawPath(flow, stroke(color, 2.8 * big))
          ..drawPath(flow, stroke(const Color(0xFFF6C177), big));
        for (var k = 0; k < 6; k++) {
          final rise = (time.value * 3 + k / 6) % 1;
          final x = from + (tip - from) * ((k * .37 + .1) % 1);
          if (x < 4 * big) continue;
          canvas.drawCircle(
              Offset(x + math.sin(rise * 5 + k) * big, y(x) - rise * 12 * big),
              (1 - rise) * 1.2 * big,
              Paint()
                ..color = const Color(0xFFF6C177).withValues(alpha: 1 - rise));
        }
        final pulse = 1 + .2 * math.sin(t * 4);
        canvas
          ..drawCircle(Offset(tip, y(tip)), 4 * big * pulse * (done ? 1.4 : 1),
              Paint()..color = (done ? bloom : color).withValues(alpha: .3))
          ..drawCircle(Offset(tip, y(tip)), 2.4 * big, Paint()..color = color)
          ..drawCircle(Offset(tip, y(tip)), 1.1 * big,
              Paint()..color = const Color(0xFFF6C177));

      case Biome.meadow:
        canvas.drawPath(line(2, tip), stroke(color, 3 * big));
    }
  }

  void _camel(Canvas canvas, Offset foot, double big, double t,
      Paint Function(Color, double) stroke) {
    final body = Offset(foot.dx, foot.dy - 8 * big);
    final step = t * 6;
    final leg = stroke(color, 1.3 * big);
    for (final (i, dx) in const [-4.0, -2.4, 2.4, 4.0].indexed) {
      final swing = math.sin(step + (i.isEven ? 0 : math.pi)) * 1.4 * big;
      canvas.drawLine(body + Offset(dx * big, 1.6 * big),
          Offset(foot.dx + dx * big + swing, foot.dy), leg);
    }
    final fill = Paint()..color = color;
    canvas
      ..drawOval(
          Rect.fromCenter(center: body, width: 10.5 * big, height: 5 * big),
          fill)
      ..drawCircle(body + Offset(-1.2 * big, -2.4 * big), 2.7 * big, fill)
      ..drawLine(body + Offset(4 * big, -.4 * big),
          body + Offset(6.4 * big, -5 * big), stroke(color, 2 * big))
      ..drawOval(
          Rect.fromCenter(
              center: body + Offset(7.4 * big, -5.4 * big),
              width: 3.8 * big,
              height: 2 * big),
          fill)
      ..drawLine(body + Offset(-5 * big, -.4 * big),
          body + Offset(-6 * big, 2 * big), stroke(color, .8 * big));
  }

  void _pine(Canvas canvas, Offset foot, double height, double half,
      Color color, double sway) {
    if (height < .8) return;
    canvas
      ..save()
      ..translate(foot.dx, foot.dy)
      ..rotate(sway)
      ..drawPath(
          Path()
            ..moveTo(0, -height)
            ..lineTo(half, -height * .45)
            ..lineTo(half * .55, -height * .45)
            ..lineTo(half * 1.2, 0)
            ..lineTo(-half * 1.2, 0)
            ..lineTo(-half * .55, -height * .45)
            ..lineTo(-half, -height * .45)
            ..close(),
          Paint()..color = color)
      ..restore();
  }

  @override
  bool shouldRepaint(PlaceTrackPainter old) =>
      old.place != place ||
      old.grown != grown ||
      old.color != color ||
      old.empty != empty ||
      old.bloom != bloom;
}

/// One piece of a ring chart in the shape of its place, pointing along
/// [angle] from [at]: a leaf, a pine, a fish, a cactus pad, a shell, a petal
/// or a basalt stone.
void paintPlaceToken(Canvas canvas, Biome place, Offset at, double angle,
    double length, double width, Color color, double time) {
  if (length <= .5) return;
  switch (place) {
    case Biome.meadow:
    case Biome.autumn:
      drawLeaf(canvas, at, angle, length, color, width: width);
      return;
    default:
  }
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..rotate(angle);
  final fill = Paint()..color = color;
  final light = Paint()
    ..color = Color.lerp(color, Colors.white, .45)!
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = math.max(.8, width * .12);
  switch (place) {
    case Biome.forest:
      canvas
        ..drawPath(
            Path()
              ..moveTo(length, 0)
              ..lineTo(length * .38, -width * 1.05)
              ..lineTo(length * .38, width * 1.05)
              ..close(),
            fill)
        ..drawPath(
            Path()
              ..moveTo(length * .66, 0)
              ..lineTo(0, -width * 1.4)
              ..lineTo(0, width * 1.4)
              ..close(),
            fill);
    case Biome.ocean:
      final wag = math.sin(time * 2 * math.pi * 6 + at.dx) * width * .35;
      canvas
        ..drawOval(
            Rect.fromCenter(
                center: Offset(length * .5, 0),
                width: length * .78,
                height: width * 1.5),
            fill)
        ..drawPath(
            Path()
              ..moveTo(length * .16, 0)
              ..lineTo(-length * .1, -width * .9 + wag)
              ..lineTo(-length * .1, width * .9 + wag)
              ..close(),
            fill)
        ..drawCircle(Offset(length * .7, -width * .2), width * .17,
            Paint()..color = Colors.white);
    case Biome.desert:
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(length * .5, 0),
              width: length * .95,
              height: width * 1.8),
          fill);
      for (final (x, yy) in const [(.3, -.4), (.55, .3), (.75, -.2)]) {
        canvas.drawCircle(Offset(length * x, width * yy), width * .12,
            Paint()..color = light.color);
      }
    case Biome.dunes:
      final r = length * .95;
      canvas.drawPath(
          Path()
            ..moveTo(0, 0)
            ..arcTo(Rect.fromCircle(center: Offset.zero, radius: r), -.62, 1.24,
                false)
            ..close(),
          fill);
      for (final a in const [-.36, 0.0, .36]) {
        canvas.drawLine(Offset.zero, Offset.fromDirection(a, r * .88), light);
      }
    case Biome.heath:
      canvas
        ..drawOval(
            Rect.fromCenter(
                center: Offset(length * .5, 0),
                width: length,
                height: width * 1.6),
            fill)
        ..drawLine(Offset(length * .15, 0), Offset(length * .75, 0), light);
    case Biome.volcano:
      final c = Offset(length * .5, 0);
      final r = length * .46;
      final hex = Path();
      for (var i = 0; i < 6; i++) {
        final p = c + Offset.fromDirection(i * math.pi / 3, r);
        i == 0 ? hex.moveTo(p.dx, p.dy) : hex.lineTo(p.dx, p.dy);
      }
      hex.close();
      canvas
        ..drawPath(hex, fill)
        ..drawPath(hex, light..color = light.color.withValues(alpha: .5));
    case Biome.meadow:
    case Biome.autumn:
  }
  canvas.restore();
}

/// A small mark that grows: a sprout in the meadow, the plant of the place
/// everywhere else (a saguaro, a sailboat, a pine).
class PlaceMark extends StatelessWidget {
  const PlaceMark({
    super.key,
    required this.grown,
    required this.color,
    required this.seed,
    this.bloom,
    this.size = 18,
  });
  final double grown;
  final Color color;
  final Color seed;
  final Color? bloom;
  final double size;

  @override
  Widget build(BuildContext context) {
    final place = Biome.at(context);
    if (place == Biome.meadow) {
      return GrowthMark(
          grown: grown, color: color, seed: seed, bloom: bloom, size: size);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(end: grown.clamp(0.0, 1.0)),
      duration: growTime(context, 600),
      curve: Curves.easeOutBack,
      builder: (context, value, _) => CustomPaint(
        size: Size(size * .9, size),
        painter: _PlaceMarkPainter(place, value, seed, bloom),
      ),
    );
  }
}

class _PlaceMarkPainter extends CustomPainter {
  _PlaceMarkPainter(this.place, this.grown, this.seed, this.bloom);
  final Biome place;
  final double grown;
  final Color seed;
  final Color? bloom;

  @override
  void paint(Canvas canvas, Size size) {
    final foot = Offset(size.width / 2, size.height);
    if (grown < .08) {
      canvas.drawCircle(
          foot - const Offset(0, 2.5), 2.5, Paint()..color = seed);
      return;
    }
    place.paintPlant(
        canvas, foot, grown, size.height * .78, place.tone(13), 13, 0);
    if (bloom case final bloom?) {
      canvas.drawCircle(Offset(size.width * .82, size.height * .2),
          size.height * .11, Paint()..color = bloom);
    }
  }

  @override
  bool shouldRepaint(_PlaceMarkPainter old) =>
      old.place != place ||
      old.grown != grown ||
      old.seed != seed ||
      old.bloom != bloom;
}
