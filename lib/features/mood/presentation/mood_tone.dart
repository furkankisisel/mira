import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../knitting/presentation/knit_garment.dart';
import '../data/mood_models.dart';

/// A mood as a colour: 0 is the worst day, 1 the best. The colour of the
/// moment is also the colour of the yarn.
abstract final class MoodTone {
  /// From a stormy night through rain, still water and green fields to
  /// honey, sunset and a rose sky.
  static const stops = [
    Color(0xFF34304F), // night
    Color(0xFF5A4579), // plum
    Color(0xFF7A5C93), // lilac storm
    Color(0xFF4F6FA6), // rain
    Color(0xFF4F8FB0), // lake
    Color(0xFF4F9C98), // teal
    Color(0xFF79AE86), // sage
    Color(0xFFA7BE6A), // meadow
    Color(0xFFD6C25A), // straw
    Color(0xFFF0B04A), // honey
    Color(0xFFF2894F), // tangerine
    Color(0xFFE9655E), // coral
    Color(0xFFE0577E), // rose
  ];

  static Color color(double tone) {
    final at = tone.clamp(0.0, 1.0) * (stops.length - 1);
    final i = at.floor().clamp(0, stops.length - 2);
    return Color.lerp(stops[i], stops[i + 1], at - i)!;
  }

  static MoodLevel level(double tone) =>
      MoodLevel.values[(tone.clamp(0.0, 1.0) * 4).round()];

  /// What the weather scenes take: 0 a storm, 4 a clear sky.
  static double weather(double tone) => tone.clamp(0.0, 1.0) * 4;

  static double of(MoodLevel level) => level.index / 4;
}

extension MoodEntryTone on MoodEntry {
  /// The colour that was chosen, or for an entry from the time of the faces,
  /// the colour of its face.
  double get value => tone ?? MoodTone.of(mood);
}

/// The colour of a mood as a small ball of yarn.
class MoodSwatch extends StatelessWidget {
  const MoodSwatch(this.tone, {super.key, required this.size});
  final double tone;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _SwatchPainter(tone));
}

class _SwatchPainter extends CustomPainter {
  const _SwatchPainter(this.tone);
  final double tone;

  @override
  void paint(Canvas canvas, Size size) => paintYarnBall(
      canvas,
      size.center(Offset.zero),
      size.shortestSide / 2,
      MoodTone.color(tone),
      tone * 3);

  @override
  bool shouldRepaint(_SwatchPainter old) => old.tone != tone;
}

/// The strip of colours a mood is chosen on: the worst at the left, the best
/// at the right. Where the finger stops is the colour of the day.
class MoodToneBar extends StatefulWidget {
  const MoodToneBar({
    super.key,
    required this.value,
    required this.onChanged,
    required this.onChangeEnd,
    required this.ink,
    this.worst,
    this.best,
    this.semanticLabel,
    this.valueLabel,
  });

  /// Null while nothing was chosen.
  final double? value;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;
  final Color ink;
  final String? worst;
  final String? best;
  final String? semanticLabel;
  final String Function(double tone)? valueLabel;

  @override
  State<MoodToneBar> createState() => _MoodToneBarState();
}

class _MoodToneBarState extends State<MoodToneBar> {
  static const _knob = 40.0;
  bool _held = false;

  /// Where the finger was last, before the page has drawn it.
  double? _last;

  double _at(Offset local, double width) =>
      ((local.dx - _knob / 2) / (width - _knob)).clamp(0.0, 1.0);

  void _move(double tone) {
    final old = _last ?? widget.value;
    _last = tone;
    // A little tick when the mood moves on to the next word.
    if (old == null || MoodTone.level(old) != MoodTone.level(tone)) {
      HapticFeedback.selectionClick();
    }
    widget.onChanged(tone);
  }

  void _end(double tone) {
    _last = null;
    setState(() => _held = false);
    widget.onChangeEnd(tone);
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    const step = .05;
    final end = TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: widget.ink.withValues(alpha: .78));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(builder: (context, box) {
          final width = box.maxWidth;
          return Semantics(
            slider: true,
            label: widget.semanticLabel,
            // Untouched, the strip stands in the middle.
            value: widget.valueLabel?.call(value ?? .5),
            increasedValue:
                widget.valueLabel?.call(math.min(1, (value ?? .5) + step)),
            decreasedValue:
                widget.valueLabel?.call(math.max(0, (value ?? .5) - step)),
            onIncrease: () => _end(math.min(1, (value ?? .5) + step)),
            onDecrease: () => _end(math.max(0, (value ?? .5) - step)),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (d) {
                setState(() => _held = true);
                _move(_at(d.localPosition, width));
              },
              onHorizontalDragUpdate: (d) => _move(_at(d.localPosition, width)),
              onHorizontalDragEnd: (_) => _end(_last ?? widget.value ?? .5),
              onHorizontalDragCancel: () => _end(_last ?? widget.value ?? .5),
              onTapDown: (d) {
                setState(() => _held = true);
                _move(_at(d.localPosition, width));
              },
              onTapUp: (d) => _end(_at(d.localPosition, width)),
              onTapCancel: () => setState(() => _held = false),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: CustomPaint(
                  painter: _BarPainter(value, _held, widget.ink, _knob,
                      Directionality.of(context)),
                ),
              ),
            ),
          );
        }),
        if (widget.worst != null && widget.best != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 2, 6, 0),
            child: ExcludeSemantics(
              child: Row(
                children: [
                  Expanded(child: Text(widget.worst!, style: end)),
                  const SizedBox(width: 16),
                  Expanded(
                      child: Text(widget.best!,
                          textAlign: TextAlign.end, style: end)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter(this.value, this.held, this.ink, this.knob, this.direction);
  final double? value;
  final bool held;
  final Color ink;
  final double knob;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    final track = RRect.fromLTRBR(knob / 2 - 8, mid - 9,
        size.width - knob / 2 + 8, mid + 9, const Radius.circular(9));
    canvas
      ..drawRRect(track.inflate(2.5),
          Paint()..color = Colors.white.withValues(alpha: .5))
      ..drawRRect(
          track,
          Paint()
            ..shader = const LinearGradient(colors: MoodTone.stops)
                .createShader(track.outerRect));
    final at = value;
    final x = knob / 2 + (size.width - knob) * (at ?? .5);
    final r = knob / 2 * (held ? 1.12 : 1);
    if (at == null) {
      // Where a finger could start: a ring without a colour.
      canvas.drawCircle(
          Offset(x, mid),
          r * .8,
          Paint()
            ..color = ink.withValues(alpha: .55)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5);
      return;
    }
    canvas
      ..drawCircle(Offset(x, mid + 1.5), r + 1,
          Paint()..color = Colors.black.withValues(alpha: .12))
      ..drawCircle(Offset(x, mid), r, Paint()..color = Colors.white);
    paintYarnBall(canvas, Offset(x, mid), r - 4, MoodTone.color(at), at * 6);
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.value != value || old.held != held || old.ink != ink;
}
