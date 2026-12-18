import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../design_system/nature/nature.dart';
import '../../design_system/nature/nature_form.dart';
import '../../design_system/nature/nature_sheet.dart';
import '../habit/domain/habit_model.dart';
import '../habit/domain/habit_repository.dart';
import '../notifications/services/notification_service.dart';
import '../vision/data/vision_repository.dart';
import 'memory_repository.dart';
import 'moment_button.dart';

/// Asks for a photo when a habit reaches a day worth remembering. Never
/// more than once a day, and never again for a habit the user said no to.
abstract final class MomentPrompt {
  static const milestones = {7, 21, 30, 50, 100, 200, 365};
  static const _dayKey = 'moment_prompt_day_v1';
  static const _offKey = 'moment_prompt_off_v1';

  /// Why [habit] is worth a photo today, or null when it is not.
  /// [lastMoment] is when the last photo of it was taken.
  static MomentReason? reasonFor({
    required int streak,
    required bool linkedToGoal,
    required DateTime? lastMoment,
    required DateTime now,
  }) {
    if (milestones.contains(streak)) return MomentReason.milestone;
    if (linkedToGoal &&
        streak >= 2 &&
        (lastMoment == null || now.difference(lastMoment).inDays >= 7)) {
      return MomentReason.goal;
    }
    return null;
  }

  static var _busy = false;

  /// Called right after [habit] was done.
  static void afterDone(Habit habit) {
    if (_busy) return;
    _busy = true;
    // Let the tick play out first.
    Timer(const Duration(milliseconds: 1400), () async {
      try {
        await _maybeAsk(habit);
      } finally {
        _busy = false;
      }
    });
  }

  static Future<void> _maybeAsk(Habit habit) async {
    final context = NotificationService.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    final repo = MemoryRepository.instance;
    await repo.load();
    final now = DateTime.now();
    if (!habit.isCompleted || repo.momentOn(habit.id, now) != null) return;
    final prefs = await SharedPreferences.getInstance();
    final today = '${now.year}-${now.month}-${now.day}';
    if (prefs.getString(_dayKey) == today) return;
    final off = _readOff(prefs);
    if (off.contains(habit.id)) return;
    final moments = repo.momentsOf(habit.id);
    final streak = HabitRepository.instance.consecutiveStreak(habit.id);
    final reason = reasonFor(
      streak: streak,
      linkedToGoal: VisionRepository.instance.visions
          .any((v) => v.linkedHabitIds.contains(habit.id)),
      lastMoment: moments.isEmpty ? null : moments.first.takenAt,
      now: now,
    );
    if (reason == null || !context.mounted) return;
    await prefs.setString(_dayKey, today);
    if (!context.mounted) return;
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final answer = await showNatureSheet<_Answer>(
      context,
      title: reason == MomentReason.milestone
          ? (isTr ? '$streak. gün! 🎉' : 'Day $streak! 🎉')
          : (isTr ? 'Bu haftanın anı' : 'This week’s moment'),
      detail: reason == MomentReason.milestone
          ? (isTr
              ? '“${habit.title}” için $streak gündür buradasın. Bu günü bir fotoğrafla sakla; ay sonunda kolajında olsun.'
              : '$streak days of “${habit.title}”. Keep this day in a photo for your monthly collage.')
          : (isTr
              ? '“${habit.title}” hedefine taşıyor. Bugün nasıl göründüğünü sakla; yolculuğun panonda birikir.'
              : '“${habit.title}” carries you to your goal. Keep how it looked today; your journey builds up on your board.'),
      builder: (sheet, setState) {
        final p = NaturePalette(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52)),
              onPressed: () => Navigator.pop(sheet, _Answer.yes),
              icon: const Icon(Icons.add_a_photo_outlined),
              label: Text(isTr ? 'Fotoğraf ekle' : 'Add a photo'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(sheet, _Answer.later),
              child: Text(isTr ? 'Şimdi değil' : 'Not now'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(sheet, _Answer.never),
              child: Text(
                isTr
                    ? 'Bu alışkanlık için bir daha sorma'
                    : 'Don’t ask again for this habit',
                style: FormText.detail(p),
              ),
            ),
          ],
        );
      },
    );
    if (answer == _Answer.never) {
      await prefs.setString(_offKey, jsonEncode([...off, habit.id]));
    } else if (answer == _Answer.yes && context.mounted) {
      await addMoment(context, habit, now,
          title: isTr ? 'Bu anı sakla' : 'Keep this moment');
    }
  }

  static List<String> _readOff(SharedPreferences prefs) {
    try {
      return [
        for (final e in jsonDecode(prefs.getString(_offKey) ?? '[]') as List)
          '$e'
      ];
    } catch (_) {
      return [];
    }
  }
}

enum MomentReason { milestone, goal }

enum _Answer { yes, later, never }
