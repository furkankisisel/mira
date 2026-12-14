import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mira/features/rhythm/domain/live_rhythm_model.dart';
import 'package:mira/features/rhythm/domain/rhythm_analyzer_service.dart';
import 'package:mira/features/rhythm/domain/rhythm_questions.dart';
import 'package:mira/features/rhythm/presentation/rhythm_onboarding_screen.dart';
import 'package:mira/features/rhythm/presentation/rhythm_results_screen.dart';
import 'package:mira/l10n/app_localizations.dart';

Future<void> _show(WidgetTester tester, Widget home, {bool small = false}) {
  if (small) {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }
  return tester.pumpWidget(MaterialApp(
    locale: const Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: ThemeData(brightness: small ? Brightness.dark : Brightness.light),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        disableAnimations: true,
        textScaler: TextScaler.linear(small ? 1.6 : 1),
      ),
      child: child!,
    ),
    home: home,
  ));
}

void main() {
  final button = find.byType(FilledButton);
  VoidCallback? action(WidgetTester t) =>
      t.widget<FilledButton>(button).onPressed;

  testWidgets('every question waits for an answer and keeps it', (t) async {
    await _show(t, const RhythmOnboardingScreen());
    for (final q in RhythmQuestions.questions) {
      expect(action(t), isNull);
      await t.tap(find.byKey(ValueKey('rhythm_${q.id}_1')));
      await t.pump();
      expect(action(t), isNotNull);
      if (q != RhythmQuestions.questions.last) {
        await t.tap(button);
        await t.pumpAndSettle();
      }
    }
    await t.tap(find.byIcon(Icons.arrow_back_rounded));
    await t.pumpAndSettle();
    expect(action(t), isNotNull);
  });

  testWidgets('nothing overflows on a small screen with large text', (t) async {
    await _show(t, const RhythmOnboardingScreen(), small: true);
    expect(t.takeException(), isNull);
    for (final answers in [0, 2, 3]) {
      await _show(
        t,
        RhythmResultsScreen(
          profile: RhythmAnalyzerService().analyze(
              {for (final q in RhythmQuestions.questions) q.id: answers}),
        ),
        small: true,
      );
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    }
  });

  test('the answers lead to all three rhythms', () {
    ChronoType type(List<int> answers) => RhythmAnalyzerService().analyze({
          for (final (i, q) in RhythmQuestions.questions.indexed)
            q.id: answers[i],
        }).chronoType;
    expect(type([0, 3, 0, 0, 0]), ChronoType.morning);
    expect(type([2, 1, 2, 1, 1]), ChronoType.intermediate);
    expect(type([4, 0, 4, 4, 3]), ChronoType.evening);
  });
}
