import 'package:flutter/material.dart';
import 'dart:math' show max;

import '../../../design_system/theme/theme_variations.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/schedule_event.dart';
import '../domain/weekly_schedule_repository.dart';
import '../../habit/domain/habit_repository.dart';
import '../../habit/domain/habit_types.dart';

import 'package:flutter/services.dart';
import 'widgets/event_sheet.dart';
import 'widgets/week_picker_sheet.dart';
import '../../../design_system/nature/nature.dart';
import '../../../design_system/nature/nature_sheet.dart';
import '../../rhythm/presentation/widgets/sky_painter.dart';

/// Weekly timetable view that displays habits and custom events in a
/// university-style schedule grid (hours × days of week).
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
  final _scrollController = ScrollController();
  final _horizontalScrollController = ScrollController();
  final GlobalKey _gridKey = GlobalKey();
  List<ScheduleEvent> _allEvents = [];
  bool _loading = true;
  late DateTime _selectedWeekStart;

  // Grid constants
  static const int _startHour = 6;
  static const int _endHour = 24;
  static const double _hourHeight = 74.0;
  static const double _timeColumnWidth = 48.0;
  static const double _dayWidth = 148.0;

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
    _scrollController.dispose();
    _horizontalScrollController.dispose();
    super.dispose();
  }

  Future<void> _initData() async {
    await _repo.initialize();
    _loadEvents();
    _scrollToCurrentTime();
  }

  void _onDataChanged() => _loadEvents();

  void _loadEvents() {
    if (!mounted) return;
    setState(() {
      _allEvents = _repo.getEventsForWeek(_selectedWeekStart);
      _loading = false;
    });
  }

  void _scrollToCurrentTime() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final now = DateTime.now();
      if (_scrollController.hasClients) {
        final offset = ((now.hour - _startHour) * _hourHeight +
                (now.minute / 60.0) * _hourHeight -
                _hourHeight * 2)
            .clamp(0.0, _scrollController.position.maxScrollExtent);
        _scrollController.jumpTo(offset);
      }

      if (_horizontalScrollController.hasClients) {
        const double dayWidth = _dayWidth;
        final screenWidth = MediaQuery.of(context).size.width;
        final hOffset = ((now.weekday - 1) * dayWidth +
                _timeColumnWidth -
                (screenWidth / 2) +
                (dayWidth / 2))
            .clamp(0.0, _horizontalScrollController.position.maxScrollExtent);
        _horizontalScrollController.jumpTo(hOffset);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    // Monday=1 ... Sunday=7
    final todayDow = now.weekday;

    const double dayWidth = _dayWidth;
    final double totalWidth = _timeColumnWidth + (dayWidth * 7);

    return Stack(
      children: [
        SingleChildScrollView(
          controller: _horizontalScrollController,
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: totalWidth,
            child: Column(
              children: [
                // Day headers
                _buildDayHeaders(l10n, todayDow, colorScheme, dayWidth),
                Divider(
                    height: 1,
                    thickness: 1,
                    color: NaturePalette(context).line),
                // Timetable grid
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    child: SizedBox(
                      height: (_endHour - _startHour) * _hourHeight,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Time column
                          _buildTimeColumn(theme),
                          // Day columns
                          SizedBox(
                            width: dayWidth * 7,
                            child: DragTarget<ScheduleEvent>(
                              onWillAcceptWithDetails: (_) => true,
                              onAcceptWithDetails: (details) =>
                                  _onEventDropped(details, dayWidth),
                              builder: (context, candidateData, rejectedData) =>
                                  AnimationLimiter(
                                child: Stack(
                                  key: _gridKey,
                                  children: [
                                    // Grid lines
                                    GestureDetector(
                                      onTapUp: (details) =>
                                          _addAt(details.localPosition),
                                      child: _buildGridLines(theme, dayWidth),
                                    ),
                                    // Event blocks
                                    ..._buildEventBlocks(dayWidth, theme),
                                    // Current time indicator
                                    _buildCurrentTimeIndicator(
                                        now, dayWidth, todayDow),
                                  ],
                                ),
                              ),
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
        ),
      ],
    );
  }

  // ─── Day Headers ──────────────────────────────────────────────────────

  Widget _buildDayHeaders(AppLocalizations l10n, int todayDow,
      ColorScheme colorScheme, double dayWidth) {
    final dayLabels = [
      l10n.dayMonShort,
      l10n.dayTueShort,
      l10n.dayWedShort,
      l10n.dayThuShort,
      l10n.dayFriShort,
      l10n.daySatShort,
      l10n.daySunShort,
    ];

    final now = DateTime.now();
    // Check if the viewed week includes today
    final isCurrentWeek = _selectedWeekStart ==
        DateTime(now.year, now.month, now.day - now.weekday + 1);

    final p = NaturePalette(context);
    final today = DateTime(now.year, now.month, now.day);

    return SizedBox(
      // Grows with the text size of the phone.
      height: 34 + MediaQuery.textScalerOf(context).scale(40),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 2, 6),
            child: Semantics(
              button: true,
              child: GestureDetector(
                onTap: () async {
                  HapticFeedback.lightImpact();
                  final pickedWeek = await showWeekPickerSheet(
                    context: context,
                    initialWeekStart: _selectedWeekStart,
                    variant: widget.variant,
                  );
                  if (pickedWeek != null) {
                    _setWeek(pickedWeek);
                  }
                },
                child: Container(
                  width: _timeColumnWidth - 6,
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: natureBox(context, radius: 14),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.calendar_month_rounded,
                          size: 20, color: p.text(p.leaf)),
                      const SizedBox(height: 3),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${_selectedWeekStart.day}/${_selectedWeekStart.month}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: p.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ...List.generate(7, (i) {
            final date = _selectedWeekStart.add(Duration(days: i));
            final isToday = isCurrentWeek && (i + 1) == todayDow;
            // The plant of a day grows with the habits that are done.
            final habits =
                _allEvents.where((e) => e.isHabit && e.dayOfWeek == i + 1);
            final done = habits.where((e) => e.isCompleted).length;
            final share = habits.isEmpty ? 0.0 : done / habits.length;
            final started = !date.isAfter(today) && habits.isNotEmpty;

            return Semantics(
              button: true,
              label: habits.isEmpty ? null : '$done / ${habits.length}',
              child: Padding(
                padding: const EdgeInsets.fromLTRB(3, 6, 3, 6),
                child: Material(
                  type: MaterialType.transparency,
                  child: Ink(
                    width: dayWidth - 6,
                    decoration:
                        natureBox(context, selected: isToday, radius: 16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        widget.onDaySelected?.call(date);
                      },
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 10, 0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    dayLabels[i],
                                    style: TextStyle(
                                      fontSize: 14,
                                      height: 1.15,
                                      color: isToday ? p.text(p.leaf) : p.muted,
                                    ),
                                  ),
                                  Text(
                                    '${date.day}',
                                    style: TextStyle(
                                      fontSize: 22,
                                      height: 1.15,
                                      fontWeight: FontWeight.w600,
                                      color: p.ink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            GrowthMark(
                              size: 40,
                              grown: started ? .6 + .4 * share : 0,
                              color: share == 0
                                  ? p.leaf.withValues(alpha: .55)
                                  : p.leaf,
                              seed: p.ink.withValues(alpha: .25),
                              bloom: started && share == 1 ? p.clay : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ─── Time Column ──────────────────────────────────────────────────────

  Widget _buildTimeColumn(ThemeData theme) {
    return SizedBox(
      width: _timeColumnWidth,
      child: Stack(
        children: List.generate(_endHour - _startHour, (i) {
          final hour = _startHour + i;
          return Positioned(
            top: i == 0 ? 2 : i * _hourHeight - 8,
            left: 0,
            right: 6,
            child: Text(
              '${hour.toString().padLeft(2, '0')}:00',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                color: NaturePalette(context).muted,
              ),
            ),
          );
        }),
      ),
    );
  }

  // ─── Grid Lines ───────────────────────────────────────────────────────

  Widget _buildGridLines(ThemeData theme, double dayWidth) {
    final p = NaturePalette(context);

    return CustomPaint(
      size: Size(dayWidth * 7, (_endHour - _startHour) * _hourHeight),
      painter: _GridPainter(
        hourHeight: _hourHeight,
        hourCount: _endHour - _startHour,
        dayWidth: dayWidth,
        dayCount: 7,
        startHour: _startHour,
        lineColor: p.ink.withValues(alpha: p.dark ? .12 : .09),
        // A breath of colour, so that everything on it can be read.
        skyStrength: p.dark ? .2 : .24,
      ),
    );
  }

  // ─── Current Time Indicator ───────────────────────────────────────────

  Widget _buildCurrentTimeIndicator(
      DateTime now, double dayWidth, int todayDow) {
    if (now.hour < _startHour || now.hour >= _endHour) {
      return const SizedBox.shrink();
    }

    // Check if viewing current week
    final isCurrentWeek = _selectedWeekStart ==
        DateTime(now.year, now.month, now.day - now.weekday + 1);
    if (!isCurrentWeek) return const SizedBox.shrink();

    final top =
        (now.hour - _startHour) * _hourHeight + (now.minute / 60) * _hourHeight;
    final left = (todayDow - 1) * dayWidth;

    final p = NaturePalette(context);
    final night = now.hour >= 20 || now.hour < 6;
    final color = night ? p.water : p.sun;
    return Positioned(
      top: top - 9,
      left: left,
      width: dayWidth,
      height: 18,
      child: IgnorePointer(
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                border: Border.all(color: p.card, width: 2),
              ),
              child: night
                  ? Icon(Icons.nightlight_round, size: 10, color: p.card)
                  : null,
            ),
            Expanded(
              child: Container(
                height: 2.5,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Event Blocks ─────────────────────────────────────────────────────

  List<Widget> _buildEventBlocks(double dayWidth, ThemeData theme) {
    final widgets = <Widget>[];
    final p = NaturePalette(context);

    final validEvents = _allEvents.where((e) {
      return e.dayOfWeek >= 1 && e.dayOfWeek <= 7 && e.startHour >= _startHour;
    }).toList();

    // Group by day of week (1..7)
    final eventsByDay = <int, List<ScheduleEvent>>{};
    for (final event in validEvents) {
      eventsByDay.putIfAbsent(event.dayOfWeek, () => []).add(event);
    }

    for (int day = 1; day <= 7; day++) {
      final dayEvents = eventsByDay[day] ?? [];
      if (dayEvents.isEmpty) continue;

      // Sort by start time, then duration
      dayEvents.sort((a, b) {
        final aStart = a.startHour * 60 + a.startMinute;
        final bStart = b.startHour * 60 + b.startMinute;
        if (aStart != bStart) return aStart.compareTo(bStart);
        return b.durationMinutes.compareTo(a.durationMinutes);
      });

      final columnAssignments = _computeEventColumns(dayEvents);

      for (int i = 0; i < dayEvents.length; i++) {
        final event = dayEvents[i];
        final colInfo = columnAssignments[event] ??
            const _ColInfo(colIndex: 0, totalCols: 1);

        final top = (event.startHour - _startHour) * _hourHeight +
            (event.startMinute / 60) * _hourHeight;
        final bottom = (event.endHour - _startHour) * _hourHeight +
            (event.endMinute / 60) * _hourHeight;
        final height = max(bottom - top, 48.0);

        final totalDayWidth = dayWidth - 2;
        final singleColWidth = totalDayWidth / colInfo.totalCols;
        final left =
            (day - 1) * dayWidth + 1 + (colInfo.colIndex * singleColWidth);
        final eventWidth = max(singleColWidth - 1, 24.0);

        final bool isHabit = event.isHabit;
        final bool isCompleted = event.isCompleted;

        final blockWidget = Container(
          margin: const EdgeInsets.all(1.5),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Color.alphaBlend(
                event.color
                    .withValues(alpha: isCompleted ? .16 : (p.dark ? .4 : .3)),
                p.card),
            borderRadius: BorderRadius.circular(12),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final availH = constraints.maxHeight;
              final availW = constraints.maxWidth;
              final scale = MediaQuery.textScalerOf(context);
              // Side by side there is no room for the whole time.
              final narrow = availW < 100 * scale.scale(1);
              final emoji =
                  event.emoji != null && !event.title.startsWith(event.emoji!)
                      ? event.emoji!
                      : '';
              final showTime = availW >= 60 &&
                  availH >= 10 + scale.scale(13) * 1.25 + scale.scale(14) * 1.2;
              final lines =
                  ((availH - 10 - (showTime ? scale.scale(13) * 1.25 : 0)) /
                          (scale.scale(14) * 1.2))
                      .floor()
                      .clamp(1, 3);
              final mark = isCompleted
                  ? Icon(Icons.check_circle_rounded,
                      size: 14, color: p.text(p.leaf))
                  : Icon(Icons.repeat_rounded,
                      size: 12, color: p.ink.withValues(alpha: .6));
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // The stem that everything of this kind hangs on.
                  Container(width: 4, color: event.color),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(5, 4, 4, 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (showTime)
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    narrow
                                        ? '${event.timeRangeText.split(' ').first} $emoji'
                                        : event.timeRangeText,
                                    maxLines: 1,
                                    overflow: TextOverflow.clip,
                                    softWrap: false,
                                    style: TextStyle(
                                      fontSize: 13,
                                      height: 1.25,
                                      letterSpacing: -.2,
                                      color: p.ink.withValues(alpha: .75),
                                    ),
                                  ),
                                ),
                                if (isHabit && !narrow) mark,
                              ],
                            ),
                          Flexible(
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    [
                                      if (emoji.isNotEmpty &&
                                          !(narrow && showTime))
                                        emoji,
                                      event.title,
                                    ].join(' '),
                                    // A word that does not fit is cut, not broken.
                                    maxLines: narrow &&
                                            !event.title.trim().contains(' ')
                                        ? 1
                                        : lines,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      height: 1.2,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: narrow ? -.4 : -.1,
                                      color: p.ink.withValues(
                                          alpha: isCompleted ? .72 : 1),
                                      decoration: isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                      decorationColor:
                                          p.ink.withValues(alpha: .5),
                                    ),
                                  ),
                                ),
                                if (!showTime && isHabit) mark,
                              ],
                            ),
                          ),
                          if (event.location != null &&
                              event.location!.isNotEmpty &&
                              availH >= 72 * scale.scale(1))
                            Text(
                              event.location!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: p.ink.withValues(alpha: .7),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );

        final childContent = isHabit
            ? GestureDetector(
                onTap: () => _showEventDetailDialog(event),
                child: blockWidget,
              )
            : LongPressDraggable<ScheduleEvent>(
                data: event,
                feedback: Material(
                  type: MaterialType.transparency,
                  child: SizedBox(
                    width: eventWidth,
                    height: height,
                    child: Opacity(
                      opacity: 0.8,
                      child: blockWidget,
                    ),
                  ),
                ),
                childWhenDragging: Opacity(
                  opacity: 0.3,
                  child: blockWidget,
                ),
                child: GestureDetector(
                  onTap: () => _showEventDetailDialog(event),
                  child: blockWidget,
                ),
              );

        widgets.add(
          Positioned(
            top: top,
            left: left,
            width: eventWidth,
            height: height,
            child: AnimationConfiguration.staggeredList(
              position: widgets.length,
              duration: const Duration(milliseconds: 375),
              child: SlideAnimation(
                verticalOffset: 20.0,
                child: FadeInAnimation(
                  child: Stack(
                    children: [
                      Positioned.fill(child: childContent),
                      if (!isHabit)
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          height: 12,
                          child: GestureDetector(
                            onVerticalDragUpdate: (details) =>
                                _onEventResizeUpdate(details, event),
                            onVerticalDragEnd: (_) => _repo.updateEvent(event),
                            child: Container(
                              color: Colors.transparent,
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                width: 24,
                                height: 4,
                                margin: const EdgeInsets.only(bottom: 2),
                                decoration: BoxDecoration(
                                  color: p.ink.withValues(alpha: .3),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }
    }
    return widgets;
  }

  Map<ScheduleEvent, _ColInfo> _computeEventColumns(
      List<ScheduleEvent> events) {
    final result = <ScheduleEvent, _ColInfo>{};
    if (events.isEmpty) return result;

    // Find connected components (clusters) of overlapping events
    final clusters = <List<ScheduleEvent>>[];
    List<ScheduleEvent> currentCluster = [events.first];
    int clusterEnd = events.first.startHour * 60 +
        events.first.startMinute +
        events.first.durationMinutes;

    for (int i = 1; i < events.length; i++) {
      final event = events[i];
      final eventStart = event.startHour * 60 + event.startMinute;
      final eventEnd = eventStart + event.durationMinutes;

      if (eventStart < clusterEnd) {
        currentCluster.add(event);
        if (eventEnd > clusterEnd) clusterEnd = eventEnd;
      } else {
        clusters.add(currentCluster);
        currentCluster = [event];
        clusterEnd = eventEnd;
      }
    }
    clusters.add(currentCluster);

    for (final cluster in clusters) {
      if (cluster.length == 1) {
        result[cluster.first] = const _ColInfo(colIndex: 0, totalCols: 1);
        continue;
      }

      final colEndTimes = <int>[];
      final clusterColIndices = <ScheduleEvent, int>{};

      for (final event in cluster) {
        final start = event.startHour * 60 + event.startMinute;
        final end = start + event.durationMinutes;

        int assignedCol = -1;
        for (int c = 0; c < colEndTimes.length; c++) {
          if (colEndTimes[c] <= start) {
            assignedCol = c;
            colEndTimes[c] = end;
            break;
          }
        }
        if (assignedCol == -1) {
          assignedCol = colEndTimes.length;
          colEndTimes.add(end);
        }
        clusterColIndices[event] = assignedCol;
      }

      final totalCols = colEndTimes.length;
      for (final event in cluster) {
        result[event] = _ColInfo(
          colIndex: clusterColIndices[event] ?? 0,
          totalCols: totalCols,
        );
      }
    }

    return result;
  }

  void _onEventDropped(
      DragTargetDetails<ScheduleEvent> details, double dayWidth) {
    final RenderBox? gridBox =
        _gridKey.currentContext?.findRenderObject() as RenderBox?;
    if (gridBox == null) return;

    final localPosition = gridBox.globalToLocal(details.offset);
    final event = details.data;
    if (event.isHabit) return; // Habits are managed by their schedule settings

    int newDayOfWeek = (localPosition.dx / dayWidth).floor() + 1;
    newDayOfWeek = newDayOfWeek.clamp(1, 7);

    double totalHoursDec = (localPosition.dy / _hourHeight) + _startHour;
    int hour = totalHoursDec.floor();
    int minute = ((totalHoursDec - hour) * 60).round();

    // Snap to 15 mins
    minute = (minute / 15).round() * 15;
    if (minute == 60) {
      hour += 1;
      minute = 0;
    }

    hour = hour.clamp(_startHour, _endHour - 1);

    final duration = event.durationMinutes;

    event.dayOfWeek = newDayOfWeek;
    event.startHour = hour;
    event.startMinute = minute;

    int endTotalMinutes = hour * 60 + minute + duration;
    event.endHour = endTotalMinutes ~/ 60;
    event.endMinute = endTotalMinutes % 60;

    _repo.updateEvent(event);
  }

  void _onEventResizeUpdate(DragUpdateDetails details, ScheduleEvent event) {
    final RenderBox? gridBox =
        _gridKey.currentContext?.findRenderObject() as RenderBox?;
    if (gridBox == null) return;

    final localPos = gridBox.globalToLocal(details.globalPosition);

    final totalHours = (localPos.dy / _hourHeight) + _startHour;
    int endHour = totalHours.floor();
    int endMin = ((totalHours - endHour) * 60).round();

    endMin = (endMin / 15).round() * 15;
    if (endMin == 60) {
      endHour += 1;
      endMin = 0;
    }

    final startTotal = event.startHour * 60 + event.startMinute;
    int endTotal = endHour * 60 + endMin;

    if (endTotal <= startTotal) {
      endTotal = startTotal + 15;
      endHour = endTotal ~/ 60;
      endMin = endTotal % 60;
    }
    if (endTotal > _endHour * 60) {
      endHour = _endHour;
      endMin = 0;
    }

    setState(() {
      event.endHour = endHour;
      event.endMinute = endMin;
    });
  }

  // ─── Habit Completion Toggle ──────────────────────────────────────────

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

  /// An empty hour is where a new event starts.
  void _addAt(Offset at) {
    HapticFeedback.selectionClick();
    showEventSheet(
      context,
      weekStart: _selectedWeekStart,
      day: (at.dx / _dayWidth).floor().clamp(0, 6) + 1,
      hour: _startHour + (at.dy / _hourHeight).floor(),
    );
  }
}

// ─── Grid Painter ─────────────────────────────────────────────────────────

class _GridPainter extends CustomPainter {
  _GridPainter({
    required this.hourHeight,
    required this.hourCount,
    required this.dayWidth,
    required this.dayCount,
    required this.startHour,
    required this.lineColor,
    required this.skyStrength,
  });

  final int startHour;
  final double skyStrength;
  final double hourHeight;
  final int hourCount;
  final double dayWidth;
  final int dayCount;
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    // Behind the hours stands the sky they have.
    canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              for (var i = 0; i <= hourCount; i++)
                Color.lerp(SkyTone.at(startHour + i.toDouble()).top,
                        SkyTone.at(startHour + i.toDouble()).bottom, .5)!
                    .withValues(alpha: skyStrength)
            ],
            stops: [for (var i = 0; i <= hourCount; i++) i / hourCount],
          ).createShader(Offset.zero & size));

    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1;

    // Horizontal hour lines
    for (int i = 0; i <= hourCount; i++) {
      final y = i * hourHeight;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Vertical day lines
    for (int i = 0; i <= dayCount; i++) {
      final x = i * dayWidth;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter old) =>
      old.lineColor != lineColor || old.dayWidth != dayWidth;
}

class _ColInfo {
  const _ColInfo({required this.colIndex, required this.totalCols});
  final int colIndex;
  final int totalCols;
}
