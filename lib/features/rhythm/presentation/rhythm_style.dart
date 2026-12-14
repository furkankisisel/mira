import 'package:flutter/material.dart';

import '../domain/live_rhythm_model.dart';

/// Names, colours and icons of the four parts of the day, shared by the Today
/// card, the rhythm test and its result.
extension RhythmWindowStyle on RhythmWindow {
  Color get color => switch (this) {
        RhythmWindow.focus => const Color(0xFF5F8C86),
        RhythmWindow.energy => const Color(0xFFD59A4A),
        RhythmWindow.light => const Color(0xFF93A86B),
        RhythmWindow.reflection => const Color(0xFF6D6C97),
      };

  IconData get icon => switch (this) {
        RhythmWindow.focus => Icons.center_focus_strong_rounded,
        RhythmWindow.energy => Icons.directions_run_rounded,
        RhythmWindow.light => Icons.eco_rounded,
        RhythmWindow.reflection => Icons.nightlight_round,
      };

  String title(bool isTr) => switch (this) {
        RhythmWindow.focus => isTr ? 'Odak zamanı' : 'Focus time',
        RhythmWindow.energy => isTr ? 'Hareket zamanı' : 'Active time',
        RhythmWindow.light => isTr ? 'Hafif işler zamanı' : 'Easy time',
        RhythmWindow.reflection => isTr ? 'Dinlenme zamanı' : 'Wind-down time',
      };

  String advice(bool isTr) => switch (this) {
        RhythmWindow.focus => isTr
            ? 'Öğrenme, yazma ve dikkat isteyen işler'
            : 'Learning, writing and anything that needs attention',
        RhythmWindow.energy => isTr
            ? 'Spor, yürüyüş ve ayakta yapılan işler'
            : 'Exercise, walks and work on your feet',
        RhythmWindow.light => isTr
            ? 'Ev işleri, mesajlar ve küçük görevler'
            : 'Chores, messages and small tasks',
        RhythmWindow.reflection => isTr
            ? 'Günlük tutma, okuma ve uykuya hazırlık'
            : 'Journaling, reading and getting ready for sleep',
      };
}

extension RhythmProfileTimes on RhythmProfile {
  TimeRange rangeOf(RhythmWindow window) => switch (window) {
        RhythmWindow.focus => focusWindow,
        RhythmWindow.energy => energyWindow,
        RhythmWindow.light => lightWindow,
        RhythmWindow.reflection => reflectionWindow,
      };

  /// When the current part of the day gives way to a different one. Unlike
  /// `getNextTransition` this makes no assumption about the windows' order.
  DateTime nextChange(DateTime now) {
    final current = getCurrentWindow(now);
    var t = DateTime(now.year, now.month, now.day, now.hour, now.minute);
    for (var i = 0; i < 24 * 60; i++) {
      t = t.add(const Duration(minutes: 1));
      if (getCurrentWindow(t) != current) return t;
    }
    return t;
  }

  /// The day from 00:00 to 24:00 as consecutive stretches, in hours.
  List<({RhythmWindow window, double start, double end})> get day {
    final out = <({RhythmWindow window, double start, double end})>[];
    var start = 0;
    RhythmWindow at(int minute) =>
        getCurrentWindow(DateTime(2024, 1, 1, minute ~/ 60, minute % 60));
    var window = at(0);
    for (var m = 5; m <= 24 * 60; m += 5) {
      final next = m == 24 * 60 ? null : at(m);
      if (next == window) continue;
      out.add((window: window, start: start / 60, end: m / 60));
      if (next != null) window = next;
      start = m;
    }
    return out;
  }
}

String clockLabel(double hours) {
  final minutes = (hours * 60).round() % (24 * 60);
  return '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
      '${(minutes % 60).toString().padLeft(2, '0')}';
}
