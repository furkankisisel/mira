import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/timer/timer_controller.dart';
import '../../design_system/nature/landscape.dart';
import '../../design_system/nature/nature.dart';
import '../../design_system/nature/nature_form.dart';
import '../../design_system/nature/nature_sheet.dart';
import '../../design_system/theme/theme_variations.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/premium_gate.dart';
import '../habit/domain/habit_model.dart';
import '../habit/domain/habit_repository.dart';
import '../habit/domain/habit_types.dart';
import '../rhythm/presentation/widgets/sky_painter.dart';
import '../social/data/room_service.dart';
import 'widgets/landscape_timer_screen.dart';
import 'widgets/timer_scene.dart';

/// The whole screen is the place where the time passes: the numbers stand in
/// the sky, the tree grows on the hill and the buttons lie on the ground.
class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key, this.variant, this.showAppBar = true});
  final ThemeVariant? variant;
  final bool showAppBar;
  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  final controller = TimerController.instance;

  bool get _isTr => Localizations.localeOf(context).languageCode == 'tr';

  @override
  void initState() {
    super.initState();
    controller.addListener(_onChange);
  }

  @override
  void dispose() {
    controller.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  void _setMode(TimerMode mode) {
    if (mode == controller.activeMode) return;
    HapticFeedback.selectionClick();
    controller.setMode(mode);
  }

  TimerDialMode get _mode => switch (controller.activeMode) {
        TimerMode.stopwatch => TimerDialMode.stopwatch,
        TimerMode.countdown => TimerDialMode.countdown,
        TimerMode.pomodoro => TimerDialMode.pomodoro,
      };

  Duration get _time => switch (controller.activeMode) {
        TimerMode.stopwatch => controller.elapsed,
        TimerMode.countdown => controller.countdownRemaining,
        TimerMode.pomodoro => controller.pomodoroRemaining,
      };

  Duration? get _total => switch (controller.activeMode) {
        TimerMode.stopwatch => null,
        TimerMode.countdown => controller.countdownTotal,
        TimerMode.pomodoro => controller.pomodoroPhaseDuration,
      };

  @override
  Widget build(BuildContext context) {
    final scene = TimerScene(
      mode: _mode,
      duration: _time,
      total: _total,
      isWorkPhase: controller.pomodoroWorkPhase,
    );
    final text = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.5);

    return TweenAnimationBuilder<double>(
      // The sky turns slowly when the phase or the timer changes.
      tween: Tween(end: scene.hour),
      duration: growTime(context, 900),
      curve: Curves.easeInOutCubic,
      builder: (context, hour, _) {
        final tone = SkyTone.at(hour);
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: widget.showAppBar && tone.isDark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: Scaffold(
            backgroundColor: tone.hillFront,
            body: LayoutBuilder(builder: (context, box) {
              final below = MediaQuery.paddingOf(context).bottom;
              final ground = 128 + 46 * text + below;
              final horizon = 1 - (ground + 34) / box.maxHeight;
              return GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragEnd: (drag) {
                  final speed = drag.primaryVelocity ?? 0;
                  if (speed.abs() < 250) return;
                  final next =
                      controller.activeMode.index + (speed < 0 ? 1 : -1);
                  if (next >= 0 && next < TimerMode.values.length) {
                    _setMode(TimerMode.values[next]);
                  }
                },
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    NatureClock(
                      period: const Duration(seconds: 24),
                      builder: (context, wind) => CustomPaint(
                        painter: _ScenePainter(
                          hour: hour,
                          day: scene.day,
                          wind: wind,
                          horizon: horizon,
                        ),
                      ),
                    ),
                    SafeArea(
                      top: widget.showAppBar,
                      bottom: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (widget.showAppBar) _header(tone),
                          _modes(tone),
                          Expanded(child: _reading(tone, scene)),
                          SizedBox(
                            height: ground,
                            child: Padding(
                              padding: EdgeInsets.only(bottom: below),
                              child: _controls(tone),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (controller.hasPending)
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: ground + 4,
                        child: _pending(),
                      ),
                  ],
                ),
              );
            }),
          ),
        );
      },
    );
  }

  // ─── Sky ──────────────────────────────────────────────────────────────

  Widget _header(SkyTone tone) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: IconTheme(
          data: IconThemeData(color: tone.ink, size: 24),
          child: Row(
            children: [
              if (Navigator.canPop(context))
                IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  color: tone.ink,
                  onPressed: () => Navigator.maybePop(context),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              const Spacer(),
              IconButton(
                tooltip: l10n.hardMode,
                color: tone.ink,
                isSelected: controller.hardMode,
                onPressed: () {
                  HapticFeedback.lightImpact();
                  controller.toggleHardMode();
                },
                icon: const Icon(Icons.lock_open_rounded),
                selectedIcon: const Icon(Icons.lock_rounded),
              ),
              IconButton(
                tooltip: l10n.fullScreen,
                color: tone.ink,
                onPressed: () async {
                  if (!await requirePremium(context)) return;
                  if (!mounted) return;
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          LandscapeTimerScreen(variant: widget.variant),
                    ),
                  );
                },
                icon: const Icon(Icons.stay_current_landscape_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _modes(SkyTone tone) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(12, widget.showAppBar ? 0 : 10, 12, 0),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            for (final (mode, label) in [
              (TimerMode.stopwatch, l10n.timerTabStopwatch),
              (TimerMode.countdown, l10n.timerTabCountdown),
              (TimerMode.pomodoro, l10n.timerTabPomodoro),
            ])
              Semantics(
                button: true,
                selected: controller.activeMode == mode,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _setMode(mode),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 17,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                            color: tone.ink.withValues(
                                alpha: controller.activeMode == mode ? 1 : .62),
                          ),
                        ),
                        const SizedBox(height: 5),
                        AnimatedContainer(
                          duration: growTime(context, 240),
                          curve: Curves.easeOutCubic,
                          width: controller.activeMode == mode ? 22 : 0,
                          height: 3,
                          decoration: BoxDecoration(
                            color: tone.ink,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _clock(Duration d) {
    final rest = '${_two(d.inMinutes % 60)}:${_two(d.inSeconds % 60)}';
    return d.inHours > 0 ? '${d.inHours}:$rest' : rest;
  }

  /// The numbers with what they count above them and how far they are below.
  Widget _reading(SkyTone tone, TimerScene scene) {
    final l10n = AppLocalizations.of(context);
    final mode = controller.activeMode;
    final running = controller.isRunning;
    final unset = mode == TimerMode.countdown && !controller.hasCountdown;
    final habit = _activeHabit;
    final small = TextStyle(
      fontSize: 16,
      height: 1.3,
      fontWeight: FontWeight.w500,
      color: tone.ink.withValues(alpha: .82),
    );
    final VoidCallback? edit = running
        ? null
        : switch (mode) {
            TimerMode.stopwatch => null,
            TimerMode.countdown => _showCountdownSettings,
            TimerMode.pomodoro => _showPomodoroSettings,
          };
    final label = switch (mode) {
      TimerMode.pomodoro => controller.pomodoroWorkPhase
          ? l10n.timerPomodoroWorkPhase
          : l10n.timerPomodoroBreakPhase,
      TimerMode.countdown when unset => l10n.timerSetDurationFirst,
      _ => habit?.title ?? (_isTr ? 'Serbest süre' : 'Free time'),
    };

    return LayoutBuilder(
      builder: (context, box) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: box.maxWidth,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: small.copyWith(fontSize: 18)),
                Semantics(
                  button: edit != null,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: edit,
                    child: SizedBox(
                      width: double.infinity,
                      child: FittedBox(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _clock(_time),
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(
                            fontSize: 120,
                            height: 1.12,
                            fontWeight: FontWeight.w500,
                            letterSpacing: -5,
                            color: tone.ink.withValues(alpha: unset ? .45 : 1),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                VineProgress(
                  value: scene.ring,
                  alive: running,
                  color: tone.isDark
                      ? const Color(0xFFA9C6A0)
                      : const Color(0xFF45664A),
                  empty: tone.ink.withValues(alpha: .2),
                ),
                const SizedBox(height: 10),
                if (mode == TimerMode.pomodoro)
                  _rounds(tone, scene, small)
                else if (mode == TimerMode.countdown && !running)
                  _presets()
                else if (mode == TimerMode.countdown)
                  Text(l10n.percentCompleted((scene.day * 100).floor()),
                      style: small),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Habit? get _activeHabit {
    final id = controller.activeTimerHabitId;
    if (id == null) return null;
    return HabitRepository.instance.findById(id) ??
        RoomService.instance.findHabitById(id);
  }

  /// Every round of work is a plant, the finished ones flower.
  Widget _rounds(SkyTone tone, TimerScene scene, TextStyle style) {
    final l10n = AppLocalizations.of(context);
    final rounds = math.max(1, controller.pomodoroLongBreakInterval);
    final all = controller.pomodoroCompletedWorkSessions;
    final done = all % rounds;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < math.min(rounds, 8); i++)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: GrowthMark(
              size: 34,
              grown: i < done
                  ? 1
                  : i == done && controller.pomodoroWorkPhase
                      ? .5 + .4 * scene.day
                      : 0,
              color: tone.ink,
              seed: tone.ink.withValues(alpha: .5),
              bloom: i < done
                  ? (tone.isDark
                      ? const Color(0xFFE0A288)
                      : const Color(0xFFB9603F))
                  : null,
            ),
          ),
        const SizedBox(width: 6),
        Flexible(
            child: Text(l10n.timerPomodoroCompletedWork(all), style: style)),
      ],
    );
  }

  Widget _presets() {
    final p = NaturePalette(context);
    final l10n = AppLocalizations.of(context);
    final minutes = controller.countdownTotal.inSeconds / 60;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final value in const [5, 15, 25, 45])
          ChoicePill(
            label: '$value',
            color: p.sun,
            selected: minutes == value,
            onTap: () => controller.setCountdown(Duration(minutes: value)),
          ),
        ChoicePill(
          icon: Icons.tune_rounded,
          label: l10n.custom,
          color: p.sun,
          selected: controller.hasCountdown &&
              !const [5, 15, 25, 45].contains(minutes),
          onTap: _showCountdownSettings,
        ),
      ],
    );
  }

  // ─── Ground ───────────────────────────────────────────────────────────

  Widget _controls(SkyTone tone) {
    final l10n = AppLocalizations.of(context);
    final mode = controller.activeMode;
    final running = controller.isRunning;
    final started = switch (mode) {
      TimerMode.stopwatch => controller.elapsed > Duration.zero,
      TimerMode.countdown => controller.hasCountdown &&
          controller.countdownRemaining != controller.countdownTotal,
      TimerMode.pomodoro => running ||
          controller.pomodoroRemaining != controller.pomodoroPhaseDuration ||
          controller.pomodoroCompletedWorkSessions > 0,
    };
    void toggle() {
      HapticFeedback.lightImpact();
      if (running) {
        controller.pause();
      } else {
        switch (mode) {
          case TimerMode.stopwatch:
            controller.start();
          case TimerMode.countdown:
            controller.hasCountdown
                ? controller.startCountdown()
                : _showCountdownSettings();
          case TimerMode.pomodoro:
            controller.startPomodoro();
        }
      }
    }

    final reset = _GroundButton(
      icon: Icons.refresh_rounded,
      label: l10n.reset,
      ink: tone.ink,
      onPressed: started ? controller.reset : null,
    );
    final finish = _GroundButton(
      icon: Icons.flag_rounded,
      label: l10n.finish,
      ink: tone.ink,
      onPressed: started ? controller.finish : null,
    );
    final sessions = controller.sessions.length;

    return Column(
      children: [
        SizedBox(
          height: 88 + 20 * MediaQuery.textScalerOf(context).scale(1),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (mode == TimerMode.pomodoro) ...[
                  Expanded(child: reset),
                  Expanded(child: finish),
                ] else
                  Expanded(child: reset),
                Semantics(
                  button: true,
                  label: running ? l10n.timerPause : l10n.start,
                  child: Material(
                    color: tone.ink,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: toggle,
                      child: SizedBox.square(
                        dimension: 88,
                        child: AnimatedSwitcher(
                          duration: growTime(context, 200),
                          transitionBuilder: (child, animation) =>
                              ScaleTransition(scale: animation, child: child),
                          child: Icon(
                            running
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            key: ValueKey(running),
                            size: 44,
                            color: tone.isDark
                                ? const Color(0xFF232C44)
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (mode == TimerMode.pomodoro) ...[
                  Expanded(
                    child: _GroundButton(
                      icon: Icons.skip_next_rounded,
                      label: l10n.skip,
                      ink: tone.ink,
                      onPressed: controller.skipPomodoroPhase,
                    ),
                  ),
                  Expanded(
                    child: _GroundButton(
                      icon: Icons.tune_rounded,
                      label: l10n.settings,
                      ink: tone.ink,
                      onPressed: running ? null : _showPomodoroSettings,
                    ),
                  ),
                ] else
                  Expanded(child: finish),
              ],
            ),
          ),
        ),
        Expanded(
          child: sessions == 0
              ? const SizedBox.shrink()
              : Center(
                  child: TextButton(
                    onPressed: _showHistory,
                    child: Text(
                      '${l10n.historyTitle} ($sessions)',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: tone.ink,
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  /// A finished session that still has to be given to a habit.
  Widget _pending() {
    final p = NaturePalette(context);
    final l10n = AppLocalizations.of(context);
    return Material(
      color: p.card,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 6, 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.formatDuration(controller.pendingDuration),
                    style: TextStyle(
                      fontSize: 22,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -.4,
                      color: p.ink,
                    ),
                  ),
                  Text(
                    _isTr ? 'Bir alışkanlığa eklensin mi?' : 'Add to a habit?',
                    style: FormText.detail(p),
                  ),
                ],
              ),
            ),
            FilledButton(
              onPressed: _savePending,
              style: FilledButton.styleFrom(
                backgroundColor: p.ink,
                foregroundColor: p.background,
                minimumSize: const Size(0, 46),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                shape: const StadiumBorder(),
              ),
              child: Text(l10n.save,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
            ),
            IconButton(
              tooltip: l10n.skip,
              color: p.muted,
              onPressed: controller.discardPending,
              icon: const Icon(Icons.close_rounded, size: 22),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Sheets ───────────────────────────────────────────────────────────

  Future<void> _sheet(
    String title,
    Widget Function(BuildContext context, StateSetter setState) body, {
    String? action,
    VoidCallback? onAction,
  }) =>
      showNatureSheet<void>(context,
          title: title,
          builder: body,
          action: action,
          onAction: () => onAction?.call());

  void _showCountdownSettings() {
    final l10n = AppLocalizations.of(context);
    final start = controller.hasCountdown
        ? controller.countdownTotal
        : const Duration(minutes: 15);
    final fields = [
      for (final value in [
        start.inHours,
        start.inMinutes % 60,
        start.inSeconds % 60
      ])
        TextEditingController(text: _two(value)),
    ];
    Duration read() {
      int at(int i) => int.tryParse(fields[i].text) ?? 0;
      return Duration(hours: at(0), minutes: at(1), seconds: at(2));
    }

    _sheet(
      l10n.countdownConfigureTitle,
      (context, setState) {
        final p = NaturePalette(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, label)
                    in [l10n.hours, l10n.minutes, l10n.seconds].indexed) ...[
                  if (i > 0)
                    Text(':',
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                            fontSize: 52, height: 1.2, color: p.muted)),
                  Expanded(
                    child: _TimeField(
                      controller: fields[i],
                      label: label,
                      onChanged: () => setState(() {}),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final minutes in const [1, 5, 10, 15, 25, 30, 45, 60])
                  ChoicePill(
                    label: '$minutes ${l10n.minutesSuffixShort}',
                    color: p.sun,
                    selected: read() == Duration(minutes: minutes),
                    onTap: () => setState(() {
                      fields[0].text = _two(minutes ~/ 60);
                      fields[1].text = _two(minutes % 60);
                      fields[2].text = '00';
                    }),
                  ),
              ],
            ),
          ],
        );
      },
      action: l10n.save,
      onAction: () => controller.setCountdown(read()),
    );
  }

  void _showPomodoroSettings() {
    final l10n = AppLocalizations.of(context);
    var work = controller.pomodoroWorkDuration.inMinutes;
    var short = controller.pomodoroShortBreakDuration.inMinutes;
    var long = controller.pomodoroLongBreakDuration.inMinutes;
    var rounds = controller.pomodoroLongBreakInterval;

    _sheet(
      l10n.timerPomodoroSettings,
      (context, setState) {
        Widget part(String title, int value, int max, ValueChanged<int> set,
                {String? label, int step = 1, bool first = false}) =>
            FormSection(
              title: title,
              first: first,
              child: NumberStepper(
                value: value,
                label: label ?? '$value ${l10n.minLabel}',
                max: max,
                step: step,
                onChanged: (value) => setState(() => set(value)),
              ),
            );
        return Column(
          children: [
            part(l10n.timerPomodoroWorkMinutesLabel, work, 180,
                (value) => work = value,
                step: work >= 10 ? 5 : 1, first: true),
            part(l10n.timerPomodoroShortBreakMinutesLabel, short, 60,
                (value) => short = value),
            part(l10n.timerPomodoroLongBreakMinutesLabel, long, 120,
                (value) => long = value,
                step: long >= 10 ? 5 : 1),
            part(l10n.timerPomodoroLongBreakIntervalLabel, rounds, 8,
                (value) => rounds = value,
                label: '$rounds'),
          ],
        );
      },
      action: l10n.save,
      onAction: () => controller.setPomodoroConfig(
        work: Duration(minutes: work),
        shortBreak: Duration(minutes: short),
        longBreak: Duration(minutes: long),
        longBreakInterval: rounds,
      ),
    );
  }

  /// Asks which habit [time] belongs to.
  void _chooseHabit(
      String title, Duration time, Future<void> Function(String id) save) {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final habits = [
      ...HabitRepository.instance.habits,
      ...RoomService.instance.roomHabits,
    ].where((habit) => habit.habitType == HabitType.timer).toList();
    if (habits.isEmpty) {
      messenger.showSnackBar(
          SnackBar(content: Text(l10n.timerCreateTimerHabitFirst)));
      return;
    }
    final active = controller.activeTimerHabitId;
    var selected =
        habits.any((habit) => habit.id == active) ? active! : habits.first.id;
    final saved = time.inMinutes > 0
        ? (_isTr
            ? 'Süre kaydedildi (+${time.inMinutes} dk)'
            : 'Time saved (+${time.inMinutes} min)')
        : (_isTr
            ? 'Süre kaydedildi (${time.inSeconds} sn)'
            : 'Time saved (${time.inSeconds} sec)');

    _sheet(
      title,
      (context, setState) => ChoiceList<String>(
        color: NaturePalette(context).leaf,
        selected: selected,
        onSelected: (id) => setState(() => selected = id),
        choices: [
          for (final habit in habits)
            FormChoice(
              habit.id,
              habit.title,
              detail: habit.isRoomHabit
                  ? (habit.roomName ?? (_isTr ? 'Oda' : 'Room'))
                  : null,
              leading: Text(habit.emoji ?? '⏱️',
                  style: const TextStyle(fontSize: 24)),
            ),
        ],
      ),
      action: l10n.save,
      onAction: () async {
        await save(selected);
        controller.setActiveTimerHabit(selected);
        messenger.showSnackBar(SnackBar(
            content: Text(saved), duration: const Duration(seconds: 2)));
      },
    );
  }

  void _savePending() => _chooseHabit(
        AppLocalizations.of(context).timerSaveDurationTitle,
        controller.totalPendingDuration,
        controller.savePendingToHabit,
      );

  void _showHistory() {
    final l10n = AppLocalizations.of(context);
    _sheet(l10n.historyTitle, (context, setState) {
      final p = NaturePalette(context);
      final sessions = controller.sessions;
      if (sessions.isEmpty) {
        return Text(l10n.noEntriesYet, style: FormText.detail(p));
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, session) in sessions.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  // The longer the session, the larger its plant.
                  GrowthMark(
                    size: 46,
                    grown: .6 +
                        .4 * (session.duration.inSeconds / 2700).clamp(0, 1),
                    color: p.leaf,
                    seed: p.leaf,
                    bloom: session.assigned ? p.clay : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(controller.formatDuration(session.duration),
                            style: FormText.heading(p).copyWith(fontSize: 19)),
                        Text(
                          switch (session.mode) {
                            TimerMode.stopwatch => l10n.timerTabStopwatch,
                            TimerMode.countdown => l10n.timerTabCountdown,
                            // 'Çalışma' is the stored label, not the text.
                            TimerMode.pomodoro => session.label == 'Çalışma'
                                ? l10n.timerPomodoroWorkPhase
                                : session.label ?? l10n.timerTabPomodoro,
                          },
                          style: FormText.detail(p),
                        ),
                      ],
                    ),
                  ),
                  if (session.assigned)
                    Text(l10n.saved, style: FormText.detail(p))
                  else
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _chooseHabit(
                          l10n.timerSaveSessionTitle,
                          session.duration,
                          (id) => controller.assignSessionToHabit(i, id),
                        );
                      },
                      child: Text(
                        _isTr ? 'Alışkanlığa ekle' : l10n.addHabit,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: p.text(p.leaf),
                        ),
                      ),
                    ),
                  IconButton(
                    tooltip: l10n.delete,
                    color: p.muted,
                    onPressed: () {
                      controller.removeSessionAt(i);
                      setState(() {});
                    },
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () {
                controller.clearHistory();
                Navigator.pop(context);
              },
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              child: Text(l10n.clearHistory,
                  style: TextStyle(fontSize: 15, color: p.muted)),
            ),
          ),
        ],
      );
    });
  }
}

class _ScenePainter extends CustomPainter {
  _ScenePainter({
    required this.hour,
    required this.day,
    required this.wind,
    required this.horizon,
  }) : super(repaint: wind);
  final double hour;
  final double day;
  final Animation<double> wind;
  final double horizon;

  @override
  void paint(Canvas canvas, Size size) => paintLandscape(
        canvas,
        Offset.zero & size,
        hour: hour,
        sun: day,
        grown: day,
        wind: wind.value,
        horizonAt: horizon,
        // The sun and the tree stay below the numbers.
        arch: .3,
        treeAt: .72,
        treeSize: ((size.height * horizon - 300) / 130).clamp(.7, 1.9),
      );

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.hour != hour || old.day != day || old.horizon != horizon;
}

/// A round button on the ground with its name below.
class _GroundButton extends StatelessWidget {
  const _GroundButton({
    required this.icon,
    required this.label,
    required this.ink,
    required this.onPressed,
  });
  final IconData icon;
  final String label;
  final Color ink;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final on = onPressed != null;
    return Semantics(
      button: true,
      enabled: on,
      child: AnimatedOpacity(
        duration: growTime(context, 200),
        opacity: on ? 1 : .42,
        child: InkResponse(
          radius: 48,
          onTap: !on
              ? null
              : () {
                  HapticFeedback.lightImpact();
                  onPressed!();
                },
          child: Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ink.withValues(alpha: .13),
                  ),
                  child: Icon(icon, size: 26, color: ink),
                ),
                const SizedBox(height: 5),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                          fontSize: 14,
                          height: 1.25,
                          fontWeight: FontWeight.w500,
                          color: ink),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeField extends StatelessWidget {
  const _TimeField(
      {required this.controller, required this.label, required this.onChanged});
  final TextEditingController controller;
  final String label;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return Column(
      children: [
        MediaQuery.withNoTextScaling(
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            cursorColor: p.ink,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(2),
            ],
            onTap: () => controller.selection = TextSelection(
                baseOffset: 0, extentOffset: controller.text.length),
            onChanged: (_) => onChanged(),
            style: TextStyle(
              fontSize: 52,
              height: 1.2,
              fontWeight: FontWeight.w500,
              letterSpacing: -1.5,
              color: p.ink,
            ),
            decoration: const InputDecoration(
              isDense: true,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        Text(label, style: FormText.detail(p)),
      ],
    );
  }
}
