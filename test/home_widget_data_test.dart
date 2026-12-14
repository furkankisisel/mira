import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mira/features/habit/domain/habit_model.dart';
import 'package:mira/features/habit/domain/habit_repository.dart';
import 'package:mira/features/habit/domain/habit_types.dart';
import 'package:mira/features/social/domain/room_habit_model.dart';
import 'package:mira/features/social/domain/room_member_model.dart';
import 'package:mira/features/social/domain/room_model.dart';
import 'package:mira/features/social/presentation/widgets/room_today.dart';
import 'package:mira/services/habit_widget_data.dart';
import 'package:mira/services/home_widget_service.dart';
import 'package:mira/services/room_race_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  final now = DateTime.now();
  DateTime daysAgo(int n) => DateTime(now.year, now.month, now.day - n);
  String key(int ago) => habitWidgetDayKey(daysAgo(ago));

  Habit habit(
    String id, {
    HabitType type = HabitType.simple,
    Map<String, int>? log,
    int target = 1,
  }) =>
      Habit(
        id: id,
        title: id,
        description: '',
        icon: Icons.check,
        color: Colors.green,
        targetCount: target,
        habitType: type,
        unit: null,
        currentStreak: 0,
        isCompleted: false,
        progressDate: '',
        startDate: key(30),
        dailyLog: log ?? {},
      );

  group('habitWidgetItem', () {
    test('describes today, the days ahead and the past week', () {
      final item = habitWidgetItem(
        habit('a', log: {key(1): 1, key(2): 1, key(4): 1}),
        now,
        streakBefore: 2,
      );
      expect(item['done'], isFalse);
      expect(item['streakBefore'], 2);
      expect(item['due'], '1' * habitWidgetDaysAhead);
      expect(item['history'], '001011'); // oldest first, yesterday last
      expect(item['room'], isNull);
    });

    test('a habit done today is done', () {
      final item =
          habitWidgetItem(habit('a', log: {key(0): 1}), now, streakBefore: 0);
      expect(item['done'], isTrue);
    });

    test('days before the start are not due', () {
      final h = habit('a')..startDate = key(2);
      expect(habitWidgetItem(h, now, streakBefore: 0)['history'], '----00');
    });
  });

  group('applyWidgetTicks', () {
    final repo = HabitRepository.instance;

    test('lands where a tick in the app lands, once', () async {
      await repo.initialize();
      final h = habit('tick', log: {key(1): 1});
      await repo.addHabit(h);
      final tick = [(habitId: 'tick', date: daysAgo(0), done: true)];

      await repo.applyWidgetTicks(tick);
      await repo.applyWidgetTicks(tick);
      final saved = repo.findById('tick')!;
      expect(saved.isCompleted, isTrue);
      expect(saved.dailyLog[key(0)], 1);
      expect(repo.consecutiveStreakFor(saved), 2);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('habits_v2'), contains('"tick"'));

      await repo.applyWidgetTicks(
          [(habitId: 'tick', date: daysAgo(0), done: false)]);
      expect(repo.findById('tick')!.isCompleted, isFalse);
    });

    test('a tick from yesterday counts for yesterday', () async {
      await repo.addHabit(habit('late', log: {key(2): 1}));
      await repo.applyWidgetTicks(
          [(habitId: 'late', date: daysAgo(1), done: true)]);
      final saved = repo.findById('late')!;
      expect(saved.dailyLog[key(1)], 1);
      expect(saved.isCompleted, isFalse);
      expect(repo.consecutiveStreakFor(saved, upTo: daysAgo(1)), 2);
    });

    test('leaves amounts and unknown habits alone', () async {
      await repo
          .addHabit(habit('water', type: HabitType.numerical, target: 8));
      await repo.applyWidgetTicks([
        (habitId: 'water', date: daysAgo(0), done: true),
        (habitId: 'gone', date: daysAgo(0), done: true),
      ]);
      expect(repo.findById('water')!.isCompleted, isFalse);
    });
  });

  group('on iOS', () {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const ticks = MethodChannel('com.koralabs.mira/home_widgets');
    const widgets = MethodChannel('home_widget');
    final shared = <String, Object?>{};
    final reloaded = <String>{};
    Map<String, int> pending = {};
    Object? confirmed;

    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      shared.clear();
      reloaded.clear();
      confirmed = null;
      messenger.setMockMethodCallHandler(ticks, (call) async {
        if (call.method == 'getPendingTicks') return pending;
        if (call.method == 'confirmTicks') confirmed = call.arguments;
        return null;
      });
      messenger.setMockMethodCallHandler(widgets, (call) async {
        final args = call.arguments;
        if (call.method == 'saveWidgetData') shared[args['id']] = args['data'];
        if (call.method == 'updateWidget') reloaded.add(args['ios']);
        return true;
      });
    });
    tearDown(() {
      debugDefaultTargetPlatformOverride = null;
      messenger.setMockMethodCallHandler(ticks, null);
      messenger.setMockMethodCallHandler(widgets, null);
    });

    test('ticks and moods from the widgets reach the app', () async {
      final repo = HabitRepository.instance;
      await repo.addHabit(habit('ios'));
      pending = {'habit|${key(0)}|ios': 1, 'mood|${key(0)}': 4};

      await HomeWidgetService.instance.applyPendingTicks();

      expect(repo.findById('ios')!.isCompleted, isTrue);
      expect(shared['widget_habits'], contains('"ios"'));
      expect(shared['mood_has_entry'], isTrue);
      expect(shared['mood_value'], 4);
      expect(shared['mood_date'], key(0));
      expect(reloaded, containsAll(['TodayHabitsWidget', 'MoodWidget']));
      expect(confirmed, pending);
    });

    test('the widgets get the language of the app', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_system_language', false);
      for (final (app, widget) in [('tr', 'tr'), ('en', 'en'), ('de', 'en')]) {
        await prefs.setString('selected_language', app);
        await HomeWidgetService.instance.updateLanguage();
        expect(shared['widget_language'], widget, reason: app);
      }
    });

    test('app and widgets share one App Group, and every widget is reloaded',
        () {
      String read(String path) => File(path).readAsStringSync();
      final service = read('lib/services/home_widget_service.dart');
      final group =
          RegExp("_iOSAppGroupId = '([^']+)'").firstMatch(service)![1]!;
      for (final path in [
        'ios/MiraWidgets/PendingTicks.swift',
        'ios/MiraWidgets/MiraWidgets.entitlements',
        'ios/Runner/Runner.entitlements',
      ]) {
        expect(read(path), contains(group), reason: path);
      }
      final project = read('ios/Runner.xcodeproj/project.pbxproj');
      final bundle = read('ios/MiraWidgets/MiraWidgetBundle.swift');
      for (final file in Directory('ios/MiraWidgets').listSync()) {
        final name = file.uri.pathSegments.last;
        if (!name.endsWith('.swift')) continue;
        expect(project, contains('/* $name in Sources */'));
        final kind = RegExp(r'kind: "(\w+)"').firstMatch(read(file.path))?[1];
        if (kind == null) continue;
        expect(bundle, contains('$kind()'));
        expect(service, contains("_updateWidget('$kind')"));
      }
    });
  });

  test('roomRaceItem puts the leader first and marks me', () {
    final room = Room(
      id: 'r',
      name: 'Crew',
      emoji: '🏃',
      inviteCode: '',
      ownerId: 'a',
      ownerName: 'A',
      createdAt: daysAgo(9),
      memberIds: const ['a', 'b'],
    );
    MemberProgress progress(String uid, bool done) => MemberProgress(
          uid: uid,
          displayName: uid,
          value: done ? 1 : 0,
          target: 1,
          isCompleted: done,
          lastUpdated: now,
          streak: done ? 3 : 0,
        );
    final task = RoomHabit(
        id: 'h', title: 'h', createdBy: 'a', createdAt: daysAgo(9));
    final today = RoomToday.from(
      members: [
        RoomMember(uid: 'a', displayName: 'A', joinedAt: daysAgo(9)),
        RoomMember(uid: 'b', displayName: 'B', joinedAt: daysAgo(8)),
      ],
      habits: [task],
      progress: {
        task.id: [progress('a', false), progress('b', true)],
      },
      date: now,
    );
    final item =
        roomRaceItem(room, today, 'a', now, avatars: {'b': '/tmp/b.png'});
    final members = item['members'] as List;
    expect(members.map((m) => m['uid']), ['b', 'a']);
    expect(members[0]['done'], 1);
    expect(members[0]['points'], 50 + 36 + 35);
    expect(members[0]['avatar'], '/tmp/b.png');
    expect(members[1]['me'], isTrue);
    expect(item['tasks'], 1);
    expect((item['due'] as List).first, 1);
  });
}
