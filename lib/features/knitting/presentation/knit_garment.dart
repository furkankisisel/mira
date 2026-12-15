import 'dart:math' as math;
import 'dart:ui' show PointMode;
import '../../rhythm/presentation/widgets/sky_painter.dart';
import '../../../design_system/nature/biome.dart';

import 'package:flutter/material.dart';

import '../../../design_system/nature/nature.dart';
import '../../mood/presentation/mood_tone.dart';
import '../knitting_model.dart';
import 'knit_motif.dart';

/// A yarn with the colours of its patterns and of its edge.
class KnitYarn {
  const KnitYarn(this.tr, this.en, this.main, this.pattern, this.edge);
  final String tr;
  final String en;
  final Color main;
  final Color pattern;
  final Color edge;

  static const all = [
    KnitYarn('Kiremit', 'Brick', Color(0xFFC8775A), Color(0xFFF8EAD6),
        Color(0xFF5E8577)),
    KnitYarn(
        'Çam', 'Pine', Color(0xFF66886A), Color(0xFFF3E9D2), Color(0xFFDD9B78)),
    KnitYarn('Hardal', 'Mustard', Color(0xFFD9AC50), Color(0xFFFCF4E2),
        Color(0xFF5F7F93)),
    KnitYarn(
        'Göl', 'Lake', Color(0xFF5D8A9C), Color(0xFFEDF2EA), Color(0xFFE3A77B)),
    KnitYarn('Vişne', 'Cherry', Color(0xFFAC5A64), Color(0xFFF5E6D6),
        Color(0xFFE4B968)),
    KnitYarn('Lavanta', 'Lavender', Color(0xFF9788B8), Color(0xFFF4EDF4),
        Color(0xFFE8C27D)),
    KnitYarn('Yulaf', 'Oat', Color(0xFFDBC9A8), Color(0xFF8A6650),
        Color(0xFFAC5A64)),
    KnitYarn('Gece', 'Night', Color(0xFF4F5B7C), Color(0xFFEBE1CA),
        Color(0xFFDD9B78)),
  ];

  static KnitYarn at(int i) => all[i % all.length];
}

/// The outline of a garment in a box of 100 by 100.
class _Shape {
  _Shape(this.outline, this.top, this.bottom,
      {this.ribs = const [], this.seams});
  final Path outline;
  final double top;
  final double bottom;

  /// Where the fabric is ribbed.
  final List<Rect> ribs;
  final Path? seams;

  static final _cache = <GarmentKind, _Shape>{};
  static _Shape of(GarmentKind kind) => _cache[kind] ??= switch (kind) {
        GarmentKind.sweater => _sweater(),
        GarmentKind.beanie => _beanie(),
        GarmentKind.scarf => _scarf(),
        GarmentKind.mittens => _mittens(),
        GarmentKind.socks => _socks(),
      };

  static Path _mirrored(Path path) => path.transform((Matrix4.identity()
        ..translateByDouble(100, 0, 0, 1)
        ..scaleByDouble(-1, 1, 1, 1))
      .storage);

  static _Shape _sweater() {
    final seam = Path()
      ..moveTo(31, 13)
      ..quadraticBezierTo(27, 28, 29, 44);
    return _Shape(
      Path()
        ..moveTo(40, 9)
        ..cubicTo(34, 11, 28, 12, 24, 16)
        ..cubicTo(14, 27, 8, 50, 4, 71)
        ..quadraticBezierTo(4, 75, 8, 76)
        ..lineTo(16, 78)
        ..quadraticBezierTo(20, 78, 21, 74)
        ..cubicTo(23, 63, 26, 52, 29, 44)
        ..cubicTo(30, 60, 29, 76, 28, 89)
        ..quadraticBezierTo(28, 93, 32, 93)
        ..lineTo(68, 93)
        ..quadraticBezierTo(72, 93, 72, 89)
        ..cubicTo(71, 76, 70, 60, 71, 44)
        ..cubicTo(74, 52, 77, 63, 79, 74)
        ..quadraticBezierTo(80, 78, 84, 78)
        ..lineTo(92, 76)
        ..quadraticBezierTo(96, 75, 96, 71)
        ..cubicTo(92, 50, 86, 27, 76, 16)
        ..cubicTo(72, 12, 66, 11, 60, 9)
        ..quadraticBezierTo(50, 22, 40, 9)
        ..close(),
      9,
      93,
      ribs: const [
        Rect.fromLTRB(26, 85, 74, 94),
        Rect.fromLTRB(2, 70, 23, 80),
        Rect.fromLTRB(77, 70, 98, 80),
      ],
      seams: seam..addPath(_mirrored(seam), Offset.zero),
    );
  }

  static _Shape _beanie() => _Shape(
        Path()
          ..moveTo(17, 72)
          ..cubicTo(15, 40, 32, 22, 50, 22)
          ..cubicTo(68, 22, 85, 40, 83, 72)
          ..quadraticBezierTo(88, 73, 88, 78)
          ..lineTo(87, 86)
          ..quadraticBezierTo(86, 91, 81, 91)
          ..lineTo(19, 91)
          ..quadraticBezierTo(14, 91, 13, 86)
          ..lineTo(12, 78)
          ..quadraticBezierTo(12, 73, 17, 72)
          ..close(),
        22,
        91,
        ribs: const [Rect.fromLTRB(10, 73, 90, 92)],
        seams: Path()
          ..moveTo(15, 73)
          ..quadraticBezierTo(50, 77, 85, 73),
      );

  static _Shape _scarf() => _Shape(
        Path.combine(
          PathOperation.union,
          Path()
            ..moveTo(30, 88)
            ..lineTo(28, 34)
            ..cubicTo(26, 4, 74, 4, 72, 34)
            ..lineTo(70, 72)
            ..lineTo(50, 72)
            ..lineTo(51, 36)
            ..cubicTo(51, 30, 49, 30, 49, 36)
            ..lineTo(50, 88)
            ..close(),
          Path(),
        ),
        11,
        88,
        seams: Path()
          ..moveTo(31, 27)
          ..quadraticBezierTo(50, 14, 69, 27),
      );

  static _Shape _mittens() {
    final left = Path()
      ..moveTo(10, 88)
      ..lineTo(9, 40)
      ..cubicTo(9, 12, 37, 12, 37, 38)
      ..lineTo(37, 44)
      ..cubicTo(38, 36, 48, 35, 47, 45)
      ..cubicTo(46, 56, 41, 60, 37, 66)
      ..lineTo(37, 88)
      ..quadraticBezierTo(37, 91, 34, 91)
      ..lineTo(13, 91)
      ..quadraticBezierTo(10, 91, 10, 88)
      ..close();
    final seam = Path()
      ..moveTo(37, 44)
      ..lineTo(37, 66);
    return _Shape(
      Path()
        ..addPath(left, Offset.zero)
        ..addPath(_mirrored(left), Offset.zero),
      18,
      91,
      ribs: const [
        Rect.fromLTRB(8, 78, 39, 92),
        Rect.fromLTRB(61, 78, 92, 92),
      ],
      seams: seam..addPath(_mirrored(seam), Offset.zero),
    );
  }

  static _Shape _socks() {
    Path sock(double x) => Path()
      ..moveTo(x, 12)
      ..lineTo(x + 20, 12)
      ..lineTo(x + 21, 56)
      ..cubicTo(x + 26, 64, x + 44, 66, x + 44, 78)
      ..cubicTo(x + 44, 89, x + 32, 89, x + 24, 88)
      ..cubicTo(x + 8, 87, x - 3, 80, x - 1, 60)
      ..close();
    return _Shape(
      Path()
        ..addPath(sock(5), Offset.zero)
        ..addPath(sock(53), Offset.zero),
      12,
      89,
      ribs: const [
        Rect.fromLTRB(3, 11, 28, 22),
        Rect.fromLTRB(51, 11, 76, 22),
      ],
    );
  }

  /// The left and right end of the fabric at [y].
  (double, double) span(double y) {
    var low = 100.0, high = 0.0;
    for (var x = 0.5; x < 100; x += 1) {
      if (outline.contains(Offset(x, y))) {
        low = math.min(low, x);
        high = math.max(high, x);
      }
    }
    return high > low ? (low, high) : (40, 60);
  }
}

/// The yarn and pattern of one row of the fabric.
class _Look {
  _Look(this.base, this.pattern)
      : strong = _contrast(base),
        middle = Color.lerp(base, _contrast(base), .68)!;
  final Color base;
  final Color strong;
  final Color middle;
  final KnitPattern pattern;

  static Color _contrast(Color base) => base.computeLuminance() > .36
      ? Color.lerp(base, const Color(0xFF2F2A38), .66)!
      : Color.lerp(base, const Color(0xFFFFF6E6), .82)!;

  /// Patterns are knitted in bands of this many rows: a thin line of dots,
  /// then one motif across the fabric.
  static const band = 11;

  /// The colour of stitch [c] in row [r].
  Color at(int r, int c) {
    final line = r % band;
    final shift = (r ~/ band).isOdd ? 4 : 0;
    final x = (c + shift) % 9;
    if (line == 0) return x % 3 == 1 ? middle : base;
    // The motif sits in the middle of the nine rows above the dots.
    final top = 1 + (9 - pattern.height + 1) ~/ 2;
    final y = pattern.height - 1 - (line - top);
    final mx = x - (9 - pattern.width) ~/ 2;
    if (y < 0 || y >= pattern.height || mx < 0 || mx >= pattern.width) {
      return base;
    }
    return switch (pattern.at(mx, y)) {
      'a' => strong,
      'b' => middle,
      _ => base,
    };
  }
}

/// [pattern] on a round piece of fabric in [yarn], to show what is knitted.
void paintPatternSwatch(
    Canvas canvas, Rect box, KnitPattern pattern, Color yarn) {
  final look = _Look(yarn, pattern);
  final cell = box.shortestSide / 10;
  canvas
    ..save()
    ..clipPath(Path()..addOval(box))
    ..drawRect(box, Paint()..color = yarn);
  final left = box.center.dx - pattern.width * cell / 2;
  final top = box.center.dy - pattern.height * cell / 2;
  for (var y = 0; y < pattern.height; y++) {
    for (var x = 0; x < pattern.width; x++) {
      final color = switch (pattern.at(x, y)) {
        'a' => look.strong,
        'b' => look.middle,
        _ => null,
      };
      if (color == null) continue;
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(left + x * cell, top + y * cell, cell, cell)
                  .deflate(cell * .08),
              Radius.circular(cell * .35)),
          Paint()..color = color);
    }
  }
  canvas.restore();
}

const _cols = 54;
const _cell = 100 / _cols;
const _rowHeight = _cell * .84;

int _rowsOf(_Shape shape) => ((shape.bottom - shape.top) / _rowHeight).ceil();

/// The colour of yarn that was knitted at [tone]; before any mood, the yarn of
/// the piece.
Color yarnOf(KnitPiece piece, double? tone) =>
    tone == null ? KnitYarn.at(piece.yarn).main : MoodTone.color(tone);

/// One look for every row of the fabric, from the bottom up. The colour of a
/// row is the mood of when it was knitted. A motif that was begun is knitted
/// to its end: a new pattern starts with the next band.
List<_Look> _looksOf(KnitPiece piece, int total) {
  final fallback = KnitPattern.builtIn[piece.motif]!;
  KnitRun? runAt(int r) {
    final stitch = (r + .5) * piece.size / total;
    var sum = 0;
    for (final run in piece.runs) {
      sum += run.stitches;
      if (sum > stitch) return run;
    }
    return piece.runs.lastOrNull;
  }

  KnitPattern patternOf(KnitRun? run) => switch (run?.emoji) {
        final emoji? => EmojiPatterns.of(emoji) ?? fallback,
        null => fallback,
      };

  final looks = <_Look>[];
  final cache = <(Color, KnitPattern), _Look>{};
  for (var r = 0; r < total; r++) {
    final pattern = patternOf(runAt(r - r % _Look.band));
    final base = yarnOf(piece, runAt(r)?.tone);
    looks.add(cache[(base, pattern)] ??= _Look(base, pattern));
  }
  return looks;
}

/// Draws [piece] into [box], knitted from the bottom up to [progress].
void paintKnit(Canvas canvas, Rect box, KnitPiece piece,
    {required double progress, required Color ghost}) {
  final shape = _Shape.of(piece.kind);
  final total = _rowsOf(shape);
  final looks = _looksOf(piece, total);
  final filled = total * progress.clamp(0.0, 1.0);
  final side = box.shortestSide;

  canvas
    ..save()
    ..translate(box.center.dx - side / 2, box.center.dy - side / 2)
    ..scale(side / 100);

  if (progress < 1) {
    canvas
      ..drawPath(shape.outline, Paint()..color = ghost.withValues(alpha: .07))
      ..drawPath(
          shape.outline,
          Paint()
            ..color = ghost.withValues(alpha: .2)
            ..style = PaintingStyle.stroke
            ..strokeWidth = .8);
  }

  // What is only there once the last stitch is done.
  final done = ((progress - .97) / .03).clamp(0.0, 1.0);
  if (piece.kind == GarmentKind.beanie && done > 0) {
    _pompom(canvas, const Offset(50, 17), 12 * done, looks.last.strong);
  }
  if (piece.kind == GarmentKind.scarf && done > 0) {
    final fringe = Paint()
      ..color = Color.lerp(looks.last.base, Colors.black, .1)!
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 5; i++) {
      final x = 32.0 + i * 4;
      canvas
        ..drawLine(Offset(x, 87), Offset(x - .4, 87 + 8 * done), fringe)
        ..drawLine(Offset(x + 20, 71), Offset(x + 20.4, 71 + 8 * done), fringe);
    }
  }

  canvas
    ..save()
    ..clipPath(shape.outline);
  final legs = <int, List<Offset>>{};
  for (var r = 0; r < filled.ceil(); r++) {
    final look = looks[math.min(r, looks.length - 1)];
    final y = shape.bottom - (r + 1) * _rowHeight;
    final upTo = math.min(1.0, filled - r);
    final (from, to) = upTo < 1 ? shape.span(y + _rowHeight / 2) : (0.0, 100.0);
    final end = from + (to - from) * upTo;
    canvas.drawRect(Rect.fromLTRB(0, y - .1, end, y + _rowHeight + .1),
        Paint()..color = Color.lerp(look.base, Colors.black, .24)!);
    for (var c = 0; c < _cols; c++) {
      final x = c * _cell;
      if (x + _cell / 2 > end) break;
      final color = look.at(r, c - _cols ~/ 2 + 400);
      // The two legs of a stitch catch the light differently.
      (legs[color.toARGB32()] ??= [])
        ..add(Offset(x + _cell * .2, y))
        ..add(Offset(x + _cell * .43, y + _rowHeight * .95));
      (legs[Color.lerp(color, Colors.black, .07)!.toARGB32()] ??= [])
        ..add(Offset(x + _cell * .8, y))
        ..add(Offset(x + _cell * .57, y + _rowHeight * .95));
    }
  }
  for (final MapEntry(key: color, value: points) in legs.entries) {
    canvas.drawPoints(
        PointMode.lines,
        points,
        Paint()
          ..color = Color(color)
          ..strokeWidth = _cell * .4
          ..strokeCap = StrokeCap.round);
  }

  canvas.clipRect(Rect.fromLTRB(
      0, shape.bottom - filled.floor() * _rowHeight, 100, shape.bottom + 1));
  final shade = Paint()
    ..color = Colors.black.withValues(alpha: .13)
    ..strokeWidth = 1;
  for (final rib in shape.ribs) {
    for (var x = rib.left; x < rib.right; x += _cell) {
      canvas.drawLine(Offset(x, rib.top), Offset(x, rib.bottom), shade);
    }
  }
  if (shape.seams case final seams?) {
    canvas.drawPath(
        seams,
        Paint()
          ..color = Colors.black.withValues(alpha: .2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..strokeCap = StrokeCap.round);
  }
  canvas.restore();

  if (piece.kind == GarmentKind.sweater && done > 0) {
    canvas.drawPath(
        Path()
          ..moveTo(40, 9)
          ..quadraticBezierTo(50, 22, 60, 9),
        Paint()
          ..color = looks.last.strong.withValues(alpha: done)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round);
  }
  canvas.restore();
}

void _pompom(Canvas canvas, Offset at, double radius, Color color) {
  final thread = Paint()
    ..strokeWidth = 1.5
    ..strokeCap = StrokeCap.round;
  canvas.drawCircle(
      at, radius * .8, Paint()..color = Color.lerp(color, Colors.black, .2)!);
  // Short threads from the rim to the middle, each ring over the last.
  for (final (ring, (count, far, shade)) in const [
    (34, 1.0, .16),
    (26, .78, .09),
    (18, .55, .03),
    (9, .3, .0),
  ].indexed) {
    for (var i = 0; i < count; i++) {
      final way = Offset.fromDirection((i + ring * .5) * 2 * math.pi / count);
      // A little uneven, as if cut by hand.
      final end = radius * far * (.92 + .08 * math.sin(i * 5.3 + ring));
      thread.color =
          Color.lerp(color, Colors.black, shade + (i.isOdd ? .06 : 0))!;
      canvas.drawLine(at + way * end * .55, at + way * end, thread);
    }
  }
}

/// The needles at the last stitch, and the yarn that runs to [ball].
void paintNeedles(Canvas canvas, Rect box, KnitPiece piece,
    {required double progress,
    required double time,
    required Offset ball,
    required Color yarn}) {
  final shape = _Shape.of(piece.kind);
  final total = _rowsOf(shape);
  final filled = math.min(total * progress.clamp(0.0, 1.0), total - .001);
  final y = shape.bottom - filled.floor() * _rowHeight;
  final (from, to) = shape.span(math.min(y, shape.bottom - 1.2));
  final x = from + (to - from) * (filled - filled.floor());
  final side = box.shortestSide, scale = side / 100;
  final origin = box.center - Offset(side / 2, side / 2);
  Offset at(double x, double y) => origin + Offset(x, y) * scale;
  final sway = math.sin(time * 2 * math.pi * 2);

  // The thread runs off to the side and hangs down to its ball.
  final start = at(x, y - 1);
  final way = ball - start;
  final sag = (34 - way.dy * .3).clamp(4.0, 34.0) + sway * 2;
  canvas.drawPath(
      Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(start.dx + way.dx * .55, start.dy + sag,
            ball.dx + way.dx * .06, start.dy + way.dy * .35, ball.dx, ball.dy),
      Paint()
        ..color = yarn
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.6, 1.3 * scale)
        ..strokeCap = StrokeCap.round);

  void needle(Offset tip, Offset end) {
    final way = (tip - end) / (tip - end).distance;
    final wide = 2.5 * scale;
    canvas
      ..drawLine(
          end,
          tip - way * wide * 1.6,
          Paint()
            ..color = const Color(0xFFC9A06B)
            ..strokeWidth = wide
            ..strokeCap = StrokeCap.round)
      ..drawLine(
          tip - way * wide * 2,
          tip,
          Paint()
            ..color = const Color(0xFFE6CFA6)
            ..strokeWidth = wide * .55
            ..strokeCap = StrokeCap.round)
      ..drawCircle(end, wide * 1.15, Paint()..color = const Color(0xFF9A6B45));
  }

  needle(at(math.min(98, to + 7), y - 2), at(math.max(-6, from - 12), y - .4));
  final tilt = -.72 + sway * .05;
  needle(at(x - 4, y + 2),
      at(x - 4, y + 2) + Offset(math.cos(tilt), math.sin(tilt)) * 34 * scale);
}

void paintYarnBall(Canvas canvas, Offset at, double radius, Color color,
    [double turn = 0]) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..drawCircle(Offset.zero, radius, Paint()..color = color)
    ..clipPath(
        Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: radius)))
    ..rotate(turn);
  final line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(1, radius * .09);
  for (final (i, (angle, shade)) in const [
    (.5, .16),
    (-.8, .1),
    (1.7, .2),
  ].indexed) {
    line.color = Color.lerp(color, Colors.black, shade)!;
    canvas
      ..save()
      ..rotate(angle);
    for (var k = -2; k <= 2; k++) {
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(k * radius * .22, i * radius * .1),
              width: radius * .9,
              height: radius * 2.3),
          line);
    }
    canvas.restore();
  }
  canvas.restore();
}

/// A wicker basket with balls of yarn looking out of it.
void paintBasket(Canvas canvas, Rect box, {required bool dark}) {
  final wicker = dark ? const Color(0xFF9A7850) : const Color(0xFFC79D68);
  final shade = Color.lerp(wicker, Colors.black, .2)!;
  final r = box.height * .3;
  final rim = box.top + box.height * .38;
  canvas.drawPath(
      Path()
        ..moveTo(box.left + box.width * .1, rim)
        ..cubicTo(
            box.left + box.width * .12,
            box.top - box.height * .55,
            box.right - box.width * .12,
            box.top - box.height * .55,
            box.right - box.width * .1,
            rim),
      Paint()
        ..color = shade
        ..style = PaintingStyle.stroke
        ..strokeWidth = box.height * .07);
  for (final (x, y, i) in const [(.26, .0, 2), (.74, .02, 3), (.5, -.1, 4)]) {
    paintYarnBall(
        canvas,
        Offset(box.left + box.width * x, rim + box.height * y),
        r,
        KnitYarn.all[i].main,
        i * .8);
  }
  final body = Path()
    ..moveTo(box.left, rim)
    ..lineTo(box.right, rim)
    ..lineTo(box.right - box.width * .1, box.bottom - 6)
    ..quadraticBezierTo(box.right - box.width * .11, box.bottom,
        box.right - box.width * .18, box.bottom)
    ..lineTo(box.left + box.width * .18, box.bottom)
    ..quadraticBezierTo(box.left + box.width * .11, box.bottom,
        box.left + box.width * .1, box.bottom - 6)
    ..close();
  canvas
    ..drawPath(body, Paint()..color = shade)
    ..save()
    ..clipPath(body);
  const rows = 5;
  final high = (box.bottom - rim) / rows, wide = box.width / 9;
  for (var row = 0; row < rows; row++) {
    for (var i = -1; i < 10; i++) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(box.left + (i + (row.isOdd ? .5 : 0)) * wide + 1,
                  rim + row * high + 1, wide - 2, high - 2),
              Radius.circular(high / 2)),
          Paint()..color = wicker);
    }
  }
  canvas
    ..restore()
    ..drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTRB(box.left - 4, rim - box.height * .06, box.right + 4,
                rim + box.height * .08),
            Radius.circular(box.height)),
        Paint()..color = Color.lerp(wicker, Colors.white, dark ? .08 : .22)!);
}

/// A garment on its own.
class KnitGarment extends StatelessWidget {
  const KnitGarment(this.piece, {super.key, required this.size});
  final KnitPiece piece;
  final double size;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: CustomPaint(
          size: Size.square(size),
          painter: _GarmentPainter(
              piece, piece.progress, null, NaturePalette(context).ink),
        ),
      );
}

class _GarmentPainter extends CustomPainter {
  _GarmentPainter(this.piece, this.progress, this.box, this.ghost)
      : super(repaint: EmojiPatterns.ready);
  final KnitPiece piece;
  final double progress;

  /// Where it is drawn; null for everywhere.
  final Rect? box;
  final Color ghost;

  @override
  void paint(Canvas canvas, Size size) =>
      paintKnit(canvas, box ?? Offset.zero & size, piece,
          progress: progress, ghost: ghost);

  @override
  bool shouldRepaint(_GarmentPainter old) =>
      old.piece != piece ||
      old.progress != progress ||
      old.box != box ||
      old.ghost != ghost;
}

/// The place where the knitting happens.
class KnitScene extends StatelessWidget {
  const KnitScene({
    super.key,
    required this.piece,
    required this.progress,
    required this.ground,
    required this.garment,
    this.basket,
    this.yarn,
    required this.child,
  });
  final KnitPiece piece;

  /// The colour on the ball: what is knitted next.
  final Color? yarn;
  final double progress;

  /// The height of the ground.
  final double ground;

  /// Where the garment hangs.
  final Rect Function(Size size) garment;
  final Rect Function(Size size)? basket;
  final Widget child;

  /// Knitting happens in the golden hour, or late at night, in the place of
  /// the theme.
  static double hour(bool dark) => dark ? 22 : 17.6;

  static SkyTone tone(NaturePalette p) => Biome.of(p.seed).tone(hour(p.dark));

  static Color sky(NaturePalette p) => tone(p).top;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                  painter: _RoomPainter(p.dark, p.seed, ground, basket)),
            ),
          ),
          Positioned.fill(
            child: RepaintBoundary(
              child: LayoutBuilder(
                builder: (context, box) => CustomPaint(
                  painter: _GarmentPainter(
                      piece, progress, garment(box.biggest), p.ink),
                ),
              ),
            ),
          ),
          if (piece.finished == null || progress < 1)
            Positioned.fill(
              child: RepaintBoundary(
                child: NatureClock(
                  builder: (context, time) => CustomPaint(
                    painter: _NeedlePainter(
                        piece,
                        progress,
                        time,
                        ground,
                        garment,
                        yarn ?? yarnOf(piece, piece.runs.lastOrNull?.tone)),
                  ),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

class _RoomPainter extends CustomPainter {
  _RoomPainter(this.dark, this.seed, this.ground, this.basket);
  final bool dark;
  final Color seed;
  final double ground;
  final Rect Function(Size size)? basket;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final place = Biome.of(seed);
    final hour = KnitScene.hour(dark);
    final tone = place.tone(hour);
    canvas.drawRect(
        box,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [tone.top, tone.bottom],
          ).createShader(box));
    void range(double top, double wave, double phase, Color color,
        double Function(double, double, double, double) line) {
      final path = Path()..moveTo(0, size.height);
      for (var i = 0; i <= 64; i++) {
        final u = i / 64;
        path.lineTo(size.width * u, line(u, top, wave, phase));
      }
      canvas.drawPath(
          path..lineTo(size.width, size.height), Paint()..color = color);
    }

    // The land of the theme's place, quiet behind the knitting.
    final top = size.height - ground;
    range(top - 16, 12, .5, tone.hillBack, place.farLine);
    place.paintFarDetails(canvas, box, top - 16, 12, .5, tone, hour, 0, 1);
    range(top, 7, 2.6, tone.hillFront, place.nearLine);
    place.paintNearDetails(canvas, box, top, 7, 2.6, tone, hour, 0, 1);
    if (basket?.call(size) case final place?) {
      paintBasket(canvas, place, dark: dark);
    }
  }

  @override
  bool shouldRepaint(_RoomPainter old) =>
      old.dark != dark || old.seed != seed || old.ground != ground;
}

class _NeedlePainter extends CustomPainter {
  _NeedlePainter(this.piece, this.progress, this.time, this.ground,
      this.garment, this.yarn)
      : super(repaint: time);
  final Color yarn;
  final KnitPiece piece;
  final double progress;
  final Animation<double> time;
  final double ground;
  final Rect Function(Size size) garment;

  @override
  void paint(Canvas canvas, Size size) {
    final box = garment(size);
    final radius = box.shortestSide * .1 + 4;
    // The ball rolls a little while the yarn is pulled off it.
    final roll = math.sin(time.value * 2 * math.pi) * 5;
    final ball = Offset(
        math.min(box.right + radius * .4, size.width - radius - 14) + roll,
        size.height - ground + radius * .5);
    paintNeedles(canvas, box, piece,
        progress: progress, time: time.value, ball: ball, yarn: yarn);
    paintYarnBall(canvas, ball, radius, yarn, roll / radius + progress * 40);
  }

  @override
  bool shouldRepaint(_NeedlePainter old) =>
      old.piece != piece ||
      old.progress != progress ||
      old.ground != ground ||
      old.yarn != yarn;
}
