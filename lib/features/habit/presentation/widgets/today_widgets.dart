import 'package:flutter/material.dart';

import '../../../games/presentation/widgets/decision_eggs_card.dart';
import 'circadian_sky_card.dart';
import 'mood_today_card.dart';

/// The widget area on top of the Today screen: one card at a time, swipe to
/// reach the next.
class TodayWidgets extends StatefulWidget {
  const TodayWidgets({
    super.key,
    required this.onOpenMood,
    required this.onOpenMoodAnalysis,
  });
  final VoidCallback onOpenMood;
  final VoidCallback onOpenMoodAnalysis;

  @override
  State<TodayWidgets> createState() => _TodayWidgetsState();
}

class _TodayWidgetsState extends State<TodayWidgets> {
  /// Survives the card being scrolled out of the list and rebuilt.
  static int _lastPage = 0;
  late final _pages = PageController(initialPage: _lastPage);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final names = isTr
        ? const ['Günün ritmi', 'Ruh hali', 'Karar yumurtaları']
        : const ['Daily rhythm', 'Mood', 'Decision eggs'];
    final cards = [
      const CircadianSkyCard(),
      MoodTodayCard(
        onOpenDetails: widget.onOpenMood,
        onOpenAnalysis: widget.onOpenMoodAnalysis,
      ),
      const DecisionEggsCard(),
    ];
    // The cards have a fixed height, so let them grow with large text.
    const maxScale = 1.4;
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: maxScale,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 168 * scale.clamp(1.0, maxScale),
            child: PageView.builder(
              controller: _pages,
              itemCount: cards.length,
              onPageChanged: (i) => setState(() => _lastPage = i),
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border:
                        Border.all(color: cs.onSurface.withValues(alpha: .07)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: cards[i],
                  ),
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final (i, name) in names.indexed)
                Semantics(
                  button: true,
                  selected: i == _lastPage,
                  label: name,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _pages.animateToPage(
                      i,
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 10),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        width: i == _lastPage ? 18 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: i == _lastPage
                              ? cs.primary
                              : cs.onSurface.withValues(alpha: .18),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
