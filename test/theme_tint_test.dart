import 'dart:math' as math;

import 'dart:ui' show PictureRecorder;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mira/design_system/nature/biome.dart';
import 'package:mira/design_system/nature/landscape.dart';
import 'package:mira/design_system/nature/nature.dart';
import 'package:mira/design_system/nature/nature_form.dart';
import 'package:mira/design_system/theme/theme_tint.dart';
import 'package:mira/design_system/theme/theme_variations.dart';
import 'package:mira/features/rhythm/presentation/widgets/sky_painter.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + .05) / (math.min(x, y) + .05);
}

/// Every theme has to be seen everywhere, and every theme has to stay readable.
void main() {
  Future<NaturePalette> palette(
      WidgetTester tester, ThemeVariant variant, bool dark) async {
    late NaturePalette p;
    await tester.pumpWidget(MaterialApp(
      themeAnimationDuration: Duration.zero,
      theme:
          dark ? ThemeVariations.dark(variant) : ThemeVariations.light(variant),
      home: Builder(builder: (context) {
        p = NaturePalette(context);
        return const SizedBox();
      }),
    ));
    return p;
  }

  for (final dark in [false, true]) {
    testWidgets('text and controls are readable in every theme, dark: $dark',
        (tester) async {
      final backgrounds = <Color>{};
      for (final variant in ThemeVariations.variants) {
        final p = await palette(tester, variant, dark);
        backgrounds.add(p.background);
        expect(contrast(p.ink, p.background), greaterThan(10),
            reason: '$variant');
        expect(contrast(p.ink, p.card), greaterThan(10), reason: '$variant');
        expect(contrast(p.muted, p.background), greaterThan(4.5),
            reason: '$variant');
        expect(contrast(p.muted, p.card), greaterThan(4.5), reason: '$variant');
        // A filled button with its icon, and the accent as a mark on the page.
        expect(contrast(inkOn(p.accent), p.accent), greaterThan(3),
            reason: '$variant');
        expect(contrast(p.accent, p.background), greaterThan(3),
            reason: '$variant');
        expect(contrast(p.text(p.accent), p.background), greaterThan(4.5),
            reason: '$variant');
      }
      // Each theme has a page of its own.
      expect(backgrounds, hasLength(ThemeVariations.variants.length));
    });
  }

  test('the sky of every place stays readable at every hour', () {
    for (final hour in [3.0, 7.0, 11.0, 17.5, 19.5, 22.5]) {
      final sky = SkyTone.at(hour);
      for (final variant in ThemeVariations.variants) {
        final tinted = sky.tinted(variant.config.primary);
        // What is written on the sky keeps its colour.
        expect(tinted.isDark, sky.isDark, reason: '$variant at $hour');
        expect(contrast(tinted.ink, tinted.top),
            greaterThan(math.min(4.5, contrast(sky.ink, sky.top) * .9)),
            reason: '$variant at $hour');
      }
    }
  });

  test('the skies of two themes differ', () {
    final noon = SkyTone.at(12);
    final warm = noon.tinted(ThemeVariant.terracotta.config.primary).top;
    final cold = noon.tinted(ThemeVariant.fjord.config.primary).top;
    expect((warm.r - cold.r).abs() + (warm.b - cold.b).abs(), greaterThan(.08));
  });

  testWidgets('pages outside the app theme fall back to the first theme',
      (tester) async {
    late Color seed;
    await tester.pumpWidget(Builder(builder: (context) {
      seed = ThemeTint.of(context);
      return const SizedBox();
    }));
    expect(seed, ThemeTint.fallback);
  });

  test('every theme has a place of its own', () {
    final places = {
      for (final variant in ThemeVariations.variants)
        Biome.of(variant.config.primary)
    };
    expect(places, hasLength(ThemeVariations.variants.length));
    expect(Biome.of(ThemeVariant.terracotta.config.primary), Biome.desert);
    expect(Biome.of(ThemeVariant.fjord.config.primary), Biome.ocean);
    expect(Biome.of(ThemeVariant.basalt.config.primary), Biome.volcano);
  });

  test('every place can be painted at every hour and size', () {
    for (final variant in ThemeVariations.variants) {
      for (final hour in [3.0, 7.0, 12.0, 19.5]) {
        for (final grown in [0.0, .5, 1.0]) {
          final recorder = PictureRecorder();
          paintLandscape(Canvas(recorder), const Rect.fromLTWH(0, 0, 360, 220),
              hour: hour,
              seed: variant.config.primary,
              sun: .4,
              grown: grown,
              wind: .3,
              more: const [(.2, .6, .8)]);
          recorder.endRecording().dispose();
        }
      }
    }
  });
}
