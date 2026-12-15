import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'place_marks.dart';
import 'biome.dart';

import '../../features/onboarding/domain/personality_report.dart';
import '../../features/onboarding/presentation/onboarding_landscape.dart';
import '../../features/onboarding/presentation/onboarding_story_widgets.dart';

/// The onboarding colours on the background of the chosen theme, with the
/// plants, the soil, the sun and the water that the progress visuals are made
/// of.
class NaturePalette extends OnboardingPalette {
  NaturePalette(super.context)
      : _scheme = Theme.of(context).colorScheme,
        _background = Theme.of(context).scaffoldBackgroundColor;
  final ColorScheme _scheme;
  final Color _background;

  @override
  Color get background => _background;
  @override
  Color get card => dark ? _scheme.surfaceContainerHigh : _scheme.surface;

  /// Plants, and money that comes in. What can be tapped is [accent].
  Color get leaf => SideColors(this, PersonalitySide.structure).strong;
  Color get clay => SideColors(this, PersonalitySide.people).strong;
  Color get sun => SideColors(this, PersonalitySide.curiosity).strong;
  Color get water => SideColors(this, PersonalitySide.calm).strong;

  /// [color] dark enough (or light enough at night) to be read as text.
  Color text(Color color) => dark
      ? Color.lerp(color, Colors.white, .25)!
      : Color.lerp(color, ink, color.computeLuminance() > .45 ? .62 : .42)!;

  /// The empty part of a progress visual.
  Color get empty => ink.withValues(alpha: dark ? .14 : .1);
}

/// A flat card; when [selected] it takes on [color].
BoxDecoration natureBox(
  BuildContext context, {
  bool selected = false,
  Color? color,
  double radius = 20,
}) {
  final p = NaturePalette(context);
  final strong = color ?? p.accent;
  return BoxDecoration(
    color: selected
        ? Color.alphaBlend(strong.withValues(alpha: p.dark ? .24 : .2), p.card)
        : p.card,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: selected ? Color.lerp(strong, p.ink, .15)! : p.line,
      width: selected ? 1.8 : 1,
    ),
  );
}

/// Gives [builder] a clock that runs 0..1 forever, or stands still when the
/// phone asks for no animations or [running] is false.
class NatureClock extends StatefulWidget {
  const NatureClock({
    super.key,
    required this.builder,
    this.running = true,
    this.period = const Duration(seconds: 12),
  });
  final Widget Function(BuildContext context, Animation<double> time) builder;
  final bool running;
  final Duration period;

  @override
  State<NatureClock> createState() => _NatureClockState();
}

class _NatureClockState extends State<NatureClock>
    with SingleTickerProviderStateMixin {
  late final _time = AnimationController(vsync: this, duration: widget.period);

  void _update() {
    if (widget.running && !MediaQuery.disableAnimationsOf(context)) {
      if (!_time.isAnimating) _time.repeat();
    } else {
      _time.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(NatureClock old) {
    super.didUpdateWidget(old);
    _update();
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _time);
}

/// How long something takes to grow; nothing without animations.
Duration growTime(BuildContext context, [int milliseconds = 1100]) => Duration(
    milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : milliseconds);

/// A leaf that starts at the origin and points to the right.
Path leafPath(double length, [double? width]) {
  final w = (width ?? length * .46) / 2;
  return Path()
    ..moveTo(0, 0)
    ..cubicTo(length * .25, -w * 1.3, length * .7, -w * 1.2, length, 0)
    ..cubicTo(length * .7, w * 1.2, length * .25, w * 1.3, 0, 0)
    ..close();
}

void drawLeaf(
    Canvas canvas, Offset at, double angle, double length, Color color,
    {double? width}) {
  if (length <= .5) return;
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..rotate(angle)
    ..drawPath(leafPath(length, width), Paint()..color = color)
    ..restore();
}

/// A small flower with five petals.
void drawBloom(
    Canvas canvas, Offset at, double radius, Color petals, Color heart,
    {double turn = 0}) {
  if (radius <= .5) return;
  final paint = Paint()..color = petals;
  for (var i = 0; i < 5; i++) {
    canvas.drawCircle(
        at + Offset.fromDirection(turn + i * 2 * math.pi / 5, radius * .58),
        radius * .46,
        paint);
  }
  canvas.drawCircle(at, radius * .34, Paint()..color = heart);
}

/// A sprout standing on [foot]: a seed at 0, a plant with leaves at 1. With
/// [bloom] it ends in a flower.
void drawSprout(Canvas canvas, Offset foot, double grown, double height,
    Color color, Color seed,
    {Color? bloom, double sway = 0}) {
  if (grown < .999) {
    canvas.drawCircle(foot - const Offset(0, 2.5), 2.5 * (1 - grown * .6),
        Paint()..color = Color.lerp(seed, color, grown)!);
  }
  if (grown <= 0) return;
  final h = height * grown;
  final top = foot + Offset(sway * h * .12, -h);
  canvas.drawPath(
      Path()
        ..moveTo(foot.dx, foot.dy)
        ..quadraticBezierTo(foot.dx, foot.dy - h * .5, top.dx, top.dy),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round);
  final leaf = height * .42 * grown;
  if (height > 17) {
    final low = Offset.lerp(foot, top, .45)!;
    drawLeaf(canvas, low, -.5 + sway * .1, leaf * .8, color);
    drawLeaf(canvas, low, math.pi + .5 + sway * .1, leaf * .8, color);
  }
  if (bloom != null) {
    drawBloom(canvas, top, height * .24 * grown, bloom, const Color(0xFFF6DFA0),
        turn: -math.pi / 2);
  } else {
    drawLeaf(canvas, top, -.75 + sway * .12, leaf, color);
    drawLeaf(canvas, top, math.pi + .75 + sway * .12, leaf, color);
  }
}

/// Progress as a stem that grows to the right and puts out leaves on its way.
/// At the end it flowers.
class VineProgress extends StatelessWidget {
  const VineProgress({
    super.key,
    required this.value,
    this.color,
    this.empty,
    this.height = 26,
    this.alive = false,
  });

  /// 0 to 1.
  final double value;
  final Color? color;

  /// The part that has not grown yet.
  final Color? empty;
  final double height;

  /// Whether the leaves move in the wind.
  final bool alive;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final place = Biome.at(context);
    return Semantics(
      value: '${(value.clamp(0.0, 1.0) * 100).round()}%',
      child: RepaintBoundary(
        child: NatureClock(
          running: alive,
          builder: (context, time) => TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
            duration: growTime(context, 1200),
            curve: Curves.easeOutCubic,
            builder: (context, grown, _) => CustomPaint(
              size: Size(double.infinity, height),
              // The meadow grows a vine; every other place has its own
              // journey along the line.
              painter: place == Biome.meadow
                  ? _VinePainter(
                      grown: grown,
                      time: time,
                      color: color ?? place.plantOn(p.dark),
                      empty: empty ?? p.empty,
                      bloom: place.bloom,
                      heart: p.card,
                    )
                  : PlaceTrackPainter(
                      place: place,
                      grown: grown,
                      time: time,
                      color: color ?? place.trackOn(p.dark),
                      empty: empty ?? p.empty,
                      bloom: place.bloom,
                      heart: p.card,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VinePainter extends CustomPainter {
  _VinePainter({
    required this.grown,
    required this.time,
    required this.color,
    required this.empty,
    required this.bloom,
    required this.heart,
  }) : super(repaint: time);
  final double grown;
  final Animation<double> time;
  final Color color;
  final Color empty;
  final Color bloom;
  final Color heart;

  @override
  void paint(Canvas canvas, Size size) {
    final big = size.height / 26;
    final end = size.width - 9 * big;
    if (end <= 0) return;
    double y(double x) =>
        size.height * .54 + math.sin(x / (15 * big)) * 2.6 * big;
    Path line(double to) {
      final path = Path()..moveTo(2, y(2));
      for (var x = 4.0; x < to; x += 3) {
        path.lineTo(x, y(x));
      }
      return path..lineTo(math.max(2, to), y(to));
    }

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
        line(end),
        stroke
          ..color = empty
          ..strokeWidth = 3 * big);
    final tip = end * grown;
    if (tip <= 2) return;
    canvas.drawPath(
        line(tip),
        stroke
          ..color = color
          ..strokeWidth = 3.4 * big);
    final step = 17 * big;
    for (var i = 1; i * step < tip; i++) {
      final x = i * step;
      final open = Curves.easeOutBack
          .transform(((tip - x) / (step * 1.6)).clamp(0.0, 1.0));
      final wind = math.sin(time.value * 4 * math.pi + i * .8) * .12;
      drawLeaf(canvas, Offset(x, y(x)), (i.isEven ? .75 : -.75) + wind,
          12.5 * big * open, color,
          width: 6.4 * big * open);
    }
    final at = Offset(tip, y(tip));
    if (grown > .985) {
      drawBloom(canvas, at, 9 * big, bloom, heart);
    } else {
      drawLeaf(canvas, at, -.1, 8 * big, color, width: 6 * big);
    }
  }

  @override
  bool shouldRepaint(_VinePainter old) =>
      old.grown != grown ||
      old.color != color ||
      old.empty != empty ||
      old.bloom != bloom;
}

/// The steps of a form as a row of plants: each finished step has grown, the
/// next ones are still seeds and the last one will flower.
class SproutSteps extends StatelessWidget {
  const SproutSteps({
    super.key,
    required this.current,
    required this.total,
    required this.color,
    this.height = 38,
  });
  final int current;
  final int total;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return Semantics(
      label: '${current + 1} / $total',
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: current + 1.0),
        duration: growTime(context, 650),
        curve: Curves.easeOutBack,
        builder: (context, grown, _) => CustomPaint(
          size: Size(double.infinity, height),
          painter: _SproutStepsPainter(
            grown: grown,
            total: total,
            color: p.text(color),
            empty: p.ink.withValues(alpha: .28),
            bloom: p.dark ? p.sun : p.clay,
          ),
        ),
      ),
    );
  }
}

class _SproutStepsPainter extends CustomPainter {
  _SproutStepsPainter({
    required this.grown,
    required this.total,
    required this.color,
    required this.empty,
    required this.bloom,
  });
  final double grown;
  final int total;
  final Color color;
  final Color empty;
  final Color bloom;

  @override
  void paint(Canvas canvas, Size size) {
    final ground = size.height - 4;
    final gap = (size.width - 24) / math.max(1, total - 1);
    final paint = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, ground), Offset(size.width, ground),
        paint..color = empty.withValues(alpha: .16));
    canvas.drawLine(
        Offset(0, ground),
        Offset((12 + gap * (grown - 1)).clamp(0, size.width), ground),
        paint..color = color);
    for (var i = 0; i < total; i++) {
      final last = i == total - 1;
      drawSprout(
        canvas,
        Offset(12 + gap * i, ground),
        (grown - i).clamp(0.0, 1.12),
        (size.height - 12) * (.5 + .5 * (i + 1) / total),
        color,
        empty,
        bloom: last ? bloom : null,
      );
    }
  }

  @override
  bool shouldRepaint(_SproutStepsPainter old) =>
      old.grown != grown || old.color != color || old.total != total;
}

/// One small plant: a seed, a sprout or a flower. Counts rounds and days.
class GrowthMark extends StatelessWidget {
  const GrowthMark({
    super.key,
    required this.grown,
    required this.color,
    required this.seed,
    this.bloom,
    this.size = 18,
  });

  /// 0 is a seed, 1 a whole plant.
  final double grown;
  final Color color;
  final Color seed;
  final Color? bloom;
  final double size;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(end: grown.clamp(0.0, 1.0)),
        duration: growTime(context, 600),
        curve: Curves.easeOutBack,
        builder: (context, value, _) => CustomPaint(
          size: Size(size * .9, size),
          painter: _MarkPainter(value, color, seed, bloom),
        ),
      );
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.grown, this.color, this.seed, this.bloom);
  final double grown;
  final Color color;
  final Color seed;
  final Color? bloom;

  @override
  void paint(Canvas canvas, Size size) => drawSprout(canvas,
      Offset(size.width / 2, size.height), grown, size.height * .8, color, seed,
      bloom: bloom);

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.grown != grown ||
      old.color != color ||
      old.seed != seed ||
      old.bloom != bloom;
}
