import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mira/features/rhythm/domain/live_rhythm_model.dart';
import 'package:mira/features/rhythm/domain/rhythm_insights.dart';
import 'package:mira/features/rhythm/presentation/rhythm_week_screen.dart';

void main() {
  setUpAll(() => initializeDateFormatting());
  final now = DateTime(2026, 12, 16, 12);
  final log = {
    'a': [
      for (var i = 1; i <= 6; i++) DateTime(2026, 12, 16 - i, 7, 30),
    ],
    'b': [
      for (var i = 1; i <= 5; i++) DateTime(2026, 12, 16 - i, 21, 10),
    ],
  };
  final windows = {
    RhythmWindow.focus: const TimeRange(startHour: 8, endHour: 12),
    RhythmWindow.energy: const TimeRange(startHour: 14, endHour: 17),
    RhythmWindow.light: const TimeRange(startHour: 17, endHour: 20),
    RhythmWindow.reflection: const TimeRange(startHour: 20, endHour: 22),
  };

  for (final tr in [true, false]) {
    testWidgets('the week poster fits (${tr ? 'tr' : 'en'})', (tester) async {
      final week = RhythmInsights.week(log: log, windows: windows, now: now);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Center(
            child: WeekPoster(week: week, windows: windows, isTr: tr),
          ),
        ),
      ));
      expect(tester.takeException(), isNull);
      expect(find.text('11'), findsOneWidget);
      expect(
          find.textContaining(tr ? 'En verimli saatlerim' : 'My best hours'),
          findsOneWidget);
    });
  }
}
