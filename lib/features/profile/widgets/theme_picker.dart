import 'package:flutter/material.dart';

import '../../../design_system/nature/landscape.dart';
import '../../../design_system/nature/nature.dart';
import '../../../design_system/nature/nature_form.dart';
import '../../../design_system/theme/theme_variations.dart';

/// Every theme as a small view of the app in its colours.
class ThemePicker extends StatelessWidget {
  const ThemePicker({
    super.key,
    required this.selected,
    required this.locked,
    required this.onSelected,
  });
  final ThemeVariant selected;
  final bool Function(ThemeVariant) locked;
  final ValueChanged<ThemeVariant> onSelected;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        const gap = 14.0;
        final large = MediaQuery.textScalerOf(context).scale(16) > 24;
        final width = large ? box.maxWidth : (box.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: 18,
          children: [
            for (final variant in ThemeVariations.variants)
              SizedBox(width: width, child: _view(context, variant)),
          ],
        );
      });

  Widget _view(BuildContext context, ThemeVariant variant) {
    final p = NaturePalette(context);
    final chosen = variant == selected;
    final config = variant.config;
    final paper = p.dark ? config.darkBackground : config.lightBackground;
    return Semantics(
      button: true,
      selected: chosen,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => onSelected(variant),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: growTime(context, 200),
              height: 104,
              width: double.infinity,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                    color: chosen ? p.ink : p.ink.withValues(alpha: 0),
                    width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: CustomPaint(
                  painter: _ViewPainter(config.primary, paper, p.dark),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
              child: Text(variant.getDisplayName(context),
                  style: FormText.option(p).copyWith(fontSize: 16)),
            ),
            if (locked(variant))
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text('Premium', style: FormText.detail(p)),
              ),
          ],
        ),
      ),
    );
  }
}

class _ViewPainter extends CustomPainter {
  _ViewPainter(this.seed, this.paper, this.dark);
  final Color seed;
  final Color paper;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = paper);
    final scene = Rect.fromLTWH(0, 0, size.width, size.height * .74);
    canvas
      ..save()
      ..clipRect(scene);
    paintLandscape(
      canvas,
      scene,
      hour: dark ? 22.5 : 11,
      seed: seed,
      sun: .25,
      grown: 1,
      wind: 0,
      treeAt: .72,
      treeSize: 1.7,
      arch: .8,
    );
    canvas
      ..restore()
      // The button of the app.
      ..drawCircle(Offset(size.width - 22, size.height - 14), 7,
          Paint()..color = dark ? Color.lerp(seed, Colors.white, .42)! : seed);
  }

  @override
  bool shouldRepaint(_ViewPainter old) =>
      old.seed != seed || old.paper != paper || old.dark != dark;
}
