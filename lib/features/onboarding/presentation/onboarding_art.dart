import 'dart:math' as math;

import 'package:flutter/material.dart';

/// One drawn scene for every question, plus the opening one.
enum OnboardingArt {
  sunrise,
  balloon,
  shelf,
  table,
  rowing,
  pond,
  easel,
  pots,
  campfire,
  umbrella,
  map,
  signpost,
  lighthouse;

  /// In the order of the questions.
  static const questions = [
    balloon, // new experiences
    shelf, // a tidy space
    table, // energy from people
    rowing, // working together
    pond, // calm under stress
    easel, // creative activities
    pots, // goals and effort
    campfire, // doing things in a group
    umbrella, // feelings of others
    map, // planning ahead
    signpost, // different approaches
    lighthouse, // steady under pressure
  ];
}

abstract final class _C {
  static const cream = Color(0xFFFFFAF0);
  static const sand = Color(0xFFE7D3AE);
  static const sage = Color(0xFF93AC8B);
  static const sageDark = Color(0xFF5F7F5B);
  static const mustard = Color(0xFFE3B04B);
  static const mustardLight = Color(0xFFF1D084);
  static const brown = Color(0xFF5B4336);
  static const wood = Color(0xFF9A7458);
  static const terra = Color(0xFFCC7A5C);
  static const terraLight = Color(0xFFE3A78E);
  static const water = Color(0xFF8DB3B5);
  static const waterDark = Color(0xFF6C979B);
  static const skin = Color(0xFFE9BD9C);
}

/// Draws on a 240 by 200 sheet, scaled to fit. [time] runs from 0 to 1 and
/// starts over, so every movement uses whole cycles.
class OnboardingArtPainter extends CustomPainter {
  OnboardingArtPainter({
    required this.art,
    required this.time,
    required this.dark,
    this.disc,
  }) : super(repaint: time);

  final OnboardingArt art;
  final Animation<double> time;
  final bool dark;

  /// The round window behind the scene.
  final Color? disc;
  Color get _disc =>
      disc ?? (dark ? const Color(0xFF59645A) : const Color(0xFFF2E7D3));

  late Canvas _k;
  double _wave(int cycles, [double phase = 0]) =>
      math.sin((time.value * cycles + phase) * 2 * math.pi);

  @override
  void paint(Canvas canvas, Size size) {
    _k = canvas;
    final s = math.min(size.width / 240, size.height / 200);
    canvas.save();
    canvas.translate((size.width - 240 * s) / 2, (size.height - 200 * s) / 2);
    canvas.scale(s);
    _o(120, 100, 92, _disc);
    switch (art) {
      case OnboardingArt.sunrise:
        _sunrise();
      case OnboardingArt.balloon:
        _balloon();
      case OnboardingArt.shelf:
        _shelf();
      case OnboardingArt.table:
        _table();
      case OnboardingArt.rowing:
        _rowing();
      case OnboardingArt.pond:
        _pond();
      case OnboardingArt.easel:
        _easel();
      case OnboardingArt.pots:
        _pots();
      case OnboardingArt.campfire:
        _campfire();
      case OnboardingArt.umbrella:
        _umbrella();
      case OnboardingArt.map:
        _map();
      case OnboardingArt.signpost:
        _signpost();
      case OnboardingArt.lighthouse:
        _lighthouse();
    }
    canvas.restore();
  }

  // ─── Pencil case ────────────────────────────────────────

  Paint _f(Color c) => Paint()..color = c;
  Paint _s(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _o(double x, double y, double r, Color c) =>
      _k.drawCircle(Offset(x, y), r, _f(c));
  void _e(double x, double y, double w, double h, Color c) => _k.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: w, height: h), _f(c));
  void _r(double l, double t, double w, double h, double radius, Color c) =>
      _k.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(l, t, w, h), Radius.circular(radius)),
          _f(c));
  void _l(double x1, double y1, double x2, double y2, Color c, double w) =>
      _k.drawLine(Offset(x1, y1), Offset(x2, y2), _s(c, w));
  void _poly(List<(double, double)> points, Color c) => _k.drawPath(
      Path()..addPolygon([for (final (x, y) in points) Offset(x, y)], true),
      _f(c));

  /// [draw] may only touch the round backdrop.
  void _inDisc(VoidCallback draw) {
    _k.save();
    _k.clipPath(Path()
      ..addOval(Rect.fromCircle(center: const Offset(120, 100), radius: 92)));
    draw();
    _k.restore();
  }

  void _turned(double x, double y, double angle, VoidCallback draw) {
    _k.save();
    _k.translate(x, y);
    _k.rotate(angle);
    draw();
    _k.restore();
  }

  /// A leaf that grows from the origin of the current transform to the right.
  void _leaf(double length, double width, Color c) => _k.drawPath(
        Path()
          ..quadraticBezierTo(length * .45, -width, length, 0)
          ..quadraticBezierTo(length * .45, width, 0, 0),
        _f(c),
      );

  void _cloud(double x, double y, double s) {
    final c = dark ? const Color(0xFF8B958B) : _C.cream;
    _r(x - 16 * s, y, 32 * s, 9 * s, 4.5 * s, c);
    _o(x - 4 * s, y + 1 * s, 8 * s, c);
    _o(x + 6 * s, y + 3 * s, 6 * s, c);
  }

  /// Seen from behind, sitting or standing with the bottom at [y].
  void _person(double x, double y, double height, Color top, Color hair) {
    final w = height * .52;
    _k.drawPath(
      Path()
        ..moveTo(x - w / 2, y)
        ..lineTo(x - w / 2, y - height * .42)
        ..quadraticBezierTo(
            x - w / 2, y - height * .62, x - w * .12, y - height * .64)
        ..lineTo(x + w * .12, y - height * .64)
        ..quadraticBezierTo(
            x + w / 2, y - height * .62, x + w / 2, y - height * .42)
        ..lineTo(x + w / 2, y)
        ..close(),
      _f(top),
    );
    _r(x - w * .12, y - height * .72, w * .24, height * .12, 2, _C.skin);
    _o(x, y - height * .83, height * .17, _C.skin);
    _k.drawArc(
        Rect.fromCircle(
            center: Offset(x, y - height * .85), radius: height * .18),
        math.pi * .94,
        math.pi * 1.12,
        true,
        _f(hair));
    _o(x, y - height * .87, height * .15, hair);
  }

  // ─── Scenes ─────────────────────────────────────────────

  void _sunrise() {
    _inDisc(() {
      final rise = _wave(1) * 2;
      for (var i = 0; i < 9; i++) {
        _turned(120, 98 + rise, math.pi + i * math.pi / 8, () {
          _l(44, 0, 54, 0, _C.mustardLight, 4);
        });
      }
      _o(120, 98 + rise, 33, _C.mustard);
      _k.drawPath(
        Path()
          ..moveTo(20, 118)
          ..quadraticBezierTo(70, 78, 122, 112)
          ..quadraticBezierTo(170, 80, 224, 112)
          ..lineTo(224, 200)
          ..lineTo(20, 200)
          ..close(),
        _f(_C.sage),
      );
      _k.drawPath(
        Path()
          ..moveTo(20, 150)
          ..quadraticBezierTo(90, 112, 224, 146)
          ..lineTo(224, 200)
          ..lineTo(20, 200)
          ..close(),
        _f(_C.sageDark),
      );
      _k.drawPath(
        Path()
          ..moveTo(104, 196)
          ..quadraticBezierTo(152, 172, 120, 156)
          ..quadraticBezierTo(98, 144, 121, 134)
          ..quadraticBezierTo(114, 146, 136, 154)
          ..quadraticBezierTo(184, 172, 150, 196)
          ..close(),
        _f(_C.cream),
      );
    });
    for (final (x, y, h) in [(52.0, 148.0, 44.0), (190.0, 150.0, 54.0)]) {
      _l(x, y, x, y - h * .5, _C.brown, 3.5);
      _e(x, y - h * .66, h * .5, h * .72, _C.terra);
      _e(x + h * .07, y - h * .62, h * .3, h * .52, _C.terraLight);
    }
  }

  void _balloon() {
    _cloud(62 + _wave(1) * 5, 68, 1);
    _cloud(188 - _wave(1) * 4, 112, .8);
    _inDisc(() {
      _k.drawPath(
        Path()
          ..moveTo(20, 170)
          ..quadraticBezierTo(80, 134, 130, 162)
          ..quadraticBezierTo(180, 140, 224, 160)
          ..lineTo(224, 200)
          ..lineTo(20, 200)
          ..close(),
        _f(_C.sage),
      );
    });
    _turned(124, 74 + _wave(2) * 4, _wave(1) * .03, () {
      final hull = Path()
        ..moveTo(-12, 46)
        ..cubicTo(-30, 30, -42, 14, -42, -8)
        ..arcToPoint(const Offset(42, -8), radius: const Radius.circular(42))
        ..cubicTo(42, 14, 30, 30, 12, 46)
        ..close();
      _k.drawPath(hull, _f(_C.terra));
      _k.save();
      _k.clipPath(hull);
      _e(0, 0, 52, 120, _C.mustardLight);
      _e(0, 0, 20, 120, _C.terra);
      _k.restore();
      _l(-10, 47, -8, 60, _C.brown, 1.6);
      _l(10, 47, 8, 60, _C.brown, 1.6);
      _r(-11, 60, 22, 15, 4, _C.wood);
      _r(-13, 58, 26, 5, 2.5, _C.brown);
    });
    for (final (x, y) in [(56.0, 112.0), (68.0, 105.0)]) {
      final flap = _wave(8, x / 50) * 2;
      _k.drawPath(
        Path()
          ..moveTo(x - 6, y - 2 - flap)
          ..quadraticBezierTo(x - 2, y - 3, x, y)
          ..quadraticBezierTo(x + 2, y - 3, x + 6, y - 2 - flap),
        _s(dark ? _C.cream : _C.brown, 1.8),
      );
    }
  }

  void _shelf() {
    // Three boards, everything in its place.
    for (final y in [84.0, 130.0, 174.0]) {
      _r(52, y, 136, 7, 3, _C.wood);
    }
    _r(52, 44, 7, 137, 3, _C.brown);
    _r(181, 44, 7, 137, 3, _C.brown);
    _r(52, 40, 136, 7, 3, _C.brown);
    var x = 66.0;
    for (final (w, h, c) in [
      (9.0, 30.0, _C.terra),
      (7.0, 26.0, _C.cream),
      (10.0, 32.0, _C.sageDark),
      (8.0, 28.0, _C.mustard),
      (9.0, 30.0, _C.terraLight),
    ]) {
      _r(x, 84 - h, w, h, 1.5, c);
      x += w + 1.5;
    }
    _turned(123, 83.5, -.2, () => _r(0, -28, 8, 28, 1.5, _C.sage));
    // Clock
    _o(158, 67, 14, _C.cream);
    _k.drawCircle(const Offset(158, 67), 14, _s(_C.brown, 2.5));
    _turned(158, 67, time.value * 2 * math.pi, () => _l(0, 0, 0, -9, _C.brown, 2));
    _l(158, 67, 163, 70, _C.terra, 2);
    // Plant and boxes
    for (final a in [-2.4, -1.9, -1.2, -.7]) {
      _turned(80, 112, a + _wave(2, a) * .04, () => _leaf(22, 6, _C.sageDark));
    }
    _poly([(71, 111), (89, 111), (86, 130), (74, 130)], _C.terra);
    for (final (bx, c) in [(106.0, _C.mustardLight), (142.0, _C.sage)]) {
      _r(bx, 104, 30, 26, 3, c);
      _r(bx + 9, 112, 12, 4, 2, _C.brown);
    }
    // Folded towels and a jar
    _r(68, 164, 38, 10, 4, _C.cream);
    _r(70, 154, 34, 10, 4, _C.terraLight);
    _r(72, 145, 30, 9, 4, _C.sage);
    _r(124, 150, 18, 24, 5, _C.water);
    _r(123, 146, 20, 6, 2, _C.brown);
    _r(152, 158, 20, 16, 3, _C.mustard);
  }

  void _table() {
    // A string of lights over a shared table.
    final wire = Path()
      ..moveTo(38, 50)
      ..quadraticBezierTo(80, 78, 120, 56)
      ..quadraticBezierTo(160, 78, 202, 50);
    _k.drawPath(wire, _s(_C.brown, 2));
    final metric = wire.computeMetrics().first;
    for (var i = 1; i < 8; i++) {
      final p = metric.getTangentForOffset(metric.length * i / 8)!.position;
      final on = .65 + .35 * _wave(3, i * .37).abs();
      _o(p.dx, p.dy + 6, 9, _C.mustardLight.withValues(alpha: .35 * on));
      _o(p.dx, p.dy + 6, 4.5, Color.lerp(_C.mustard, _C.mustardLight, on)!);
    }
    for (final (x, h, c, hair) in [
      (70.0, 74.0, _C.sageDark, _C.brown),
      (120.0, 80.0, _C.terra, _C.mustard),
      (170.0, 74.0, _C.mustard, _C.brown),
    ]) {
      _person(x, 146 + _wave(2, x / 70) * 1.2, h, c, hair);
    }
    _r(34, 140, 172, 11, 5, _C.wood);
    _poly([(58, 151), (66, 151), (60, 186), (53, 186)], _C.brown);
    _poly([(174, 151), (182, 151), (187, 186), (180, 186)], _C.brown);
    for (final (x, c) in [(64.0, _C.cream), (120.0, _C.cream), (176.0, _C.cream)]) {
      _r(x - 8, 126, 16, 14, 4, c);
      _k.drawCircle(Offset(x + 9, 132), 4, _s(c, 2.5));
      final drift = _wave(2, x / 90) * 2;
      _k.drawPath(
        Path()
          ..moveTo(x - 2, 121)
          ..quadraticBezierTo(x + 3 + drift, 116, x - 1, 111),
        _s(_C.cream.withValues(alpha: .9), 2),
      );
    }
    _e(92, 139, 24, 6, _C.cream);
    _o(88, 134, 4.5, _C.terra);
    _o(96, 134, 4.5, _C.mustard);
  }

  void _rowing() {
    _o(172, 58, 17, _C.mustard);
    _cloud(78 + _wave(1) * 4, 54, .9);
    _inDisc(() {
      _k.drawPath(_water(134, 1, 0), _f(_C.water));
    });
    final stroke = _wave(4);
    final bob = _wave(4, .25) * 1.5;
    _k.save();
    _k.translate(0, bob);
    _person(96, 140, 56, _C.terra, _C.brown);
    _person(146, 140, 56, _C.sageDark, _C.mustard);
    _k.drawPath(
      Path()
        ..moveTo(46, 134)
        ..quadraticBezierTo(120, 142, 198, 132)
        ..quadraticBezierTo(184, 162, 160, 162)
        ..lineTo(82, 162)
        ..quadraticBezierTo(58, 160, 46, 134)
        ..close(),
      _f(_C.mustard),
    );
    _k.drawPath(
      Path()
        ..moveTo(46, 134)
        ..quadraticBezierTo(120, 142, 198, 132),
      _s(_C.brown, 4),
    );
    // Both pull at the same moment.
    for (final x in [96.0, 146.0]) {
      _turned(x + 4, 124, 1.0 + stroke * .16, () {
        _l(-10, 0, 40, 0, _C.wood, 3.5);
        _r(36, -5, 18, 10, 5, _C.cream);
      });
    }
    _k.restore();
    _inDisc(() => _k.drawPath(_water(156, -1, .4), _f(_C.waterDark)));
  }

  /// The water surface from [y] down.
  Path _water(double y, int direction, double phase) {
    final p = Path()..moveTo(20, 200);
    for (var x = 20.0; x <= 222; x += 4) {
      p.lineTo(
          x,
          y +
              math.sin(x / 13 + (time.value * 6 * direction + phase) * 2 * math.pi) *
                  2.2);
    }
    return p
      ..lineTo(222, 200)
      ..close();
  }

  void _pond() {
    _inDisc(() {
      _r(20, 136, 204, 70, 0, _C.water);
      for (var i = 0; i < 3; i++) {
        final t = (time.value * 3 + i / 3) % 1;
        _k.drawOval(
          Rect.fromCenter(
              center: const Offset(120, 157),
              width: 70 + 120 * t,
              height: 16 + 30 * t),
          _s(_C.cream.withValues(alpha: .7 * (1 - t)), 2),
        );
      }
    });
    // Balanced stones
    _e(120, 152, 84, 26, _C.brown);
    _e(119, 133, 62, 21, _C.wood);
    _e(122, 116, 46, 18, _C.sand);
    _e(118, 101, 32, 15, _C.terra);
    _e(121, 89, 19, 12, _C.cream);
    // Reeds
    for (final (x, h, c) in [
      (52.0, 62.0, _C.sageDark),
      (61.0, 48.0, _C.sage),
      (190.0, 54.0, _C.sageDark),
    ]) {
      final sway = _wave(1, x / 90) * 3;
      _k.drawPath(
        Path()
          ..moveTo(x, 158)
          ..quadraticBezierTo(x, 158 - h * .6, x + sway, 158 - h),
        _s(c, 3),
      );
      _turned(x + sway, 158 - h, sway * .03,
          () => _r(-3, -12, 6, 17, 3, _C.brown));
    }
    // Water lily
    _e(176, 168, 34, 9, _C.sageDark);
    for (final a in [-2.5, -2.0, -1.57, -1.1, -.6]) {
      _turned(176, 166, a, () => _leaf(15, 5, _C.terraLight));
    }
  }

  void _easel() {
    _l(88, 60, 66, 184, _C.wood, 5);
    _l(152, 60, 174, 184, _C.wood, 5);
    _l(120, 36, 120, 176, _C.brown, 5);
    _r(66, 48, 108, 92, 4, _C.cream);
    _k.save();
    _k.clipRRect(RRect.fromLTRBR(72, 54, 168, 134, const Radius.circular(2)));
    _r(72, 54, 96, 80, 0, _C.water);
    _o(144, 76, 11, _C.mustard);
    _k.drawPath(
      Path()
        ..moveTo(72, 112)
        ..quadraticBezierTo(98, 84, 124, 108)
        ..quadraticBezierTo(146, 92, 168, 106)
        ..lineTo(168, 134)
        ..lineTo(72, 134)
        ..close(),
      _f(_C.sage),
    );
    _k.drawPath(
      Path()
        ..moveTo(72, 126)
        ..quadraticBezierTo(112, 108, 168, 124)
        ..lineTo(168, 134)
        ..lineTo(72, 134)
        ..close(),
      _f(_C.sageDark),
    );
    _k.restore();
    _r(60, 140, 120, 8, 3, _C.wood);
    // A brush at work
    final x = 108 + _wave(2) * 9, y = 100 + _wave(4) * 3;
    _turned(x, y, .85, () {
      _r(8, -2.5, 46, 5, 2.5, _C.brown);
      _r(2, -3, 8, 6, 1.5, _C.sand);
      _leaf(-9, 4, _C.terra);
    });
    // Palette
    _turned(184, 158, -.2, () {
      _e(0, 0, 58, 38, _C.sand);
      _o(15, 8, 5, _disc);
      _o(-16, 2, 5, _C.terra);
      _o(-8, -9, 5, _C.mustard);
      _o(5, -10, 5, _C.sageDark);
      _o(-5, 9, 4.5, _C.water);
    });
  }

  void _pots() {
    _r(36, 168, 168, 8, 4, _C.wood);
    void pot(double x, double w, double h, Color c) {
      _poly([
        (x - w / 2, 168 - h),
        (x + w / 2, 168 - h),
        (x + w * .36, 168),
        (x - w * .36, 168),
      ], c);
      _r(x - w / 2 - 2, 168 - h - 4, w + 4, 7, 2.5, c);
    }

    void plant(double x, double base, double h, int pairs) {
      final sway = _wave(1, x / 120) * 2;
      _k.drawPath(
        Path()
          ..moveTo(x, base)
          ..quadraticBezierTo(x, base - h * .5, x + sway, base - h),
        _s(_C.sageDark, 3),
      );
      for (var i = 0; i < pairs; i++) {
        final y = base - h * (i + 1) / (pairs + .4);
        final len = 21.0 - i * 2.5;
        _turned(x, y, -.5 + sway * .02,
            () => _leaf(len, 8, i.isEven ? _C.sage : _C.sageDark));
        _turned(x, y, math.pi + .5 + sway * .02,
            () => _leaf(len, 8, i.isEven ? _C.sageDark : _C.sage));
      }
      if (pairs == 0) {
        _turned(x, base - h, -.7, () => _leaf(12, 5, _C.sage));
        _turned(x, base - h, math.pi + .7, () => _leaf(12, 5, _C.sageDark));
      }
    }

    plant(66, 142, 12, 0);
    pot(66, 30, 24, _C.terraLight);
    plant(114, 140, 42, 2);
    pot(114, 34, 27, _C.mustard);
    plant(170, 138, 80, 4);
    // The grown one blooms.
    final top = Offset(170 + _wave(1, 170 / 120) * 2, 56);
    for (var i = 0; i < 7; i++) {
      _turned(top.dx, top.dy, i * math.pi * 2 / 7 + _wave(1) * .08,
          () => _leaf(16, 6, _C.mustardLight));
    }
    _o(top.dx, top.dy, 6, _C.terra);
    pot(170, 38, 30, _C.terra);
    // Watering can
    _turned(54, 84, .22 + _wave(2) * .05, () {
      _r(-20, -12, 32, 27, 5, _C.water);
      _k.drawArc(const Rect.fromLTWH(-32, -9, 22, 20), math.pi * .5, math.pi,
          false, _s(_C.waterDark, 4));
      _poly([(11, 4), (32, -12), (36, -7), (11, 14)], _C.waterDark);
    });
    for (var i = 0; i < 3; i++) {
      final t = (time.value * 8 + i / 3) % 1;
      _e(92 + i * 5 - t * 2, 92 + t * 26, 3, 5,
          _C.waterDark.withValues(alpha: 1 - t));
    }
  }

  void _campfire() {
    for (final (x, y) in [
      (70.0, 44.0),
      (104.0, 30.0),
      (150.0, 36.0),
      (182.0, 62.0),
      (126.0, 56.0),
    ]) {
      final r = 2.1 + _wave(3, x / 40) * .8;
      _o(x, y, r, dark ? _C.mustardLight : _C.mustard);
    }
    // Tent
    _poly([(152, 84), (200, 160), (110, 160)], _C.sage);
    _poly([(152, 84), (200, 160), (166, 160)], _C.sageDark);
    _poly([(152, 106), (166, 160), (138, 160)], _C.brown);
    _inDisc(() => _r(20, 158, 204, 50, 0, _C.sand));
    _o(99, 150, 38 + _wave(9) * 2.5, _C.mustardLight.withValues(alpha: .45));
    _person(50, 168, 58, _C.terra, _C.brown);
    _person(148, 174, 58, _C.mustard, _C.wood);
    // Fire
    final f = _wave(9) * 2.5, g = _wave(13, .3) * 2;
    void flame(double h, double w, double lean, Color c) => _k.drawPath(
          Path()
            ..moveTo(99 - w, 166)
            ..quadraticBezierTo(99 - w * 1.1, 166 - h * .5, 99 + lean, 166 - h)
            ..quadraticBezierTo(99 + w * 1.3, 166 - h * .42, 99 + w, 166)
            ..close(),
          _f(c),
        );
    flame(46 + f, 17, g, _C.terra);
    flame(31 + g, 11, -g, _C.mustard);
    flame(16 + f, 6, g * .5, _C.cream);
    _turned(99, 168, .22, () => _r(-24, -4, 48, 8, 4, _C.wood));
    _turned(99, 168, -.22, () => _r(-24, -4, 48, 8, 4, _C.brown));
  }

  void _umbrella() {
    final rain = Paint()
      ..color = _C.waterDark
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (final (i, x) in [36.0, 52.0, 70.0, 172.0, 190.0, 206.0].indexed) {
      final y = 60 + ((time.value * 10 + i * .29) % 1) * 90;
      _k.drawLine(Offset(x, y), Offset(x - 2, y + 10), rain);
    }
    _inDisc(() => _r(20, 172, 204, 40, 0, _C.sage));
    _person(98, 178, 82, _C.mustard, _C.brown);
    _person(142, 178, 74, _C.terra, _C.wood);
    // The umbrella leans over the other one.
    _turned(122, 66, .06 + _wave(1) * .02, () {
      _l(0, 0, 0, 84, _C.brown, 4);
      final dome = Path()
        ..moveTo(-62, 24)
        ..arcToPoint(const Offset(62, 24), radius: const Radius.circular(63));
      for (var i = 2; i >= -2; i--) {
        dome.quadraticBezierTo(i * 24.8, 14, i * 24.8 - 12.4, 24);
      }
      _k.drawPath(dome..close(), _f(_C.sageDark));
      _k.drawPath(
        Path()
          ..moveTo(-13, 24)
          ..quadraticBezierTo(-12, -26, 0, -38)
          ..quadraticBezierTo(12, -26, 13, 24)
          ..quadraticBezierTo(0, 12, -13, 24)
          ..close(),
        _f(_C.sage),
      );
      _l(0, -38, 0, -44, _C.brown, 4);
    });
  }

  void _map() {
    _turned(120, 104, -.05, () {
      const folds = [-78.0, -39.0, 0.0, 39.0, 78.0];
      for (var i = 0; i < 4; i++) {
        final a = i.isEven ? 0.0 : 10.0, b = i.isEven ? 10.0 : 0.0;
        _poly([
          (folds[i], -50 + a),
          (folds[i + 1], -50 + b),
          (folds[i + 1], 48 + b),
          (folds[i], 48 + a),
        ], i.isEven ? _C.cream : const Color(0xFFF6EAD3));
      }
      _k.drawPath(
        Path()
          ..moveTo(-78, 22)
          ..quadraticBezierTo(-44, 8, -26, 30)
          ..quadraticBezierTo(-12, 46, -16, 56)
          ..lineTo(-39, 58)
          ..lineTo(-78, 48)
          ..close(),
        _f(_C.water),
      );
      _e(44, -18, 40, 26, _C.sage);
      _e(58, 30, 26, 18, _C.mustardLight);
      // The route is drawn again and again.
      final route = Path()
        ..moveTo(-56, -22)
        ..cubicTo(-20, -46, -14, 14, 12, 12)
        ..cubicTo(32, 10, 24, -20, 48, -22);
      final m = route.computeMetrics().first;
      final shown = m.length * math.min(1, time.value * 3 % 1 * 1.5);
      for (var d = 0.0; d < m.length; d += 11) {
        _k.drawPath(m.extractPath(d, d + 6),
            _s(d < shown ? _C.terra : _C.sand, 3.4));
      }
      _o(-56, -22, 6, _C.brown);
      _o(-56, -22, 2.4, _C.cream);
      _k.save();
      _k.translate(48, -22 - _wave(6).abs() * 4);
      _k.drawPath(
        Path()
          ..moveTo(0, 0)
          ..cubicTo(-18, -20, -14, -38, 0, -38)
          ..cubicTo(14, -38, 18, -20, 0, 0)
          ..close(),
        _f(_C.terra),
      );
      _o(0, -24, 5.5, _C.cream);
      _k.restore();
    });
    _turned(182, 160, -.75, () {
      _r(-28, -4.5, 48, 9, 2, _C.mustard);
      _r(-34, -4.5, 8, 9, 2.5, _C.terra);
      _poly([(20, -4.5), (32, 0), (20, 4.5)], _C.sand);
      _poly([(27.5, -1.7), (32, 0), (27.5, 1.7)], _C.brown);
    });
  }

  void _signpost() {
    _inDisc(() {
      _k.drawPath(
        Path()
          ..moveTo(20, 152)
          ..quadraticBezierTo(90, 130, 224, 150)
          ..lineTo(224, 200)
          ..lineTo(20, 200)
          ..close(),
        _f(_C.sage),
      );
      // Three ways lead on from here.
      for (final (x, bend) in [(50.0, 96.0), (120.0, 122.0), (196.0, 150.0)]) {
        _k.drawPath(
          Path()
            ..moveTo(120, 206)
            ..quadraticBezierTo(bend, 168, x, 146),
          _s(_C.cream, 9),
        );
      }
    });
    _r(115.5, 40, 9, 134, 3, _C.brown);
    _o(120, 40, 7, _C.mustard);
    void arm(double y, bool right, double length, Color c, double phase) {
      _turned(120, y, _wave(1, phase) * .018, () {
        final d = right ? 1.0 : -1.0;
        _poly([
          (-14 * d, -11),
          (length * d, -11),
          ((length + 14) * d, 0),
          (length * d, 11),
          (-14 * d, 11),
        ], c);
        _l(0, -2, length * .72 * d, -2, _C.cream.withValues(alpha: .85), 3);
        _l(0, 4, length * .5 * d, 4, _C.cream.withValues(alpha: .6), 3);
      });
    }

    arm(62, true, 54, _C.terra, 0);
    arm(90, false, 58, _C.sageDark, .3);
    arm(118, true, 44, _C.mustard, .6);
    _cloud(64 + _wave(1) * 4, 54, .9);
  }

  void _lighthouse() {
    _cloud(62 + _wave(1) * 5, 60, .9);
    // The beam sweeps slowly.
    _inDisc(() {
      final open = 12 + _wave(2) * 5;
      _poly([(126, 62), (226, 62 - open - 10), (226, 62 + open)],
          _C.mustardLight.withValues(alpha: .6));
    });
    _poly([(106, 76), (134, 76), (142, 154), (98, 154)], _C.cream);
    _poly([(104.2, 94), (135.8, 94), (137.6, 112), (102.4, 112)], _C.terra);
    _poly([(100.6, 130), (139.6, 130), (141.6, 150), (98.4, 150)], _C.terra);
    _r(100, 71, 40, 6, 2.5, _C.brown);
    _r(109, 53, 22, 19, 3, _C.mustard);
    _o(120, 62, 5, _C.cream);
    _poly([(105, 54), (120, 38), (135, 54)], _C.brown);
    _k.drawPath(
      Path()
        ..moveTo(76, 168)
        ..quadraticBezierTo(82, 148, 104, 150)
        ..quadraticBezierTo(122, 142, 142, 150)
        ..quadraticBezierTo(164, 150, 168, 168)
        ..close(),
      _f(_C.wood),
    );
    _inDisc(() {
      _k.drawPath(_water(160, 1, 0), _f(_C.water));
      _k.drawPath(_water(174, -1, .3), _f(_C.waterDark));
    });
  }

  @override
  bool shouldRepaint(OnboardingArtPainter old) =>
      old.art != art || old.disc != disc || old.dark != dark || old.time != time;
}
