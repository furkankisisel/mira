import 'package:flutter/material.dart';

/// The colour of the chosen theme, for everything that is painted and not
/// built from the colour scheme: scenes, plants and pages.
class ThemeTint extends ThemeExtension<ThemeTint> {
  const ThemeTint(this.seed);
  final Color seed;

  /// The colour of the first theme, for pages outside the app's own theme.
  static const fallback = Color(0xFF5B6B4F);

  static Color of(BuildContext context) =>
      Theme.of(context).extension<ThemeTint>()?.seed ?? fallback;

  /// [color] with its hue moved towards the theme. It stays as light or dark
  /// as it was, so what is written on it stays readable.
  static Color pull(Color color, Color seed, double amount) {
    final from = HSLColor.fromColor(color);
    final to = HSLColor.fromColor(seed);
    final light = color.computeLuminance();
    var target = to.withLightness(from.lightness).toColor();
    // The same lightness looks darker in blue than in yellow.
    for (var i = 0; i < 4; i++) {
      final now = target.computeLuminance();
      if ((now - light).abs() < .005) break;
      target = now > light
          ? Color.lerp(target, Colors.black, (now - light) / (now + .05) * .5)!
          : Color.lerp(target, Colors.white, (light - now) / (1.05 - now))!;
    }
    return Color.lerp(color, target, amount)!.withValues(alpha: color.a);
  }

  @override
  ThemeTint copyWith({Color? seed}) => ThemeTint(seed ?? this.seed);

  @override
  ThemeTint lerp(ThemeTint? other, double t) =>
      ThemeTint(Color.lerp(seed, other?.seed, t) ?? seed);
}
