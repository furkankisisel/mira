import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Colours of the sky and the land at a given hour.
class SkyTone {
  const SkyTone(this.top, this.bottom, this.hillBack, this.hillFront);
  final Color top;
  final Color bottom;
  final Color hillBack;
  final Color hillFront;

  bool get isDark => top.computeLuminance() < 0.28;
  Color get ink => isDark ? const Color(0xFFF6F3EC) : const Color(0xFF26302F);

  static const _night = SkyTone(Color(0xFF232C44), Color(0xFF3F4866),
      Color(0xFF2F3A50), Color(0xFF222C3D));

  static const _keys = <(double, SkyTone)>[
    (0, _night),
    (5, _night),
    (6.5, SkyTone(Color(0xFF8E97B5), Color(0xFFF1C7AE), Color(0xFF8C93A0),
        Color(0xFF66766F))),
    (8.5, SkyTone(Color(0xFFB5D2DB), Color(0xFFF5E6CC), Color(0xFFA9BFAE),
        Color(0xFF83A089))),
    (13, SkyTone(Color(0xFFA9D0DC), Color(0xFFE3EFEA), Color(0xFFA6C3A4),
        Color(0xFF7FA282))),
    (17, SkyTone(Color(0xFFB9CFD3), Color(0xFFF6DFB6), Color(0xFFB0B88F),
        Color(0xFF869A73))),
    (19.3, SkyTone(Color(0xFF8F84A3), Color(0xFFEFB08E), Color(0xFF8D7F8E),
        Color(0xFF63666F))),
    (21, _night),
    (24, _night),
  ];

  static SkyTone at(double hour) {
    final h = hour % 24;
    for (var i = 1; i < _keys.length; i++) {
      final (end, b) = _keys[i];
      if (h > end) continue;
      final (start, a) = _keys[i - 1];
      final t = (h - start) / (end - start);
      return SkyTone(
        Color.lerp(a.top, b.top, t)!,
        Color.lerp(a.bottom, b.bottom, t)!,
        Color.lerp(a.hillBack, b.hillBack, t)!,
        Color.lerp(a.hillFront, b.hillFront, t)!,
      );
    }
    return _night;
  }
}

/// A small landscape that looks like the given [hour]: the sun or the moon
/// travels over the hills, clouds drift by day and stars twinkle at night.
class SkyPainter extends CustomPainter {
  SkyPainter({required this.hour, required this.drift, this.groundHeight = 46})
      : super(repaint: Listenable.merge([hour, drift]));

  final Animation<double> hour;

  /// Runs 0..1 forever. Everything that depends on it ends where it began.
  final Animation<double> drift;
  final double groundHeight;

  static const _sunrise = 6.0;
  static const _sunset = 20.0;
  static const _stars = <(double, double, double)>[
    (.08, .16, 1.3), (.24, .56, .9), (.31, .12, 1.1), (.42, .33, .8), //
    (.5, .1, 1.4), (.58, .46, .9), (.67, .2, 1.1), (.74, .5, .8),
    (.83, .13, 1.3), (.9, .4, 1.0), (.96, .22, .8), (.14, .6, .8),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final h = hour.value % 24;
    final t = drift.value;
    final tone = SkyTone.at(h);
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tone.top, tone.bottom],
        ).createShader(rect),
    );

    final night = _nightAmount(h);
    if (night > 0) {
      for (final (i, (x, y, r)) in _stars.indexed) {
        final twinkle = .6 + .4 * math.sin((t * (2 + i % 3) + i * .37) * 2 * math.pi);
        canvas.drawCircle(
          Offset(x * size.width, y * size.height),
          r,
          Paint()..color = Colors.white.withValues(alpha: night * twinkle * .85),
        );
      }
    }

    final horizon = size.height - groundHeight;
    final isDay = h >= _sunrise && h <= _sunset;
    final p = isDay
        ? (h - _sunrise) / (_sunset - _sunrise)
        : ((h - _sunset) % 24) / (24 - _sunset + _sunrise);
    final body = Offset(
      // The left side belongs to the text.
      size.width * (.6 + .34 * p),
      horizon + 14 - math.sin(p * math.pi) * (horizon - 14),
    );
    isDay ? _sun(canvas, body, t) : _moon(canvas, body, tone);

    if (night < 1) {
      final cloud = Paint()
        ..color = Colors.white.withValues(alpha: .55 * (1 - night));
      final sway = math.sin(t * 2 * math.pi);
      _cloud(canvas, size, cloud, .66 + .07 * sway, .42, 1);
      _cloud(canvas, size, cloud, .9 - .05 * sway, .2, .7);
    }

    _hill(canvas, size, horizon - 8, 14, .9, tone.hillBack);
    _hill(canvas, size, horizon + 8, 9, 2.4, tone.hillFront);
  }

  static double _nightAmount(double h) {
    if (h >= 21 || h <= 5) return 1;
    if (h > 19.3) return (h - 19.3) / 1.7;
    if (h < 6.5) return (6.5 - h) / 1.5;
    return 0;
  }

  void _sun(Canvas canvas, Offset c, double t) {
    final breath = math.sin(t * 8 * 2 * math.pi) * 1.5;
    canvas.drawCircle(
        c, 27 + breath, Paint()..color = const Color(0x33FFF3CF));
    canvas.drawCircle(c, 20, Paint()..color = const Color(0x55FFEFC0));
    canvas.drawCircle(c, 14, Paint()..color = const Color(0xFFF7D486));
  }

  void _moon(Canvas canvas, Offset c, SkyTone tone) {
    final disc = Path()..addOval(Rect.fromCircle(center: c, radius: 13));
    final bite = Path()
      ..addOval(Rect.fromCircle(center: c + const Offset(6, -4), radius: 11));
    canvas.drawPath(
      Path.combine(PathOperation.difference, disc, bite),
      Paint()..color = const Color(0xFFF3ECD9),
    );
  }

  void _cloud(Canvas canvas, Size size, Paint paint, double x, double y,
      double scale) {
    canvas.save();
    canvas.translate(x * size.width, y * size.height);
    canvas.scale(scale);
    canvas.drawPath(
      Path()
        ..addRRect(RRect.fromRectAndRadius(
            const Rect.fromLTWH(-26, 0, 52, 13), const Radius.circular(7)))
        ..addOval(const Rect.fromLTWH(-16, -9, 21, 20))
        ..addOval(const Rect.fromLTWH(-1, -5, 16, 16)),
      paint,
    );
    canvas.restore();
  }

  void _hill(Canvas canvas, Size size, double top, double height, double phase,
      Color color) {
    final path = Path()..moveTo(0, size.height);
    for (var x = 0.0; x <= size.width + 6; x += 6) {
      final f = x / size.width;
      path.lineTo(
        x,
        top +
            math.sin(f * 4.2 + phase) * height * .6 +
            math.sin(f * 9 + phase * 2) * height * .25,
      );
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(SkyPainter old) =>
      old.hour != hour || old.drift != drift || old.groundHeight != groundHeight;
}
