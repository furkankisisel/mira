import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/theme/theme_variations.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/schedule_event.dart';
import '../domain/weekly_schedule_repository.dart';
import '../../habit/domain/habit_repository.dart';
import '../../habit/domain/habit_types.dart';

import 'package:flutter/services.dart';
import 'widgets/event_sheet.dart';
import 'widgets/week_picker_sheet.dart';
import '../../../design_system/nature/nature.dart';
import '../../../design_system/nature/nature_form.dart';
import '../../../design_system/nature/nature_sheet.dart';

/// The week as seven strips, one under the other: each day with its date,
/// how much of its habits is done, and its events in time order. The whole
/// week is seen at once.
class WeeklyScheduleScreen extends StatefulWidget {
  const WeeklyScheduleScreen({
    super.key,
    this.variant,
    this.onDaySelected,
    this.isEmbedded = false,
    this.weekStart,
    this.onWeekChanged,
  });

  final ThemeVariant? variant;
  final ValueChanged<DateTime>? onDaySelected;
  final bool isEmbedded;
  final DateTime? weekStart;
  final ValueChanged<DateTime>? onWeekChanged;

  @override
  State<WeeklyScheduleScreen> createState() => _WeeklyScheduleScreenState();
}

class _WeeklyScheduleScreenState extends State<WeeklyScheduleScreen> {
  final _repo = WeeklyScheduleRepository.instance;
  List<ScheduleEvent> _allEvents = [];
  bool _loading = true;
  late DateTime _selectedWeekStart;

  @override
  void initState() {
    super.initState();
    final base = widget.weekStart ?? DateTime.now();
    final monday = base.subtract(Duration(days: base.weekday - 1));
    _selectedWeekStart = DateTime(monday.year, monday.month, monday.day);
    _initData();
    _repo.addListener(_onDataChanged);
    HabitRepository.instance.addListener(_onDataChanged);
  }

  @override
  void didUpdateWidget(WeeklyScheduleScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.weekStart != null && widget.weekStart != oldWidget.weekStart) {
      final base = widget.weekStart!;
      final monday = base.subtract(Duration(days: base.weekday - 1));
      final norm = DateTime(monday.year, monday.month, monday.day);
      if (norm != _selectedWeekStart) {
        setState(() {
          _selectedWeekStart = norm;
          _loadEvents();
        });
      }
    }
  }

  void _setWeek(DateTime newMonday) {
    final norm = DateTime(newMonday.year, newMonday.month, newMonday.day);
    setState(() {
      _selectedWeekStart = norm;
      _loadEvents();
    });
    widget.onWeekChanged?.call(norm);
  }

  @override
  void dispose() {
    _repo.removeListener(_onDataChanged);
    HabitRepository.instance.removeListener(_onDataChanged);
    super.dispose();
  }

  Future<void> _initData() async {
    await _repo.initialize();
    _loadEvents();
  }

  void _onDataChanged() => _loadEvents();

  void _loadEvents() {
    if (!mounted) return;
    setState(() {
      _allEvents = _repo.getEventsForWeek(_selectedWeekStart);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      children: [
        _buildWeekBar(),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            itemCount: 7,
            itemBuilder: (context, i) => _buildDay(i + 1),
          ),
        ),
      ],
    );
  }

  bool get _isTr => Localizations.localeOf(context).languageCode == 'tr';

  DateTime get _thisMonday {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - now.weekday + 1);
  }

  // ─── Week Bar ─────────────────────────────────────────────────────────

  /// The week shown, with a step to the one before and after. A tap on the
  /// dates opens the picker.
  Widget _buildWeekBar() {
    final p = NaturePalette(context);
    final locale = Localizations.localeOf(context).toString();
    final end = _selectedWeekStart.add(const Duration(days: 6));
    final dayFirst = DateFormat.MMMd(locale).pattern!.startsWith('d');
    final day = DateFormat.d(locale);
    final range = end.month != _selectedWeekStart.month
        ? '${DateFormat.MMMd(locale).format(_selectedWeekStart)} – '
            '${DateFormat.MMMd(locale).format(end)}'
        : dayFirst
            ? '${day.format(_selectedWeekStart)} – '
                '${DateFormat.MMMd(locale).format(end)}'
            : '${DateFormat.MMMd(locale).format(_selectedWeekStart)} – '
                '${day.format(end)}';
    final current = _selectedWeekStart == _thisMonday;
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          const SizedBox(width: 4),
          IconButton(
            tooltip: _isTr ? 'Önceki hafta' : 'Previous week',
            onPressed: () {
              HapticFeedback.selectionClick();
              _setWeek(_selectedWeekStart.subtract(const Duration(days: 7)));
            },
            icon: Icon(Icons.chevron_left_rounded, color: p.ink),
          ),
          Expanded(
            child: Semantics(
              button: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () async {
                  HapticFeedback.lightImpact();
                  final pickedWeek = await showWeekPickerSheet(
                    context: context,
                    initialWeekStart: _selectedWeekStart,
                    variant: widget.variant,
                  );
                  if (pickedWeek != null) _setWeek(pickedWeek);
                },
                child: Center(
                  child: Text(
                    range,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: p.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (!current)
            IconButton(
              tooltip: _isTr ? 'Bu hafta' : 'This week',
              onPressed: () {
                HapticFeedback.selectionClick();
                _setWeek(_thisMonday);
              },
              icon: Icon(Icons.today_rounded, color: p.text(p.accent)),
            ),
          IconButton(
            tooltip: _isTr ? 'Sonraki hafta' : 'Next week',
            onPressed: () {
              HapticFeedback.selectionClick();
              _setWeek(_selectedWeekStart.add(const Duration(days: 7)));
            },
            icon: Icon(Icons.chevron_right_rounded, color: p.ink),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  // ─── Day Strips ───────────────────────────────────────────────────────

  /// One day: the date on the left with a thin line of its habits, its
  /// events beside it. A tap on the date opens the day, a tap on the free
  /// part adds an event.
  Widget _buildDay(int dow) {
    final l10n = AppLocalizations.of(context);
    final p = NaturePalette(context);
    final labels = [
      l10n.dayMonShort,
      l10n.dayTueShort,
      l10n.dayWedShort,
      l10n.dayThuShort,
      l10n.dayFriShort,
      l10n.daySatShort,
      l10n.daySunShort,
    ];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = _selectedWeekStart.add(Duration(days: dow - 1));
    final isToday = date == today;
    final past = date.isBefore(today);
    final habits = _allEvents.where((e) => e.isHabit && e.dayOfWeek == dow);
    final done = habits.where((e) => e.isCompleted).length;
    final events = _allEvents
        .where((e) => !e.isHabit && e.dayOfWeek == dow)
        .toList()
      ..sort((a, b) => (a.startHour * 60 + a.startMinute)
          .compareTo(b.startHour * 60 + b.startMinute));

    final dateColumn = Semantics(
      button: true,
      label: habits.isEmpty ? null : '$done / ${habits.length}',
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onDaySelected?.call(date);
        },
        child: SizedBox(
          width: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  labels[dow - 1],
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                    color: isToday ? p.text(p.accent) : p.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isToday ? p.accent : null,
                  ),
                  child: Text(
                    '${date.day}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: isToday
                          ? inkOn(p.accent)
                          : past
                              ? p.muted
                              : p.ink,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                // How much of the day's habits is done.
                Container(
                  width: 30,
                  height: 4,
                  decoration: BoxDecoration(
                    color: habits.isEmpty
                        ? Colors.transparent
                        : p.ink.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: habits.isEmpty || date.isAfter(today)
                        ? 0
                        : done / habits.length,
                    child: Container(
                      decoration: BoxDecoration(
                        color: p.accent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final strip = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        dateColumn,
        const SizedBox(width: 6),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticFeedback.selectionClick();
              showEventSheet(context, weekStart: _selectedWeekStart, day: dow);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: events.isEmpty
                  ? Align(
                      alignment: Alignment.centerLeft,
                      child: Icon(Icons.add_rounded,
                          size: 20, color: p.ink.withValues(alpha: .25)),
                    )
                  : Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [for (final e in events) _eventChip(e, p)],
                    ),
            ),
          ),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Container(
        constraints: const BoxConstraints(minHeight: 76),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: isToday
            ? natureBox(context, radius: 22)
            : BoxDecoration(
                border: Border(bottom: BorderSide(color: p.line)),
              ),
        child: Opacity(opacity: past ? .7 : 1, child: strip),
      ),
    );
  }

  /// An event as a small pill: its colour, its start and its name.
  Widget _eventChip(ScheduleEvent e, NaturePalette p) {
    final emoji =
        e.emoji != null && !e.title.startsWith(e.emoji!) ? '${e.emoji} ' : '';
    final start =
        '${e.startHour.toString().padLeft(2, '0')}:${e.startMinute.toString().padLeft(2, '0')}';
    return Material(
      color: Color.alphaBlend(
          e.color.withValues(alpha: p.dark ? .4 : .28), p.card),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          HapticFeedback.selectionClick();
          _showEventDetailDialog(e);
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 220),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Text.rich(
              TextSpan(children: [
                TextSpan(
                  text: '$start  ',
                  style: TextStyle(fontWeight: FontWeight.w500, color: p.muted),
                ),
                TextSpan(text: '$emoji${e.title}'),
              ]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: p.ink,
                decoration: e.isCompleted ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _toggleHabitEvent(ScheduleEvent event) {
    if (event.habitId == null) return;
    final habit = HabitRepository.instance.findById(event.habitId!);
    if (habit == null) return;

    final eventDate =
        _selectedWeekStart.add(Duration(days: event.dayOfWeek - 1));
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(eventDate.year, eventDate.month, eventDate.day);
    final isToday = targetDate.isAtSameMomentAs(today);
    final isFuture = targetDate.isAfter(today);

    if (isFuture) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(Localizations.localeOf(context).languageCode == 'tr'
              ? 'Gelecek günlerin alışkanlıkları henüz tamamlanamaz.'
              : 'Habits for future days cannot be completed yet.'),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();

    if (habit.habitType == HabitType.simple ||
        habit.habitType == HabitType.checkbox) {
      if (isToday) {
        HabitRepository.instance.toggleSimple(habit.id);
      } else {
        HabitRepository.instance.toggleSimpleForDate(habit.id, targetDate);
      }
    } else {
      final dayKey =
          '${targetDate.year}-${targetDate.month.toString().padLeft(2, '0')}-${targetDate.day.toString().padLeft(2, '0')}';
      final bool currentlyCompleted = isToday
          ? (habit.isCompleted ||
              HabitRepository.evaluateCompletionFromLog(habit, dayKey))
          : HabitRepository.evaluateCompletionFromLog(habit, dayKey);

      final int newProgress = currentlyCompleted
          ? 0
          : (habit.targetCount > 0 ? habit.targetCount : 1);

      if (isToday) {
        HabitRepository.instance.setManualProgress(habit.id, newProgress);
      } else {
        HabitRepository.instance
            .setManualProgressForDate(habit.id, targetDate, newProgress);
      }
    }

    _loadEvents();
  }

  // ─── Event Detail Dialog ──────────────────────────────────────────────

  void _showEventDetailDialog(ScheduleEvent event) => showEventDetails(
        context,
        event: event,
        date: DateTime(_selectedWeekStart.year, _selectedWeekStart.month,
            _selectedWeekStart.day + event.dayOfWeek - 1),
        onToggle: () => _toggleHabitEvent(event),
        onEdit: () => showEventSheet(context,
            weekStart: _selectedWeekStart, event: event),
        onDelete: () => _confirmDeleteEvent(event),
      );

  Future<void> _confirmDeleteEvent(ScheduleEvent event) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmNature(
      context,
      title: l10n.deleteEvent,
      detail: event.title,
      action: l10n.delete,
    );
    if (confirmed) await _repo.removeEvent(event.id);
  }
}
