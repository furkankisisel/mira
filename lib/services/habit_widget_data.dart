import '../features/habit/domain/habit_model.dart';
import '../features/habit/domain/habit_repository.dart';
import '../features/habit/domain/habit_types.dart';

/// How far ahead the widgets know on which days a habit is due, so they keep
/// showing the right list when the app has not been opened for a while.
const habitWidgetDaysAhead = 45;

/// Past days shown as dots in the streak widget, today not included.
const habitWidgetHistoryDays = 6;

String habitWidgetDayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime _addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

/// One habit as the widgets read it (HabitWidgetData.kt and .swift).
///
/// [streakBefore] is the streak up to yesterday: the widget adds today itself,
/// because today can be ticked there.
Map<String, dynamic> habitWidgetItem(
  Habit habit,
  DateTime now, {
  required int streakBefore,
}) {
  final today = habitWidgetDayKey(now);
  final fresh = habit.progressDate == today;
  final done = (fresh && habit.isCompleted) ||
      HabitRepository.evaluateCompletionFromLog(habit, today);
  final isSubtasks = habit.habitType == HabitType.subtasks;

  String history(DateTime day) {
    if (!habit.isScheduledForDate(day)) return '-';
    return HabitRepository.evaluateCompletionFromLog(
      habit,
      habitWidgetDayKey(day),
    )
        ? '1'
        : '0';
  }

  return {
    'id': habit.id,
    'title': habit.title,
    'emoji': habit.emoji ?? '',
    'color': habit.color.toARGB32(),
    'type': habit.habitType.name,
    'unit': habit.unit ?? '',
    'room': habit.isRoomHabit ? (habit.roomName ?? '') : null,
    'focus': habit.isFocus,
    'target': isSubtasks ? habit.subtasks.length : habit.targetCount,
    'progress': !fresh
        ? 0
        : isSubtasks
            ? habit.subtasks.where((s) => s.isCompleted).length
            : habit.currentStreak,
    'done': done,
    'streakBefore': streakBefore,
    'due': [
      for (var i = 0; i < habitWidgetDaysAhead; i++)
        habit.isScheduledForDate(_addDays(now, i)) ? '1' : '0',
    ].join(),
    'history': [
      for (var i = habitWidgetHistoryDays; i > 0; i--)
        history(_addDays(now, -i)),
    ].join(),
  };
}
