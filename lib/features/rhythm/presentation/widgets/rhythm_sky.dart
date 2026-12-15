import 'package:flutter/material.dart';

import '../../../../design_system/theme/theme_tint.dart';
import 'sky_painter.dart';

/// A landscape at the top of the rhythm test and its result. When [hour]
/// changes, the sun or the moon travels there the short way round.
class RhythmSky extends StatefulWidget {
  const RhythmSky({
    super.key,
    required this.hour,
    required this.height,
    required this.builder,
    this.from,
  });

  final double hour;

  /// Where the journey starts the first time.
  final double? from;
  final double height;

  /// What lies over the sky, in the colour that can be read on it.
  final Widget Function(BuildContext context, Color ink) builder;

  @override
  State<RhythmSky> createState() => _RhythmSkyState();
}

class _RhythmSkyState extends State<RhythmSky> with TickerProviderStateMixin {
  late final AnimationController _hour = AnimationController.unbounded(
      vsync: this, value: widget.from ?? widget.hour);
  late final AnimationController _drift =
      AnimationController(vsync: this, duration: const Duration(seconds: 24));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _drift.stop();
    } else if (!_drift.isAnimating) {
      _drift.repeat();
    }
    if (!_started) {
      _started = true;
      _travel();
    }
  }

  @override
  void didUpdateWidget(RhythmSky old) {
    super.didUpdateWidget(old);
    if (old.hour != widget.hour) _travel();
  }

  void _travel() {
    final way = (widget.hour - _hour.value + 12) % 24 - 12;
    final target = _hour.value + way;
    if (way == 0) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _hour.value = target;
    } else {
      _hour.animateTo(target,
          duration: const Duration(milliseconds: 1100),
          curve: Curves.easeInOutCubic);
    }
  }

  @override
  void dispose() {
    _hour.dispose();
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        height: widget.height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: SkyPainter(
                      hour: _hour,
                      drift: _drift,
                      seed: ThemeTint.of(context),
                      groundHeight: 58),
                ),
              ),
            ),
            AnimatedBuilder(
              animation: _hour,
              builder: (context, _) =>
                  widget.builder(context, SkyTone.of(context, _hour.value).ink),
            ),
          ],
        ),
      );
}
