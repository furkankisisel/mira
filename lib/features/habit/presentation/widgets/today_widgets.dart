import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design_system/nature/nature.dart';
import '../../../../design_system/nature/nature_page.dart';
import '../../../../design_system/nature/nature_sheet.dart';
import '../../../games/presentation/widgets/decision_eggs_card.dart';
import '../../../knitting/presentation/knit_garment.dart';
import '../../../knitting/presentation/knitting_card.dart';
import '../../../mood/presentation/mood_weather.dart';
import '../../../rhythm/presentation/widgets/sky_painter.dart';
import 'circadian_sky_card.dart';
import 'mood_today_card.dart';
import 'today_scenes.dart';

/// What is written over a scene of the Today page.
TextStyle sceneTitle(Color ink) => TextStyle(
      fontSize: 24,
      height: 1.2,
      fontWeight: FontWeight.w600,
      letterSpacing: -.7,
      color: ink,
    );

/// The Today page. Its top is a scene that reaches behind the clock and the
/// title; a swipe leads to the next one.
class TodayPage extends StatefulWidget {
  const TodayPage({
    super.key,
    required this.header,
    required this.headerHeight,
    required this.onOpenMood,
    required this.onOpenMoodAnalysis,
    required this.onOpenGoals,
    required this.onOpenWeek,
    required this.itemCount,
    required this.itemBuilder,
  });

  /// The title and the tabs, in the colour that is readable on the scene.
  final Widget Function(Color ink) header;

  /// Without the space for the clock.
  final double headerHeight;
  final VoidCallback onOpenMood;
  final VoidCallback onOpenMoodAnalysis;
  final VoidCallback onOpenGoals;
  final VoidCallback onOpenWeek;

  /// What follows below the scene.
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  /// Survives a visit to another page of the app.
  static int _lastPage = 0;
  late final _pages = PageController(initialPage: _lastPage);

  /// The weather of today's mood.
  final _mood = ValueNotifier<double>(MoodTodayCard.calm);

  /// The colours of the sky follow the hour.
  late final Timer _minute;

  @override
  void initState() {
    super.initState();
    _minute =
        Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _minute.cancel();
    _mood.dispose();
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The scenes have a fixed height, so let them grow with large text.
    const maxScale = 1.4;
    final scale =
        (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, maxScale);
    final clock = MediaQuery.paddingOf(context).top;
    final top = clock + widget.headerHeight;
    final inset = EdgeInsets.only(top: top, bottom: 48);
    final height = top + 158 * scale + inset.bottom;

    return ValueListenableBuilder<double>(
      valueListenable: _mood,
      builder: (context, mood, _) {
        final p = NaturePalette(context);
        final now = DateTime.now();
        final sky = SkyTone.of(context, now.hour + now.minute / 60);
        final weather = MoodWeather(mood, dark: p.dark, seed: p.seed);
        final week = WeekScene.sky(context);
        final weekDark = week.computeLuminance() < .28;
        final looks = [
          (sky.top, sky.ink, sky.isDark),
          (VisionScene.sky(context), VisionScene.ink, true),
          (
            week,
            weekDark ? const Color(0xFFF6F3EC) : const Color(0xFF26302F),
            weekDark
          ),
          (weather.top, weather.ink, weather.isDark),
          (KnitScene.sky(p), p.ink, p.dark),
          (DecisionEggsCard.sky(p), p.ink, p.dark),
        ];
        final (color, _, dark) = looks[_lastPage];
        return ScenePage(
          sky: color,
          darkSky: dark,
          sceneHeight: height - clock - 24,
          bottom: 32,
          children: [
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: maxScale,
              child: SizedBox(
                height: height,
                child: ClipPath(
                  clipper: const ShoreClipper(),
                  child: _scenes(inset, [for (final (_, ink, _) in looks) ink]),
                ),
              ),
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < widget.itemCount; i++)
              Builder(builder: (context) => widget.itemBuilder(context, i)),
          ],
        );
      },
    );
  }

  Widget _scenes(EdgeInsets inset, List<Color> inks) {
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final names = isTr
        ? const [
            'Günün ritmi',
            'Hedefin',
            'Bu hafta',
            'Ruh hali',
            'Örgü sepeti',
            'Karar yumurtaları'
          ]
        : const [
            'Daily rhythm',
            'Your goal',
            'This week',
            'Mood',
            'Knitting basket',
            'Decision eggs'
          ];
    final scenes = [
      CircadianSkyCard(inset: inset),
      VisionScene(inset: inset, onOpen: widget.onOpenGoals),
      WeekScene(inset: inset, onOpen: widget.onOpenWeek),
      MoodTodayCard(
        inset: inset,
        weather: _mood,
        onOpenDetails: widget.onOpenMood,
        onOpenAnalysis: widget.onOpenMoodAnalysis,
      ),
      KnittingCard(inset: inset),
      DecisionEggsCard(inset: inset),
    ];
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _pages,
          itemCount: scenes.length,
          onPageChanged: (i) => setState(() => _lastPage = i),
          itemBuilder: (context, i) => scenes[i],
        ),
        AnimatedBuilder(
          animation: _pages,
          builder: (context, _) {
            final at = _pages.hasClients && _pages.position.haveDimensions
                ? _pages.page!.clamp(0.0, inks.length - 1.0)
                : _lastPage.toDouble();
            final ink = Color.lerp(
                inks[at.floor()], inks[at.ceil()], at - at.floorToDouble())!;
            return Stack(
              children: [
                Positioned(
                  top: inset.top - widget.headerHeight,
                  left: 0,
                  right: 0,
                  child: widget.header(ink),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 18,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final (i, name) in names.indexed) _dot(i, name, ink),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _dot(int i, String name, Color ink) => Semantics(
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
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: i == _lastPage ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: ink.withValues(alpha: i == _lastPage ? .85 : .32),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      );
}
