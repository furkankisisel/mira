import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'place_marks.dart';
import 'biome.dart';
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

  static Color skyOf(NaturePalette p) => Biome.of(p.seed).skyOf(Color.lerp(
      SideColors.of(p, p.water).field, p.background, p.dark ? .25 : .35)!);

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final colors = SideColors.of(p, p.water);
    final place = Biome.of(p.seed);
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
              sky: skyOf(p),
              farHill: place.farOf(Color.lerp(colors.hill, p.leaf, .45)!),
              shore: Color.lerp(p.sun, p.background, p.dark ? .62 : .45)!,
              // It stays water in every place.
              water: p.dark
                  ? Color.lerp(place.water, p.background, .35)!
                  : place.water,
              sunColor: p.sun,
              leaf: p.dark
                  ? Color.lerp(place.plant, p.background, .25)!
                  : place.plant,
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
      // Low over the hills, so that nothing is written over it.
      final at = Offset(
          size.width * (.1 + .8 * s), bank - 8 - math.sin(s * math.pi) * 24);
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
                  place: Biome.of(p.seed),
                  stem: Biome.of(p.seed)
                      .trackOn(p.dark)
                      .withValues(alpha: p.dark ? .5 : .45),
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
    required this.place,
  }) : super(repaint: time);
  final Biome place;
  final List<Color> colors;
  final double grown;
  final Animation<double> time;
  final Color stem;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final radius = size.width * .375;
    final ring = Paint()
      ..color = stem
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    if (place == Biome.ocean) {
      // The sea runs round in waves.
      final wave = Path();
      final steps = (120 * grown).ceil();
      for (var k = 0; k <= steps; k++) {
        final a = -math.pi / 2 + 2 * math.pi * grown * k / math.max(1, steps);
        final r = radius +
            math.sin(a * 14 + time.value * 2 * math.pi * 2) * size.width * .008;
        final p = centre + Offset.fromDirection(a, r);
        k == 0 ? wave.moveTo(p.dx, p.dy) : wave.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(wave, ring);
    } else {
      canvas.drawArc(Rect.fromCircle(center: centre, radius: radius),
          -math.pi / 2, 2 * math.pi * grown, false, ring);
    }
    final n = colors.length;
    final length = size.width * .125;
    final width = size.width * .062;
    for (var i = 0; i < n; i++) {
      final open = Curves.easeOutBack
          .transform(((grown * 1.35 - i / n) / .35).clamp(0.0, 1.0));
      final at = -math.pi / 2 + (i + .5) / n * 2 * math.pi;
      final wind = math.sin(time.value * 4 * math.pi + i * .6) * .07;
      switch (place) {
        case Biome.meadow:
        case Biome.autumn:
          // Leaves point along the stem, in turn outwards and inwards. In
          // autumn they tremble in the wind.
          final side = i.isEven ? -.62 : .62;
          paintPlaceToken(
              canvas,
              place,
              centre + Offset.fromDirection(at - .05, radius),
              at + math.pi / 2 + side + wind * (place == Biome.autumn ? 3 : 1),
              length * open,
              width * open,
              colors[i],
              time.value);
        case Biome.ocean:
          // Fish swim round the ring, one behind the other, alternately
          // just inside and just outside it.
          final room = 2 * math.pi * radius / n * .8;
          final fish = math.min(length, room);
          paintPlaceToken(
              canvas,
              place,
              centre +
                  Offset.fromDirection(at - fish / radius * .5,
                      radius + (i.isEven ? 1 : -1) * fish * .18),
              at + math.pi / 2 + wind,
              fish * open,
              fish * .42 * open,
              colors[i],
              time.value);
        default:
          // Pines, pads, shells, petals and stones stand out from the ring.
          paintPlaceToken(
              canvas,
              place,
              centre + Offset.fromDirection(at, radius - length * .45 * open),
              at + wind * .5,
              length * open,
              width * open,
              colors[i],
              time.value);
      }
    }
  }

  @override
  bool shouldRepaint(_WreathPainter old) =>
      old.grown != grown ||
      old.stem != stem ||
      old.place != place ||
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
    this.until,
  });
  final List<double> values;

  /// The last column that has happened; the ones after it are still to come.
  final int? until;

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
                    until: widget.until,
                    veil: p.background,
                    place: Biome.of(p.seed),
                    dark: p.dark,
                    gain: p.leaf,
                    loss: p.clay,
                    line: Color.lerp(p.card, p.ink, .3)!,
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

/// The month as a piece of land in the theme's place. The running balance
/// is the height of the land: what is kept rises into hills, where more went
/// out than came in the land sinks below the water line and a lake forms.
class _MeadowPainter extends CustomPainter {
  _MeadowPainter({
    required this.values,
    required this.grown,
    required this.picked,
    required this.until,
    required this.veil,
    required this.place,
    required this.dark,
    required this.gain,
    required this.loss,
    required this.line,
  });
  final List<double> values;
  final double grown;
  final int? picked;
  final int? until;
  final Color veil;
  final Biome place;
  final bool dark;
  final Color gain;
  final Color loss;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final box =
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(16));
    canvas
      ..save()
      ..clipRRect(box);
    final tone = place.tone(dark ? 21 : 13);
    canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              tone.top.withValues(alpha: .55),
              tone.bottom.withValues(alpha: .35),
            ],
          ).createShader(Offset.zero & size));

    var sum = 0.0;
    final level = [for (final v in values) sum += v];
    final up = level.fold<double>(0, math.max);
    final down = -level.fold<double>(0, math.min);
    final share = up + down == 0 ? .62 : (up / (up + down)).clamp(.3, .75);
    final water = size.height * share;
    final room = math.max(up, down);
    final scale = room == 0
        ? 0.0
        : math.min(up == 0 ? double.infinity : (water - 26) / up,
            down == 0 ? double.infinity : (size.height - water - 14) / down);
    final slot = size.width / values.length;
    final rise = Curves.easeOutCubic.transform(grown);
    // The land is drawn a little softened, so that a big day is a slope and
    // not a wall.
    final soft = [
      for (var i = 0; i < level.length; i++)
        () {
          var total = 0.0, weight = 0.0;
          for (var k = -2; k <= 2; k++) {
            final j = (i + k).clamp(0, level.length - 1);
            final w = 3.0 - k.abs();
            total += level[j] * w;
            weight += w;
          }
          return total / weight;
        }()
    ];
    Offset at(int i) => Offset(slot * (i + .5), water - soft[i] * scale * rise);

    // A low far range gives the land its place.
    final far = Path()..moveTo(0, size.height);
    for (var k = 0; k <= 40; k++) {
      final u = k / 40;
      far.lineTo(size.width * u, place.farLine(u, water - 18, 10, .6));
    }
    canvas.drawPath(far..lineTo(size.width, size.height),
        Paint()..color = tone.hillBack.withValues(alpha: .55));

    // The water line, and the lake below it.
    canvas.drawRect(Rect.fromLTRB(0, water, size.width, size.height),
        Paint()..color = place.water.withValues(alpha: dark ? .55 : .7));

    // The land, smooth from day to day.
    final points = [
      Offset(0, at(0).dy),
      for (var i = 0; i < values.length; i++) at(i),
      Offset(size.width, at(values.length - 1).dy),
    ];
    final land = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final a = points[i - 1], b = points[i];
      final mid = (a.dx + b.dx) / 2;
      land.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
    }
    land
      ..lineTo(size.width, size.height)
      ..close();
    // By the sea the near hills are the sea itself, so the land is a beach.
    canvas.drawPath(
        land,
        Paint()
          ..color = place == Biome.ocean
              ? Color(dark ? 0xFF9C8A62 : 0xFFE2C98F)
              : tone.hillFront);

    // Small waves on the open water.
    final wave = Paint()
      ..color = Colors.white.withValues(alpha: .55)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.4;
    for (var i = 0; i < values.length; i += 3) {
      final p = at(i);
      if (p.dy > water + 10) {
        final y = water + (p.dy - water) * .45;
        canvas.drawArc(
            Rect.fromCenter(center: Offset(p.dx, y), width: 10, height: 5),
            math.pi * 1.1,
            math.pi * .8,
            false,
            wave);
      }
    }

    // The plant of the place on the highest hill.
    if (up > 0 && rise > .3) {
      var top = 0;
      for (var i = 1; i < level.length; i++) {
        if (level[i] > level[top]) top = i;
      }
      place.paintPlant(canvas, at(top) + const Offset(0, 2), rise, 26, tone,
          dark ? 21 : 13, 0);
    }

    // Days on which money moved.
    for (var i = 0; i < values.length; i++) {
      if (values[i] == 0) continue;
      final p = at(i);
      canvas
        ..drawCircle(p, picked == i ? 6 : 4, Paint()..color = Colors.white)
        ..drawCircle(p, picked == i ? 4 : 2.6,
            Paint()..color = values[i] > 0 ? gain : loss);
    }

    // What is still to come lies under a light mist.
    if (until case final last? when last < values.length - 1) {
      canvas.drawRect(
          Rect.fromLTRB(slot * (last + 1), 0, size.width, size.height),
          Paint()..color = veil.withValues(alpha: .6));
    }

    if (picked case final i?) {
      final p = at(i);
      canvas.drawLine(
          Offset(p.dx, 0),
          Offset(p.dx, size.height),
          Paint()
            ..color = line
            ..strokeWidth = 1.2);
      if (values[i] == 0) {
        canvas.drawCircle(p, 3.5, Paint()..color = line);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MeadowPainter old) =>
      old.grown != grown ||
      old.picked != picked ||
      old.values != values ||
      old.until != until ||
      old.place != place ||
      old.dark != dark;
}
