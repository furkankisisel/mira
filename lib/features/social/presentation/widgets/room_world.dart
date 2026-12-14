import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/room_model.dart';

enum _Plant { pine, palm, cactus, snowPine, lavender }

/// The place a room plays in. It follows from the room's emoji, so every
/// member sees the same one and nothing new has to be stored.
enum RoomWorld {
  forest(
    skyTop: Color(0xFFA9CFD4),
    skyBottom: Color(0xFFEAF1E4),
    ridge: Color(0xFFB5CDBE),
    mountain: Color(0xFF86A98E),
    mountainShade: Color(0xFF739880),
    ground: Color(0xFF5F8569),
    accent: Color(0xFFD9785F),
    plant: _Plant.pine,
  ),
  coast(
    skyTop: Color(0xFFA4CFE0),
    skyBottom: Color(0xFFF6EBD5),
    ridge: Color(0xFF8DBBC6),
    mountain: Color(0xFFDCC59C),
    mountainShade: Color(0xFFCBB184),
    ground: Color(0xFFC2A873),
    accent: Color(0xFFE0705C),
    plant: _Plant.palm,
  ),
  canyon(
    skyTop: Color(0xFFF0CDA6),
    skyBottom: Color(0xFFFAEBD3),
    ridge: Color(0xFFE5B58F),
    mountain: Color(0xFFCF8E6A),
    mountainShade: Color(0xFFBB7A58),
    ground: Color(0xFFA7694B),
    accent: Color(0xFF4E7F7C),
    plant: _Plant.cactus,
  ),
  snow(
    skyTop: Color(0xFFB0C6DC),
    skyBottom: Color(0xFFEFF3F5),
    ridge: Color(0xFFC6D3DE),
    mountain: Color(0xFFA3B7CA),
    mountainShade: Color(0xFF8FA5BA),
    ground: Color(0xFFDDE6EC),
    accent: Color(0xFFD06A62),
    plant: _Plant.snowPine,
  ),
  heath(
    skyTop: Color(0xFFB9AFCF),
    skyBottom: Color(0xFFF6D9C8),
    ridge: Color(0xFFB5A3C2),
    mountain: Color(0xFF917FA6),
    mountainShade: Color(0xFF7E6C95),
    ground: Color(0xFF6C6A82),
    accent: Color(0xFFE3A24F),
    plant: _Plant.lavender,
  );

  const RoomWorld({
    required this.skyTop,
    required this.skyBottom,
    required this.ridge,
    required this.mountain,
    required this.mountainShade,
    required this.ground,
    required this.accent,
    required this.plant,
  });

  final Color skyTop, skyBottom, ridge, mountain, mountainShade, ground, accent;
  // ignore: library_private_types_in_public_api
  final _Plant plant;

  static RoomWorld forEmoji(String? emoji) {
    const known = {
      '🏠': forest, '🏃': forest, '🎯': heath, '📚': heath, //
      '🧘': coast, '🎨': coast, '💡': coast, '🌟': snow, //
      '🏆': snow, '🚀': snow, '🔥': canyon, '💪': canyon,
    };
    final world = known[emoji];
    if (world != null) return world;
    final sum = (emoji ?? '').runes.fold(0, (a, b) => a + b);
    return values[sum % values.length];
  }

  static RoomWorld of(Room room) => forEmoji(room.emoji);

  String title(bool isTr) => switch (this) {
        RoomWorld.forest => isTr ? 'Orman zirvesi' : 'Forest peak',
        RoomWorld.coast => isTr ? 'Sahil tepesi' : 'Coast hill',
        RoomWorld.canyon => isTr ? 'Kızıl kanyon' : 'Red canyon',
        RoomWorld.snow => isTr ? 'Karlı zirve' : 'Snowy summit',
        RoomWorld.heath => isTr ? 'Mor yayla' : 'Purple heath',
      };
}

/// The trail from the camp at the bottom left to the flag on the summit.
class RoomTrail {
  RoomTrail(this.size) {
    final pts = [
      for (final (x, y) in _points) Offset(x * size.width, y * size.height),
    ];
    path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final p0 = pts[math.max(0, i - 1)];
      final p1 = pts[i];
      final p2 = pts[i + 1];
      final p3 = pts[math.min(pts.length - 1, i + 2)];
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
  }

  static const _points = [
    (.06, .9),
    (.24, .88),
    (.42, .885),
    (.6, .82),
    (.78, .74),
    (.7, .64),
    (.56, .56),
    (.6, .46),
    (.7, .39),
    (.715, .3),
    (.695, .235),
  ];

  final Size size;
  late final Path path;
  late final _metric = path.computeMetrics().first;
  double get length => _metric.length;

  Offset at(double distance) =>
      _metric.getTangentForOffset(distance.clamp(0, length))!.position;
}

class RoomWorldPainter extends CustomPainter {
  RoomWorldPainter({
    required this.world,
    required this.flag,
    required this.isDark,
    this.wind,
  }) : super(repaint: wind);

  final RoomWorld world;

  /// How far up its pole the flag is, 0..1.
  final double flag;
  final bool isDark;
  final Animation<double>? wind;

  Color _c(Color c) =>
      isDark ? Color.lerp(c, const Color(0xFF1A2230), .5)! : c;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final t = wind?.value ?? 0;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_c(world.skyTop), _c(world.skyBottom)],
        ).createShader(rect),
    );
    canvas.drawCircle(
      Offset(w * .16, h * .24),
      h * .085,
      Paint()..color = _c(const Color(0xFFFBEBC3)),
    );
    final cloud = Paint()
      ..color = Colors.white.withValues(alpha: isDark ? .13 : .6);
    final sway = math.sin(t * 2 * math.pi) * w * .02;
    _cloud(canvas, Offset(w * .36 + sway, h * .17), h * .0042, cloud);
    _cloud(canvas, Offset(w * .9 - sway, h * .3), h * .0032, cloud);

    // Distant ridge
    final ridge = Path()..moveTo(0, h);
    for (var x = 0.0; x <= w + 8; x += 4) {
      final f = x / w;
      ridge.lineTo(
          x, h * (.62 + math.sin(f * 7 + 1) * .05 + math.sin(f * 15) * .018));
    }
    canvas.drawPath(
      ridge
        ..lineTo(w + 8, h)
        ..close(),
      Paint()..color = _c(world.ridge),
    );

    // Mountain with a shaded side
    final peak = Offset(w * .665, h * .22);
    canvas.drawPath(
      Path()
        ..moveTo(w * .2, h)
        ..lineTo(w * .41, h * .66)
        ..lineTo(w * .49, h * .56)
        ..lineTo(w * .58, h * .33)
        ..lineTo(peak.dx - w * .022, peak.dy)
        ..lineTo(peak.dx + w * .035, peak.dy)
        ..lineTo(w * .755, h * .42)
        ..lineTo(w * .82, h * .5)
        ..lineTo(w * .92, h * .74)
        ..lineTo(w * 1.02, h)
        ..close(),
      Paint()
        ..color = _c(world.mountain)
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      Path()
        ..moveTo(peak.dx + w * .035, peak.dy)
        ..lineTo(w * .755, h * .42)
        ..lineTo(w * .82, h * .5)
        ..lineTo(w * .92, h * .74)
        ..lineTo(w * 1.02, h)
        ..lineTo(w * .86, h)
        ..lineTo(w * .8, h * .7)
        ..lineTo(w * .74, h * .56)
        ..lineTo(w * .72, h * .4)
        ..close(),
      Paint()..color = _c(world.mountainShade),
    );

    // Ground
    final ground = Path()..moveTo(0, h);
    for (var x = 0.0; x <= w + 8; x += 4) {
      ground.lineTo(x, h * (.835 + math.sin(x / w * 5 + 2.2) * .022));
    }
    canvas.drawPath(
      ground
        ..lineTo(w + 8, h)
        ..close(),
      Paint()..color = _c(world.ground),
    );

    _trail(canvas, size);
    _flag(canvas, peak - Offset(w * .012, 0), h, t);

    for (final (x, y, s) in const [
      (.05, .83, .9),
      (.125, .85, .65),
      (.93, .87, 1.0),
      (.985, .85, .75),
      (.3, .815, .6),
    ]) {
      _plant(canvas, Offset(w * x, h * y), h * .2 * s);
    }
  }

  void _trail(Canvas canvas, Size size) {
    final trail = RoomTrail(size);
    final dash = size.height * .024;
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: isDark ? .42 : .85)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1.8, size.height * .0125);
    final metric = trail.path.computeMetrics().first;
    for (var d = 0.0; d < metric.length; d += dash * 2.3) {
      canvas.drawPath(metric.extractPath(d, d + dash), paint);
    }
  }

  void _flag(Canvas canvas, Offset peak, double h, double t) {
    final pole = h * .165;
    final top = peak - Offset(0, pole);
    canvas.drawLine(
      peak,
      top,
      Paint()
        ..color = _c(const Color(0xFF5B4B3F))
        ..strokeWidth = math.max(1.6, h * .011)
        ..strokeCap = StrokeCap.round,
    );
    final fh = h * .07, fw = -h * .12; // flies to the left, off the trail
    final y = peak.dy - fh - (pole - fh) * flag.clamp(0.0, 1.0);
    final wave = math.sin(t * 20 * 2 * math.pi) * fh * .16;
    canvas.drawPath(
      Path()
        ..moveTo(peak.dx, y)
        ..quadraticBezierTo(peak.dx + fw * .5, y - fh * .18 + wave,
            peak.dx + fw, y + fh * .12 - wave)
        ..lineTo(peak.dx + fw * .8, y + fh * .55)
        ..lineTo(peak.dx + fw, y + fh * .95 - wave)
        ..quadraticBezierTo(
            peak.dx + fw * .5, y + fh * .8 + wave, peak.dx, y + fh)
        ..close(),
      Paint()..color = world.accent,
    );
  }

  void _cloud(Canvas canvas, Offset c, double s, Paint paint) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(s * 2.2);
    canvas.drawPath(
      Path()
        ..addRRect(RRect.fromRectAndRadius(
            const Rect.fromLTWH(-13, 0, 26, 6.5), const Radius.circular(3.5)))
        ..addOval(const Rect.fromLTWH(-8, -4.5, 10.5, 10))
        ..addOval(const Rect.fromLTWH(-.5, -2.5, 8, 8)),
      paint,
    );
    canvas.restore();
  }

  /// [base] is where the plant touches the ground.
  void _plant(Canvas canvas, Offset base, double s) {
    final trunk = Paint()
      ..color = _c(const Color(0xFF7A6250))
      ..strokeWidth = s * .09
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    Path tier(double top, double bottom, double half) => Path()
      ..moveTo(base.dx, base.dy - s * top)
      ..lineTo(base.dx + s * half, base.dy - s * bottom)
      ..lineTo(base.dx - s * half, base.dy - s * bottom)
      ..close();

    switch (world.plant) {
      case _Plant.pine:
      case _Plant.snowPine:
        final snow = world.plant == _Plant.snowPine;
        canvas.drawLine(base, base - Offset(0, s * .25), trunk);
        final green =
            Paint()..color = _c(Color(snow ? 0xFF6F8C8E : 0xFF446B54));
        canvas
          ..drawPath(tier(.72, .18, .27), green)
          ..drawPath(tier(1, .48, .2), green);
        if (snow) {
          canvas.drawPath(
              tier(1, .78, .085), Paint()..color = _c(Colors.white));
        }
      case _Plant.palm:
        final top = base + Offset(s * .12, -s * .78);
        canvas.drawPath(
          Path()
            ..moveTo(base.dx, base.dy)
            ..quadraticBezierTo(
                base.dx + s * .02, base.dy - s * .45, top.dx, top.dy),
          trunk,
        );
        final leaf = Paint()..color = _c(const Color(0xFF5E8E6C));
        for (final a in const [-2.9, -2.3, -1.4, -.6, .05]) {
          canvas.save();
          canvas.translate(top.dx, top.dy);
          canvas.rotate(a);
          canvas.drawPath(
            Path()
              ..quadraticBezierTo(s * .2, -s * .12, s * .42, s * .05)
              ..quadraticBezierTo(s * .2, s * .06, 0, 0),
            leaf,
          );
          canvas.restore();
        }
      case _Plant.cactus:
        final green = Paint()
          ..color = _c(const Color(0xFF5F8468))
          ..strokeWidth = s * .17
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke;
        canvas.drawLine(base, base - Offset(0, s * .72), green);
        green.strokeWidth = s * .12;
        canvas.drawPath(
          Path()
            ..moveTo(base.dx, base.dy - s * .28)
            ..relativeLineTo(-s * .22, 0)
            ..relativeLineTo(0, -s * .2)
            ..moveTo(base.dx, base.dy - s * .4)
            ..relativeLineTo(s * .22, 0)
            ..relativeLineTo(0, -s * .16),
          green,
        );
      case _Plant.lavender:
        final stem = Paint()
          ..color = _c(const Color(0xFF7C8A72))
          ..strokeWidth = s * .05
          ..strokeCap = StrokeCap.round;
        final bloom = Paint()..color = _c(const Color(0xFFC39BD0));
        for (final (dx, len) in const [(-.2, .55), (0, .75), (.2, .6)]) {
          final tip = base + Offset(s * dx * 1.3, -s * len);
          canvas.drawLine(base + Offset(s * dx * .5, 0), tip, stem);
          for (var i = 0; i < 3; i++) {
            canvas.drawCircle(
                tip + Offset(0, s * .09 * i), s * (.05 + .012 * i), bloom);
          }
        }
    }
  }

  @override
  bool shouldRepaint(RoomWorldPainter old) =>
      old.world != world ||
      old.flag != flag ||
      old.isDark != isDark ||
      old.wind != wind;
}
