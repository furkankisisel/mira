import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mira/design_system/theme/app_theme.dart';
import 'package:mira/design_system/theme/theme_variations.dart';
import 'package:mira/features/knitting/knitting_repository.dart';
import 'package:mira/features/mood/data/detailed_mood_repository.dart';
import 'package:mira/features/mood/data/mood_models.dart';
import 'package:mira/features/mood/mood_screen.dart';
import 'package:mira/features/mood/presentation/mood_tone.dart';
import 'package:mira/features/onboarding/presentation/onboarding_story_widgets.dart';
import 'package:mira/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the strip runs from the worst mood to the best', () {
    expect(MoodTone.level(0), MoodLevel.terrible);
    expect(MoodTone.level(.49), MoodLevel.neutral);
    expect(MoodTone.level(1), MoodLevel.excellent);
    expect(MoodTone.color(0), MoodTone.stops.first);
    expect(MoodTone.color(1), MoodTone.stops.last);
    expect(MoodTone.weather(.5), 2);
  });

  test('entries from the time of the faces keep their colour', () {
    final old = MoodEntry.fromJson({
      'id': 'a',
      'timestamp': '2026-12-01T10:00:00.000',
      'mood': 3,
      'reason': 0,
      'journalText': '',
    });
    expect(old.tone, isNull);
    expect(old.value, .75);
    final copy = MoodEntry.fromJson(MoodEntry(
      id: 'b',
      timestamp: DateTime(2026, 12, 2),
      mood: MoodLevel.bad,
      tone: .3,
      subEmotions: const [],
      reason: ReasonCategory.other,
      journalText: '',
    ).toJson());
    expect(copy.value, .3);
  });

  testWidgets('a mood is chosen on the strip and dyes the yarn',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await KnittingRepository.instance.reload();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 860);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(ThemeVariant.cotton),
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const MoodScreen(),
    ));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    // Nothing more is asked before the strip was touched.
    expect(find.byType(OnboardingAction), findsNothing);
    final bar = tester.getRect(find.byType(MoodToneBar));
    await tester.dragFrom(
        bar.centerLeft + const Offset(30, -10), Offset(bar.width - 40, 0));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('Mükemmel'), findsWidgets);
    await tester.tap(find.byType(OnboardingAction));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    final saved =
        (await DetailedMoodRepository().getMoodEntriesForDate(DateTime.now()))
            .single;
    expect(saved.mood, MoodLevel.excellent);
    expect(saved.tone, greaterThan(.9));
    expect(KnittingRepository.instance.tone, saved.tone);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
