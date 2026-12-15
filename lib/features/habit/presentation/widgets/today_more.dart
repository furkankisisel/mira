import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design_system/nature/nature.dart';
import '../../../../design_system/nature/nature_form.dart';
import '../../../../design_system/nature/nature_sheet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/daily_task_model.dart';
import '../../domain/daily_task_repository.dart';
import '../../domain/habit_repository.dart';
import 'daily_task_dialog.dart';

/// The tasks of the day, below the habits.
class TodayMore extends StatelessWidget {
  const TodayMore({
    super.key,
    required this.date,
    required this.onAddTask,
  });
  final DateTime date;
  final VoidCallback onAddTask;

  static final _tasks = DailyTaskRepository.instance;

  String get _day => '${date.year}-${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([_tasks, HabitRepository.instance]),
        builder: (context, _) => _lines(context),
      );

  Widget _lines(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isTr = l10n.localeName.startsWith('tr');
    final tasks = _tasks.tasksForDateWithCarryover(_day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DayPart(
          isTr ? 'Görevler' : 'Tasks',
          trailing: IconButton(
            tooltip: isTr ? 'Görev ekle' : 'Add task',
            onPressed: onAddTask,
            icon: Icon(Icons.add_rounded,
                size: 24, color: NaturePalette(context).muted),
          ),
        ),
        if (tasks.isEmpty)
          _Hint(
            isTr ? 'Bugün için görev yok' : 'No tasks for today',
            onTap: onAddTask,
          ),
        for (final task in tasks)
          _TaskLine(
            key: ValueKey(task.id),
            task: task,
            onTap: () => _toggle(task),
            onLongPress: () => _options(context, task),
          ),
      ],
    );
  }

  Future<void> _toggle(DailyTask task) {
    unawaited(HapticFeedback.selectionClick());
    task
      ..isDone = !task.isDone
      ..completionDateKey = task.isDone ? _day : null;
    return _tasks.updateTask(task);
  }

  Future<void> _options(BuildContext context, DailyTask task) {
    final l10n = AppLocalizations.of(context);
    final isTr = l10n.localeName.startsWith('tr');
    unawaited(HapticFeedback.mediumImpact());
    final note = task.description.trim();
    return showNatureSheet<void>(
      context,
      title: task.title,
      detail: note.isEmpty ? null : note,
      builder: (sheet, _) => Column(
        children: [
          SheetAction(
            icon: Icons.edit_outlined,
            label: isTr ? 'Düzenle' : 'Edit',
            onTap: () async {
              Navigator.pop(sheet);
              final changed = await showDialog<Map<String, dynamic>>(
                context: context,
                builder: (_) => DailyTaskDialog(
                  initialTitle: task.title,
                  initialDescription: task.description,
                  isEditing: true,
                ),
              );
              final title = (changed?['title'] as String?)?.trim() ?? '';
              if (title.isEmpty) return;
              task
                ..title = title
                ..description =
                    (changed!['description'] as String?)?.trim() ?? '';
              await _tasks.updateTask(task);
            },
          ),
          SheetAction(
            icon: Icons.delete_outline_rounded,
            label: isTr ? 'Sil' : 'Delete',
            color: NaturePalette(context).clay,
            onTap: () {
              Navigator.pop(sheet);
              _tasks.removeTask(task.id);
            },
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(
      {required this.mark,
      required this.title,
      this.faded = false,
      this.onTap,
      this.onLongPress});
  final Widget mark;
  final String title;
  final bool faded;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Row(
            children: [
              SizedBox(width: 42, child: Center(child: mark)),
              const SizedBox(width: 16),
              Expanded(
                child: Text(title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: FormText.option(p)
                        .copyWith(color: faded ? p.muted : p.ink)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskLine extends StatelessWidget {
  const _TaskLine(
      {super.key,
      required this.task,
      required this.onTap,
      required this.onLongPress});
  final DailyTask task;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return Semantics(
      button: true,
      checked: task.isDone,
      child: _Line(
        onTap: onTap,
        onLongPress: onLongPress,
        title: task.title,
        faded: task.isDone,
        mark: AnimatedContainer(
          duration: growTime(context, 220),
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: task.isDone ? p.accent : p.accent.withValues(alpha: 0),
            border:
                Border.all(color: task.isDone ? p.accent : p.muted, width: 1.6),
          ),
          child: task.isDone
              ? Icon(Icons.check_rounded, size: 17, color: inkOn(p.accent))
              : null,
        ),
      ),
    );
  }
}

/// A quiet line that leads on.
class _Hint extends StatelessWidget {
  const _Hint(this.text, {required this.onTap});
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          alignment: AlignmentDirectional.centerStart,
          child: Text(text,
              style:
                  TextStyle(fontSize: 16, color: NaturePalette(context).muted)),
        ),
      );
}

/// The name of a group, above its lines.
class DayPart extends StatelessWidget {
  const DayPart(this.name, {super.key, this.trailing});
  final String name;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 18, 12, 2),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(name,
                      style: FormText.heading(NaturePalette(context))),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      );
}
