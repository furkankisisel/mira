import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mira/features/habit/domain/habit_model.dart';
import 'package:mira/features/habit/domain/habit_types.dart';
import 'package:mira/features/notifications/services/notification_service.dart';
import 'package:mira/features/rhythm/domain/live_rhythm_model.dart';

Habit _habit(String id,
    {RhythmWindow? window, bool reminder = false, String? end}) {
  final h = Habit(
    id: id,
    title: 'Alışkanlık $id',
    description: '',
    icon: Icons.check,
    color: Colors.green,
    targetCount: 1,
    habitType: HabitType.simple,
    unit: null,
    currentStreak: 0,
    isCompleted: false,
    progressDate: '2026-12-16',
    startDate: '2026-12-01',
  );
  h.rhythmWindow = window;
  h.endDate = end;
  if (reminder) {
    h.reminderEnabled = true;
    h.reminderTime = const TimeOfDay(hour: 8, minute: 0);
  }
  return h;
}

void main() {
  final today = DateTime(2026, 12, 16);

  test('a window note names only the habits waiting for that window', () {
    final habits = [
      _habit('a', window: RhythmWindow.focus),
      _habit('b', window: RhythmWindow.focus, reminder: true),
      _habit('c', window: RhythmWindow.focus, end: '2026-12-10'),
      _habit('d', window: RhythmWindow.energy),
      _habit('e'),
    ];
    final focus =
        NotificationService.habitsForWindow(habits, RhythmWindow.focus, today);
    expect(focus.map((h) => h.id), ['a']);
  });

  test('the note tells how many more there are', () {
    final habits = [
      for (final id in ['1', '2', '3', '4', '5'])
        _habit(id, window: RhythmWindow.reflection),
    ];
    final (title, body) =
        NotificationService.windowNote(RhythmWindow.reflection, habits, true);
    expect(title, contains('Dinginlik'));
    expect(body, contains('ve 2 tane daha'));
  });
}
