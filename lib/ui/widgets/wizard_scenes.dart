import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../design_system/theme/theme_tint.dart';
import '../../design_system/nature/nature.dart';
import '../../features/rhythm/presentation/widgets/sky_painter.dart';

/// What stands above the questions of a wizard. Every kind of thing that can
/// be made has its own place: a habit is a plant, a vision a mountain that is
/// climbed and money a lake.
abstract class WizardScene {
  const WizardScene();

  /// The room for the question, below the line with the steps.
  double height(bool last);

  /// The colour of the question, [step] being 0 on the first page.
  Color ink(BuildContext context, double step);

  /// [height] runs from the top of the screen to the start of the answers.
  Widget build(BuildContext context, double height, double step);
}

void _emoji(Canvas canvas, String emoji, Offset center, double size) {
  final text = TextPainter(
    text: TextSpan(text: emoji, style: TextStyle(fontSize: size)),
    textDirection: TextDirection.ltr,
  )..layout();
  text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
  text.dispose();
}

// ─── Vision ─────────────────────────────────────────────────────────────

/// The way to the top of a mountain. It starts under the stars, and when the
/// vision is ready the sun has come up over the flag. Every habit that leads
/// there is a light along the path.
class SummitScene extends WizardScene {
  const SummitScene({
    required this.color,
    required this.emoji,
    required this.steps,
    this.lights = 0,
  });
  final Color color;
  final String emoji;
  final int steps;
  final int lights;

  @override
  double height(bool last) => last ? 238 : 218;

  SkyTone _tone(BuildContext context, double done) =>
      SkyTone.at(NaturePalette(context).dark
          ? 4.4 + 1.2 * done
          : done < .5
              ? 4.6 + 3.6 * done
              : 6.4 + 4 * (done - .5)).tinted(ThemeTint.of(context));

  double _done(double step) => (step / math.max(1, steps - 1)).clamp(0.0, 1.0);

  @override
  Color ink(BuildContext context, double step) =>
      _tone(context, _done(step)).ink;

  @override
  Widget build(BuildContext context, double height, double step) {
    final p = NaturePalette(context);
    final done = _done(step);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: lights.toDouble()),
        duration: growTime(context, 500),
        builder: (context, lights, _) => NatureClock(
          period: const Duration(seconds: 12),
          builder: (context, time) => RepaintBoundary(
            child: CustomPaint(
              painter: _SummitPainter(
                tone: _tone(context, done),
                ground: p.background,
                color: color,
                emoji: emoji,
                done: done,
                lights: lights,
                time: time,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SummitPainter extends CustomPainter {
  _SummitPainter({
    required this.tone,
    required this.ground,
    required this.color,
    required this.emoji,
    required this.done,
    required this.lights,
    required this.time,
  }) : super(repaint: time);
  final SkyTone tone;
  final Color ground;
  final Color color;
  final String emoji;
  final double done;
  final double lights;
  final Animation<double> time;

  static const _stars = [
    (.06, .2), (.17, .42), (.3, .14), (.41, .56), (.5, .2), //
    (.64, .62), (.68, .14), (.86, .16), (.95, .36), (.1, .62),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value * 2 * math.pi;
    final w = size.width, h = size.height;
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(
          Offset.zero & size,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [tone.top, tone.bottom],
            ).createShader(Offset.zero & size));

    final dark = (1 - done * 1.6).clamp(0.0, 1.0);
    for (final (i, (x, y)) in _stars.indexed) {
      canvas.drawCircle(
          Offset(w * x, h * y),
          1 + (i % 3) * .35,
          Paint()
            ..color = Colors.white.withValues(
                alpha: dark * (.6 + .3 * math.sin(t * (1 + i % 3) + i))));
    }

    final right = math.min(94.0, w * .25);
    final top = Offset(w - right, h * .5);
    // The sun comes up behind the mountain.
    final sun = top + Offset(-34, 130 - 156 * Curves.easeOut.transform(done));
    canvas
      ..drawCircle(sun, 38 + 1.5 * math.sin(t * 2),
          Paint()..color = const Color(0x44FFE9B8))
      ..drawCircle(sun, 23, Paint()..color = const Color(0xFFF5CB73));

    Path ridge(List<(double, double)> points) {
      final path = Path()..moveTo(points.first.$1, h);
      for (final (x, y) in points) {
        path.lineTo(x, y);
      }
      return path
        ..lineTo(points.last.$1, h)
        ..close();
    }

    final soft = Paint()
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 8;
    void mountain(Path path, Color color) {
      canvas
        ..drawPath(path, soft..color = color)
        ..drawPath(
            path,
            soft
              ..style = PaintingStyle.stroke
              ..color = color);
      soft.style = PaintingStyle.fill;
    }

    final far = Color.lerp(tone.bottom, color, .42)!;
    mountain(
        ridge([
          (-20, h * .84),
          (w * .16, h * .72),
          (w * .3, h * .83),
          (w * .48, h * .68),
          (w * .66, h * .86),
          (w + 20, h * .6),
        ]),
        far);
    final near = Color.lerp(color, tone.isDark ? tone.top : tone.hillFront,
        tone.isDark ? .34 : .1)!;
    final foot = h * .97;
    mountain(
        ridge([
          (top.dx - w * .4, foot),
          (top.dx - 62, h * .68),
          (top.dx - 44, h * .655),
          (top.dx, top.dy),
          (top.dx + 34, h * .6),
          (top.dx + 52, h * .62),
          (top.dx + right + 60, foot),
        ]),
        near);
    // The snow on the top.
    canvas.drawPath(
        Path()
          ..moveTo(top.dx, top.dy - 3)
          ..lineTo(top.dx + 19, top.dy + 25)
          ..lineTo(top.dx + 8, top.dy + 20)
          ..lineTo(top.dx + 1, top.dy + 30)
          ..lineTo(top.dx - 8, top.dy + 21)
          ..lineTo(top.dx - 19, top.dy + 29)
          ..close(),
        Paint()..color = Colors.white.withValues(alpha: .82));

    // The path and how far it has been walked.
    final way = Path()
      ..moveTo(top.dx - w * .27, foot)
      ..cubicTo(
          top.dx - w * .1, h * .93, top.dx + 64, h * .93, top.dx + 34, h * .82)
      ..cubicTo(top.dx + 14, h * .74, top.dx - 52, h * .8, top.dx - 33, h * .7)
      ..cubicTo(
          top.dx - 20, h * .63, top.dx + 22, h * .63, top.dx + 1, top.dy + 26);
    final metric = way.computeMetrics().first;
    final walked = metric.length * (.2 + .8 * done);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.6;
    for (var at = 0.0; at < metric.length; at += 9) {
      canvas.drawPath(
          metric.extractPath(at, at + 3.5),
          line
            ..color = Colors.white.withValues(alpha: at < walked ? .95 : .38));
    }
    for (var i = 0; i < math.min(5, lights.ceil()); i++) {
      final on = (lights - i).clamp(0.0, 1.0);
      final spot =
          metric.getTangentForOffset(metric.length * (.3 + i * .14))!.position;
      canvas
        ..drawCircle(spot, (10 + math.sin(t * 2 + i)) * on,
            Paint()..color = const Color(0x55FFDF94))
        ..drawCircle(spot, 4 * on, Paint()..color = const Color(0xFFFFE3A0));
    }
    final here = metric.getTangentForOffset(walked)!.position;
    canvas
      ..drawCircle(here, 8 + math.sin(t * 3), Paint()..color = Colors.white38)
      ..drawCircle(here, 4.5, Paint()..color = Colors.white);

    // The flag.
    final wave = math.sin(t * 3) * 2;
    final pole = top - const Offset(0, 50);
    canvas.drawLine(
        top,
        pole,
        Paint()
          ..color = tone.ink
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round);
    canvas.drawPath(
        Path()
          ..moveTo(pole.dx, pole.dy)
          ..cubicTo(pole.dx + 16, pole.dy - 5 + wave, pole.dx + 30,
              pole.dy + 6 - wave, pole.dx + 48, pole.dy + wave)
          ..lineTo(pole.dx + 48, pole.dy + 34 + wave)
          ..cubicTo(pole.dx + 30, pole.dy + 40 - wave, pole.dx + 16,
              pole.dy + 29 + wave, pole.dx, pole.dy + 34)
          ..close(),
        Paint()..color = const Color(0xFFFFFBF2));
    _emoji(canvas, emoji, pole + Offset(24, 17 + wave * .5), 20);

    // The valley has the colour of the page.
    canvas.drawPath(
        Path()
          ..moveTo(0, h)
          ..lineTo(0, h - 20)
          ..cubicTo(w * .3, h - 34, w * .62, h - 2, w, h - 18)
          ..lineTo(w, h)
          ..close(),
        Paint()..color = ground);
  }

  @override
  bool shouldRepaint(_SummitPainter old) =>
      old.done != done ||
      old.color != color ||
      old.emoji != emoji ||
      old.lights != lights ||
      old.ground != ground;
}

// ─── Money ──────────────────────────────────────────────────────────────

/// A lake with a paper boat that carries what the money is for. Income comes
/// in and the water rises, an expense sails away and it sinks.
class LakeBoatScene extends WizardScene {
  const LakeBoatScene({
    required this.income,
    required this.amount,
    required this.color,
    this.emoji,
  });
  final bool income;
  final double amount;
  final Color color;
  final String? emoji;

  @override
  double height(bool last) => last ? 196 : 168;

  @override
  Color ink(BuildContext context, double step) => NaturePalette(context).ink;

  @override
  Widget build(BuildContext context, double height, double step) {
    final p = NaturePalette(context);
    // 10 hardly moves the water, 10000 moves it all the way.
    final weight = amount <= 0
        ? 0.0
        : ((math.log(amount) / math.ln10 - 1) / 3).clamp(.12, 1.0);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: income ? weight : -weight),
        duration: growTime(context, 900),
        curve: Curves.easeInOutCubic,
        builder: (context, level, _) => TweenAnimationBuilder<double>(
          tween: Tween(end: income ? 1 : -1),
          duration: growTime(context, 600),
          curve: Curves.easeInOutCubic,
          builder: (context, course, _) => NatureClock(
            period: const Duration(seconds: 9),
            builder: (context, time) => RepaintBoundary(
              child: CustomPaint(
                painter: _LakePainter(
                  ground: p.background,
                  sky: Color.lerp(p.background, color, p.dark ? .16 : .2)!,
                  water: Color.lerp(p.background, p.water, p.dark ? .5 : .62)!,
                  paper: p.dark
                      ? const Color(0xFFE9E4D8)
                      : const Color(0xFFFFFBF2),
                  color: color,
                  emoji: emoji,
                  level: level,
                  course: course,
                  step: step,
                  time: time,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LakePainter extends CustomPainter {
  _LakePainter({
    required this.ground,
    required this.sky,
    required this.water,
    required this.paper,
    required this.color,
    required this.emoji,
    required this.level,
    required this.course,
    required this.step,
    required this.time,
  }) : super(repaint: time);
  final Color ground;
  final Color sky;
  final Color water;
  final Color paper;
  final Color color;
  final String? emoji;

  /// How far the water has risen (1) or sunk (-1).
  final double level;

  /// 1 when the boat comes in, -1 when it leaves.
  final double course;
  final double step;
  final Animation<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value * 2 * math.pi;
    final w = size.width, h = size.height;
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = sky);

    final still = h - 50 - 12 * level;
    // The waves run the way the money goes.
    final run = course >= 0 ? t : -t;
    double wave(double x, double lag) =>
        math.sin(x / 46 + run + lag) * 2.6 + math.sin(x / 27 + run * 2) * 1.2;
    void sea(double top, double lag, Color color) {
      final path = Path()..moveTo(0, h);
      for (var x = 0.0; x <= w + 6; x += 6) {
        path.lineTo(x, top + wave(x, lag));
      }
      canvas.drawPath(path..lineTo(w, h), Paint()..color = color);
    }

    sea(still - 8, 2, Color.lerp(sky, water, .5)!);

    // The boat lies between the two waves.
    final x = w - 78 + 10 * course + math.sin(t) * 3 - step * 3;
    final y = still + 5 + wave(x, 0);
    canvas
      ..save()
      ..translate(x, y)
      ..rotate(math.sin(t * 2) * .05)
      ..scale(course.abs() < .05 ? .05 : -course, 1);
    final shade = Color.lerp(paper, color, .3)!;
    final deep = Color.lerp(paper, color, .52)!;
    canvas
      // The sail, its far side a little darker.
      ..drawPath(
          Path()
            ..moveTo(0, -52)
            ..lineTo(28, -16)
            ..lineTo(0, -10)
            ..close(),
          Paint()..color = shade)
      ..drawPath(
          Path()
            ..moveTo(0, -52)
            ..lineTo(-28, -16)
            ..lineTo(0, -10)
            ..close(),
          Paint()..color = paper)
      // The hull.
      ..drawPath(
          Path()
            ..moveTo(-50, -22)
            ..lineTo(0, -12)
            ..lineTo(50, -22)
            ..lineTo(30, 10)
            ..lineTo(-30, 10)
            ..close(),
          Paint()..color = paper)
      ..drawPath(
          Path()
            ..moveTo(50, -22)
            ..lineTo(0, -12)
            ..lineTo(14, 10)
            ..lineTo(30, 10)
            ..close(),
          Paint()..color = deep)
      ..restore();
    if (emoji case final emoji?) {
      canvas
        ..drawCircle(Offset(x, y - 44), 23, Paint()..color = paper)
        ..drawCircle(
            Offset(x, y - 44),
            23,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.5
              ..color = color);
      _emoji(canvas, emoji, Offset(x, y - 44), 23);
    }
    sea(still, 0, water);

    // Light on the water.
    final light = Paint()
      ..color = Colors.white.withValues(alpha: .4)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final (at, down, long) in const [
      (.12, 15, 26),
      (.36, 24, 16),
      (.6, 13, 22)
    ]) {
      final from = Offset(
          w * at + math.sin(t + at * 9) * 8 * course, still + down.toDouble());
      canvas.drawLine(from, from + Offset(long.toDouble(), 0), light);
    }

    // The shore.
    canvas.drawPath(
        Path()
          ..moveTo(0, h)
          ..lineTo(0, h - 8)
          ..cubicTo(w * .28, h - 26, w * .5, h - 2, w * .74, h - 8)
          ..cubicTo(w * .86, h - 11, w * .94, h - 20, w, h - 22)
          ..lineTo(w, h)
          ..close(),
        Paint()..color = ground);
  }

  @override
  bool shouldRepaint(_LakePainter old) =>
      old.level != level ||
      old.course != course ||
      old.step != step ||
      old.color != color ||
      old.emoji != emoji ||
      old.ground != ground;
}
