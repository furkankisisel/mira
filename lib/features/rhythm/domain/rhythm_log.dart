import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// When each habit was done, day by day: what Live Rhythm learns from.
///
/// One time is kept for a habit on a day (the last one), for 90 days.
class RhythmLog extends ChangeNotifier {
  RhythmLog._();
  static final RhythmLog instance = RhythmLog._();

  /// Ends in a version, so backups carry it.
  static const key = 'rhythm_completions_v1';
  static const keepDays = 90;

  final Map<String, List<DateTime>> _times = {};
  Future<void>? _loading;

  Future<void> load() => _loading ??= _read();

  Future<void> _read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _times
        ..clear()
        ..addAll(decode(prefs.getString(key)));
      notifyListeners();
    } catch (e) {
      debugPrint('[RhythmLog] Could not read: $e');
    }
  }

  /// Reads the log again, after a backup was restored.
  Future<void> reload() {
    _loading = null;
    return load();
  }

  static Map<String, List<DateTime>> decode(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    final out = <String, List<DateTime>>{};
    final json = jsonDecode(raw);
    if (json is! Map) return out;
    json.forEach((id, list) {
      if (list is! List) return;
      out['$id'] = [
        for (final s in list)
          if (DateTime.tryParse('$s') case final d?) d,
      ]..sort();
    });
    return out;
  }

  /// The times [habitId] was done, oldest first.
  List<DateTime> of(String habitId) => List.unmodifiable(_times[habitId] ?? []);

  /// Every habit with its times.
  Map<String, List<DateTime>> get all => Map.unmodifiable(_times);

  /// Notes that [habitId] was done at [at].
  ///
  /// A time of exactly midnight carries no hour, so it is left out.
  Future<void> add(String habitId, DateTime at) async {
    if (at.hour == 0 && at.minute == 0 && at.second == 0) return;
    await load();
    final list = _times.putIfAbsent(habitId, () => []);
    list.removeWhere((d) => DateUtils.isSameDay(d, at));
    list
      ..add(at)
      ..sort();
    _trim(list);
    await _save();
  }

  /// Takes back today's time of [habitId], when it was unticked.
  Future<void> undo(String habitId, DateTime day) async {
    await load();
    final list = _times[habitId];
    if (list == null) return;
    final before = list.length;
    list.removeWhere((d) => DateUtils.isSameDay(d, day));
    if (list.length != before) await _save();
  }

  void _trim(List<DateTime> list) {
    final from = DateTime.now().subtract(const Duration(days: keepDays));
    list.removeWhere((d) => d.isBefore(from));
  }

  Future<void> _save() async {
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        key,
        jsonEncode({
          for (final e in _times.entries)
            if (e.value.isNotEmpty)
              e.key: [for (final d in e.value) d.toIso8601String()],
        }),
      );
    } catch (e) {
      debugPrint('[RhythmLog] Could not save: $e');
    }
  }

  @visibleForTesting
  void setForTest(Map<String, List<DateTime>> times) {
    _loading = Future.value();
    _times
      ..clear()
      ..addAll({
        for (final e in times.entries) e.key: [...e.value]..sort()
      });
  }
}

/// DateUtils without Flutter's material library.
abstract final class DateUtils {
  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
