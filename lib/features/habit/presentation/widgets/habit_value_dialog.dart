import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design_system/nature/nature.dart';
import '../../../../design_system/nature/nature_form.dart';
import '../../../../design_system/nature/nature_sheet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/habit_model.dart';
import '../../domain/habit_types.dart';
import '../../domain/subtask_model.dart';
import '../../../timer/timer_screen.dart';

/// Shows the data entry for advanced habits (numerical, timer, subtasks), in
/// the same sheet as every other form of the app.
Future<void> showAdvancedHabitDialog({
  required BuildContext context,
  required Habit habit,
  required int currentProgress,
  required ValueChanged<int> onValueUpdate,
  List<Subtask>? subtasks,
  Function(String, bool)? onSubtaskToggle,
}) async {
  if (habit.habitType == HabitType.subtasks) {
    await _showSubtasksSheet(
      context: context,
      habit: habit,
      subtasks: subtasks ?? habit.subtasks,
      onSubtaskToggle: onSubtaskToggle,
    );
    return;
  }

  final l10n = AppLocalizations.of(context);
  final isTr = l10n.localeName.startsWith('tr');
  final isTimer = habit.habitType == HabitType.timer;
  final unit = (habit.unit?.isNotEmpty ?? false)
      ? habit.unit!
      : (isTimer ? l10n.minutes.toLowerCase() : l10n.valueLabel.toLowerCase());
  var value = currentProgress < 0 ? 0 : currentProgress;
  final controller = TextEditingController(text: '$value');

  final saved = await showNatureSheet<int>(
    context,
    title: habit.title,
    detail: _ruleHint(habit, l10n, unit),
    trailing: _HabitBadge(habit: habit),
    action: isTr ? 'Kaydet' : 'Save',
    onAction: () => int.tryParse(controller.text) ?? value,
    builder: (context, setState) {
      final p = NaturePalette(context);
      final target = habit.targetCount;
      final progress = target > 0 ? (value / target).clamp(0.0, 1.0) : 0.0;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isTimer) ...[
            _TimerLink(
              color: habit.color,
              label:
                  isTr ? 'Zamanlayıcıyla süre tut' : 'Track it with the timer',
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const TimerScreen()),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
          NumberStepper(
            value: value,
            label: '$value',
            controller: controller,
            min: 0,
            max: isTimer ? 24 * 60 : 999999,
            step: isTimer ? 5 : 1,
            onChanged: (number) {
              HapticFeedback.selectionClick();
              setState(() => value = number);
            },
          ),
          const SizedBox(height: 2),
          Text(
            isTimer && value >= 60
                ? '$unit · ${_hoursAndMinutes(value, isTr)}'
                : unit,
            textAlign: TextAlign.center,
            style: FormText.detail(p),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  isTr ? 'Bugünkü ilerleme' : "Today's progress",
                  style: FormText.option(p),
                ),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: FormText.option(p).copyWith(
                  color: p.text(habit.color),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              minHeight: 10,
              value: progress,
              backgroundColor: p.empty,
              valueColor: AlwaysStoppedAnimation(habit.color),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$value / $target $unit',
            style: FormText.detail(p),
          ),
        ],
      );
    },
  );
  controller.dispose();
  if (saved != null) {
    HapticFeedback.mediumImpact();
    onValueUpdate(saved);
  }
}

String _hoursAndMinutes(int minutes, bool isTr) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (isTr) return m == 0 ? '$h sa' : '$h sa $m dk';
  return m == 0 ? '$h h' : '$h h $m min';
}

/// What counts as done, in words, for habits with a rule.
String? _ruleHint(Habit habit, AppLocalizations l10n, String unit) {
  final targetText = '${habit.targetCount} $unit';
  if (habit.habitType == HabitType.numerical) {
    return switch (habit.numericalTargetType) {
      NumericalTargetType.minimum => l10n.ruleEnteredValueAtLeast(targetText),
      NumericalTargetType.exact => l10n.ruleEnteredValueExactly(targetText),
      NumericalTargetType.maximum => l10n.ruleEnteredValueAtMost(targetText),
    };
  }
  if (habit.habitType == HabitType.timer) {
    return switch (habit.timerTargetType) {
      TimerTargetType.minimum => l10n.ruleEnteredDurationAtLeast(targetText),
      TimerTargetType.exact => l10n.ruleEnteredDurationExactly(targetText),
      TimerTargetType.maximum => l10n.ruleEnteredDurationAtMost(targetText),
    };
  }
  return null;
}

/// The habit's own mark next to the title.
class _HabitBadge extends StatelessWidget {
  const _HabitBadge({required this.habit});
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final emoji = habit.emoji;
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Color.alphaBlend(
            habit.color.withValues(alpha: p.dark ? .3 : .18), p.card),
      ),
      child: emoji != null && emoji.isNotEmpty
          ? Text(emoji, style: const TextStyle(fontSize: 22))
          : Icon(habit.icon, color: p.text(habit.color), size: 22),
    );
  }
}

/// A quiet card that opens the timer.
class _TimerLink extends StatelessWidget {
  const _TimerLink(
      {required this.color, required this.label, required this.onTap});
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Ink(
          decoration: natureBox(context, color: color),
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(
            children: [
              Icon(Icons.play_circle_outline_rounded,
                  color: p.text(color), size: 26),
              const SizedBox(width: 14),
              Expanded(child: Text(label, style: FormText.option(p))),
              Icon(Icons.chevron_right_rounded, color: p.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// The checklist of a habit made of steps.
Future<void> _showSubtasksSheet({
  required BuildContext context,
  required Habit habit,
  required List<Subtask> subtasks,
  Function(String, bool)? onSubtaskToggle,
}) async {
  final isTr = Localizations.localeOf(context).languageCode == 'tr';
  await showNatureSheet<void>(
    context,
    title: habit.title,
    trailing: _HabitBadge(habit: habit),
    builder: (context, setState) {
      final p = NaturePalette(context);
      final done = subtasks.where((s) => s.isCompleted).length;
      final total = subtasks.length;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isTr ? '$done / $total tamamlandı' : '$done / $total done',
            style: FormText.detail(p),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              minHeight: 8,
              value: total > 0 ? done / total : 0,
              backgroundColor: p.empty,
              valueColor: AlwaysStoppedAnimation(habit.color),
            ),
          ),
          const SizedBox(height: 12),
          for (final subtask in subtasks)
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                final value = !subtask.isCompleted;
                HapticFeedback.selectionClick();
                setState(() => subtask.isCompleted = value);
                onSubtaskToggle?.call(subtask.id, value);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        subtask.title,
                        style: FormText.option(p).copyWith(
                          color: subtask.isCompleted ? p.muted : p.ink,
                          decoration: subtask.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ChoiceRing(
                        selected: subtask.isCompleted, color: habit.color),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}
