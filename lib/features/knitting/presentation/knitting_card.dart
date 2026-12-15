import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/nature/nature.dart';
import '../../habit/presentation/widgets/today_widgets.dart';
import '../knitting_repository.dart';
import 'knit_garment.dart';
import 'knitting_labels.dart';
import 'knitting_screen.dart';

/// What is on the needles, among the scenes of the Today page.
class KnittingCard extends StatefulWidget {
  const KnittingCard({super.key, this.inset = EdgeInsets.zero});

  /// What the page needs of the scene for itself.
  final EdgeInsets inset;

  @override
  State<KnittingCard> createState() => _KnittingCardState();
}

class _KnittingCardState extends State<KnittingCard> {
  final _basket = KnittingRepository.instance;

  @override
  void initState() {
    super.initState();
    _basket.initialize();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _basket,
        builder: (context, _) {
          final p = NaturePalette(context);
          final words = KnitWords(context);
          final piece = _basket.current;
          final done = piece.finished != null;
          final today = _basket.today.stitches;
          final detail = done
              ? (words.tr
                  ? 'Dokun, dolabına as.'
                  : 'Tap to hang it in your wardrobe.')
              : today == 0
                  ? (words.tr
                      ? 'Alışkanlık ve odak örer. Rengi ruh halin, deseni son kaydın verir.'
                      : 'Habits and focus knit. Your mood gives the colour, your last entry the pattern.')
                  : (words.tr
                      ? 'Bugün $today ilmek attın.'
                      : '$today stitches today.');
          return Semantics(
            button: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const KnittingScreen())),
              child: TweenAnimationBuilder<double>(
                // A new piece starts at its own progress.
                key: ValueKey((piece.kind, _basket.finished.length, done)),
                tween: Tween(end: piece.progress),
                duration: growTime(context, 1800),
                curve: Curves.easeInOutCubic,
                builder: (context, progress, child) => KnitScene(
                  piece: piece,
                  progress: progress,
                  ground: widget.inset.bottom + 34,
                  yarn: done ? null : yarnOf(piece, _basket.tone),
                  garment: (size) {
                    final side = math.min(
                        size.height - widget.inset.vertical - 14,
                        size.width * .38);
                    return Rect.fromLTWH(
                        size.width - side - 34,
                        size.height - widget.inset.bottom - side - 4,
                        side,
                        side);
                  },
                  child: child!,
                ),
                child: Padding(
                  padding:
                      widget.inset + const EdgeInsets.fromLTRB(24, 14, 24, 0),
                  child: FractionallySizedBox(
                    alignment: Alignment.topLeft,
                    widthFactor: .5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(words.title(piece),
                            maxLines: 2, style: sceneTitle(p.ink)),
                        const SizedBox(height: 4),
                        Flexible(
                          child: Text(
                            detail,
                            overflow: TextOverflow.fade,
                            style: TextStyle(
                                fontSize: 15,
                                height: 1.35,
                                color: p.ink.withValues(alpha: .84)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
}
