import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../nature/nature.dart';
import '../nature/nature_form.dart';
import '../nature/nature_sheet.dart';

/// Picks a day in a sheet of the app's own look, in place of the Material
/// date picker. It takes the same dates as [showDatePicker].
Future<DateTime?> pickNatureDate({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  String? title,
  String? detail,
  Color? color,
}) {
  DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
  final first = day(firstDate), last = day(lastDate);
  var picked = day(initialDate);
  if (picked.isBefore(first)) picked = first;
  if (picked.isAfter(last)) picked = last;
  var month = DateTime(picked.year, picked.month);
  final isTr = Localizations.localeOf(context).languageCode == 'tr';
  return showNatureSheet<DateTime>(
    context,
    title: title ?? (isTr ? 'Bir gün seç' : 'Pick a day'),
    detail: detail,
    builder: (sheet, setState) => NatureMonth(
      month: month,
      selected: picked,
      first: first,
      last: last,
      color: color,
      onMonth: (m) => setState(() => month = m),
      onDay: (d) => setState(() => picked = d),
    ),
    action: isTr ? 'Bu günü seç' : 'Choose this day',
    onAction: () => picked,
  );
}

/// One month of days to pick from, with the month before and after a tap
/// away.
class NatureMonth extends StatelessWidget {
  const NatureMonth({
    super.key,
    required this.month,
    required this.selected,
    required this.onMonth,
    required this.onDay,
    this.first,
    this.last,
    this.color,
  });

  final DateTime month;
  final DateTime? selected;
  final DateTime? first;
  final DateTime? last;
  final Color? color;
  final ValueChanged<DateTime> onMonth;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final strong = p.text(color ?? p.accent);
    final locale = Localizations.localeOf(context).toString();
    final words = MaterialLocalizations.of(context);
    final now = DateTime.now();
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final lead = (DateTime(month.year, month.month).weekday - 1) % 7;
    // Monday first, as in the rest of the app.
    final names = [
      for (var i = 0; i < 7; i++)
        DateFormat.E(locale).format(DateTime(2024, 1, 1 + i)),
    ];
    bool open(DateTime d) =>
        (first == null || !d.isBefore(first!)) &&
        (last == null || !d.isAfter(last!));
    final before = DateTime(month.year, month.month, 0);
    final after = DateTime(month.year, month.month + 1);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: words.previousMonthTooltip,
              onPressed: first == null || !before.isBefore(first!)
                  ? () => onMonth(DateTime(month.year, month.month - 1))
                  : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(
                DateFormat.yMMMM(locale).format(month),
                textAlign: TextAlign.center,
                style: FormText.option(p).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            IconButton(
              tooltip: words.nextMonthTooltip,
              onPressed: last == null || !after.isAfter(last!)
                  ? () => onMonth(DateTime(month.year, month.month + 1))
                  : null,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final name in names)
              Expanded(
                child: Center(
                  child: Text(name,
                      style: FormText.detail(p).copyWith(fontSize: 13)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var row = 0; row * 7 < lead + days; row++)
          Row(
            children: [
              for (var col = 0; col < 7; col++)
                Expanded(
                  child: () {
                    final i = row * 7 + col - lead;
                    if (i < 0 || i >= days) return const SizedBox(height: 46);
                    final d = DateTime(month.year, month.month, i + 1);
                    final can = open(d);
                    final on = selected != null && DateUtils.isSameDay(d, selected);
                    final today = DateUtils.isSameDay(d, now);
                    return Semantics(
                      button: can,
                      selected: on,
                      label: DateFormat.yMMMMd(locale).format(d),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: can ? () => onDay(d) : null,
                        child: SizedBox(
                          height: 46,
                          child: Center(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: on ? strong : null,
                                border: today && !on
                                    ? Border.all(color: p.ink, width: 1.4)
                                    : null,
                              ),
                              child: Text(
                                '${i + 1}',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: on || today
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: on
                                      ? inkOn(strong)
                                      : can
                                          ? p.ink
                                          : p.muted.withValues(alpha: .45),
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
}
