import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../features/onboarding/presentation/onboarding_landscape.dart';
import 'nature.dart';

/// A lake between hills; the fuller it is, the more there is left. The sun
/// stands where we are in the month.
class LakeScene extends StatelessWidget {
  const LakeScene({
    super.key,
    required this.level,
    required this.height,
    this.sun,
    this.child,
  });

  /// 0 (dry) to 1 (full).
  final double level;
  final double height;

  /// 0 is sunrise on the left, 1 is sunset on the right; null for no sun.
  final double? sun;

  /// What stands in the sky.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final colors = SideColors.of(p, p.water);
    return RepaintBoundary(
      child: NatureClock(
        builder: (context, time) => TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: level.clamp(0.0, 1.0)),
          duration: growTime(context, 1600),
          curve: Curves.easeOutCubic,
          builder: (context, filled, child) => CustomPaint(
            painter: _LakePainter(
              level: filled,
              time: time,
              sun: sun,
              sky: Color.lerp(colors.field, p.background, p.dark ? .25 : .35)!,
              farHill: Color.lerp(colors.hill, p.leaf, .45)!,
              shore: Color.lerp(p.sun, p.background, p.dark ? .62 : .45)!,
              water: p.dark ? Color.lerp(p.water, p.background, .35)! : p.water,
              sunColor: p.sun,
              leaf: p.dark ? Color.lerp(p.leaf, p.background, .25)! : p.leaf,
            ),
            child: child,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: SizedBox(width: double.infinity, child: child),
          ),
        ),
      ),
    );
  }
}

class _LakePainter extends CustomPainter {
  _LakePainter({
    required this.level,
    required this.time,
    required this.sun,
    required this.sky,
    required this.farHill,
    required this.shore,
    required this.water,
    required this.sunColor,
    required this.leaf,
  }) : super(repaint: time);
  final double level;
  final Animation<double> time;
  final double? sun;
  final Color sky;
  final Color farHill;
  final Color shore;
  final Color water;
  final Color sunColor;
  final Color leaf;

  /// The part of the picture below the far bank.
  static const lakeHeight = 74.0;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value * 2 * math.pi;
    final bank = size.height - lakeHeight;
    canvas.drawRect(Offset.zero & size, Paint()..color = sky);

    if (sun case final s?) {
      // Right of the text, so that nothing is written over it.
      final at = Offset(size.width * (.56 + .36 * s),
          bank - 12 - math.sin(s * math.pi) * math.max(0, bank - 84));
      final breath = math.sin(t * 2) * 1.5;
      canvas.drawCircle(
          at, 25 + breath, Paint()..color = sunColor.withValues(alpha: .18));
      canvas.drawCircle(at, 15, Paint()..color = sunColor);
    }

    void range(Color color, double top, double wave, double phase) {
      final path = Path()..moveTo(0, size.height);
      for (var i = 0; i <= 40; i++) {
        final u = i / 40;
        path.lineTo(
            size.width * u,
            top +
                wave * math.sin(u * 4.4 + phase) +
                wave * .35 * math.sin(u * 9.3 + phase));
      }
      canvas.drawPath(
          path..lineTo(size.width, size.height), Paint()..color = color);
    }

    range(farHill, bank - 4, 11, 1.1);
    range(shore, bank + 12, 3, .4);

    // The water rises over the sand.
    final top = size.height - 6 - (lakeHeight - 24) * level;
    Path surface(double y, double move, double wave) {
      final path = Path()..moveTo(0, size.height);
      for (var x = 0.0; x <= size.width + 4; x += 4) {
        path.lineTo(x, y + math.sin(x / 26 + move) * wave);
      }
      return path..lineTo(size.width, size.height);
    }

    canvas.drawPath(surface(top, t, 1.9),
        Paint()..color = Color.lerp(water, Colors.white, .35)!);
    canvas.drawPath(surface(top + 5, -t * 2, 2.2), Paint()..color = water);
    final gleam = Paint()
      ..color = Colors.white.withValues(alpha: .4)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    for (final (x, y, w) in const [
      (.2, 18.0, 22.0),
      (.52, 27.0, 30.0),
      (.78, 15.0, 18.0),
      (.35, 38.0, 16.0),
    ]) {
      if (top + y > size.height - 5) continue;
      final at = Offset(size.width * x + math.sin(t + x * 9) * 6, top + y);
      canvas.drawLine(at, at + Offset(w, 0), gleam);
    }

    // Reeds on the right bank show where a full lake ends.
    for (final (x, h, lean) in const [
      (.9, 34.0, -.1),
      (.925, 44.0, .05),
      (.955, 30.0, .16),
    ]) {
      final foot = Offset(size.width * x, size.height - 14);
      final tip = foot + Offset(h * (lean + math.sin(t + x * 20) * .05), -h);
      canvas.drawLine(
          foot,
          tip,
          Paint()
            ..color = leaf
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round);
      drawLeaf(canvas, Offset.lerp(foot, tip, .35)!, -1.1 + lean, h * .5, leaf,
          width: 5);
    }
  }

  @override
  bool shouldRepaint(_LakePainter old) =>
      old.level != level ||
      old.sun != sun ||
      old.sky != sky ||
      old.water != water;
}

/// One part of a whole.
class WreathPart {
  const WreathPart({required this.value, required this.color});
  final double value;
  final Color color;
}

/// How a sum is divided, as a wreath: every leaf is an equal share of it.
class LeafWreath extends StatelessWidget {
  const LeafWreath({
    super.key,
    required this.parts,
    required this.child,
    this.onTap,
    this.size = 220,
  });
  final List<WreathPart> parts;
  final Widget child;
  final ValueChanged<int>? onTap;
  final double size;

  static const leaves = 44;

  /// How many leaves each part gets; every part has at least one.
  static List<int> share(List<double> values, [int total = leaves]) {
    final sum = values.fold<double>(0, (a, b) => a + b);
    if (sum <= 0 || values.isEmpty) return List.filled(values.length, 0);
    final counts = [
      for (final v in values) math.max(1, (v / sum * total).floor())
    ];
    while (true) {
      final missing = total - counts.fold<int>(0, (a, b) => a + b);
      if (missing == 0) return counts;
      // Give to whoever is furthest below their share, or take from whoever is
      // furthest above it and can spare one.
      double off(int i) => values[i] / sum * total - counts[i];
      final order = [
        for (var i = 0; i < counts.length; i++)
          if (missing > 0 || counts[i] > 1) i
      ];
      if (order.isEmpty) return counts;
      order.sort((a, b) =>
          missing > 0 ? off(b).compareTo(off(a)) : off(a).compareTo(off(b)));
      counts[order.first] += missing > 0 ? 1 : -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final counts = share([for (final part in parts) part.value]);
    final owner = [
      for (var i = 0; i < parts.length; i++)
        for (var j = 0; j < counts[i]; j++) i
    ];
    return GestureDetector(
      onTapUp: onTap == null || owner.isEmpty
          ? null
          : (details) {
              final from = details.localPosition - Offset(size / 2, size / 2);
              if (from.distance < size * .26 || from.distance > size * .52) {
                return;
              }
              final turn = (from.direction + math.pi / 2) / (2 * math.pi) % 1.0;
              HapticFeedback.selectionClick();
              onTap!(owner[(turn * owner.length).floor() % owner.length]);
            },
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: size,
          child: NatureClock(
            builder: (context, time) => TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: growTime(context, 1500),
              builder: (context, grown, child) => CustomPaint(
                painter: _WreathPainter(
                  colors: [for (final i in owner) parts[i].color],
                  grown: grown,
                  time: time,
                  stem: p.leaf.withValues(alpha: p.dark ? .5 : .45),
                ),
                child: child,
              ),
              child: Center(
                child: SizedBox(width: size * .5, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WreathPainter extends CustomPainter {
  _WreathPainter({
    required this.colors,
    required this.grown,
    required this.time,
    required this.stem,
  }) : super(repaint: time);
  final List<Color> colors;
  final double grown;
  final Animation<double> time;
  final Color stem;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final radius = size.width * .375;
    canvas.drawArc(
        Rect.fromCircle(center: centre, radius: radius),
        -math.pi / 2,
        2 * math.pi * grown,
        false,
        Paint()
          ..color = stem
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4);
    final n = colors.length;
    for (var i = 0; i < n; i++) {
      final open = Curves.easeOutBack
          .transform(((grown * 1.35 - i / n) / .35).clamp(0.0, 1.0));
      final at = -math.pi / 2 + (i + .5) / n * 2 * math.pi;
      final wind = math.sin(time.value * 4 * math.pi + i * .6) * .07;
      // Leaves point along the stem, in turn outwards and inwards.
      final side = i.isEven ? -.62 : .62;
      drawLeaf(
        canvas,
        centre + Offset.fromDirection(at - .05, radius),
        at + math.pi / 2 + side + wind,
        size.width * .125 * open,
        colors[i],
        width: size.width * .062 * open,
      );
    }
  }

  @override
  bool shouldRepaint(_WreathPainter old) =>
      old.grown != grown ||
      old.stem != stem ||
      !identical(old.colors, colors) && '${old.colors}' != '$colors';
}

/// Gains grow out of the ground, losses reach down into it like roots. A touch
/// or a swipe picks one of them.
class MeadowChart extends StatefulWidget {
  const MeadowChart({
    super.key,
    required this.values,
    required this.titleOf,
    required this.format,
    required this.ticks,
    required this.hint,
    this.height = 190,
  });
  final List<double> values;

  /// The full name of a column, such as "12 March".
  final String Function(int index) titleOf;
  final String Function(double value) format;

  /// The columns that have a name under the chart.
  final Map<int, String> ticks;

  /// Stands above the chart while nothing is picked.
  final Widget hint;
  final double height;

  @override
  State<MeadowChart> createState() => _MeadowChartState();
}

class _MeadowChartState extends State<MeadowChart> {
  int? _picked;

  @override
  void didUpdateWidget(MeadowChart old) {
    super.didUpdateWidget(old);
    if (old.values.length != widget.values.length) _picked = null;
  }

  void _pick(double x, double width) {
    final i = (x / width * widget.values.length)
        .floor()
        .clamp(0, widget.values.length - 1);
    if (i == _picked) return;
    HapticFeedback.selectionClick();
    setState(() => _picked = i);
  }

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final picked = _picked;
    final value = picked == null ? 0.0 : widget.values[picked];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 24),
          child: picked == null
              ? widget.hint
              : Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.titleOf(picked),
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: p.muted),
                      ),
                    ),
                    Text(
                      widget.format(value),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: value == 0
                            ? p.muted
                            : p.text(value > 0 ? p.leaf : p.clay),
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, box) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => _pick(d.localPosition.dx, box.maxWidth),
            onHorizontalDragUpdate: (d) =>
                _pick(d.localPosition.dx, box.maxWidth),
            child: RepaintBoundary(
              child: TweenAnimationBuilder<double>(
                key: ValueKey(widget.values.length),
                tween: Tween(begin: 0, end: 1),
                duration: growTime(context, 1300),
                builder: (context, grown, _) => CustomPaint(
                  size: Size(box.maxWidth, widget.height),
                  painter: _MeadowPainter(
                    values: widget.values,
                    grown: grown,
                    picked: picked,
                    gain: p.leaf,
                    loss: p.clay,
                    soil: Color.lerp(p.card, p.clay, p.dark ? .12 : .1)!,
                    line: Color.lerp(p.card, p.ink, .22)!,
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          height: MediaQuery.textScalerOf(context).scale(12) + 8,
          child: LayoutBuilder(
            builder: (context, box) => Stack(
              clipBehavior: Clip.none,
              children: [
                for (final tick in widget.ticks.entries)
                  Positioned(
                    left: ((tick.key + .5) / widget.values.length) *
                            box.maxWidth -
                        20,
                    width: 40,
                    top: 5,
                    child: Text(
                      tick.value,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.1,
                        fontWeight: tick.key == picked
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: tick.key == picked ? p.ink : p.muted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MeadowPainter extends CustomPainter {
  _MeadowPainter({
    required this.values,
    required this.grown,
    required this.picked,
    required this.gain,
    required this.loss,
    required this.soil,
    required this.line,
  });
  final List<double> values;
  final double grown;
  final int? picked;
  final Color gain;
  final Color loss;
  final Color soil;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final up = values.fold<double>(0, math.max);
    final down = -values.fold<double>(0, math.min);
    // The ground lies where both sides fit at the same scale.
    final share = up + down == 0 ? .6 : (up / (up + down)).clamp(.2, .8);
    final ground = size.height * share;
    final scale = math.min(up == 0 ? double.infinity : (ground - 12) / up,
        down == 0 ? double.infinity : (size.height - ground - 12) / down);

    canvas.drawRRect(
        RRect.fromRectAndCorners(
            Rect.fromLTRB(0, ground, size.width, size.height),
            bottomLeft: const Radius.circular(14),
            bottomRight: const Radius.circular(14)),
        Paint()..color = soil);

    final slot = size.width / values.length;
    if (picked case final i?) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(slot * i, 0, slot, size.height),
              Radius.circular(math.min(8, slot / 2))),
          Paint()..color = line.withValues(alpha: .28));
    }
    canvas.drawLine(
        Offset(0, ground),
        Offset(size.width, ground),
        Paint()
          ..color = line
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round);

    final wide = math.min(5.0, slot * .4);
    final head = math.min(15.0, slot * 1.05);
    for (var i = 0; i < values.length; i++) {
      final v = values[i];
      final x = slot * (i + .5);
      if (v == 0) {
        canvas.drawCircle(Offset(x, ground), 1.8, Paint()..color = line);
        continue;
      }
      final open = Curves.easeOutCubic
          .transform(((grown * 1.5 - i / values.length * .5)).clamp(0.0, 1.0));
      final length = math.max(5.0, v.abs() * scale) * open;
      final color = (v > 0 ? gain : loss)
          .withValues(alpha: picked == null || picked == i ? 1 : .5);
      final stroke = Paint()
        ..color = color
        ..strokeWidth = wide
        ..strokeCap = StrokeCap.round;
      if (v > 0) {
        final tip = Offset(x, ground - length);
        canvas.drawLine(Offset(x, ground), tip, stroke);
        if (length > 12) {
          final low = Offset(x, ground - length * .55);
          drawLeaf(canvas, low, -.7, head * open, color, width: head * .5);
          drawLeaf(canvas, low, math.pi + .7, head * open, color,
              width: head * .5);
        }
        drawLeaf(canvas, tip + Offset(0, wide), -math.pi / 2, wide * 2.6, color,
            width: wide * 2);
      } else {
        // A root is thick at the ground and thin at its end.
        final path = Path()
          ..moveTo(x - wide * .8, ground)
          ..quadraticBezierTo(
              x - wide * .7, ground + length * .6, x, ground + length)
          ..quadraticBezierTo(
              x + wide * .7, ground + length * .6, x + wide * .8, ground)
          ..close();
        canvas.drawPath(path, Paint()..color = color);
        if (length > 22) {
          final side = Paint()
            ..color = color
            ..strokeWidth = math.max(1.1, wide * .34)
            ..strokeCap = StrokeCap.round;
          for (final (at, dir) in const [(.3, 1.0), (.5, -1.0)]) {
            final from = Offset(x, ground + length * at);
            canvas.drawLine(
                from, from + Offset(dir * slot * .42, slot * .36), side);
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(_MeadowPainter old) =>
      old.grown != grown ||
      old.picked != picked ||
      old.values != values ||
      old.gain != gain;
}
