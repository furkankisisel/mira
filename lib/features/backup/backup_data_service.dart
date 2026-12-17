import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/media/media_store.dart';
import '../../core/settings/settings_repository.dart';
import '../../core/timer/timer_controller.dart';
import '../gamification/gamification_repository.dart';
import '../habit/domain/category_repository.dart';
import '../habit/domain/daily_task_repository.dart';
import '../habit/domain/focus_repository.dart';
import '../habit/domain/habit_repository.dart';
import '../habit/domain/list_repository.dart';
import '../knitting/knitting_repository.dart';
import '../mood/data/detailed_mood_repository.dart';
import '../notifications/data/notification_settings_repository.dart';
import '../profile/profile_repository.dart';
import '../rhythm/domain/live_rhythm_repository.dart';
import '../schedule/domain/weekly_schedule_repository.dart';
import '../vision/data/freeform_image_repository.dart';
import '../vision/data/freeform_text_repository.dart';
import '../vision/data/vision_repository.dart';
import '../rhythm/domain/rhythm_log.dart';
import '../dreams/dream_album.dart';
import '../dreams/dream_repository.dart';
import '../memories/memory_repository.dart';

/// Turns everything the user created into one JSON document and back.
///
/// Pictures are not embedded: the document refers to them by name (see
/// [MediaStore.portablePrefix]) and the Drive service moves the files.
class BackupDataService {
  BackupDataService._();
  static final BackupDataService instance = BackupDataService._();

  /// Stored values whose key does not end in a version suffix.
  static const _unversionedKeys = {
    'onboarding_completed',
    'onboarding_result',
    'rhythm_last_evolution',
    'timer_sessions',
    'selected_language',
    'is_system_language',
    'selected_theme_variant',
    'landscape_timer_use_oled',
  };
  /// Values stored as a list of texts.
  static const _stringLists = {'detailed_mood_entries_v1'};
  static final _versioned = RegExp(r'_v\d+$');
  static final _monthlyBudget = RegExp(r'^budget_\d{4}_\d{2}$');

  /// Purchases, token balance and sign-in state never match, so a backup can
  /// neither carry nor overwrite them.
  static bool includes(String key) =>
      _unversionedKeys.contains(key) ||
      _versioned.hasMatch(key) ||
      _monthlyBudget.hasMatch(key) ||
      key.startsWith('profile_');

  /// False on a fresh install. The automatic backup waits until there is
  /// something to save, so it cannot bury a real backup under empty ones.
  Future<bool> hasUserContent() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in const [
      'habits_v2',
      'visions_v1',
      'daily_tasks_v1',
      'finance_transactions_v1',
      'freeform_images_v1',
    ]) {
      final raw = prefs.getString(key);
      if (raw != null && raw.isNotEmpty && raw != '[]') return true;
    }
    return (await DetailedMoodRepository.storedEntries(prefs)).isNotEmpty;
  }

  Future<String> collectBackupData() async {
    final prefs = await SharedPreferences.getInstance();
    final data = <String, dynamic>{};
    for (final key in prefs.getKeys().where(includes)) {
      final value = prefs.get(key);
      data[key] = value is String ? MediaStore.toPortable(value) : value;
    }
    return jsonEncode({
      'version': 3,
      'createdAt': DateTime.now().toIso8601String(),
      'appName': 'Mira',
      'data': data,
    });
  }

  Future<void> restoreBackupData(String jsonString) async {
    final Object? decoded = jsonDecode(jsonString);
    final Object? data = decoded is Map ? decoded['data'] : null;
    if (data is! Map) {
      throw const FormatException('Backup has no data section');
    }

    final prefs = await SharedPreferences.getInstance();
    for (final entry in data.entries) {
      final key = entry.key as String;
      final value = entry.value;
      if (!includes(key)) continue;
      if (_stringLists.contains(key) && value is String) {
        // Older versions wrote these lists as one text. The repository turns
        // it back into a list when it reads it.
        await prefs.setString(key, value);
        if (key == 'detailed_mood_entries_v1') {
          await DetailedMoodRepository.storedEntries(prefs);
        }
      } else if (value is String) {
        await prefs.setString(key, await MediaStore.instance.fromPortable(value));
      } else if (value is bool) {
        await prefs.setBool(key, value);
      } else if (value is int) {
        await prefs.setInt(key, value);
      } else if (value is double) {
        await prefs.setDouble(key, value);
      } else if (value is List && value.every((e) => e is String)) {
        await prefs.setStringList(key, value.cast<String>());
      } else if (value != null) {
        await prefs.setString(key, jsonEncode(value));
      }
    }
    await _reloadAllRepositories();
  }

  /// Every repository that keeps data in memory has to read it again,
  /// otherwise its next save would overwrite what was just restored.
  Future<void> _reloadAllRepositories() async {
    final reloads = <String, Future<void> Function()>{
      'habits': HabitRepository.instance.reload,
      'categories': CategoryRepository.instance.reload,
      'lists': ListRepository.instance.reload,
      'dailyTasks': DailyTaskRepository.instance.reload,
      'focus': FocusRepository.instance.reload,
      'gamification': GamificationRepository.instance.reload,
      'knitting': KnittingRepository.instance.reload,
      'schedule': WeeklyScheduleRepository.instance.reload,
      'visions': VisionRepository.instance.initialize,
      'visionImages': FreeformImageRepository.instance.initialize,
      'visionTexts': FreeformTextRepository.instance.initialize,
      'rhythm': LiveRhythmRepository.instance.reload,
      'rhythmLog': RhythmLog.instance.reload,
      'memories': MemoryRepository.instance.reload,
      'dreams': DreamRepository.instance.reload,
      'dreamAlbum': DreamAlbum.instance.reload,
      'profile': ProfileRepository.instance.initialize,
      'settings': SettingsRepository.instance.reload,
      'notifications': NotificationSettingsRepository.instance.initialize,
      'timer': TimerController.instance.reloadSessions,
    };
    for (final entry in reloads.entries) {
      try {
        await entry.value();
      } catch (e) {
        debugPrint('[Backup] Could not reload ${entry.key}: $e');
      }
    }
  }
}
