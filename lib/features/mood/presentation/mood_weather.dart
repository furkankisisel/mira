import 'dart:math' as math;
import 'dart:ui' show lerpDouble;
import '../../rhythm/presentation/widgets/sky_painter.dart';
import '../../../design_system/nature/biome.dart';

import 'package:flutter/material.dart';

import '../../../design_system/nature/nature.dart';
import '../../../design_system/nature/nature_sheet.dart';

/// A mood as weather: 0 is a storm, 2 a still grey day and 4 a clear sky.
class MoodWeather {
  MoodWeather(double level, {required this.dark, required this.seed})
      : level = level.clamp(0.0, 4.0);
  final double level;
  final bool dark;

  /// The colour of the theme. The weather is the mood, so the sky takes only a
  /// little of it and the land takes more.
  final Color seed;

  static const _top = [
    Color(0xFF596174),
    Color(0xFF8799A9),
    Color(0xFFBECBCC),
    Color(0xFFAFD3DF),
    Color(0xFF97CDE2),
  ];
  static const _bottom = [
    Color(0xFF878CA0),
    Color(0xFFBBC7CE),
    Color(0xFFEAE6DA),
    Color(0xFFF5E8CA),
    Color(0xFFFCE9BC),
  ];
  static const _hill = [
    Color(0xFF59675F),
    Color(0xFF71857A),
    Color(0xFF8FA28E),
    Color(0xFF86A782),
    Color(0xFF84AF78),
  ];

  static Color _mix(List<Color> colors, double at) {
    final i = at.floor().clamp(0, colors.length - 2);
    return Color.lerp(colors[i], colors[i + 1], at - i)!;
  }

  Color _night(Color color, [double much = .66]) =>
      dark ? Color.lerp(color, const Color(0xFF171E2C), much)! : color;

  Biome get _place => Biome.of(seed);
  Color get top => _place.skyOf(_night(_mix(_top, level)));
  Color get bottom => _place.skyOf(_night(_mix(_bottom, level), .58));
  Color get hill => _place.landOf(_night(_mix(_hill, level), .58));
  Color get farHill => Color.lerp(hill, bottom, .5)!;

  bool get isDark => top.computeLuminance() < .28;
  Color get ink => isDark ? const Color(0xFFF6F3EC) : const Color(0xFF26302F);
}

/// The sky, the hills and the weather of a mood. It turns slowly when [level]
/// changes. The shore at its lower edge runs into the page.
class MoodWeatherScene extends StatelessWidget {
  const MoodWeatherScene({
    super.key,
    required this.level,
    required this.builder,
    this.ground = 96,
    this.shore = true,
    this.clear = 0,
  });
  final double level;

  /// How much land there is at the bottom.
  final double ground;

  /// Whether a page follows below.
  final bool shore;

  /// How much of the top belongs to a title. The sun then rises beside the
  /// text, not behind it, and the clouds stay below the title.
  final double clear;
  final Widget Function(BuildContext context, MoodWeather weather) builder;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final scene = TweenAnimationBuilder<double>(
      tween: Tween(end: level),
      duration: growTime(context, 1100),
      curve: Curves.easeInOutCubic,
      builder: (context, level, _) {
        final weather = MoodWeather(level, dark: p.dark, seed: p.seed);
        final content = builder(context, weather);
        return RepaintBoundary(
          child: NatureClock(
            builder: (context, time) => CustomPaint(
              painter: _WeatherPainter(weather, time, ground, clear),
              child: content,
            ),
          ),
        );
      },
    );
    return shore
        ? ClipPath(clipper: const ShoreClipper(), child: scene)
        : scene;
  }
}

class _WeatherPainter extends CustomPainter {
  _WeatherPainter(this.weather, this.time, this.ground, this.clear)
      : super(repaint: time);
  final MoodWeather weather;
  final Animation<double> time;
  final double ground;
  final double clear;

  @override
  void paint(Canvas canvas, Size size) {
    final level = weather.level;
    final t = time.value * 2 * math.pi;
    final box = Offset.zero & size;
    final horizon = size.height - ground;
    final dim = weather.dark ? .55 : 1.0;
    canvas.drawRect(
        box,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [weather.top, weather.bottom],
          ).createShader(box));

    // The better the mood, the higher the sun; in bad weather it is gone.
    final shine = ((level - 1.2) / 1.8).clamp(0.0, 1.0);
    if (shine > 0) {
      final radius = clear > 0 ? 50.0 : math.min(size.width * .25, 104.0);
      // Behind what is written in the sky once it is out.
      final at = clear > 0
          ? Offset(size.width * .7, horizon + 40 - 46 * shine)
          : Offset(
              size.width / 2,
              lerpDouble(horizon + radius * .4, size.height / 2 - 14, shine)! -
                  (level - 3).clamp(0.0, 1.0) * 14);
      final breath = math.sin(t * 2) * 3;
      const sun = Color(0xFFF7CF7C);
      canvas
        ..drawCircle(at, radius * 1.34 + breath,
            Paint()..color = sun.withValues(alpha: .2 * shine * dim))
        ..drawCircle(at, radius,
            Paint()..color = sun.withValues(alpha: .62 * shine * dim));
    }

    final arc = (level - 3).clamp(0.0, 1.0);
    if (arc > 0) {
      for (final (i, color) in const [
        Color(0xFFE58F72),
        Color(0xFFF2C76B),
        Color(0xFF8DB98A),
        Color(0xFF7FB2CF),
      ].indexed) {
        canvas.drawArc(
            Rect.fromCircle(
                center:
                    Offset(size.width * (clear > 0 ? .7 : .5), horizon + 26),
                radius: (clear > 0 ? 108 : size.width * .47) - i * 7),
            math.pi,
            math.pi * arc,
            false,
            Paint()
              ..color = color.withValues(alpha: .34 * dim)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 7);
      }
    }

    // Clouds gather and darken as the mood sinks.
    final grey = (1 - level / 2.6).clamp(0.0, 1.0);
    final cloud = Color.lerp(Colors.white, const Color(0xFF6E7688), grey)!;
    for (final (i, (x, y, s)) in const [
      (.13, .2, 1.1),
      (.88, .3, 1.35),
      (.72, .13, .8),
      (.3, .36, .9),
      (.5, .16, 1.5),
      (.06, .42, 1.3),
      (.95, .5, 1.1),
    ].indexed) {
      final there = (6.6 - level * 1.15 - i).clamp(0.0, 1.0);
      if (there <= 0) continue;
      canvas
        ..save()
        ..translate(
            size.width * (clear > 0 ? .5 + x * .5 : x) +
                math.sin(t + i * 1.7) * 12,
            clear + (horizon - clear) * y + 16)
        ..scale(s * (.7 + .3 * there) * (clear > 0 ? .6 : 1))
        ..drawPath(
            Path()
              ..addRRect(RRect.fromRectAndRadius(
                  const Rect.fromLTWH(-46, 0, 92, 24),
                  const Radius.circular(12)))
              ..addOval(const Rect.fromLTWH(-30, -17, 38, 36))
              ..addOval(const Rect.fromLTWH(-2, -11, 31, 30)),
            Paint()..color = cloud.withValues(alpha: .5 * there * dim))
        ..restore();
    }

    // A still, undecided day has haze over the hills.
    final haze = 1 - (level - 2).abs();
    void mist(double y, double way) {
      if (haze <= 0) return;
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(
                  center: Offset(size.width * .5 + math.sin(t) * 16 * way, y),
                  width: size.width * .82,
                  height: 15),
              const Radius.circular(8)),
          Paint()..color = Colors.white.withValues(alpha: .3 * haze * dim));
    }

    // The land of the theme's place.
    final place = Biome.of(weather.seed);
    final hour = weather.dark ? 22.0 : 13.0;
    final tone =
        SkyTone(weather.top, weather.bottom, weather.farHill, weather.hill);
    double line(double u, double top, double wave, double phase) =>
        place.nearLine(u, top, wave, phase);
    void range(double top, double wave, double phase, Color color,
        double Function(double, double, double, double) line) {
      final path = Path()..moveTo(0, size.height);
      for (var i = 0; i <= 64; i++) {
        path.lineTo(size.width * i / 64, line(i / 64, top, wave, phase));
      }
      canvas.drawPath(
          path..lineTo(size.width, size.height), Paint()..color = color);
    }

    range(horizon - 10, 13, .7, weather.farHill, place.farLine);
    place.paintFarDetails(
        canvas, box, horizon - 10, 13, .7, tone, hour, time.value, 1);
    mist(horizon - 20, 1);
    range(horizon + 10, 8, 2.9, weather.hill, line);
    place.paintNearDetails(
        canvas, box, horizon + 10, 8, 2.9, tone, hour, time.value, 1);
    mist(horizon + 4, -1);

    // Grass bends in the storm and flowers when the sun is out. Where there
    // is no grass, the plants of the place stand in the weather.
    final wind = (1 - level / 3).clamp(0.0, 1.0);
    final grassy = switch (place) {
      Biome.desert || Biome.ocean || Biome.volcano || Biome.dunes => false,
      _ => true,
    };
    if (!grassy) {
      for (final (i, (x, size)) in const [(.12, 26.0), (.86, 34.0)].indexed) {
        place.paintPlant(
            canvas,
            Offset(box.width * x, line(x, horizon + 10, 8, 2.9) + 4),
            1,
            size,
            tone,
            hour,
            (wind * .12 + .03) * math.sin(t * 2 + i));
      }
    }
    final grass = Color.lerp(
        weather.hill,
        weather.dark
            ? Color.lerp(place.plant, Colors.white, .45)!
            : place.plant,
        .45)!;
    final open = ((level - 2.4) / 1.4).clamp(0.0, 1.0);
    for (final (i, x) in (grassy
            ? const [.04, .1, .17, .26, .37, .49, .6, .7, .79, .87, .94]
            : const <double>[])
        .indexed) {
      drawSprout(
        canvas,
        Offset(size.width * x, line(x, horizon + 10, 8, 2.9) + 3),
        1,
        11.0 + i * 5 % 9,
        grass,
        grass,
        sway: wind * 4 + math.sin(t * 2 + i) * (.6 + wind),
        bloom: open > 0 && i.isOdd
            ? Color.lerp(
                grass,
                [
                  const Color(0xFFE59A7E),
                  const Color(0xFFF6E3B4),
                  const Color(0xFFB9A2CF)
                ][i ~/ 2 % 3],
                open)
            : null,
      );
    }

    final rain = ((1.75 - level) / 1.75).clamp(0.0, 1.0);
    if (rain > 0) {
      final drop = Paint()
        ..color = Colors.white.withValues(alpha: (.2 + .25 * rain) * dim)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;
      final drops = (28 + 52 * rain).round();
      final slant = 3 + 8 * rain;
      for (var i = 0; i < drops; i++) {
        final x = (i * .618 % 1) * (size.width + 40);
        // Whole rounds, so that the rain has no seam.
        final y = (i * .387 + time.value * (9 + i % 4)) % 1 * horizon * 1.06;
        canvas.drawLine(Offset(x, y), Offset(x - slant, y + 15), drop);
      }
    }
  }

  @override
  bool shouldRepaint(_WeatherPainter old) =>
      old.weather.level != weather.level ||
      old.weather.dark != weather.dark ||
      old.weather.seed != weather.seed ||
      old.ground != ground ||
      old.clear != clear;
}
