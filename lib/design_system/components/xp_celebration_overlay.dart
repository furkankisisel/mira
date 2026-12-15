import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../nature/biome.dart';
import '../nature/nature.dart';
import '../nature/place_marks.dart';

/// Experience that was earned: a small stone of the page drops in from the
/// top, the plant of the theme's place grows in it, and a few pieces of the
/// place (leaves, fish, sparks of lava) rise from it before it goes again.
class XpCelebrationToast extends StatefulWidget {
  const XpCelebrationToast({
    super.key,
    required this.amount,
    required this.primaryColor,
  });
  final int amount;

  /// Kept for callers; the colours come from the theme's place.
  final Color primaryColor;

  @override
  State<XpCelebrationToast> createState() => _XpCelebrationToastState();
}

class _XpCelebrationToastState extends State<XpCelebrationToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..forward();

  @override
  void initState() {
    super.initState();
    HapticFeedback.lightImpact();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final place = Biome.at(context);
    final l10n = AppLocalizations.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        // In for a fifth, still for most of the time, out for the last.
        final come = Curves.easeOutBack.transform((t / .18).clamp(0.0, 1.0));
        final go =
            Curves.easeInCubic.transform(((t - .84) / .16).clamp(0.0, 1.0));
        final shown = (come - go).clamp(0.0, 1.0);
        final grow =
            Curves.easeOutCubic.transform(((t - .1) / .4).clamp(0.0, 1.0));
        return Opacity(
          opacity: shown,
          child: Transform.translate(
            offset: Offset(0, reduce ? 0 : -28 * (1 - come) - 20 * go),
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 6, 18, 6),
              decoration: BoxDecoration(
                color: p.card,
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: p.dark ? .35 : .12),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: CustomPaint(
                      painter: _GainPainter(
                        place: place,
                        grow: reduce ? 1 : grow,
                        rise: reduce ? 0 : t,
                        dark: p.dark,
                        disc: Color.lerp(p.card, place.trackOn(p.dark), .16)!,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    l10n.xpEarned(widget.amount),
                    // Above the pages there is no text style to take after.
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      color: p.ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.none,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GainPainter extends CustomPainter {
  _GainPainter({
    required this.place,
    required this.grow,
    required this.rise,
    required this.dark,
    required this.disc,
  });
  final Biome place;
  final double grow;
  final double rise;
  final bool dark;
  final Color disc;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawCircle(c, size.width / 2, Paint()..color = disc);
    canvas
      ..save()
      ..clipPath(Path()..addOval(Offset.zero & size));
    final hour = dark ? 21.0 : 13.0;
    place.paintPlant(canvas, Offset(c.dx, size.height - 6), grow,
        size.height * .62, place.tone(hour), hour, 0);
    canvas.restore();

    // Pieces of the place rise out of the stone and fade.
    final palette = place.palette;
    for (var i = 0; i < 4; i++) {
      final k = ((rise - .15 - i * .06) / .55).clamp(0.0, 1.0);
      if (k <= 0 || k >= 1) continue;
      final side = (i.isEven ? -1 : 1) * (6 + i * 3.0);
      final at = c + Offset(side * k, -size.height * .2 - k * 24);
      paintPlaceToken(
          canvas,
          place,
          at,
          -math.pi / 2 + side * .04,
          8 * (1 - k * .4),
          4 * (1 - k * .4),
          palette[i % palette.length].withValues(alpha: 1 - k),
          rise);
    }
  }

  @override
  bool shouldRepaint(_GainPainter old) =>
      old.grow != grow || old.rise != rise || old.place != place;
}
