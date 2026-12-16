import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../design_system/nature/nature.dart';
import '../../../design_system/nature/nature_form.dart';
import '../../../services/premium_manager.dart';
import '../../../ui/premium_gate.dart';
import '../../habit/domain/habit_model.dart';
import '../../habit/domain/habit_repository.dart';
import '../domain/live_rhythm_repository.dart';
import '../domain/rhythm_insights.dart';
import '../domain/rhythm_log.dart';

/// When [habit] is planned, in minutes of the day, if it has a time.
int? plannedMinuteOf(Habit habit) {
  if (habit.reminderEnabled && habit.reminderTime != null) {
    return habit.reminderTime!.hour * 60 + habit.reminderTime!.minute;
  }
  if (habit.rhythmWindow case final w?) {
    final r = LiveRhythmRepository.instance.rangeOf(w);
    return r.startHour * 60 + r.startMinute;
  }
  return null;
}

/// The time Live Rhythm would move [habit] to, unless it was turned down.
Future<HabitShift?> rhythmShiftFor(Habit habit) async {
  await RhythmLog.instance.load();
  final shift = RhythmInsights.shiftFor(
    times: RhythmLog.instance.of(habit.id),
    plannedMinute: plannedMinuteOf(habit),
    now: DateTime.now(),
  );
  if (shift == null) return null;
  final declined = (await _declined())[habit.id];
  // Asked again only when the habit has moved on by an hour.
  if (declined != null &&
      RhythmInsights.gap(declined, shift.minute).abs() < 60) {
    return null;
  }
  return shift;
}

const _declinedKey = 'rhythm_declined_v1';

Future<Map<String, int>> _declined() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_declinedKey);
    if (raw == null) return {};
    return (jsonDecode(raw) as Map).map((k, v) => MapEntry('$k', v as int));
  } catch (_) {
    return {};
  }
}

Future<void> _decline(String habitId, int minute) async {
  final all = await _declined();
  all[habitId] = minute;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_declinedKey, jsonEncode(all));
}

/// Gives [habit] a reminder at the time it is really done.
Future<void> applyRhythmShift(Habit habit, HabitShift shift) async {
  final repo = HabitRepository.instance;
  await repo.setHabitReminderTime(
      habit.id, TimeOfDay(hour: shift.minute ~/ 60, minute: shift.minute % 60));
  if (!habit.reminderEnabled) await repo.toggleHabitReminder(habit.id, true);
}

/// Tells that [habit] is done at another time than planned, and moves it
/// there in one tap.
class RhythmShiftCard extends StatefulWidget {
  const RhythmShiftCard({super.key, required this.habit});
  final Habit habit;

  @override
  State<RhythmShiftCard> createState() => _RhythmShiftCardState();
}

class _RhythmShiftCardState extends State<RhythmShiftCard> {
  HabitShift? _shift;
  var _done = false;

  @override
  void initState() {
    super.initState();
    _find();
  }

  @override
  void didUpdateWidget(RhythmShiftCard old) {
    super.didUpdateWidget(old);
    if (old.habit.id != widget.habit.id) _find();
  }

  Future<void> _find() async {
    final shift = await rhythmShiftFor(widget.habit);
    if (mounted) setState(() => _shift = shift);
  }

  @override
  Widget build(BuildContext context) {
    final shift = _shift;
    if (shift == null && !_done) return const SizedBox.shrink();
    final p = NaturePalette(context);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final premium = PremiumManager.instance.isPremium;
    final strong = p.text(p.water);
    final String title, body;
    if (_done) {
      title = isTr ? 'Yeni saatine taşındı' : 'Moved to its new time';
      body = isTr
          ? 'Hatırlatıcın ve Bugün’deki yeri artık ritmine uyuyor.'
          : 'Its reminder and place on Today now follow your rhythm.';
    } else if (!premium) {
      title =
          isTr ? 'Ritmin bir şey fark etti' : 'Your rhythm noticed something';
      body = isTr
          ? 'Bu alışkanlığı en çok hangi saatte yaptığını Canlı Ritim ile gör ve oraya taşı.'
          : 'See with Live Rhythm when you really do this habit, and move it there.';
    } else {
      final at = RhythmInsights.clock(shift!.minute);
      title =
          isTr ? 'Genelde $at gibi yapıyorsun' : 'You usually do it around $at';
      body = shift.planned == null
          ? (isTr
              ? 'Son ${shift.of} günün ${shift.hits} tanesinde bu saatteydin. Hatırlatıcıyı $at’e kuralım mı?'
              : 'On ${shift.hits} of the last ${shift.of} days it was at this hour. Set its reminder for $at?')
          : (isTr
              ? '${RhythmInsights.clock(shift.planned!)}’e planlı ama son ${shift.of} günün ${shift.hits} tanesinde $at civarında yaptın. Oraya taşıyalım mı?'
              : 'It is planned for ${RhythmInsights.clock(shift.planned!)}, yet on ${shift.hits} of the last ${shift.of} days you did it around $at. Move it there?');
    }
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
      decoration: BoxDecoration(
        color: strong.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🌗', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title,
                    style: FormText.option(p)
                        .copyWith(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(body, style: FormText.detail(p)),
          if (!_done)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Wrap(
                spacing: 4,
                children: [
                  if (premium)
                    TextButton(
                      onPressed: () async {
                        await _decline(widget.habit.id, shift!.minute);
                        if (mounted) setState(() => _shift = null);
                      },
                      child: Text(isTr ? 'Böyle kalsın' : 'Keep it'),
                    ),
                  FilledButton.tonal(
                    onPressed: () async {
                      if (!premium) {
                        await requirePremium(context, source: 'rhythm');
                        if (mounted) setState(() {});
                        return;
                      }
                      await applyRhythmShift(widget.habit, shift!);
                      if (mounted) setState(() => _done = true);
                    },
                    child: Text(premium
                        ? (isTr
                            ? '${RhythmInsights.clock(shift!.minute)}’e taşı'
                            : 'Move to ${RhythmInsights.clock(shift!.minute)}')
                        : (isTr ? 'Canlı Ritim’i aç' : 'Open Live Rhythm')),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
