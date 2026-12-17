import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:mira/l10n/app_localizations.dart';
import '../domain/habit_repository.dart';
import '../domain/habit_types.dart';
import '../domain/habit_model.dart';
import '../../../design_system/nature/biome.dart';
import '../../../design_system/nature/nature.dart';
import '../../../design_system/nature/nature_charts.dart';
import '../../../design_system/nature/nature_form.dart';
import '../../../design_system/nature/nature_page.dart';
import '../../../design_system/nature/nature_sheet.dart';
import '../../rhythm/presentation/rhythm_shift_card.dart';
import '../../rhythm/presentation/widgets/sky_painter.dart';
import '../../memories/memory_repository.dart';
import '../../memories/memory_widgets.dart';
import '../../memories/moment_button.dart';

class HabitAnalysisScreen extends StatefulWidget {
  final String habitTitle;
  final String habitDescription;
  final IconData habitIcon;
  final Color habitColor;
  final int currentStreak;
  final int targetCount;
  final String? unit;
  final String? habitId; // repository id (opsiyonel)

  const HabitAnalysisScreen({
    super.key,
    required this.habitTitle,
    required this.habitDescription,
    required this.habitIcon,
    required this.habitColor,
    required this.currentStreak,
    required this.targetCount,
    this.unit,
    this.habitId,
  });

  @override
  State<HabitAnalysisScreen> createState() => _HabitAnalysisScreenState();
}

class _HabitAnalysisScreenState extends State<HabitAnalysisScreen> {
  int _selectedPeriod = 0; // 0: weekly, 1: monthly, 2: yearly, 3: overall
  Habit? _liveHabit;
  final HabitRepository _repo = HabitRepository.instance;
  List<double> _computedWeekly = [];
  List<double> _computedMonthly = []; // last 30 days (%)
  List<double> _computedYearly = []; // last 12 months avg (%)
  List<double> _computedGeneral = []; // monthly avg from start to now
  DateTime _calendarMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );
  late List<String> weekDays;

  @override
  void initState() {
    super.initState();
    _refreshHabit();
  }

  void _refreshHabit() {
    if (widget.habitId == null) {
      _liveHabit = null;
    } else {
      _liveHabit = _repo.findById(widget.habitId!);
    }
  }

  @override
  void didUpdateWidget(covariant HabitAnalysisScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.habitId != widget.habitId) {
      _refreshHabit();
    }
  }

  bool get _isTr => Localizations.localeOf(context).languageCode == 'tr';

  @override
  Widget build(BuildContext context) {
    if (widget.habitId != null) {
      _liveHabit = _repo.findById(widget.habitId!);
    }
    final bool isTimer = _liveHabit?.habitType == HabitType.timer;
    _buildWeeklyFromDailyLog(isTimer);
    _buildMonthlyFromDailyLog(isTimer);
    _buildYearlyFromDailyLog(isTimer);
    _buildGeneralFromDailyLog(isTimer);

    final l10n = AppLocalizations.of(context);
    weekDays = [
      l10n.weekdaysShortMon,
      l10n.weekdaysShortTue,
      l10n.weekdaysShortWed,
      l10n.weekdaysShortThu,
      l10n.weekdaysShortFri,
      l10n.weekdaysShortSat,
      l10n.weekdaysShortSun,
    ];
    final p = NaturePalette(context);
    final color = _liveHabit?.color ?? widget.habitColor;
    final tone = _tone(p);
    return Scaffold(
      backgroundColor: p.background,
      body: ScenePage(
        sky: tone.top,
        darkSky: tone.isDark,
        sceneHeight: 300,
        children: [
          _scene(p, tone, color),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _streaks(p, color),
                if (_liveHabit case final habit?) RhythmShiftCard(habit: habit),
                if (_liveHabit case final habit?)
                  FormSection(
                    title: _isTr ? 'Anlar' : 'Moments',
                    detail: _isTr
                        ? 'Yaptığın günlerden fotoğraflar. Ay sonunda kolajına girerler; uzun basarak silebilirsin.'
                        : 'Photos from the days you did it. They go into your monthly collage; long press to remove.',
                    child: ListenableBuilder(
                      listenable: MemoryRepository.instance..load(),
                      builder: (context, _) => MemoryStrip(
                        photos: MemoryRepository.instance.momentsOf(habit.id),
                        color: color,
                        addLabel: _isTr ? 'Bugün' : 'Today',
                        onAdd: () => addMoment(context, habit, DateTime.now()),
                      ),
                    ),
                  ),
                FormSection(
                  title: _isTr ? 'Takvim' : 'Calendar',
                  detail: _liveHabit == null
                      ? null
                      : _isTr
                          ? 'Bir güne dokunup o günü işaretleyebilir ya da değiştirebilirsin.'
                          : 'Tap a day to mark it or change it.',
                  child: _calendar(p, color),
                ),
                FormSection(
                  title: _isTr ? 'Gidişat' : 'How it goes',
                  child: _trend(p, color, l10n),
                ),
                FormSection(
                  title: l10n.badges,
                  child: _badgeWrap(p, color),
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.motivationBody(
                    _selectedAvgPercent().round(),
                    _motivationPeriodTextLocalized(l10n),
                  ),
                  style: FormText.detail(p),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// A morning garden by day, an evening one in the dark theme.
  SkyTone _tone(NaturePalette p) => Biome.at(context).tone(p.dark ? 20.2 : 9.5);

  /// How every day of the calendar's month went: null for a day that does
  /// not count, else 0 to 1 (and -1 for one that is still to come).
  List<double?> _monthDays() {
    final habit = _liveHabit;
    final month = _calendarMonth;
    final days = _daysInMonth(month.year, month.month);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      for (var d = 1; d <= days; d++)
        () {
          final date = DateTime(month.year, month.month, d);
          if (habit == null) return null;
          if (date.isAfter(today)) {
            return date.isBefore(_parseIsoDate(habit.startDate)) ? null : -1.0;
          }
          if (!_isEffectiveDay(date, habit) ||
              !habit.isScheduledForDate(date)) {
            return null;
          }
          final key = _dateKey(date);
          return _percentFor(habit, key, habit.dailyLog[key] ?? 0) / 100;
        }()
    ];
  }

  Widget _scene(NaturePalette p, SkyTone tone, Color color) {
    final days = _monthDays();
    final counted = days.whereType<double>().where((v) => v >= 0).toList();
    final done = counted.where((v) => v >= 1).length;
    final habit = _liveHabit;
    final emoji = (habit?.emoji ?? '').isEmpty ? null : habit!.emoji;
    final month = DateFormat.MMMM(Localizations.localeOf(context).toString())
        .format(_calendarMonth);
    final clock = MediaQuery.paddingOf(context).top;
    return ClipPath(
      clipper: const ShoreClipper(),
      child: SizedBox(
        height: clock + 330,
        child: NatureClock(
          builder: (context, time) => CustomPaint(
            painter: _GardenPainter(
              days: days,
              color: color,
              tone: tone,
              place: Biome.at(context),
              time: time,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SceneBar(
                  ink: tone.ink,
                  title: Text(
                    _isTr ? 'Analiz' : 'Analysis',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -.3,
                        color: tone.ink),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color.withValues(alpha: .28),
                        ),
                        child: emoji == null
                            ? Icon(widget.habitIcon, color: tone.ink)
                            : Text(emoji,
                                textScaler: TextScaler.noScaling,
                                style: const TextStyle(fontSize: 28)),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              habit?.title ?? widget.habitTitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 26,
                                  height: 1.15,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -.7,
                                  color: tone.ink),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              counted.isEmpty
                                  ? (_isTr
                                      ? '$month bahçesi henüz boş.'
                                      : 'The $month garden is still empty.')
                                  : _isTr
                                      ? '$month: ${counted.length} günün $done tanesinde çiçek açtı.'
                                      : '$month: $done of ${counted.length} days in bloom.',
                              style: TextStyle(
                                  fontSize: 15,
                                  height: 1.35,
                                  color: tone.ink.withValues(alpha: .8)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _streaks(NaturePalette p, Color color) {
    final current =
        _liveHabit != null ? _currentStreakSelected() : widget.currentStreak;
    final longest = _liveHabit != null ? _longestStreakAllHistory() : current;
    final success = _completedDaysInAllHistory();
    String days(int n) => _isTr ? '$n gün' : (n == 1 ? '1 day' : '$n days');
    Widget tile(String label, String value) => Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -.5,
                        color: p.text(color))),
                const SizedBox(height: 2),
                Text(label,
                    maxLines: 2,
                    style: FormText.detail(p).copyWith(fontSize: 13)),
              ],
            ),
          ),
        );
    return IntrinsicHeight(
        child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        tile(_isTr ? 'Şu anki seri' : 'Current streak', days(current)),
        const SizedBox(width: 10),
        tile(_isTr ? 'En uzun seri' : 'Longest streak', days(longest)),
        const SizedBox(width: 10),
        tile(_isTr ? 'Başarılı gün' : 'Days done', '$success'),
      ],
    ));
  }

  Widget _calendar(NaturePalette p, Color color) {
    final locale = Localizations.localeOf(context).toString();
    final month = _calendarMonth;
    final days = _monthDays();
    final lead = DateTime(month.year, month.month, 1).weekday - 1;
    final now = DateTime.now();
    final strong = p.text(color);
    return Column(
      children: [
        PeriodBar(
          label: DateFormat.yMMMM(locale).format(month),
          onMove: (step) => setState(() =>
              _calendarMonth = DateTime(month.year, month.month + step, 1)),
          onPick: () =>
              setState(() => _calendarMonth = DateTime(now.year, now.month, 1)),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final name in weekDays)
              Expanded(
                child: Center(
                  child: Text(name,
                      style: FormText.detail(p).copyWith(fontSize: 13)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (var row = 0; row * 7 < lead + days.length; row++)
          Row(
            children: [
              for (var col = 0; col < 7; col++)
                Expanded(
                  child: () {
                    final i = row * 7 + col - lead;
                    if (i < 0 || i >= days.length) {
                      return const SizedBox(height: 46);
                    }
                    final date = DateTime(month.year, month.month, i + 1);
                    final value = days[i];
                    final isToday = DateUtils.isSameDay(date, now);
                    final done = value != null && value >= 1;
                    final part = value != null && value > 0 && value < 1;
                    final missed = value != null && value == 0;
                    return Semantics(
                      button: value != null && value >= 0,
                      label: DateFormat.MMMMd(locale).format(date),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: value == null || value < 0
                            ? null
                            : () => _onCalendarDayTap(date),
                        child: SizedBox(
                          height: 46,
                          child: Center(
                            child: Container(
                              width: 38,
                              height: 38,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: done
                                    ? strong
                                    : missed
                                        ? p.empty
                                        : null,
                                gradient: part
                                    ? SweepGradient(
                                        startAngle: -math.pi / 2,
                                        endAngle: 3 * math.pi / 2,
                                        stops: [value, value],
                                        colors: [
                                          strong.withValues(alpha: .55),
                                          p.empty,
                                        ],
                                        transform: const GradientRotation(
                                            -math.pi / 2),
                                      )
                                    : null,
                                border: isToday
                                    ? Border.all(color: p.ink, width: 1.6)
                                    : null,
                              ),
                              child: Text(
                                '${i + 1}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isToday
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: done
                                      ? inkOn(strong)
                                      : value == null || value < 0
                                          ? p.muted.withValues(alpha: .6)
                                          : p.ink,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }(),
                ),
            ],
          ),
      ],
    );
  }

  Widget _trend(NaturePalette p, Color color, AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).toString();
    final now = DateTime.now();
    final values = switch (_selectedPeriod) {
      0 => _computedWeekly,
      1 => _computedMonthly,
      2 => _computedYearly,
      _ => _computedGeneral,
    };
    final start = _getDateRange(3).start;
    String titleOf(int i) => switch (_selectedPeriod) {
          0 => DateFormat.MMMMEEEEd(locale)
              .format(_getDateRange(0).start.add(Duration(days: i))),
          1 => DateFormat.MMMMd(locale)
              .format(DateTime(now.year, now.month, i + 1)),
          2 => DateFormat.yMMMM(locale).format(DateTime(now.year, i + 1)),
          _ => DateFormat.yMMMM(locale)
              .format(DateTime(start.year, start.month + i)),
        };
    final ticks = <int, String>{
      if (_selectedPeriod == 0)
        for (var i = 0; i < 7; i++) i: weekDays[i],
      if (_selectedPeriod == 1)
        for (final d in [1, 8, 15, 22, 29])
          if (d <= values.length) (d - 1): '$d',
      if (_selectedPeriod == 2)
        for (final m in [0, 3, 6, 9])
          m: DateFormat.MMM(locale).format(DateTime(now.year, m + 1)),
      if (_selectedPeriod == 3 && values.isNotEmpty) ...{
        0: DateFormat.yMMM(locale).format(start),
        values.length - 1: DateFormat.MMM(locale).format(now),
      },
    };
    final average = _selectedAvgPercent().round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextTabs(
          labels: [l10n.weekly, l10n.monthly, l10n.yearly, l10n.overall],
          selected: _selectedPeriod,
          onSelected: (i) => setState(() => _selectedPeriod = i),
          color: p.accent,
        ),
        const SizedBox(height: 16),
        if (values.isEmpty)
          Text(_isTr ? 'Henüz kayıt yok.' : 'Nothing recorded yet.',
              style: FormText.detail(p))
        else
          MeadowChart(
            key: ValueKey(_selectedPeriod),
            values: values,
            until: switch (_selectedPeriod) {
              0 => now.weekday - 1,
              1 => now.day - 1,
              2 => now.month - 1,
              _ => null,
            },
            titleOf: titleOf,
            format: (v) => _isTr ? '%${v.round()}' : '${v.round()}%',
            ticks: ticks,
            hint: Text(
              _isTr ? 'Ortalama %$average' : '$average% on average',
              style: FormText.heading(p),
            ),
          ),
        const SizedBox(height: 16),
        FactList(facts: [
          (l10n.totalSuccessfulDays, '${_successfulDaysSelected()}', null),
          (l10n.totalUnsuccessfulDays, '${_unsuccessfulDaysSelected()}', null),
          if (_liveHabit != null && _liveHabit!.habitType != HabitType.simple)
            (l10n.totalProgress, _totalRawSelectedWithUnit(), null),
        ]),
      ],
    );
  }

  Widget _badgeWrap(NaturePalette p, Color color) {
    final badges = _badges();
    if (badges.isEmpty) return const SizedBox.shrink();
    final strong = p.text(color);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final b in badges)
          Semantics(
            selected: b.achieved,
            child: Container(
              constraints: const BoxConstraints(minHeight: 42),
              padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
              decoration: BoxDecoration(
                color: b.achieved ? strong : p.card,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(b.achieved ? Icons.check_rounded : b.icon,
                      size: 18, color: b.achieved ? inkOn(strong) : p.muted),
                  const SizedBox(width: 8),
                  Text(b.title,
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: b.achieved ? inkOn(strong) : p.muted)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _onCalendarDayTap(DateTime date) async {
    if (!mounted || _liveHabit == null || widget.habitId == null) return;
    final habit = _repo.findById(widget.habitId!);
    if (habit == null) return;
    final DateTime startDate = _parseIsoDate(habit.startDate);
    if (date.isBefore(startDate)) return;
    if (habit.endDate != null) {
      final DateTime endDate = _parseIsoDate(habit.endDate!);
      if (date.isAfter(endDate)) return;
    }
    final DateTime now = DateTime.now();
    final DateTime todayDate = DateTime(now.year, now.month, now.day);
    final bool isToday = date.year == todayDate.year &&
        date.month == todayDate.month &&
        date.day == todayDate.day;

    if (habit.habitType == HabitType.simple) {
      _repo.toggleSimpleForDate(habit.id, date);
      if (!mounted) return;
      setState(() {
        _liveHabit = _repo.findById(habit.id);
      });
      return;
    }

    final String dateKey = _dateKey(date);
    final int currentValue =
        habit.dailyLog[dateKey] ?? (isToday ? habit.currentStreak : 0);
    final int? newValue = await _showManualValueDialogForDate(
      habit,
      date,
      currentValue,
    );
    if (!mounted) return;
    if (newValue == null) return;
    // context ile yapılacak işlemlerden önce tekrar kontrol
    if (!mounted) return;
    _repo.setManualProgressForDate(habit.id, date, newValue);
    if (!mounted) return;
    setState(() {
      _liveHabit = _repo.findById(habit.id);
    });
  }

  Future<int?> _showManualValueDialogForDate(
    Habit habit,
    DateTime date,
    int initialValue,
  ) async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final localeName = Localizations.localeOf(context).toString();
    final formattedDate = DateFormat.yMMMMd(localeName).format(date);
    final String effectiveUnitLabel =
        habit.unit != null && habit.unit!.trim().isNotEmpty
            ? habit.unit!.trim()
            : (habit.habitType == HabitType.timer
                ? l10n.minutes.toLowerCase()
                : '');
    final String targetText = effectiveUnitLabel.isNotEmpty
        ? '${habit.targetCount} $effectiveUnitLabel'
        : '${habit.targetCount}';

    String? ruleHint;
    if (habit.habitType == HabitType.numerical) {
      switch (habit.numericalTargetType) {
        case NumericalTargetType.minimum:
          ruleHint = l10n.ruleEnteredValueAtLeast(targetText);
          break;
        case NumericalTargetType.exact:
          ruleHint = l10n.ruleEnteredValueExactly(targetText);
          break;
        case NumericalTargetType.maximum:
          ruleHint = l10n.ruleEnteredValueAtMost(targetText);
          break;
      }
    } else if (habit.habitType == HabitType.timer) {
      switch (habit.timerTargetType) {
        case TimerTargetType.minimum:
          ruleHint = l10n.ruleEnteredDurationAtLeast(targetText);
          break;
        case TimerTargetType.exact:
          ruleHint = l10n.ruleEnteredDurationExactly(targetText);
          break;
        case TimerTargetType.maximum:
          ruleHint = l10n.ruleEnteredDurationAtMost(targetText);
          break;
      }
    }

    var value = initialValue;
    final controller = TextEditingController(text: '$initialValue');
    final result = await showNatureSheet<int>(
      context,
      title: formattedDate,
      detail: ruleHint ?? l10n.enterValueTitle,
      builder: (sheet, setState) => NumberStepper(
        value: value,
        min: 0,
        max: 100000,
        label: effectiveUnitLabel.isEmpty
            ? '$value'
            : '$value $effectiveUnitLabel',
        controller: controller,
        onChanged: (v) => setState(() => value = v),
      ),
      action: l10n.save,
      onAction: () => value,
    );
    controller.dispose();
    return result;
  }

  List<_Badge> _badges() {
    final habit = _liveHabit;
    if (habit == null) return const [];
    final l10n = AppLocalizations.of(context);
    final longest = _longestStreakAllHistory();
    final success = _completedDaysInAllHistory();
    var total = 0;
    habit.dailyLog.forEach((_, v) => total += v);
    final unit = habit.habitType == HabitType.timer
        ? l10n.minutes
        : (habit.unit ?? '').trim();
    return [
      for (final n in [3, 7, 30])
        _Badge(l10n.streakDays(n), Icons.local_fire_department_outlined, n,
            longest >= n),
      if (habit.habitType == HabitType.timer ||
          habit.habitType == HabitType.numerical)
        for (final n in [100, 500, 1000])
          _Badge('$n $unit'.trim(), Icons.auto_graph_rounded, n, total >= n)
      else
        for (final n in [10, 25, 50])
          _Badge(l10n.successfulDaysCount(n), Icons.verified_outlined, n,
              success >= n),
    ];
  }

  DateTimeRange _getDateRange(int period) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (period == 0) {
      // Weekly
      final monday = today.subtract(Duration(days: today.weekday - 1));
      final sunday = monday.add(const Duration(days: 6));
      return DateTimeRange(start: monday, end: sunday);
    } else if (period == 1) {
      // Monthly
      final startOfMonth = DateTime(today.year, today.month, 1);
      final endOfMonth = DateTime(today.year, today.month + 1, 0);
      return DateTimeRange(start: startOfMonth, end: endOfMonth);
    } else if (period == 2) {
      // Yearly
      final startOfYear = DateTime(today.year, 1, 1);
      final endOfYear = DateTime(today.year, 12, 31);
      return DateTimeRange(start: startOfYear, end: endOfYear);
    } else {
      // Overall
      final start =
          _liveHabit != null ? _parseIsoDate(_liveHabit!.startDate) : today;
      return DateTimeRange(start: start, end: today);
    }
  }

  void _buildWeeklyFromDailyLog(bool isTimer) {
    if (_liveHabit == null) return;
    final habit = _liveHabit!;
    final range = _getDateRange(0);
    final List<double> values = List.filled(7, 0);

    for (int i = 0; i < 7; i++) {
      final d = range.start.add(Duration(days: i));
      final key = _dateKey(d);
      if (!_isEffectiveDay(d, habit)) {
        values[i] = 0;
        continue;
      }
      final raw = habit.dailyLog[key] ?? 0;
      values[i] = _percentFor(habit, key, raw);
    }
    _computedWeekly = values;
  }

  void _buildMonthlyFromDailyLog(bool isTimer) {
    if (_liveHabit == null) return;
    final habit = _liveHabit!;
    final range = _getDateRange(1);
    final daysInMonth = range.duration.inDays + 1;

    final List<double> values = List.filled(daysInMonth, 0);
    for (int i = 0; i < daysInMonth; i++) {
      final d = range.start.add(Duration(days: i));
      final key = _dateKey(d);
      if (!_isEffectiveDay(d, habit)) {
        values[i] = 0;
        continue;
      }
      final raw = habit.dailyLog[key] ?? 0;
      values[i] = _percentFor(habit, key, raw);
    }
    _computedMonthly = values;
  }

  void _buildYearlyFromDailyLog(bool isTimer) {
    if (_liveHabit == null) return;
    final habit = _liveHabit!;
    final now = DateTime.now();
    final List<double> months = [];

    for (int m = 1; m <= 12; m++) {
      final monthDate = DateTime(now.year, m, 1);
      final daysIn = _daysInMonth(monthDate.year, monthDate.month);
      double sum = 0;
      int eff = 0;
      for (int d = 0; d < daysIn; d++) {
        final day = DateTime(monthDate.year, monthDate.month, 1 + d);
        if (!_isEffectiveDay(day, habit)) continue;
        final key = _dateKey(day);
        final raw = habit.dailyLog[key] ?? 0;
        sum += _percentFor(habit, key, raw);
        eff++;
      }
      final double avg = eff > 0 ? (sum / eff) : 0.0;
      months.add(avg);
    }
    _computedYearly = months;
  }

  void _buildGeneralFromDailyLog(bool isTimer) {
    if (_liveHabit == null) return;
    if (_liveHabit!.dailyLog.isEmpty) {
      _computedGeneral = [];
      return;
    }
    final habit = _liveHabit!;
    // Determine first effective date
    DateTime parseKey(String k) {
      final parts = k.split('-');
      return DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
    }

    DateTime start = parseKey(habit.startDate);
    if (habit.dailyLog.isNotEmpty) {
      final firstLogKey = (habit.dailyLog.keys.toList()..sort()).first;
      final firstLogDate = parseKey(firstLogKey);
      if (firstLogDate.isAfter(start)) start = firstLogDate;
    }
    final now = DateTime.now();
    final List<double> series = [];
    DateTime cursor = DateTime(start.year, start.month, 1);
    while (!DateTime(cursor.year, cursor.month + 1, 1).isAfter(now)) {
      final daysIn = _daysInMonth(cursor.year, cursor.month);
      double sumPct = 0;
      int eff = 0;
      for (int d = 1; d <= daysIn; d++) {
        final day = DateTime(cursor.year, cursor.month, d);
        if (!_isEffectiveDay(day, habit)) continue;
        final key =
            '${cursor.year}-${cursor.month.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';
        final raw = habit.dailyLog[key] ?? 0;
        sumPct += _percentFor(habit, key, raw);
        eff++;
      }
      final avg = eff > 0 ? (sumPct / eff) : 0.0;
      series.add(avg);
      cursor = DateTime(cursor.year, cursor.month + 1, 1);
    }
    _computedGeneral = series;
  }

  String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  DateTime _parseIsoDate(String iso) {
    final parts = iso.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  int _safeTarget() =>
      (_liveHabit?.targetCount ?? widget.targetCount).clamp(1, 1000000);
  int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;
  double _avg(List<double> xs) =>
      xs.isEmpty ? 0 : xs.reduce((a, b) => a + b) / xs.length;

  // A day is effective if it is within start/end, not in the future, and if scheduledDates is set, the date is scheduled
  bool _isEffectiveDay(DateTime date, Habit habit) {
    final today = DateTime.now();
    final dateOnly = DateTime(date.year, date.month, date.day);
    final start = _parseIsoDate(habit.startDate);
    final end = habit.endDate != null ? _parseIsoDate(habit.endDate!) : null;
    if (dateOnly.isBefore(start)) return false;
    if (end != null && dateOnly.isAfter(end)) return false;
    if (dateOnly.isAfter(DateTime(today.year, today.month, today.day))) {
      return false; // future day
    }
    if (habit.scheduledDates != null && habit.scheduledDates!.isNotEmpty) {
      final key = _dateKey(dateOnly);
      return habit.scheduledDates!.contains(key);
    }
    return true;
  }

  // Compute percent contribution for a given raw value according to habit policy.
  // - minimum: raw/target * 100 capped at 100
  // - exact: 100 if raw == target else 0
  // - maximum: 100 if raw <= target and there is an entry; values above target score 0 to reflect overage against a maximum policy
  double _percentFor(Habit habit, String dateKey, int raw) {
    switch (habit.habitType) {
      case HabitType.simple:
      case HabitType.checkbox:
        return HabitRepository.evaluateCompletionForProgress(habit, raw)
            ? 100
            : 0;
      case HabitType.subtasks:
        return HabitRepository.evaluateCompletionForProgress(habit, raw)
            ? 100
            : 0;
      case HabitType.numerical:
        switch (habit.numericalTargetType) {
          case NumericalTargetType.minimum:
            final target = habit.targetCount <= 0 ? 1 : habit.targetCount;
            return (raw / target * 100).clamp(0, 100).toDouble();
          case NumericalTargetType.exact:
            return raw == habit.targetCount ? 100 : 0;
          case NumericalTargetType.maximum:
            // Only count if there is an explicit entry for the day
            if (!habit.dailyLog.containsKey(dateKey)) return 0;
            return raw <= habit.targetCount ? 100 : 0;
        }
      case HabitType.timer:
        switch (habit.timerTargetType) {
          case TimerTargetType.minimum:
            final target = habit.targetCount <= 0 ? 1 : habit.targetCount;
            return (raw / target * 100).clamp(0, 100).toDouble();
          case TimerTargetType.exact:
            return raw == habit.targetCount ? 100 : 0;
          case TimerTargetType.maximum:
            if (!habit.dailyLog.containsKey(dateKey)) return 0;
            return raw <= habit.targetCount ? 100 : 0;
        }
    }
  }

  // --- Yeni metrik yardımcıları ---
  int _successfulDaysSelected() {
    if (_liveHabit == null) return 0;
    final range = _getDateRange(_selectedPeriod);
    int count = 0;
    final habit = _liveHabit!;

    for (var d = range.start;
        !d.isAfter(range.end);
        d = d.add(const Duration(days: 1))) {
      if (!_isEffectiveDay(d, habit)) continue;
      final key = _dateKey(d);
      if (HabitRepository.evaluateCompletionFromLog(habit, key)) count++;
    }
    return count;
  }

  int _unsuccessfulDaysSelected() {
    if (_liveHabit == null) return 0;
    final range = _getDateRange(_selectedPeriod);
    int count = 0;
    final habit = _liveHabit!;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (var d = range.start;
        !d.isAfter(range.end);
        d = d.add(const Duration(days: 1))) {
      if (!_isEffectiveDay(d, habit)) continue;
      // Don't count future days as unsuccessful
      if (d.isAfter(today)) continue;

      final key = _dateKey(d);
      if (!HabitRepository.evaluateCompletionFromLog(habit, key)) count++;
    }
    return count;
  }

  int _currentStreakSelected() {
    if (_liveHabit == null) return 0;
    final habit = _liveHabit!;
    return _repo.consecutiveStreakFor(habit, upTo: DateTime.now());
  }

  String _totalRawSelectedWithUnit() {
    if (_liveHabit == null) return '0';
    final range = _getDateRange(_selectedPeriod);
    int sum = 0;
    final habit = _liveHabit!;

    for (var d = range.start;
        !d.isAfter(range.end);
        d = d.add(const Duration(days: 1))) {
      final key = _dateKey(d);
      sum += habit.dailyLog[key] ?? 0;
    }
    final unit = widget.unit;
    return unit == null || unit.isEmpty ? '$sum' : '$sum $unit';
  }

  int _totalMinutesSelected() {
    if (_liveHabit == null) return 0;
    final range = _getDateRange(_selectedPeriod);
    int sum = 0;
    final habit = _liveHabit!;

    for (var d = range.start;
        !d.isAfter(range.end);
        d = d.add(const Duration(days: 1))) {
      final key = _dateKey(d);
      sum += habit.dailyLog[key] ?? 0;
    }
    return sum;
  }

  int _completedDaysInAllHistory() {
    if (_liveHabit == null) return 0;
    int count = 0;
    _liveHabit!.dailyLog.forEach((_, raw) {
      if (HabitRepository.evaluateCompletionForProgress(_liveHabit!, raw)) {
        count++;
      }
    });
    return count;
  }

  int _sumMinutesAllHistory() {
    if (_liveHabit == null) return 0;
    int sum = 0;
    _liveHabit!.dailyLog.forEach((_, raw) => sum += raw);
    return sum;
  }

  double _selectedAvgPercent() {
    if (_liveHabit == null) return 0;
    final habit = _liveHabit!;
    // For weekly/monthly, compute average only over effective days (exclude non-scheduled/future days)
    if (_selectedPeriod == 0) {
      final range = _getDateRange(0);
      double sum = 0;
      int eff = 0;
      for (var d = range.start;
          !d.isAfter(range.end);
          d = d.add(const Duration(days: 1))) {
        if (!_isEffectiveDay(d, habit)) continue;
        final key = _dateKey(d);
        final raw = habit.dailyLog[key] ?? 0;
        sum += _percentFor(habit, key, raw);
        eff++;
      }
      return eff > 0 ? (sum / eff) : 0;
    } else if (_selectedPeriod == 1) {
      final range = _getDateRange(1);
      double sum = 0;
      int eff = 0;
      for (var d = range.start;
          !d.isAfter(range.end);
          d = d.add(const Duration(days: 1))) {
        if (!_isEffectiveDay(d, habit)) continue;
        final key = _dateKey(d);
        final raw = habit.dailyLog[key] ?? 0;
        sum += _percentFor(habit, key, raw);
        eff++;
      }
      return eff > 0 ? (sum / eff) : 0;
    } else if (_selectedPeriod == 2) {
      return _computedYearly.isEmpty ? 0 : _avg(_computedYearly);
    } else {
      return _computedGeneral.isEmpty ? 0 : _avg(_computedGeneral);
    }
  }

  String _motivationPeriodTextLocalized(AppLocalizations l10n) {
    switch (_selectedPeriod) {
      case 1:
        return l10n.thisMonth;
      case 2:
        return l10n.thisYear;
      case 3:
        return l10n.overall;
      case 0:
      default:
        return l10n.thisWeek;
    }
  }

  int _totalDaysInAllHistory() {
    if (_liveHabit == null) return 0;
    final habit = _liveHabit!;
    // Count only scheduled/effective days from start to today (or endDate)
    final DateTime start = _parseIsoDate(habit.startDate);
    final DateTime end = DateTime.now();
    int count = 0;
    DateTime cursor = DateTime(start.year, start.month, start.day);
    while (!cursor.isAfter(end)) {
      if (_isEffectiveDay(cursor, habit)) count++;
      cursor = cursor.add(const Duration(days: 1));
    }
    return count;
  }

  int _longestStreakAllHistory() {
    if (_liveHabit == null) return 0;
    final habit = _liveHabit!;
    // Scan from start to today; skip non-effective days; use log-based completion
    final DateTime start = _parseIsoDate(habit.startDate);
    final DateTime end = DateTime.now();
    int longest = 0;
    int current = 0;
    DateTime cursor = DateTime(start.year, start.month, start.day);
    while (!cursor.isAfter(end)) {
      if (_isEffectiveDay(cursor, habit)) {
        final completed = HabitRepository.evaluateCompletionFromLog(
          habit,
          _dateKey(cursor),
        );
        if (completed) {
          current++;
          if (current > longest) longest = current;
        } else {
          current = 0;
        }
      }
      cursor = cursor.add(const Duration(days: 1));
    }
    return longest;
  }
}

class _Badge {
  final String title;
  final IconData icon;
  final int threshold;
  final bool achieved;
  const _Badge(this.title, this.icon, this.threshold, this.achieved);
}

/// A garden of the month: one plant for every day, in bloom on a day that
/// was done, a bud on a day partly done, a bare stem on a missed one and a
/// seed in the ground for the days still to come.
class _GardenPainter extends CustomPainter {
  _GardenPainter({
    required this.days,
    required this.color,
    required this.tone,
    required this.place,
    required this.time,
  }) : super(repaint: time);

  final List<double?> days;
  final Color color;
  final SkyTone tone;
  final Biome place;
  final Animation<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final t = time.value * 2 * math.pi;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tone.top, tone.bottom],
        ).createShader(Offset.zero & size),
    );
    // The far land.
    final far = Path()..moveTo(0, h);
    for (var x = 0.0; x <= w; x += 6) {
      far.lineTo(x, place.farLine(x / w, h * .66, h * .05, 1.3));
    }
    far
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(far, Paint()..color = tone.hillBack);
    // The bed the plants grow in.
    final ground = h * .8;
    final bed = Path()..moveTo(0, h);
    for (var x = 0.0; x <= w; x += 6) {
      bed.lineTo(x, ground + math.sin(x / w * 3.2 + .6) * h * .018);
    }
    bed
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(bed, Paint()..color = tone.hillFront);

    if (days.isEmpty) return;
    // Two rows, so a month of plants still has room to bloom.
    final perRow = (days.length / 2).ceil();
    final gap = (w - 40) / perRow;
    final stem = Paint()
      ..color = Color.lerp(tone.hillFront, const Color(0xFF1F3A26), .55)!
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final petal = Paint()..color = color;
    final heart = Paint()..color = const Color(0xFFF6D77A);
    for (var i = 0; i < days.length; i++) {
      final value = days[i];
      if (value == null) continue;
      final back = i < perRow;
      final col = back ? i : i - perRow;
      final x = 20 + gap * (col + .5) + (back ? 0 : gap * .25);
      final base = ground + (back ? h * .015 : h * .1);
      final scale = back ? .8 : 1.0;
      if (value < 0) {
        canvas.drawCircle(Offset(x, base - 1), 1.6 * scale,
            Paint()..color = stem.color.withValues(alpha: .7));
        continue;
      }
      final sway = math.sin(t + i * .7) * 2.2 * scale;
      final tall = (value >= 1
              ? 30.0
              : value > 0
                  ? 22.0
                  : 12.0) *
          scale;
      final top = Offset(x + sway, base - tall);
      canvas.drawPath(
        Path()
          ..moveTo(x, base)
          ..quadraticBezierTo(x, base - tall * .5, top.dx, top.dy),
        stem,
      );
      if (value >= 1) {
        final r = 4.2 * scale;
        for (var k = 0; k < 5; k++) {
          final a = k * 2 * math.pi / 5 + i;
          canvas.drawCircle(
              top + Offset(math.cos(a), math.sin(a)) * r, r * .82, petal);
        }
        canvas.drawCircle(top, r * .62, heart);
      } else if (value > 0) {
        canvas.drawOval(
            Rect.fromCenter(
                center: top, width: 5.5 * scale, height: 8.5 * scale),
            Paint()..color = Color.lerp(color, stem.color, .35)!);
      } else {
        canvas.drawLine(top, top + Offset(4 * scale, 2 * scale), stem);
      }
    }
  }

  @override
  bool shouldRepaint(_GardenPainter old) =>
      old.days != days || old.color != color || old.tone != tone;
}
