import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/personality_report.dart';
import 'onboarding_story_widgets.dart';

/// The colours of one side of the personality, or of the app itself for null.
class SideColors {
  SideColors.of(this.palette, this.strong);

  SideColors(this.palette, PersonalitySide? side)
      : strong = switch (side) {
          PersonalitySide.curiosity =>
            palette.dark ? const Color(0xFFE3B95F) : const Color(0xFFD9A23A),
          PersonalitySide.structure =>
            palette.dark ? const Color(0xFFA3BF9A) : const Color(0xFF6F9069),
          PersonalitySide.people =>
            palette.dark ? const Color(0xFFE0A288) : const Color(0xFFCB7556),
          PersonalitySide.cooperation =>
            palette.dark ? const Color(0xFFC3A5CC) : const Color(0xFF96749F),
          PersonalitySide.calm =>
            palette.dark ? const Color(0xFF93BFC2) : const Color(0xFF5B9196),
          null =>
            palette.dark ? const Color(0xFFA3BF9A) : const Color(0xFF6F9069),
        };

  final OnboardingPalette palette;

  /// Petals, dots and other shapes.
  final Color strong;

  Color _on(Color base, double amount) => Color.lerp(base, strong, amount)!;

  /// The sky behind a scene.
  Color get field => _on(palette.background, palette.dark ? .22 : .34);

  /// The far hill.
  Color get hill => _on(palette.background, palette.dark ? .34 : .56);

  /// The round window a scene is drawn in.
  Color get disc => palette.dark
      ? _on(palette.background, .44)
      : Color.lerp(field, Colors.white, .58)!;

  /// Behind a piece of text.
  Color get tint => _on(palette.background, palette.dark ? .13 : .13);

  /// Dark enough to read as text on [tint] and on the background.
  Color get text =>
      palette.dark ? strong : Color.lerp(strong, palette.ink, .5)!;
}

/// A coloured sky over two hills. The near hill has the colour of the page, so
/// whatever follows appears to stand on it.
class HillBackdrop extends StatelessWidget {
  const HillBackdrop({
    super.key,
    required this.colors,
    required this.height,
    this.phase = 0,
  });
  final SideColors colors;
  final double height;

  /// Where along the hills we are; changing it moves past them.
  final double phase;

  /// The near hill at [u] (the phase plus the part of the width), measured from
  /// the bottom.
  static double groundAt(double u) =>
      -22 + 13 * math.sin(u * 2.7 + 3.4) + 4 * math.sin(u * 6.3);

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          size: Size(double.infinity, math.max(0, height)),
          painter: _HillPainter(
            sky: colors.field,
            hill: colors.hill,
            ground: colors.palette.background,
            phase: phase,
          ),
        ),
      );
}

class _HillPainter extends CustomPainter {
  _HillPainter({
    required this.sky,
    required this.hill,
    required this.ground,
    required this.phase,
  });
  final Color sky;
  final Color hill;
  final Color ground;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    // The near hill reaches lower than the rest, so that no edge shows.
    final end = math.max(0.0, size.height - 4);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, end), Paint()..color = sky);
    void range(Color color, double base, double bottom,
        double Function(double u) wave) {
      final path = Path()..moveTo(0, bottom);
      for (var i = 0; i <= 48; i++) {
        path.lineTo(size.width * i / 48, size.height - base + wave(i / 48));
      }
      path.lineTo(size.width, bottom);
      canvas.drawPath(path, Paint()..color = color);
    }

    // The far hills pass more slowly than the near one.
    range(hill, 58, end, (x) {
      final u = phase * .5 + x;
      return 20 * math.sin(u * 3.4 + .4) + 7 * math.sin(u * 7.1 + 2);
    });
    range(ground, 22, size.height, (x) {
      final u = phase + x;
      return 13 * math.sin(u * 2.7 + 3.4) + 4 * math.sin(u * 6.3);
    });
  }

  @override
  bool shouldRepaint(_HillPainter old) =>
      old.phase != phase ||
      old.sky != sky ||
      old.hill != hill ||
      old.ground != ground;
}
