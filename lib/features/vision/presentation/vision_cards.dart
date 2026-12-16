import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/nature/biome.dart';
import '../../../design_system/nature/nature.dart';
import '../../../design_system/nature/nature_form.dart';
import '../../../design_system/nature/nature_page.dart';
import '../../../design_system/nature/nature_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../../habit/domain/habit_model.dart';
import '../../habit/domain/habit_repository.dart';
import '../../habit/presentation/widgets/today_scenes.dart';
import '../data/vision_model.dart';
import '../data/vision_repository.dart';

bool _tr(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'tr';

/// The top of the goals page: the night sky of the theme's place, where every
/// goal is a star that shines as brightly as the goal has come along.
class GoalSky extends StatelessWidget {
  const GoalSky({
    super.key,
    required this.goals,
    required this.onAdd,
    required this.child,
  });
  final List<Vision> goals;
  final VoidCallback onAdd;

  /// What stands on the sky below the bar.
  final Widget child;

  static const _hour = 21.5;
  static Color sky(BuildContext context) => Biome.at(context).tone(_hour).top;
  static const ink = Color(0xFFF6F3EC);

  @override
  Widget build(BuildContext context) {
    final isTr = _tr(context);
    final place = Biome.of(NaturePalette(context).seed);
    return ClipPath(
      clipper: const ShoreClipper(),
      child: NatureClock(
        builder: (context, time) => CustomPaint(
          painter: _GoalSkyPainter(
            place: place,
            time: time,
            stars: [
              for (final goal in goals)
                VisionRepository.instance.progressOf(goal)
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 44),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SceneBar(
                  ink: ink,
                  title: Text(
                    isTr ? 'Hedeflerin' : 'Your goals',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -.3,
                        color: ink),
                  ),
                  action: IconButton(
                    tooltip: isTr ? 'Hedef ekle' : 'Add a goal',
                    onPressed: onAdd,
                    icon: const Icon(Icons.add_rounded),
                  ),
                ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoalSkyPainter extends CustomPainter {
  _GoalSkyPainter(
      {required this.place, required this.time, required this.stars})
      : super(repaint: time);
  final Biome place;
  final Animation<double> time;
  final List<double> stars;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final tone = place.tone(GoalSky._hour);
    final t = time.value * 2 * math.pi;
    canvas.drawRect(
        box,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [tone.top, tone.bottom],
          ).createShader(box));

    // Dust of far stars.
    final random = math.Random(11);
    for (var i = 0; i < 60; i++) {
      final at = Offset(random.nextDouble() * size.width,
          random.nextDouble() * size.height * .8);
      final twinkle = .25 + .25 * math.sin(t * 3 + i * 2.3);
      canvas.drawCircle(at, .5 + random.nextDouble() * .8,
          Paint()..color = Colors.white.withValues(alpha: twinkle));
    }

    // One star for every goal, on an arc across the sky. A goal that has
    // come far is large and warm; a new one is a small cold point.
    final lit = place.bloom;
    final n = stars.length;
    for (var i = 0; i < n; i++) {
      final u = n == 1 ? .78 : .14 + .72 * i / (n - 1);
      final at = Offset(
          size.width * u,
          size.height * (.62 - .3 * math.sin(math.pi * u)) +
              6 * math.sin(t + i));
      final grown = stars[i].clamp(0.0, 1.0);
      final pulse = .85 + .15 * math.sin(t * 2 + i);
      final radius = 2.2 + 4.2 * grown;
      final color = Color.lerp(Colors.white, lit, grown)!;
      canvas.drawCircle(
          at,
          radius * 4.5 * pulse,
          Paint()
            ..shader = RadialGradient(colors: [
              color.withValues(alpha: .18 + .3 * grown),
              color.withValues(alpha: 0),
            ]).createShader(
                Rect.fromCircle(center: at, radius: radius * 4.5 * pulse)));
      _spark(canvas, at, radius * 1.8, color);
      canvas.drawCircle(at, radius * .55, Paint()..color = color);
    }

    // The land lies dark below.
    final top = size.height * .9;
    final land = Path()..moveTo(0, size.height);
    for (var i = 0; i <= 48; i++) {
      final u = i / 48;
      land.lineTo(size.width * u, place.farLine(u, top, 12, .7));
    }
    canvas.drawPath(
        land..lineTo(size.width, size.height), Paint()..color = tone.hillBack);
  }

  void _spark(Canvas canvas, Offset at, double r, Color color) {
    final path = Path();
    for (var k = 0; k < 8; k++) {
      final a = k * math.pi / 4 - math.pi / 2;
      final d = k.isEven ? r : r * .32;
      final p = at + Offset(math.cos(a) * d, math.sin(a) * d);
      k == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
        path..close(), Paint()..color = color.withValues(alpha: .9));
  }

  @override
  bool shouldRepaint(_GoalSkyPainter old) =>
      old.place != place || old.stars.length != stars.length;
}

/// The habits linked with [goal], in the order of the habit list.
List<Habit> goalHabits(Vision goal) => [
      for (final habit in HabitRepository.instance.habits)
        if (goal.linkedHabitIds.contains(habit.id) ||
            habit.linkedVisionId == goal.id)
          habit
    ];

/// One goal on the goals page.
class GoalCard extends StatelessWidget {
  const GoalCard({
    super.key,
    required this.goal,
    required this.onToday,
    required this.onOpen,
    required this.onMenu,
    required this.onShowToday,
    required this.onHabits,
    required this.onSteps,
  });
  final Vision goal;

  /// Whether this goal stands on the Today page.
  final bool onToday;
  final VoidCallback onOpen;
  final VoidCallback onMenu;
  final VoidCallback onShowToday;
  final VoidCallback onHabits;
  final VoidCallback onSteps;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final isTr = _tr(context);
    final color = Color(goal.colorValue);
    final strong = p.text(color);
    final progress = VisionRepository.instance.progressOf(goal);
    final percent = (progress * 100).round();
    final habits = goalHabits(goal);
    final done = goal.tasks.where((t) => t.isCompleted).length;
    final facts = [
      isTr ? '%$percent' : '$percent%',
      if (habits.isNotEmpty)
        isTr
            ? '${habits.length} alışkanlık'
            : '${habits.length} ${habits.length == 1 ? 'habit' : 'habits'}',
      if (goal.tasks.isNotEmpty)
        isTr
            ? '$done/${goal.tasks.length} adım'
            : '$done/${goal.tasks.length} steps',
    ];
    final until = goal.endDate;
    return Material(
      color: p.card,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        onLongPress: () {
          HapticFeedback.mediumImpact();
          onMenu();
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GoalCover(goal: goal, size: 52),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(goal.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: FormText.heading(p).copyWith(fontSize: 19)),
                        const SizedBox(height: 4),
                        Text(
                          [
                            ...facts,
                            if (until != null)
                              isTr
                                  ? '${until.day}.${until.month}.${until.year} hedefi'
                                  : 'by ${until.day}/${until.month}/${until.year}',
                          ].join(' · '),
                          style: FormText.detail(p),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isTr ? 'Diğer' : 'More',
                    onPressed: onMenu,
                    icon: Icon(Icons.more_horiz_rounded, color: p.muted),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 14, 12, 0),
                child: _Growth(value: progress, color: strong, empty: p.empty),
              ),
              if (habits.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 14, 12, 0),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final habit in habits)
                        _HabitChip(habit: habit, color: color),
                    ],
                  ),
                ),
              if (goal.tasks.isNotEmpty) ...[
                const SizedBox(height: 8),
                for (final task in goal.tasks.take(3))
                  _StepLine(
                    title: task.title,
                    done: task.isCompleted,
                    color: color,
                    onTap: () =>
                        VisionRepository.instance.toggleTask(goal.id, task.id),
                  ),
                if (goal.tasks.length > 3)
                  Padding(
                    padding: const EdgeInsets.only(left: 38, bottom: 4),
                    child: Text(
                      isTr
                          ? '${goal.tasks.length - 3} adım daha'
                          : '${goal.tasks.length - 3} more steps',
                      style: FormText.detail(p),
                    ),
                  ),
              ],
              const SizedBox(height: 6),
              Wrap(
                spacing: 2,
                children: [
                  _CardAction(
                    icon: onToday
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    label: onToday
                        ? (isTr ? 'Bugün\'de' : 'On Today')
                        : (isTr ? 'Bugün\'de göster' : 'Show on Today'),
                    color: onToday ? strong : p.ink,
                    selected: onToday,
                    onTap: onShowToday,
                  ),
                  _CardAction(
                    icon: Icons.link_rounded,
                    label: isTr ? 'Alışkanlıklar' : 'Habits',
                    color: p.ink,
                    onTap: onHabits,
                  ),
                  _CardAction(
                    icon: Icons.checklist_rounded,
                    label: isTr ? 'Adımlar' : 'Steps',
                    color: p.ink,
                    onTap: onSteps,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Growth extends StatelessWidget {
  const _Growth(
      {required this.value, required this.color, required this.empty});
  final double value;
  final Color color;
  final Color empty;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(end: value),
        duration: growTime(context, 700),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: SizedBox(
            height: 8,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: empty),
                FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: v.clamp(0.0, 1.0),
                  child: ColoredBox(color: color),
                ),
              ],
            ),
          ),
        ),
      );
}

class _HabitChip extends StatelessWidget {
  const _HabitChip({required this.habit, required this.color});
  final Habit habit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: p.dark ? .18 : .12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text((habit.emoji ?? '').isEmpty ? '•' : habit.emoji!,
              style: const TextStyle(fontSize: 15)),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: Text(habit.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: p.ink,
                    decoration:
                        habit.isCompleted ? TextDecoration.lineThrough : null)),
          ),
        ],
      ),
    );
  }
}

class _StepLine extends StatelessWidget {
  const _StepLine(
      {super.key,
      required this.title,
      required this.done,
      required this.color,
      required this.onTap,
      this.trailing});
  final String title;
  final bool done;
  final Color color;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            ChoiceRing(selected: done, color: color),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: FormText.option(p).copyWith(
                  fontSize: 16,
                  color: done ? p.muted : p.ink,
                  decoration: done ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

class _CardAction extends StatelessWidget {
  const _CardAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.selected = false,
  });
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) => Semantics(
        selected: selected,
        child: TextButton.icon(
          onPressed: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          style: TextButton.styleFrom(
            foregroundColor: color,
            minimumSize: const Size(0, 46),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            textStyle:
                const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          icon: Icon(icon, size: 20),
          label: Text(label),
        ),
      );
}

/// The steps of [goal]: they can be added, ticked and taken away.
Future<void> showGoalSteps(BuildContext context, Vision goal) {
  final isTr = _tr(context);
  final repo = VisionRepository.instance;
  final field = TextEditingController();
  Future<void> add(StateSetter setState) async {
    final title = field.text.trim();
    if (title.isEmpty) return;
    await repo.addTask(goal.id, title);
    field.clear();
    setState(() {});
  }

  return showNatureSheet<void>(
    context,
    title: isTr ? 'Adımlar' : 'Steps',
    detail: isTr
        ? 'Bir kez yapılıp biten işler. Her biri hedefini biraz ilerletir.'
        : 'Things done once. Each one moves your goal along.',
    builder: (context, setState) {
      final p = NaturePalette(context);
      final now =
          repo.visions.firstWhere((v) => v.id == goal.id, orElse: () => goal);
      final color = Color(now.colorValue);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: LineField(
                  controller: field,
                  hint: isTr ? 'Yeni bir adım' : 'A new step',
                  color: p.accent,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => add(setState),
                ),
              ),
              IconButton.filledTonal(
                tooltip: isTr ? 'Ekle' : 'Add',
                onPressed: () => add(setState),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (now.tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                isTr ? 'Henüz adım yok.' : 'No steps yet.',
                style: FormText.detail(p),
              ),
            ),
          for (final task in now.tasks)
            _StepLine(
              key: ValueKey(task.id),
              title: task.title,
              done: task.isCompleted,
              color: color,
              onTap: () async {
                await repo.toggleTask(goal.id, task.id);
                setState(() {});
              },
              trailing: IconButton(
                tooltip: isTr ? 'Sil' : 'Delete',
                onPressed: () async {
                  await repo.removeTask(goal.id, task.id);
                  setState(() {});
                },
                icon: Icon(Icons.close_rounded, color: p.muted),
              ),
            ),
        ],
      );
    },
  ).whenComplete(field.dispose);
}

/// Which habits work towards [goal].
Future<void> showGoalHabits(BuildContext context, Vision goal) async {
  final isTr = _tr(context);
  final habits = HabitRepository.instance.habits;
  final picked = {for (final h in goalHabits(goal)) h.id};
  final before = {...picked};
  final save = await showNatureSheet<bool>(
    context,
    title: isTr ? 'Alışkanlık bağla' : 'Link habits',
    detail: habits.isEmpty
        ? (isTr
            ? 'Önce bir alışkanlık oluştur, sonra onu buraya bağlarsın.'
            : 'Create a habit first, then link it here.')
        : (isTr
            ? 'Bağladığın alışkanlıkların her günü hedefini ilerletir.'
            : 'Every day of a linked habit moves the goal along.'),
    action: habits.isEmpty ? null : AppLocalizations.of(context).save,
    onAction: () => true,
    builder: (context, setState) {
      final p = NaturePalette(context);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final habit in habits)
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => picked.contains(habit.id)
                    ? picked.remove(habit.id)
                    : picked.add(habit.id));
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 58),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: habit.color.withValues(alpha: .18),
                      ),
                      child: Text(
                          (habit.emoji ?? '').isEmpty ? '•' : habit.emoji!,
                          style: const TextStyle(fontSize: 20)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(habit.title, style: FormText.option(p)),
                    ),
                    const SizedBox(width: 12),
                    ChoiceRing(
                        selected: picked.contains(habit.id), color: p.accent),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
  if (save != true ||
      (picked.length == before.length && picked.containsAll(before))) {
    return;
  }
  final repo = VisionRepository.instance;
  final now =
      repo.visions.firstWhere((v) => v.id == goal.id, orElse: () => goal);
  for (final habit in habits) {
    final want = picked.contains(habit.id);
    if (want && habit.linkedVisionId != goal.id) {
      habit.linkedVisionId = goal.id;
      await HabitRepository.instance.updateHabit(habit);
    } else if (!want && habit.linkedVisionId == goal.id) {
      habit.linkedVisionId = null;
      await HabitRepository.instance.updateHabit(habit);
    }
  }
  await repo.update(now.copyWith(linkedHabitIds: picked.toList()));
}

/// Everything about [goal] at once, with what can be done with it.
Future<void> showGoalSummary(
  BuildContext context,
  Vision goal, {
  required VoidCallback onEdit,
  required VoidCallback onDelete,
}) {
  final isTr = _tr(context);
  final words = MaterialLocalizations.of(context);
  final repo = VisionRepository.instance;
  return showNatureSheet<void>(
    context,
    title: goal.title,
    detail: (goal.description ?? '').trim().isEmpty ? null : goal.description,
    trailing: GoalCover(goal: goal, size: 48),
    builder: (sheet, setState) {
      final p = NaturePalette(context);
      final now =
          repo.visions.firstWhere((v) => v.id == goal.id, orElse: () => goal);
      final color = Color(now.colorValue);
      final strong = p.text(color);
      final progress = repo.progressOf(now);
      final habits = goalHabits(now);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                isTr
                    ? '%${(progress * 100).round()}'
                    : '${(progress * 100).round()}%',
                style: TextStyle(
                    fontSize: 40,
                    height: 1,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -1.2,
                    color: strong),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(isTr ? 'yol aldın' : 'of the way',
                    style: FormText.detail(p)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _Growth(value: progress, color: strong, empty: p.empty),
          const SizedBox(height: 20),
          FactList(facts: [
            (
              isTr ? 'Başladı' : 'Started',
              words.formatMediumDate(now.startDate ?? now.createdAt),
              null
            ),
            (
              isTr ? 'Hedef tarih' : 'Target date',
              now.endDate == null
                  ? (isTr ? 'Yok, acelen yok' : 'None, no hurry')
                  : words.formatMediumDate(now.endDate!),
              null
            ),
          ]),
          FormSection(
            title: isTr ? 'Alışkanlıklar' : 'Habits',
            detail: habits.isEmpty
                ? (isTr
                    ? 'Bağlı alışkanlık yok. Bağladığın her gün hedefini ilerletir.'
                    : 'No linked habits. Every day of one moves the goal along.')
                : null,
            trailing: TextButton(
              onPressed: () async {
                await showGoalHabits(context, now);
                setState(() {});
              },
              child: Text(isTr ? 'Bağla' : 'Link'),
            ),
            child: Column(
              children: [
                for (final habit in habits)
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 52),
                    child: Row(
                      children: [
                        Text((habit.emoji ?? '').isEmpty ? '•' : habit.emoji!,
                            style: const TextStyle(fontSize: 22)),
                        const SizedBox(width: 14),
                        Expanded(
                            child:
                                Text(habit.title, style: FormText.option(p))),
                        if (habit.currentStreak > 0)
                          Text(
                              isTr
                                  ? '${habit.currentStreak} gün seri'
                                  : '${habit.currentStreak}-day streak',
                              style: FormText.detail(p)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          FormSection(
            title: isTr ? 'Adımlar' : 'Steps',
            detail: now.tasks.isEmpty
                ? (isTr ? 'Henüz adım yok.' : 'No steps yet.')
                : null,
            trailing: TextButton(
              onPressed: () async {
                await showGoalSteps(context, now);
                setState(() {});
              },
              child: Text(isTr ? 'Yönet' : 'Manage'),
            ),
            child: Column(
              children: [
                for (final task in now.tasks)
                  _StepLine(
                    key: ValueKey(task.id),
                    title: task.title,
                    done: task.isCompleted,
                    color: color,
                    onTap: () async {
                      await repo.toggleTask(now.id, task.id);
                      setState(() {});
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheet);
                    onEdit();
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: const StadiumBorder(),
                    foregroundColor: p.ink,
                    side: BorderSide(color: p.line),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  label: Text(AppLocalizations.of(context).edit),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                tooltip: AppLocalizations.of(context).delete,
                onPressed: () {
                  Navigator.pop(sheet);
                  onDelete();
                },
                icon: Icon(Icons.delete_outline_rounded, color: p.clay),
              ),
            ],
          ),
        ],
      );
    },
  );
}
