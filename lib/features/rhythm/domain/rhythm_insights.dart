import 'dart:math' as math;

import 'live_rhythm_model.dart';

/// What Live Rhythm reads out of the times habits were done.
///
/// A day is counted from 04:00, so a habit done at 00:30 sits after one
/// done at 23:30 and not at the start of the day.
abstract final class RhythmInsights {
  static const _dayStart = 4 * 60;
  static const _day = 24 * 60;

  static int minuteOf(DateTime d) => d.hour * 60 + d.minute;

  /// [minute] moved so that the day starts at 04:00.
  static int _shift(int minute) => (minute - _dayStart) % _day;
  static int _unshift(int minute) => (minute + _dayStart) % _day;

  /// The shortest way from [a] to [b] round the clock, in minutes.
  static int gap(int a, int b) {
    final d = (b - a) % _day;
    return d > _day ~/ 2 ? d - _day : d;
  }

  static int _round(int minute, int step) =>
      ((minute / step).round() * step) % _day;

  /// The middle time of [minutes], or null without any.
  static int? usual(Iterable<int> minutes) {
    final s = [for (final m in minutes) _shift(m)]..sort();
    if (s.isEmpty) return null;
    final mid = s.length ~/ 2;
    final median = s.length.isOdd ? s[mid] : (s[mid - 1] + s[mid]) ~/ 2;
    return _unshift(median);
  }

  /// The time a habit is really done at, when it is done at much the same
  /// time and far from where it is planned (or has no time at all).
  static HabitShift? shiftFor({
    required List<DateTime> times,
    required int? plannedMinute,
    required DateTime now,
  }) {
    final from = now.subtract(const Duration(days: 30));
    final recent = [
      for (final t in times)
        if (t.isAfter(from)) t
    ];
    final last =
        recent.length > 10 ? recent.sublist(recent.length - 10) : recent;
    if (last.length < 6) return null;
    final minutes = [for (final t in last) minuteOf(t)];
    final middle = usual(minutes)!;
    final hits = minutes.where((m) => gap(middle, m).abs() <= 60).length;
    if (hits / minutes.length < .6) return null;
    if (plannedMinute != null && gap(plannedMinute, middle).abs() < 90) {
      return null;
    }
    return HabitShift(
      minute: _round(middle, 15),
      planned: plannedMinute,
      hits: hits,
      of: minutes.length,
    );
  }

  /// New hours for the windows, moved halfway (at most two hours) towards
  /// when their habits were really done in the last three weeks. Windows with too little to
  /// go on, or that would move less than half an hour, are left out.
  static Map<RhythmWindow, TimeRange> learnWindows({
    required Map<RhythmWindow, TimeRange> windows,
    required Map<String, RhythmWindow> habitWindows,
    required Map<String, List<DateTime>> log,
    required DateTime now,
  }) {
    final from = now.subtract(const Duration(days: 21));
    final out = <RhythmWindow, TimeRange>{};
    for (final entry in windows.entries) {
      final minutes = [
        for (final h in habitWindows.entries)
          if (h.value == entry.key)
            for (final t in log[h.key] ?? const <DateTime>[])
              if (t.isAfter(from)) minuteOf(t),
      ];
      if (minutes.length < 8) continue;
      final range = entry.value;
      final start = range.startHour * 60 + range.startMinute;
      final end = range.endHour * 60 + range.endMinute;
      final length = (end - start) % _day == 0 ? 180 : (end - start) % _day;
      final target = (usual(minutes)! - length ~/ 3) % _day;
      // Along the day, not round the clock: a window never crosses the night
      // to get somewhere.
      final move = ((_shift(target) - _shift(start)) ~/ 2).clamp(-120, 120);
      final next = _round(start + move, 30);
      if (gap(start, next).abs() < 30) continue;
      final nextEnd = (next + length) % _day;
      out[entry.key] = TimeRange(
        startHour: next ~/ 60,
        startMinute: next % 60,
        endHour: nextEnd ~/ 60,
        endMinute: nextEnd % 60,
      );
    }
    return out;
  }

  /// The week that ends with [now], read out of [log].
  static WeekRhythm week({
    required Map<String, List<DateTime>> log,
    required Map<RhythmWindow, TimeRange> windows,
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final start = today.subtract(const Duration(days: 6));
    final before = start.subtract(const Duration(days: 7));
    final thisWeek = <DateTime>[];
    var lastWeek = 0;
    for (final times in log.values) {
      for (final t in times) {
        if (!t.isBefore(start)) {
          thisWeek.add(t);
        } else if (!t.isBefore(before)) {
          lastWeek++;
        }
      }
    }
    // The two hours with the most done in them.
    final perHour = List.filled(24, 0);
    for (final t in thisWeek) {
      perHour[t.hour]++;
    }
    var bestHour = -1, bestCount = 0;
    for (var h = 0; h < 24; h++) {
      final n = perHour[h] + perHour[(h + 1) % 24];
      if (n > bestCount) {
        bestCount = n;
        bestHour = h;
      }
    }
    final perWindow = {for (final w in RhythmWindow.values) w: 0};
    for (final t in thisWeek) {
      final w = windowAt(windows, t);
      if (w != null) perWindow[w] = perWindow[w]! + 1;
    }
    final perDay = List.filled(7, 0);
    for (final t in thisWeek) {
      final i = DateTime(t.year, t.month, t.day).difference(start).inDays;
      if (i >= 0 && i < 7) perDay[i]++;
    }
    return WeekRhythm(
      from: start,
      done: thisWeek.length,
      doneBefore: lastWeek,
      bestHour: bestHour < 0 ? null : bestHour,
      bestCount: bestCount,
      perWindow: perWindow,
      perDay: perDay,
      perHour: perHour,
    );
  }

  /// The window [time] falls in, if any.
  static RhythmWindow? windowAt(
      Map<RhythmWindow, TimeRange> windows, DateTime time) {
    for (final e in windows.entries) {
      if (e.value.contains(time)) return e.key;
    }
    return null;
  }

  /// Minutes left in the window around [time].
  static int minutesLeft(TimeRange range, DateTime time) {
    final end = range.endHour * 60 + range.endMinute;
    final left = (end - minuteOf(time)) % _day;
    return left == 0 ? _day : left;
  }

  static String clock(int minute) =>
      '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';

  /// [a] and [b] are the same hours.
  static bool sameRange(TimeRange a, TimeRange b) =>
      a.startHour == b.startHour &&
      a.startMinute == b.startMinute &&
      a.endHour == b.endHour &&
      a.endMinute == b.endMinute;

  static int maxOf(List<int> xs) => xs.isEmpty ? 0 : xs.reduce(math.max);
}

/// A habit done at a different time than it is planned.
class HabitShift {
  const HabitShift({
    required this.minute,
    required this.planned,
    required this.hits,
    required this.of,
  });

  /// When it is really done.
  final int minute;

  /// When it is planned, if it has a time.
  final int? planned;

  /// How many of the last [of] days were near [minute].
  final int hits;
  final int of;
}

/// One week of rhythm.
class WeekRhythm {
  const WeekRhythm({
    required this.from,
    required this.done,
    required this.doneBefore,
    required this.bestHour,
    required this.bestCount,
    required this.perWindow,
    required this.perDay,
    required this.perHour,
  });

  final DateTime from;
  final int done;
  final int doneBefore;

  /// The first of the two hours with the most done.
  final int? bestHour;
  final int bestCount;
  final Map<RhythmWindow, int> perWindow;
  final List<int> perDay;
  final List<int> perHour;
}
