import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../features/rhythm/presentation/widgets/sky_painter.dart';
import '../theme/theme_tint.dart';
import '../theme/theme_variations.dart';

/// The place a theme takes you to. Each one has its own land, its own sky
/// and its own plants: a green meadow, a red desert, a sea under a fjord.
///
/// A scene is painted in the colours of the meadow and turned into the
/// place: every colour keeps the light of its hour (dawn, noon, night) and
/// takes on the land of the place. Nothing is tinted over.
enum Biome {
  meadow(
    sky: Color(0xFFA9D0DC),
    far: Color(0xFFA6C3A4),
    near: Color(0xFF7FA282),
    plant: Color(0xFF466A45),
    water: Color(0xFF6FA3B8),
  ),
  desert(
    sky: Color(0xFFB4D2DA),
    far: Color(0xFFCB8A68),
    near: Color(0xFFE2AE7E),
    plant: Color(0xFF5F7F4E),
    water: Color(0xFF6FA6B0),
  ),
  ocean(
    sky: Color(0xFF9CC6DE),
    far: Color(0xFF8BA3B3),
    near: Color(0xFF4F88A8),
    plant: Color(0xFF3F6457),
    water: Color(0xFF4F88A8),
  ),
  dunes(
    sky: Color(0xFFB2D3DD),
    far: Color(0xFFD9C7A4),
    near: Color(0xFFE6D6B2),
    plant: Color(0xFF8A9A62),
    water: Color(0xFF7BAFBF),
  ),
  forest(
    sky: Color(0xFFA6CFCB),
    far: Color(0xFF5E8A6C),
    near: Color(0xFF6E9C72),
    plant: Color(0xFF2F5A40),
    water: Color(0xFF5E99A0),
  ),
  heath(
    sky: Color(0xFFB8C4DC),
    far: Color(0xFFA394B8),
    near: Color(0xFF8F9E7E),
    plant: Color(0xFF9B6FA8),
    water: Color(0xFF8299BE),
  ),
  autumn(
    sky: Color(0xFFBCD2D8),
    far: Color(0xFFC9A766),
    near: Color(0xFFB99556),
    plant: Color(0xFFD27A2E),
    water: Color(0xFF7FA6B0),
  ),
  volcano(
    sky: Color(0xFFAAB7C0),
    far: Color(0xFF6F757B),
    near: Color(0xFF5A5F63),
    plant: Color(0xFF6E8A60),
    water: Color(0xFF6E8EA0),
  );

  const Biome({
    required this.sky,
    required this.far,
    required this.near,
    required this.plant,
    required this.water,
  });

  /// The colours of the place at noon.
  final Color sky;
  final Color far;
  final Color near;
  final Color plant;
  final Color water;

  /// What flowers in this place: on a finished vine, on a finished round.
  Color get bloom => switch (this) {
        meadow => const Color(0xFFF2C76B),
        desert => const Color(0xFFE77F86),
        ocean => const Color(0xFFF4F1EA),
        dunes => const Color(0xFFE9B97A),
        forest => const Color(0xFFF1EEE4),
        heath => const Color(0xFFC39AD0),
        autumn => const Color(0xFFE59A45),
        volcano => const Color(0xFFE2724E),
      };

  /// Colours that belong to this place and stay apart from each other, for
  /// the parts of a chart. The first ones are the calmest.
  List<Color> get palette => switch (this) {
        meadow => const [
            Color(0xFF6F9069), Color(0xFFCB7556), Color(0xFFE0B04C), //
            Color(0xFF6C97BF), Color(0xFF9C8BC4), Color(0xFFD790A6),
            Color(0xFF5FA096), Color(0xFFDE9A5A), Color(0xFF8A7B6C),
            Color(0xFFA6AE62),
          ],
        desert => const [
            Color(0xFFC0613F), Color(0xFFE2A85A), Color(0xFF6F8F5C), //
            Color(0xFF4F9C9A), Color(0xFFD98C84), Color(0xFF8C5A44),
            Color(0xFFE6C38E), Color(0xFF9B7FA6), Color(0xFFB68A52),
            Color(0xFF7DAE92),
          ],
        ocean => const [
            Color(0xFF3F7BA0), Color(0xFF6FB3B8), Color(0xFFE38C78), //
            Color(0xFF2F5872), Color(0xFFE6C47F), Color(0xFF8FB9DA),
            Color(0xFF5E8F7A), Color(0xFFB6A2C9), Color(0xFF9AA9B3),
            Color(0xFFD7A9A0),
          ],
        dunes => const [
            Color(0xFFB79567), Color(0xFF7E9A6A), Color(0xFF6FA2B2), //
            Color(0xFFD79A6B), Color(0xFFCDB88C), Color(0xFF8E7A9E),
            Color(0xFF9A6E52), Color(0xFFB4C08C), Color(0xFFE1B9A0),
            Color(0xFF6E8C8A),
          ],
        forest => const [
            Color(0xFF3F6D55), Color(0xFF8DB06C), Color(0xFFC98A4E), //
            Color(0xFF5E8FA0), Color(0xFFD8B65E), Color(0xFF8A6A52),
            Color(0xFFB0809A), Color(0xFF6FA58C), Color(0xFF9A9A6A),
            Color(0xFFC36B5A),
          ],
        heath => const [
            Color(0xFF8A6FA3), Color(0xFFC39AD0), Color(0xFF7E9C70), //
            Color(0xFFD9A3B4), Color(0xFF6E86B2), Color(0xFFE0C08A),
            Color(0xFF5F7E8A), Color(0xFFB57A8C), Color(0xFFA7B88E),
            Color(0xFF9890B8),
          ],
        autumn => const [
            Color(0xFFC98135), Color(0xFFA8553A), Color(0xFFE2B455), //
            Color(0xFF7D8E4E), Color(0xFFD9925E), Color(0xFF8A6448),
            Color(0xFF5F8A8A), Color(0xFFC96F6A), Color(0xFFB9A26A),
            Color(0xFF9B7A9E),
          ],
        volcano => const [
            Color(0xFF5E6870), Color(0xFFD5643F), Color(0xFF8FA07A), //
            Color(0xFFE3A35A), Color(0xFF7D8E9E), Color(0xFFA9554A),
            Color(0xFFB9B2A6), Color(0xFF4E7A74), Color(0xFFC98A7E),
            Color(0xFF8A7A9A),
          ],
      };

  /// The plant colour on the page, readable in light and dark.
  Color plantOn(bool dark) =>
      dark ? Color.lerp(plant, Colors.white, .42)! : plant;

  static Biome forVariant(ThemeVariant variant) => switch (variant) {
        ThemeVariant.cotton => meadow,
        ThemeVariant.terracotta => desert,
        ThemeVariant.fjord => ocean,
        ThemeVariant.sandstone => dunes,
        ThemeVariant.moss => forest,
        ThemeVariant.heather => heath,
        ThemeVariant.amber => autumn,
        ThemeVariant.basalt => volcano,
      };

  /// The place of the theme whose colour is closest to [seed]. While one
  /// theme fades into another, the closer one wins.
  static Biome of(Color seed) {
    var best = meadow;
    var distance = double.infinity;
    for (final variant in ThemeVariant.values) {
      final c = variant.config.primary;
      final d = math.pow(c.r - seed.r, 2) +
          math.pow(c.g - seed.g, 2) +
          math.pow(c.b - seed.b, 2);
      if (d < distance) {
        distance = d.toDouble();
        best = forVariant(variant);
      }
    }
    return best;
  }

  static Biome at(BuildContext context) => of(ThemeTint.of(context));

  // The meadow at noon, that every scene is painted in.
  static const _noonSky = Color(0xFFA9D0DC);
  static const _noonLand = Color(0xFF7FA282);

  static Color _carry(Color color, Color from, Color to) {
    double ch(double c, double f, double t) =>
        (c * (t / math.max(f, .02))).clamp(0.0, 1.0);
    return Color.from(
      alpha: color.a,
      red: ch(color.r, from.r, to.r),
      green: ch(color.g, from.g, to.g),
      blue: ch(color.b, from.b, to.b),
    );
  }

  /// A colour of the meadow's sky, in this place.
  Color skyOf(Color meadowSky) =>
      this == meadow ? meadowSky : _carry(meadowSky, _noonSky, sky);

  /// A colour of the meadow's land, in this place.
  Color landOf(Color meadowLand) =>
      this == meadow ? meadowLand : _carry(meadowLand, _noonLand, near);

  /// A colour of the meadow's far hills, in this place.
  Color farOf(Color meadowLand) => this == meadow
      ? meadowLand
      : _carry(meadowLand, const Color(0xFFA6C3A4), far);

  /// [noon], a colour of this place, in the light of [hour].
  static Color lit(Color noon, double hour) =>
      _carry(noon, _noonLand, SkyTone.at(hour).hillFront);

  /// The sky and the land at [hour].
  SkyTone tone(double hour) {
    final base = SkyTone.at(hour);
    if (this == meadow) return base;
    return SkyTone(skyOf(base.top), skyOf(base.bottom), farOf(base.hillBack),
        landOf(base.hillFront));
  }

  /// The height of the far land at [u] (0 on the left, 1 on the right).
  double farLine(double u, double top, double height, double phase) {
    double wave(double a, double b) =>
        top +
        math.sin(u * a + phase) * height * .6 +
        math.sin(u * b + phase * 2) * height * .22;
    switch (this) {
      case desert:
        // Flat topped mesas over the sand.
        double mesa(double from, double to, double rise) {
          const edge = .035;
          final up = ((u - from) / edge).clamp(0.0, 1.0);
          final down = ((to - u) / edge).clamp(0.0, 1.0);
          return math.min(up, down) * rise;
        }
        return top +
            height * .7 -
            height * math.max(mesa(.06, .3, 1.9), mesa(.62, .8, 1.35)) +
            math.sin(u * 7 + phase) * height * .08;
      case ocean:
        // Steep fjord walls.
        final saw = (u * 3.2 + phase * .2) % 1;
        final peak = 1 - (saw - .5).abs() * 2;
        return top + height * .9 - height * 2.1 * math.pow(peak, 1.6);
      case volcano:
        final cone = math.max(0.0, 1 - (u - .3).abs() / .24);
        final crater = math.min(cone, .86);
        return wave(3.4, 8) - height * 4.6 * crater;
      case dunes:
      case heath:
        return wave(2.3, 5.2);
      case meadow:
      case forest:
      case autumn:
        return wave(4.4, 9);
    }
  }

  /// The height of the near land at [u].
  double nearLine(double u, double top, double height, double phase) =>
      switch (this) {
        ocean => top + height * .15,
        desert || dunes => top +
            math.sin(u * 2.6 + phase) * height * .7 +
            math.sin(u * 6 + phase) * height * .12,
        _ => top +
            math.sin(u * 4.4 + phase) * height * .6 +
            math.sin(u * 9 + phase * 2) * height * .22,
      };

  /// What stands on the far line: pines on the forest, smoke over the
  /// volcano, snow on the fjord.
  void paintFarDetails(Canvas canvas, Rect box, double top, double height,
      double phase, SkyTone tone, double hour, double t, double unit) {
    switch (this) {
      case forest:
        final pine = Paint()
          ..color = Color.lerp(tone.hillBack, lit(plant, hour), .45)!;
        for (var i = 0; i < 26; i++) {
          final u = (i + .5) / 26;
          final x = box.left + box.width * u;
          final y = farLine(u, top, height, phase) + 2 * unit;
          final h = (10 + 5 * math.sin(i * 2.3)) * unit;
          canvas.drawPath(
              Path()
                ..moveTo(x - h * .3, y)
                ..lineTo(x, y - h)
                ..lineTo(x + h * .3, y)
                ..close(),
              pine);
        }
      case ocean:
        final snow = Paint()
          ..color = Color.lerp(tone.hillBack, Colors.white, .55)!;
        for (var i = 0; i < 4; i++) {
          final u = ((i + .5 - phase * .2 / 1) / 3.2);
          if (u < 0 || u > 1) continue;
          final x = box.left + box.width * u;
          final y = farLine(u, top, height, phase);
          final w = box.width / 3.2 * .09;
          canvas.drawPath(
              Path()
                ..moveTo(x - w, y + w * 1.3)
                ..lineTo(x, y)
                ..lineTo(x + w, y + w * 1.3)
                ..close(),
              snow);
        }
      case volcano:
        final x = box.left + box.width * .3;
        final y = farLine(.3, top, height, phase);
        final smoke = Paint()
          ..color = Color.lerp(tone.top, const Color(0xFFE9E6E1), .5)!
              .withValues(alpha: .75);
        for (var i = 0; i < 4; i++) {
          final rise = ((t + i / 4) % 1);
          canvas.drawCircle(
              Offset(x + math.sin(rise * 4 + i) * 6 * unit + rise * 14 * unit,
                  y - (4 + rise * 34) * unit),
              (4 + rise * 8) * unit,
              Paint()
                ..color =
                    smoke.color.withValues(alpha: smoke.color.a * (1 - rise)));
        }
      default:
        break;
    }
  }

  /// What lies on the near land: waves on the sea, flowers in the grass,
  /// stones on the lava.
  void paintNearDetails(Canvas canvas, Rect box, double top, double height,
      double phase, SkyTone tone, double hour, double t, double unit) {
    final random = math.Random(index * 7 + 3);
    switch (this) {
      case ocean:
        final crest = Paint()
          ..color = Color.lerp(tone.hillFront, Colors.white, .4)!
          ..strokeWidth = 1.6 * unit
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
        for (var i = 0; i < 9; i++) {
          final u = (random.nextDouble() + t * .05 * (i.isEven ? 1 : -1)) % 1;
          final depth = random.nextDouble();
          final x = box.left + box.width * u;
          final y = top + height * .6 + (box.bottom - top) * .55 * depth;
          final w = (7 + 6 * depth) * unit;
          canvas.drawArc(
              Rect.fromCenter(center: Offset(x, y), width: w, height: w * .5),
              math.pi * 1.1,
              math.pi * .8,
              false,
              crest);
        }
      case meadow:
      case heath:
        final colors = this == meadow
            ? const [Color(0xFFF2D27A), Color(0xFFF3F0E6), Color(0xFFE59C8A)]
            : const [Color(0xFFB487C0), Color(0xFF9B6FA8), Color(0xFFC9A6D2)];
        for (var i = 0; i < (this == heath ? 26 : 14); i++) {
          final u = random.nextDouble();
          final x = box.left + box.width * u;
          final y = nearLine(u, top, height, phase) +
              (4 + random.nextDouble() * 18) * unit;
          if (y > box.bottom) continue;
          canvas.drawCircle(Offset(x, y), (this == heath ? 2.4 : 1.7) * unit,
              Paint()..color = lit(colors[i % colors.length], hour));
        }
      case volcano:
        final stone = Paint()
          ..color = Color.lerp(tone.hillFront, Colors.black, .25)!;
        for (var i = 0; i < 7; i++) {
          final u = random.nextDouble();
          final x = box.left + box.width * u;
          final y = nearLine(u, top, height, phase) +
              (5 + random.nextDouble() * 16) * unit;
          final r = (2 + random.nextDouble() * 3) * unit;
          canvas.drawOval(
              Rect.fromCenter(
                  center: Offset(x, y), width: r * 2.4, height: r * 1.4),
              stone);
        }
      case desert:
      case dunes:
        final ripple = Paint()
          ..color = Color.lerp(tone.hillFront, Colors.white, .18)!
          ..strokeWidth = 1.2 * unit
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 6; i++) {
          final u = random.nextDouble();
          final x = box.left + box.width * u;
          final y = nearLine(u, top, height, phase) +
              (6 + random.nextDouble() * 16) * unit;
          canvas.drawArc(
              Rect.fromCenter(
                  center: Offset(x, y), width: 22 * unit, height: 6 * unit),
              math.pi * 1.15,
              math.pi * .7,
              false,
              ripple);
        }
      case forest:
      case autumn:
        break;
    }
  }

  /// The plant (or the boat) of the place, standing at [foot]. It is small at
  /// a [grown] of 0 and full at 1; [height] is its full height.
  void paintPlant(Canvas canvas, Offset foot, double grown, double height,
      SkyTone tone, double hour, double sway) {
    final size = Curves.easeOut.transform(grown.clamp(0.0, 1.0));
    final green = Color.lerp(tone.hillFront, lit(plant, hour), .78)!;
    final wood = Color.lerp(tone.hillFront, const Color(0xFF5B4636), .75)!;
    final h = height * (.25 + .75 * size);
    canvas
      ..save()
      ..translate(foot.dx, foot.dy)
      ..rotate(this == ocean ? sway * .5 : sway);
    final fill = Paint()..color = green;
    void stem(double width) => canvas.drawLine(
        Offset.zero,
        Offset(0, -h * .7),
        Paint()
          ..color = wood
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round);
    final small = size < .22;
    switch (this) {
      case meadow:
      case autumn:
        if (small) {
          _sprout(canvas, h, green);
          break;
        }
        stem(math.max(1.6, h * .09));
        final crown = h * .36;
        canvas
          ..drawCircle(Offset(-crown * .72, -h * .72), crown * .8, fill)
          ..drawCircle(Offset(crown * .74, -h * .74), crown * .76, fill)
          ..drawCircle(Offset(0, -h), crown, fill);
        if (size > .8) {
          final fruit = Paint()
            ..color = this == meadow
                ? const Color(0xFFE0896A)
                : lit(const Color(0xFFB4512A), hour);
          for (final (x, y) in const [(-.75, -.68), (.1, -1.05), (.72, -.8)]) {
            canvas.drawCircle(
                Offset(crown * x, h * y), h * .07 * ((size - .8) / .2), fruit);
          }
        }
      case desert:
        // A saguaro.
        final w = math.max(2.5, h * .16);
        final body = Paint()
          ..color = green
          ..strokeWidth = w
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
        canvas.drawLine(Offset.zero, Offset(0, -h), body);
        if (!small) {
          canvas
            ..drawPath(
                Path()
                  ..moveTo(0, -h * .42)
                  ..lineTo(-h * .26, -h * .42)
                  ..lineTo(-h * .26, -h * .72),
                body..strokeWidth = w * .75)
            ..drawPath(
                Path()
                  ..moveTo(0, -h * .55)
                  ..lineTo(h * .24, -h * .55)
                  ..lineTo(h * .24, -h * .82),
                body);
          if (size > .8) {
            canvas.drawCircle(Offset(0, -h - w * .6), w * .45,
                Paint()..color = lit(const Color(0xFFE77F86), hour));
          }
        }
      case ocean:
        // A sailboat on the water.
        final hull = Paint()..color = wood;
        final sail = Paint()
          ..color = Color.lerp(tone.top, const Color(0xFFF7F3EA), .75)!;
        canvas
          ..drawPath(
              Path()
                ..moveTo(-h * .42, -h * .12)
                ..lineTo(h * .42, -h * .12)
                ..lineTo(h * .3, 0)
                ..lineTo(-h * .3, 0)
                ..close(),
              hull)
          ..drawPath(
              Path()
                ..moveTo(0, -h * .16)
                ..lineTo(0, -h)
                ..lineTo(h * .34, -h * .16)
                ..close(),
              sail)
          ..drawPath(
              Path()
                ..moveTo(-h * .04, -h * .2)
                ..lineTo(-h * .04, -h * .78)
                ..lineTo(-h * .3, -h * .2)
                ..close(),
              sail);
      case dunes:
        // A tuft of marram grass.
        final blade = Paint()
          ..color = green
          ..strokeWidth = math.max(1.2, h * .045)
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
        for (var i = -3; i <= 3; i++) {
          final lean = i * .14;
          canvas.drawPath(
              Path()
                ..moveTo(i * h * .03, 0)
                ..quadraticBezierTo(lean * h * .4, -h * .5, lean * h * 1.1,
                    -h * (1 - i.abs() * .09)),
              blade);
        }
      case forest:
        // A pine.
        stem(math.max(1.6, h * .07));
        for (var i = 0; i < 3; i++) {
          final y = -h * (.3 + i * .25);
          final w = h * (.36 - i * .08);
          canvas.drawPath(
              Path()
                ..moveTo(-w, y)
                ..lineTo(0, y - h * .38)
                ..lineTo(w, y)
                ..close(),
              fill);
        }
      case heath:
        // A heather bush in bloom, a birch behind it.
        if (!small) {
          canvas.drawLine(
              Offset(h * .18, 0),
              Offset(h * .18, -h),
              Paint()
                ..color =
                    Color.lerp(tone.hillFront, const Color(0xFFF1EEE6), .7)!
                ..strokeWidth = math.max(1.6, h * .06)
                ..strokeCap = StrokeCap.round);
          final leaves = Paint()
            ..color = Color.lerp(
                tone.hillFront, lit(const Color(0xFF8DAA6A), hour), .7)!;
          canvas
            ..drawCircle(Offset(h * .1, -h * .92), h * .18, leaves)
            ..drawCircle(Offset(h * .3, -h * .82), h * .15, leaves);
        }
        final bush = Paint()
          ..color = Color.lerp(tone.hillFront, lit(plant, hour), .8)!;
        final r = h * .2;
        canvas
          ..drawCircle(Offset(-r * .8, -r * .6), r, bush)
          ..drawCircle(Offset(r * .6, -r * .5), r * .9, bush)
          ..drawCircle(Offset(-r * .1, -r * 1.1), r * .95, bush);
      case volcano:
        // Basalt columns, with a fern that grows in their shelter.
        final stone = Paint()
          ..color = Color.lerp(tone.hillFront, Colors.black, .3)!;
        final top = Paint()
          ..color = Color.lerp(tone.hillFront, Colors.white, .1)!;
        for (final (x, k) in const [
          (-.3, .55),
          (-.1, .8),
          (.1, 1.0),
          (.3, .65)
        ]) {
          final rect = Rect.fromLTWH(h * x - h * .1, -h * k * (.4 + .6 * size),
              h * .2, h * k * (.4 + .6 * size));
          canvas
            ..drawRect(rect, stone)
            ..drawRect(
                Rect.fromLTWH(rect.left, rect.top, rect.width, h * .04), top);
        }
        if (size > .5) {
          canvas
            ..save()
            ..translate(h * .5, 0);
          _sprout(canvas, h * .45 * size, green);
          canvas.restore();
        }
    }
    canvas.restore();
  }

  static void _sprout(Canvas canvas, double h, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = math.max(1.4, h * .08)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas
      ..drawLine(Offset.zero, Offset(0, -h * .8), paint)
      ..drawOval(
          Rect.fromCenter(
              center: Offset(-h * .2, -h * .78), width: h * .4, height: h * .2),
          paint..style = PaintingStyle.fill)
      ..drawOval(
          Rect.fromCenter(
              center: Offset(h * .2, -h * .9), width: h * .4, height: h * .2),
          paint);
  }
}
