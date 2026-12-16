import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'live_rhythm_model.dart';
import '../../../services/home_widget_service.dart';
import 'rhythm_insights.dart';
import 'rhythm_log.dart';

/// Repository for managing live rhythm profile and state
class LiveRhythmRepository extends ChangeNotifier {
  LiveRhythmRepository._();
  static final LiveRhythmRepository instance = LiveRhythmRepository._();

  static const String _profileKey = 'rhythm_profile_v1';
  static const String _behaviorLogKey = 'rhythm_behavior_log_v1';

  RhythmProfile? _profile;
  bool _initialized = false;

  /// Current rhythm profile, null if not set up
  RhythmProfile? get profile => _profile;

  /// Whether the user has completed rhythm onboarding
  bool get hasProfile => _profile != null;

  /// Get current rhythm window
  RhythmWindow? get currentWindow => _profile?.getCurrentWindow();

  /// The hours of [window] for this user, or the usual ones before the
  /// rhythm test is done.
  TimeRange rangeOf(RhythmWindow window) {
    final p = _profile ?? RhythmProfile.defaultProfile();
    return switch (window) {
      RhythmWindow.focus => p.focusWindow,
      RhythmWindow.energy => p.energyWindow,
      RhythmWindow.light => p.lightWindow,
      RhythmWindow.reflection => p.reflectionWindow,
    };
  }

  /// Initialize the repository
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_profileKey);

      if (raw != null) {
        final json = jsonDecode(raw) as Map<String, dynamic>;
        _profile = RhythmProfile.fromJson(json);
        debugPrint('[LiveRhythm] Profile loaded: ${_profile?.chronoType}');
      }
    } catch (e) {
      debugPrint('[LiveRhythm] Error loading profile: $e');
      _profile = null;
    }

    try {
      await _readShift(await SharedPreferences.getInstance());
    } catch (_) {}
    _initialized = true;
    notifyListeners();
  }

  /// Save a new rhythm profile
  Future<void> saveProfile(RhythmProfile profile) async {
    _profile = profile;
    await _persist();
    notifyListeners();
    debugPrint('[LiveRhythm] Profile saved: ${profile.chronoType}');
    // Update widget
    HomeWidgetService.instance.updateRhythmWidget();
  }

  /// Clear the rhythm profile
  Future<void> clearProfile() async {
    _profile = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profileKey);
    notifyListeners();
  }

  /// Persist profile to SharedPreferences
  Future<void> _persist() async {
    if (_profile == null) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_profileKey, jsonEncode(_profile!.toJson()));
    } catch (e) {
      debugPrint('[LiveRhythm] Error persisting profile: $e');
    }
  }

  /// Log a habit completion with timestamp for evolution analysis
  Future<void> logHabitCompletion({
    required String habitId,
    required DateTime completedAt,
    required RhythmWindow? assignedWindow,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_behaviorLogKey);
      List<Map<String, dynamic>> logs = [];

      if (raw != null) {
        logs = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      }

      logs.add({
        'habitId': habitId,
        'completedAt': completedAt.toIso8601String(),
        'assignedWindow': assignedWindow?.name,
        'actualWindow': _profile?.getCurrentWindow(completedAt).name,
      });

      // Keep only last 7 days of logs
      final weekAgo = DateTime.now().subtract(const Duration(days: 7));
      logs = logs.where((log) {
        final completedAt = DateTime.parse(log['completedAt'] as String);
        return completedAt.isAfter(weekAgo);
      }).toList();

      await prefs.setString(_behaviorLogKey, jsonEncode(logs));
    } catch (e) {
      debugPrint('[LiveRhythm] Error logging completion: $e');
    }
  }

  /// Get behavior logs for evolution analysis
  Future<List<Map<String, dynamic>>> getBehaviorLogs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_behaviorLogKey);
      if (raw == null) return [];
      return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('[LiveRhythm] Error reading behavior logs: $e');
      return [];
    }
  }

  /// Sync getter for behavior logs (uses cached data, must be initialized)
  List<Map<String, dynamic>> get behaviorLogs {
    // Returns empty if not initialized; use getBehaviorLogs for fresh fetch
    return _cachedLogs;
  }

  List<Map<String, dynamic>> _cachedLogs = [];

  /// Last evolution date
  DateTime? get lastEvolutionDate => _lastEvolutionDate;
  DateTime? _lastEvolutionDate;
  static const String _evolutionDateKey = 'rhythm_last_evolution';

  /// Load behavior logs into cache
  Future<void> loadBehaviorLogs() async {
    _cachedLogs = await getBehaviorLogs();
    // Load last evolution date
    final prefs = await SharedPreferences.getInstance();
    final dateStr = prefs.getString(_evolutionDateKey);
    if (dateStr != null) {
      _lastEvolutionDate = DateTime.tryParse(dateStr);
    }
  }

  /// Apply evolution suggestions to profile
  Future<void> applyEvolutionSuggestions(
      Map<RhythmWindow, TimeRange> suggestions) async {
    if (_profile == null) return;

    // Apply suggestions to individual windows
    final focusWindow =
        suggestions[RhythmWindow.focus] ?? _profile!.focusWindow;
    final energyWindow =
        suggestions[RhythmWindow.energy] ?? _profile!.energyWindow;
    final lightWindow =
        suggestions[RhythmWindow.light] ?? _profile!.lightWindow;
    final reflectionWindow =
        suggestions[RhythmWindow.reflection] ?? _profile!.reflectionWindow;

    _profile = RhythmProfile(
      focusWindow: focusWindow,
      energyWindow: energyWindow,
      lightWindow: lightWindow,
      reflectionWindow: reflectionWindow,
      chronoType: _profile!.chronoType,
      flexibilityScore: _profile!.flexibilityScore,
      createdAt: _profile!.createdAt,
      lastEvolution: DateTime.now(),
    );

    await _persist();
    await markEvolutionRan();
    notifyListeners();
    debugPrint('[LiveRhythm] Evolution suggestions applied');
    // Update widget
    HomeWidgetService.instance.updateRhythmWidget();
  }

  static const String _shiftKey = 'rhythm_last_shift_v1';

  /// How the windows moved the last time they were learned: old and new
  /// hours of each window that moved.
  Map<RhythmWindow, (TimeRange, TimeRange)> get lastShift => _lastShift;
  Map<RhythmWindow, (TimeRange, TimeRange)> _lastShift = {};

  Future<void> _readShift(SharedPreferences prefs) async {
    try {
      final raw = prefs.getString(_shiftKey);
      if (raw == null) return;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _lastShift = {
        for (final e in json.entries)
          if (RhythmWindow.values.asNameMap()[e.key] case final w?)
            w: (
              TimeRange.fromJson(
                  (e.value as Map)['old'].cast<String, dynamic>()),
              TimeRange.fromJson(
                  (e.value as Map)['new'].cast<String, dynamic>()),
            ),
      };
    } catch (_) {}
  }

  /// Moves the windows towards when the habits in them are really done,
  /// at most once a week. Returns whether any window moved.
  Future<bool> learn({
    required Map<String, RhythmWindow> habitWindows,
    bool force = false,
  }) async {
    await initialize();
    if (_profile == null) return false;
    final prefs = await SharedPreferences.getInstance();
    _lastEvolutionDate ??=
        DateTime.tryParse(prefs.getString(_evolutionDateKey) ?? '');
    final now = DateTime.now();
    if (!force &&
        _lastEvolutionDate != null &&
        now.difference(_lastEvolutionDate!).inDays < 7) {
      return false;
    }
    await RhythmLog.instance.load();
    final windows = {for (final w in RhythmWindow.values) w: rangeOf(w)};
    final moved = RhythmInsights.learnWindows(
      windows: windows,
      habitWindows: habitWindows,
      log: RhythmLog.instance.all,
      now: now,
    );
    if (moved.isEmpty) {
      await markEvolutionRan();
      return false;
    }
    _lastShift = {
      for (final e in moved.entries) e.key: (windows[e.key]!, e.value)
    };
    await prefs.setString(
        _shiftKey,
        jsonEncode({
          for (final e in _lastShift.entries)
            e.key.name: {
              'old': e.value.$1.toJson(),
              'new': e.value.$2.toJson()
            },
        }));
    await applyEvolutionSuggestions(moved);
    return true;
  }

  /// Mark that evolution has been run
  Future<void> markEvolutionRan() async {
    _lastEvolutionDate = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _evolutionDateKey, _lastEvolutionDate!.toIso8601String());
  }

  /// Reload data from storage
  Future<void> reload() async {
    _initialized = false;
    _profile = null;
    await initialize();
    await loadBehaviorLogs();
  }

  /// Wipe all stored data
  Future<void> wipeAllStoredData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profileKey);
    await prefs.remove(_behaviorLogKey);
    await prefs.remove(_evolutionDateKey);
    await prefs.remove(_shiftKey);
    _lastShift = {};
    _profile = null;
    _cachedLogs = [];
    _lastEvolutionDate = null;
    notifyListeners();
  }
}
