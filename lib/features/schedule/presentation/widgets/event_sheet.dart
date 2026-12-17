import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../design_system/nature/nature.dart';
import '../../../../design_system/nature/nature_form.dart';
import '../../../../design_system/nature/nature_sheet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/schedule_event.dart';
import '../../domain/weekly_schedule_repository.dart';

const _colors = [
  Color(0xFF5C6BC0),
  Color(0xFF42A5F5),
  Color(0xFF26A69A),
  Color(0xFF66BB6A),
  Color(0xFFFFA726),
  Color(0xFFEF5350),
  Color(0xFFAB47BC),
  Color(0xFF78909C),
  Color(0xFFEC407A),
  Color(0xFF8D6E63),
];

const _emojis = [
  '🎯', '📚', '💻', '✍️', '💪', '🏃‍♂️', '🧘‍♀️', '🎵', //
  '🎨', '☕', '🍕', '🥗', '🛒', '🏠', '💰', '🎬',
  '🎮', '✈️', '🐶', '🎁', '❤️', '⭐', '🌱', '🔔',
];

/// The last minute the week can show.
const _dayEnd = 24 * 60 - 1;

/// The first hour the week shows; an event before it would never be seen.
const _dayStart = 6 * 60;

String _clock(int minutes) => '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
    '${(minutes % 60).toString().padLeft(2, '0')}';

/// Adds an event to the week, or changes [event].
Future<void> showEventSheet(
  BuildContext context, {
  required DateTime weekStart,
  ScheduleEvent? event,
  int? day,
  int? hour,
}) async {
  final l10n = AppLocalizations.of(context);
  final isTr = l10n.localeName.startsWith('tr');
  final title = TextEditingController(text: event?.title ?? '');
  final note = TextEditingController(text: event?.description ?? '');
  final place = TextEditingController(text: event?.location ?? '');
  final days = {event?.dayOfWeek ?? day ?? DateTime.now().weekday};
  var weeks = 1;
  var start = event == null
      ? (hour ?? 9) * 60
      : event.startHour * 60 + event.startMinute;
  var length = event?.durationMinutes ?? 60;
  if (length <= 0) length = 60;
  var color = event?.color ?? _colors.first;
  var emoji = event?.emoji ?? _emojis.first;
  int end() => (start + length).clamp(start, _dayEnd);

  String lengthText(int minutes) {
    final hours = minutes / 60;
    if (minutes < 60 || minutes % 30 != 0) {
      return isTr ? '$minutes dk' : '$minutes min';
    }
    final number = NumberFormat('0.#', l10n.localeName).format(hours);
    return isTr ? '$number sa' : '$number h';
  }

  List<ScheduleEvent> result() {
    final base = DateTime.now().millisecondsSinceEpoch;
    ScheduleEvent on(int day, String id, String startDate) => ScheduleEvent(
          id: id,
          title: title.text.trim(),
          description: note.text.trim(),
          dayOfWeek: day,
          startHour: start ~/ 60,
          startMinute: start % 60,
          endHour: end() ~/ 60,
          endMinute: end() % 60,
          color: color,
          location: place.text.trim().isEmpty ? null : place.text.trim(),
          emoji: emoji,
          startDate: startDate,
        );
    String monday(int week) => DateFormat('yyyy-MM-dd', 'en').format(
        DateTime(weekStart.year, weekStart.month, weekStart.day + week * 7));
    if (event != null) {
      return [on(days.first, event.id, event.startDate ?? monday(0))];
    }
    return [
      for (var week = 0; week < weeks; week++)
        for (final day in days) on(day, '${base}_w${week}_d$day', monday(week)),
    ];
  }

  final events = await showNatureSheet<List<ScheduleEvent>>(
    context,
    title: event == null ? l10n.addEvent : l10n.editEvent,
    action: event == null ? l10n.addEvent : l10n.save,
    enabled: () => title.text.trim().isNotEmpty,
    onAction: result,
    builder: (context, setState) {
      final p = NaturePalette(context);
      final lengths = {30, 60, 90, 120, 180, length}.toList()..sort();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AnimatedContainer(
                duration: growTime(context, 220),
                width: 62,
                height: 62,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                child: Text(emoji,
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(fontSize: 30)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: LineField(
                  controller: title,
                  hint: l10n.eventTitle,
                  color: color,
                  large: true,
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          FormSection(
            title: l10n.selectDay,
            child: WeekdayPicker(
              names: [
                l10n.dayMonShort,
                l10n.dayTueShort,
                l10n.dayWedShort,
                l10n.dayThuShort,
                l10n.dayFriShort,
                l10n.daySatShort,
                l10n.daySunShort,
              ],
              selected: days,
              color: color,
              onToggle: (day) => setState(() {
                if (event != null) {
                  days
                    ..clear()
                    ..add(day);
                } else if (!days.remove(day)) {
                  days.add(day);
                } else if (days.isEmpty) {
                  // An event is always on some day.
                  days.add(day);
                }
              }),
            ),
          ),
          FormSection(
            title: isTr ? 'Saat kaçta?' : 'What time?',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${_clock(start)} - ${_clock(end())}',
                    style: TextStyle(
                      fontSize: 34,
                      height: 1.15,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -1,
                      color: p.ink,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DayBand(
                  time: TimeOfDay(hour: start ~/ 60, minute: start % 60),
                  onChanged: (time) => setState(() => start =
                      (time.hour * 60 + time.minute)
                          .clamp(_dayStart, _dayEnd - 14)),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final minutes in lengths)
                      ChoicePill(
                        label: lengthText(minutes),
                        color: color,
                        selected: minutes == length,
                        onTap: () => setState(() => length = minutes),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (event == null)
            FormSection(
              title: isTr ? 'Kaç hafta sürsün?' : 'For how many weeks?',
              child: NumberStepper(
                value: weeks,
                min: 1,
                max: 12,
                label: isTr
                    ? '$weeks hafta'
                    : '$weeks ${weeks == 1 ? 'week' : 'weeks'}',
                onChanged: (value) => setState(() => weeks = value),
              ),
            ),
          FormSection(
            title: isTr ? 'Yer ve not' : 'Place and note',
            child: Column(
              children: [
                LineField(
                  controller: place,
                  hint: isTr ? 'Yer, salon ya da bağlantı' : 'Place or link',
                  color: color,
                ),
                const SizedBox(height: 14),
                LineField(
                  controller: note,
                  hint: l10n.eventDescription,
                  color: color,
                  maxLines: 2,
                ),
              ],
            ),
          ),
          FormSection(
            title: isTr ? 'Simge ve renk' : 'Icon and colour',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EmojiChoice(
                  emojis: _emojis,
                  selected: emoji,
                  color: color,
                  onSelected: (value) => setState(() => emoji = value),
                  onMore: () async {
                    final typed = await askEmoji(context, color: color);
                    if (typed != null) setState(() => emoji = typed);
                  },
                  moreLabel: AppLocalizations.of(context).customEmoji,
                ),
                const SizedBox(height: 16),
                ColorChoice(
                  colors: _colors,
                  selected: color,
                  onSelected: (value) => setState(() => color = value),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
  if (events == null) return;
  final repo = WeeklyScheduleRepository.instance;
  if (event != null) {
    await repo.updateEvent(events.single);
  } else {
    await repo.addEvents(events);
  }
}

/// What an event or habit of the week is, and what can be done with it.
Future<void> showEventDetails(
  BuildContext context, {
  required ScheduleEvent event,
  required DateTime date,
  required VoidCallback onToggle,
  required VoidCallback onEdit,
  required VoidCallback onDelete,
}) async {
  final l10n = AppLocalizations.of(context);
  final isTr = l10n.localeName.startsWith('tr');
  final emoji = event.emoji ?? '';
  final place = event.location ?? '';
  final toggled = await showNatureSheet<bool>(
    context,
    title: event.title,
    detail: '${DateFormat('d MMMM EEEE', l10n.localeName).format(date)}, '
        '${event.timeRangeText}',
    trailing: emoji.isEmpty || event.title.startsWith(emoji)
        ? null
        : Text(emoji,
            textScaler: TextScaler.noScaling,
            style: const TextStyle(fontSize: 30)),
    action: !event.isHabit
        ? null
        : event.isCompleted
            ? (isTr ? 'Geri al' : 'Undo')
            : (isTr ? 'Tamamla' : 'Complete'),
    onAction: () => true,
    builder: (context, _) {
      final p = NaturePalette(context);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (event.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(event.description,
                  style: FormText.detail(p)
                      .copyWith(fontSize: 16, height: 1.4, color: p.ink)),
            ),
          if (place.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(event.isHabit ? l10n.targetShort(place) : place,
                  style: FormText.detail(p)),
            ),
          if (event.isHabit)
            Row(
              children: [
                GrowthMark(
                  size: 44,
                  grown: event.isCompleted ? 1 : .6,
                  color: p.leaf,
                  seed: p.leaf,
                  bloom: event.isCompleted ? p.clay : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    event.isCompleted
                        ? (isTr ? 'Bu gün tamamlandı' : 'Done on this day')
                        : (isTr ? 'Henüz tamamlanmadı' : 'Not done yet'),
                    style: FormText.option(p),
                  ),
                ),
              ],
            )
          else ...[
            SheetAction(
                icon: Icons.edit_outlined, label: l10n.edit, onTap: onEdit),
            SheetAction(
                icon: Icons.delete_outline_rounded,
                label: l10n.delete,
                color: p.text(p.clay),
                onTap: onDelete),
          ],
        ],
      );
    },
  );
  if (toggled == true) onToggle();
}
