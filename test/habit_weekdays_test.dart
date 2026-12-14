import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mira/features/backup/backup_data_service.dart';
import 'package:mira/features/habit/domain/ai_habit_dto.dart';
import 'package:mira/features/habit/domain/habit_model.dart';
import 'package:mira/features/habit/domain/habit_repository.dart';
import 'package:mira/features/habit/domain/habit_types.dart';
import 'package:mira/features/habit/domain/habit_weekdays.dart';
import 'package:mira/features/habit/presentation/advanced_habit_wizard_screen.dart';
import 'package:mira/features/habit/presentation/simple_habit_wizard_screen.dart';
import 'package:mira/features/habit/presentation/widgets/active_goal_card.dart';
import 'package:mira/features/onboarding/presentation/onboarding_story_widgets.dart';
import 'package:mira/features/schedule/domain/weekly_schedule_repository.dart';
import 'package:mira/features/social/domain/room_habit_model.dart';
import 'package:mira/l10n/app_localizations.dart';
import 'package:mira/providers/premium_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Premium extends ChangeNotifier implements PremiumProvider {
  @override
  bool get isPremium => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// 2026-11-02 is a Monday.
final week = [for (var i = 0; i < 7; i++) DateTime(2026, 11, 2 + i)];

Habit weekly(List<int>? days, {String type = 'weekly', List<String>? dates}) =>
    Habit(
      id: 'h1',
      title: 'Weekly',
      description: '',
      icon: Icons.check_circle,
      color: Colors.blue,
      targetCount: 1,
      habitType: HabitType.simple,
      unit: null,
      frequency: 'weekly',
      frequencyType: type,
      selectedWeekdays: days,
      scheduledDates: dates,
      currentStreak: 0,
      isCompleted: false,
      progressDate: '2026-11-02',
      startDate: '2026-11-02',
    );

/// What an older version stored: no weekday marker.
Map<String, dynamic> legacy(
  List<int> days, {
  required String type,
  String? frequency,
  String id = '[#a1b2c]',
  String start = '2026-11-02',
  List<String>? dates,
}) =>
    weekly(days, type: type, dates: dates).toJson()
      ..remove(weekdayBaseKey)
      ..['id'] = id
      ..['frequency'] = frequency
      ..['startDate'] = start;

List<int> dueDays(bool Function(DateTime) isDue) =>
    week.where(isDue).map((d) => d.weekday).toList();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('due days', () {
    test('every reader uses only the chosen weekday', () {
      for (final type in [
        'weekly',
        'specificWeekdays',
        'FrequencyType.specificWeekdays',
      ]) {
        for (var day = 1; day <= 7; day++) {
          final h = weekly([day], type: type);
          final room = RoomHabit.fromHabit(h, createdBy: 'u');
          expect(dueDays(h.isScheduledForDate), [day]);
          expect(dueDays(room.isScheduledForDate), [day]);
          expect(
            dueDays((d) => ActiveGoalCard.isHabitScheduledForDate(h, d)),
            [day],
          );
          expect(
            dueDays(
              (d) => WeeklyScheduleRepository.isHabitScheduledForDate(h, d),
            ),
            [day],
          );
        }
      }
    });

    test('other weekdays do not break the streak', () {
      final h = weekly([DateTime.tuesday])
        ..dailyLog.addAll({'2026-11-03': 1, '2026-11-10': 1, '2026-11-17': 1});
      expect(
        HabitRepository.instance
            .consecutiveStreakFor(h, upTo: DateTime(2026, 11, 20)),
        3,
      );
    });

    test('AI habits are stored as 1..7', () {
      final h = AiHabitDto(
        title: 'AI',
        description: '',
        category: 'Productivity',
        frequency: 'weekly',
        days: ['mon', 'sun'],
        type: 'simple',
      ).toHabit();
      expect(h.selectedWeekdays!.toSet(), {1, 7, DateTime.now().weekday});
    });
  });

  for (final (name, wizard) in const [
    ('simple', SimpleHabitWizardScreen()),
    ('advanced', AdvancedHabitWizardScreen()),
  ]) {
    testWidgets('$name wizard saves Tuesday as 2', (tester) async {
      tester.view.physicalSize = const Size(1200, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});

      Habit? saved;
      await tester.pumpWidget(
        ChangeNotifierProvider<PremiumProvider>(
          create: (_) => _Premium(),
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () async => saved = await Navigator.of(context)
                    .push<Habit>(MaterialPageRoute(builder: (_) => wizard)),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      // The scene never stands still, so there is nothing to settle.
      Future<void> settle() async {
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 400));
        }
      }

      await tester.tap(find.text('open'));
      await settle();

      var named = false, chosen = false;
      for (var page = 0; page < 8 && saved == null; page++) {
        final name = find.byType(TextField).hitTestable();
        if (!named && name.evaluate().isNotEmpty) {
          await tester.enterText(name.first, 'Run');
          named = true;
        }
        final weekly = find.text('Weekly').hitTestable();
        if (!chosen && weekly.evaluate().isNotEmpty) {
          await tester.tap(weekly.first);
          await settle();
          await tester.tap(find.text('Tue').hitTestable());
          chosen = true;
        }
        await settle();
        await tester.tap(find.byType(OnboardingAction).hitTestable().last);
        await settle();
      }
      expect((named, chosen), (true, true));

      expect(saved!.selectedWeekdays, [DateTime.tuesday]);
    });
  }

  group('old records', () {
    List<int>? read(Map<String, dynamic> json) =>
        Habit.fromJson(json).selectedWeekdays;

    test('wizards stored 0..6', () {
      expect(read(legacy([1], type: 'weekly', frequency: 'Haftalık')), [2]);
      expect(read(legacy([6, 0], type: 'weekly', frequency: 'Weekly')), [1, 7]);
    });

    test('full editors stored 1..7', () {
      const type = 'FrequencyType.specificWeekdays';
      expect(read(legacy([1], type: type, frequency: 'weekly')), [1]);
      expect(
        read(
          legacy(
            [0, 2],
            type: type,
            frequency: 'weekly',
            dates: ['2026-11-03', '2026-11-10'],
          ),
        ),
        [2],
        reason: 'the 0 was not part of the generated dates',
      );
      expect(
        read(
          legacy(
            [1],
            type: type,
            frequency: 'weekly',
            dates: ['2026-11-03', '2026-11-10'],
          ),
        ),
        [2],
        reason: 'the dates show that the days stayed 0..6',
      );
    });

    test('vision habits stored 1..7', () {
      expect(read(legacy([1, 3], type: 'specificWeekdays')), [1, 3]);
    });

    test('AI habits depend on the creation date', () {
      List<int>? ai(List<int> days, String start) => read(
            legacy(
              days,
              type: 'specificWeekdays',
              frequency: 'weekly',
              start: start,
            ),
          );
      expect(ai([1], '2026-01-20'), [1]);
      expect(ai([1], '2026-01-21'), [2]);
      expect(ai([0, 4], '2026-05-01'), [1, 5]);
    });

    test('onboarding habits depend on the creation date', () {
      List<int>? onboarding(List<int> days, String start) => read(
            legacy(
              days,
              type: 'specificWeekdays',
              frequency: 'weekly',
              id: '1780000000000_4821',
              start: start,
            ),
          );
      expect(onboarding([1, 2, 3, 4, 5], '2026-09-30'), [1, 2, 3, 4, 5]);
      expect(onboarding([6, 7], '2026-10-05'), [6, 7]);
      expect(onboarding([5, 6], '2026-10-03'), [6, 7]);
      expect(onboarding([1], '2026-10-06'), [2]);
      expect(
        onboarding([0, 6, 7], '2026-08-01'),
        [1, 6, 7],
        reason: 'the 0 is the Monday an older version added',
      );
    });

    test('converting twice changes nothing', () {
      final once = Habit.fromJson(legacy([0, 1], type: 'weekly')).toJson();
      expect(once[weekdayBaseKey], weekdayBase);
      expect(Habit.fromJson(once).selectedWeekdays, [1, 2]);
    });

    test('room habits convert the same way', () {
      final stored = RoomHabit.fromHabit(weekly([1]), createdBy: 'u').toJson();
      expect(weekdaysFromStored(stored), [1]);
      expect(weekdaysFromStored(stored..remove(weekdayBaseKey)), [2]);
    });
  });

  group('migration', () {
    final stored = jsonEncode([
      legacy([1], type: 'weekly', frequency: 'Haftalık'),
    ]);

    Future<List<dynamic>> saved() async {
      final prefs = await SharedPreferences.getInstance();
      return jsonDecode(prefs.getString('habits_v2')!) as List;
    }

    test('saves converted habits once', () async {
      SharedPreferences.setMockInitialValues({'habits_v2': stored});
      for (var i = 0; i < 2; i++) {
        await HabitRepository.instance.reload();
        expect(HabitRepository.instance.habits.single.selectedWeekdays, [2]);
        expect((await saved()).single['selectedWeekdays'], [2]);
        expect((await saved()).single[weekdayBaseKey], weekdayBase);
      }
    });

    test('converts an old backup on restore', () async {
      SharedPreferences.setMockInitialValues({});
      await BackupDataService.instance.restoreBackupData(
        jsonEncode({
          'version': 3,
          'data': {'habits_v2': stored},
        }),
      );
      expect(HabitRepository.instance.habits.single.selectedWeekdays, [2]);
      expect((await saved()).single[weekdayBaseKey], weekdayBase);
    });
  });
}
