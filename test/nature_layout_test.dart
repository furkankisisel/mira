import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mira/core/language_manager.dart';
import 'package:mira/design_system/theme/app_theme.dart';
import 'package:mira/design_system/theme/theme_variations.dart';
import 'package:mira/features/finance/data/finance_category_repository.dart';
import 'package:mira/features/finance/data/transaction_repository.dart';
import 'package:mira/features/finance/finance_analysis_screen.dart';
import 'package:mira/features/finance/finance_screen.dart';
import 'package:mira/features/finance/finance_wizard_screen.dart';
import 'package:mira/features/habit/presentation/advanced_habit_wizard_screen.dart';
import 'package:mira/features/habit/presentation/simple_habit_wizard_screen.dart';
import 'package:mira/features/habit/presentation/widgets/today_widgets.dart';
import 'package:mira/features/knitting/knitting_repository.dart';
import 'package:mira/features/knitting/presentation/knitting_screen.dart';
import 'package:mira/features/mood/mood_screen.dart';
import 'package:mira/features/mood/presentation/mood_analytics_screen.dart';
import 'package:mira/features/mood/presentation/mood_tone.dart';
import 'package:mira/features/onboarding/presentation/onboarding_story_widgets.dart';
import 'package:mira/features/profile/profile_screen.dart';
import 'package:mira/features/profile/settings_screen.dart';
import 'package:mira/features/schedule/presentation/weekly_schedule_screen.dart';
import 'package:mira/features/schedule/presentation/widgets/event_sheet.dart';
import 'package:mira/features/timer/timer_screen.dart';
import 'package:mira/features/vision/data/vision_repository.dart';
import 'package:mira/features/vision/presentation/vision_wizard_screen.dart';
import 'package:mira/l10n/app_localizations.dart';
import 'package:mira/providers/premium_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The screens drawn with landscapes have to fit a small phone with large text,
/// and what is being written has to stay above the keyboard.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final month = DateTime(DateTime.now().year, DateTime.now().month);
  final screens = <String, Widget Function()>{
    'simple habit': () => const SimpleHabitWizardScreen(),
    'advanced habit': () => const AdvancedHabitWizardScreen(),
    'vision': () => VisionWizardScreen(repo: VisionRepository.instance),
    'finance wizard': () => FinanceWizardScreen(
        repo: TransactionRepository(), catRepo: FinanceCategoryRepository()),
    'finance': () => const Scaffold(body: FinanceScreen()),
    'analysis': () => FinanceAnalysisScreen(month: month),
    'weekly': () =>
        const Scaffold(body: WeeklyScheduleScreen(isEmbedded: true)),
    'timer': () => const TimerScreen(),
    'mood': () => const MoodScreen(),
    'mood analysis': () => const MoodAnalyticsScreen(),
    'profile': () => const ProfileScreen(),
    'today': () => Scaffold(
          body: TodayPage(
            header: (ink) => Text('title', style: TextStyle(color: ink)),
            headerHeight: 106,
            onOpenMood: () {},
            onOpenMoodAnalysis: () {},
            onOpenGoals: () {},
            onOpenWeek: () {},
            itemCount: 12,
            itemBuilder: (_, i) => SizedBox(height: 80, child: Text('$i')),
          ),
        ),
    'knitting': () => const KnittingScreen(),
    'settings': () => SettingsScreen(
          onToggleTheme: () {},
          themeMode: ThemeMode.light,
          currentVariant: ThemeVariant.cotton,
          onVariantChanged: (_) {},
          languageManager: LanguageManager(),
        ),
    'event sheet': () => Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  showEventSheet(context, weekStart: DateTime(2026, 12, 14)),
              child: const Text('open'),
            ),
          ),
        ),
  };

  Future<void> show(WidgetTester tester, Widget home,
      {required Size size,
      double text = 1,
      String language = 'tr',
      bool dark = false}) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => PremiumProvider(),
        child: MaterialApp(
          theme: AppTheme.light(ThemeVariant.cotton),
          darkTheme: AppTheme.dark(ThemeVariant.cotton),
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      ),
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  for (final entry in screens.entries) {
    for (final (size, text, language, dark) in const [
      (Size(320, 568), 1.0, 'de', false),
      (Size(360, 640), 1.5, 'tr', true),
      (Size(411, 914), 1.0, 'en', false),
    ]) {
      testWidgets('${entry.key} fits ${size.width.round()} $text $language',
          (tester) async {
        await show(tester, entry.value(),
            size: size, text: text, language: language, dark: dark);
        if (entry.key == 'knitting') {
          await _knitSome(tester);
        }
        if (entry.key == 'event sheet') {
          await tester.tap(find.text('open'));
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
        }
        if (entry.key == 'mood') {
          // Along the strip of colours, and let go.
          await tester.drag(find.byType(MoodToneBar), const Offset(120, 0));
          await tester.pump();
          await tester.pump(const Duration(seconds: 2));
        }
        if (entry.key == 'today') {
          // All four scenes, and back to the first.
          for (final way in [-1, -1, -1, 1, 1, 1]) {
            expect(tester.takeException(), isNull);
            await tester.fling(
                find.byType(PageView), Offset(way * 200, 0), 1200);
            for (var i = 0; i < 4; i++) {
              await tester.pump(const Duration(milliseconds: 400));
            }
          }
        }
        expect(tester.takeException(), isNull);
        // Whatever a lazy list builds only further down.
        final list = find.byWidgetPredicate((w) =>
            w is Scrollable &&
            axisDirectionToAxis(w.axisDirection) == Axis.vertical);
        if (list.evaluate().isNotEmpty) {
          for (var i = 0; i < 4; i++) {
            await tester.drag(list.first, const Offset(0, -400),
                warnIfMissed: false);
            await tester.pump(const Duration(milliseconds: 400));
          }
        }
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
      });
    }
  }

  testWidgets('name and amount of a transaction stay above the keyboard',
      (tester) async {
    const size = Size(360, 640), keyboard = 300.0;
    await show(tester, screens['finance wizard']!(), size: size);
    final fields = find.byType(EditableText);
    for (final i in [0, 1]) {
      if (i == 0) {
        await tester.tap(fields.first);
        tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
      } else {
        // On to the amount with the key of the keyboard.
        await tester.testTextInput.receiveAction(TextInputAction.next);
      }
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final box = tester.getRect(fields.at(i));
      expect(
          tester.widget<EditableText>(fields.at(i)).focusNode.hasFocus, isTrue);
      final button =
          tester.getRect(find.byType(OnboardingAction).hitTestable());
      expect(button.bottom, lessThanOrEqualTo(size.height - keyboard));
      expect(box.top, greaterThan(0), reason: 'field $i');
      expect(box.bottom, lessThan(button.top), reason: 'field $i');
    }
    // The name is asked first.
    expect(tester.getTopLeft(fields.at(0)).dy,
        lessThan(tester.getTopLeft(fields.at(1)).dy));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}

/// Two pieces, one of them waiting to be hung up, and the sheet for the next.
Future<void> _knitSome(WidgetTester tester) async {
  final basket = KnittingRepository.instance;
  final start = DateTime(2026, 12, 1);
  basket.clock = () => start;
  await basket.reload();
  addTearDown(() => basket.clock = DateTime.now);
  Future<void> days(int from, int to) async {
    for (var i = from; i < to; i++) {
      basket.clock = () => start.add(Duration(days: i));
      await basket.habitDone('a', basket.clock());
      await basket.habitDone('b', basket.clock());
      // Mood first: the stitches of the day take its colour.
      await basket.moodOn(basket.clock(), i % 5 / 4);
      await basket.financeEntry(null);
      await basket.focused(const Duration(minutes: 50));
    }
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  await days(0, 3);
  expect(basket.waiting, isNotNull);
  await tester.ensureVisible(find.byType(OnboardingAction));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.byType(OnboardingAction));
  await tester.pump(const Duration(milliseconds: 500));
  expect(basket.waiting, isNull);
  expect(tester.takeException(), isNull);
  await tester.ensureVisible(find.byIcon(Icons.checkroom_outlined));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.byIcon(Icons.checkroom_outlined));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  expect(tester.takeException(), isNull);
  tester.state<NavigatorState>(find.byType(Navigator).first).pop();
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await days(3, 9);
}
