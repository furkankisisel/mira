import 'package:flutter_test/flutter_test.dart';
import 'package:mira/features/rhythm/domain/live_rhythm_model.dart';
import 'package:mira/features/rhythm/domain/rhythm_insights.dart';
import 'package:mira/features/rhythm/domain/rhythm_log.dart';

void main() {
  final now = DateTime(2026, 12, 16, 12);
  List<DateTime> daily(int days, int hour, [int minute = 0]) => [
        for (var i = days; i >= 1; i--)
          DateTime(now.year, now.month, now.day - i, hour, minute),
      ];

  test('the usual time reads across midnight', () {
    expect(
        RhythmInsights.usual([23 * 60 + 30, 30, 23 * 60 + 50]), 23 * 60 + 50);
    expect(RhythmInsights.gap(23 * 60, 60), 120);
  });

  test('a habit done at the same late hour is moved there', () {
    final shift = RhythmInsights.shiftFor(
      times: daily(10, 22, 10),
      plannedMinute: 18 * 60,
      now: now,
    );
    expect(shift, isNotNull);
    expect(shift!.minute, 22 * 60 + 15);
    expect(shift.hits, 10);
  });

  test('no suggestion when close to the plan, scattered or too new', () {
    expect(
        RhythmInsights.shiftFor(
            times: daily(10, 18, 40), plannedMinute: 18 * 60, now: now),
        isNull);
    final scattered = [
      for (final (i, h) in [7, 13, 20, 9, 22, 15, 11, 18].indexed)
        DateTime(2026, 12, 6 + i, h),
    ];
    expect(
        RhythmInsights.shiftFor(
            times: scattered, plannedMinute: 6 * 60, now: now),
        isNull);
    expect(
        RhythmInsights.shiftFor(
            times: daily(4, 22), plannedMinute: 9 * 60, now: now),
        isNull);
  });

  test('a habit without a time is given one', () {
    final shift = RhythmInsights.shiftFor(
        times: daily(8, 7), plannedMinute: null, now: now);
    expect(shift?.minute, 7 * 60);
    expect(shift?.planned, isNull);
  });

  test('windows move halfway towards when their habits are done', () {
    final moved = RhythmInsights.learnWindows(
      windows: {
        RhythmWindow.energy: const TimeRange(startHour: 19, endHour: 22),
        RhythmWindow.focus: const TimeRange(startHour: 10, endHour: 14),
      },
      habitWindows: {'run': RhythmWindow.energy, 'read': RhythmWindow.focus},
      log: {'run': daily(14, 7), 'read': daily(3, 6)},
      now: now,
    );
    // Energy is done at 07:00 every day; it starts at 19:00, so it heads
    // back through the day for 06:00, moving no more than two hours a week.
    expect(moved.keys, [RhythmWindow.energy]);
    final e = moved[RhythmWindow.energy]!;
    expect((e.startHour, e.startMinute), (17, 0));
    expect((e.endHour, e.endMinute), (20, 0));
  });

  test('a small pull moves a window half the way', () {
    final moved = RhythmInsights.learnWindows(
      windows: {
        RhythmWindow.focus: const TimeRange(startHour: 10, endHour: 14),
      },
      habitWindows: {'read': RhythmWindow.focus},
      log: {'read': daily(10, 9)},
      now: now,
    );
    // Done at 09:00; a four hour window would start near 07:40, half of
    // the way there is 08:50, which rounds to 09:00.
    final f = moved[RhythmWindow.focus]!;
    expect((f.startHour, f.startMinute), (9, 0));
  });

  test('the week counts hours, windows and the week before', () {
    final week = RhythmInsights.week(
      log: {
        'a': [...daily(5, 8), DateTime(2026, 12, 3, 8)],
        'b': daily(3, 21),
      },
      windows: {
        RhythmWindow.focus: const TimeRange(startHour: 6, endHour: 12),
        RhythmWindow.reflection: const TimeRange(startHour: 20, endHour: 6),
      },
      now: now,
    );
    expect(week.done, 8);
    expect(week.doneBefore, 1);
    expect(week.bestHour, 7);
    expect(week.perWindow[RhythmWindow.focus], 5);
    expect(week.perWindow[RhythmWindow.reflection], 3);
  });

  test('the log reads what it wrote and skips what it cannot', () {
    final log = RhythmLog.decode(
        '{"a":["2026-12-15T08:00:00.000","nope","2026-12-14T09:00:00.000"],"b":3}');
    expect(log.keys, ['a']);
    expect(log['a']!.first, DateTime(2026, 12, 14, 9));
    expect(RhythmLog.decode(null), isEmpty);
  });
}
