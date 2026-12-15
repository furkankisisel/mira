import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../../design_system/nature/nature.dart';
import '../../../../design_system/nature/nature_form.dart';
import '../../../../design_system/nature/nature_sheet.dart';
import '../../../../design_system/theme/theme_variations.dart';

/// Formats a week start date into localized text like "Ekim • 1. Hafta" or "October • Week 1".
String formatWeekTitle(DateTime weekStart, {String? locale}) {
  final loc = locale ?? 'tr';
  final monday = weekStart.subtract(Duration(days: weekStart.weekday - 1));
  final normalizedMonday = DateTime(monday.year, monday.month, monday.day);
  final thursday = normalizedMonday.add(const Duration(days: 3));
  final month = DateTime(thursday.year, thursday.month, 1);
  final firstDay = DateTime(month.year, month.month, 1);
  DateTime currentMonday = DateTime(
    firstDay.year,
    firstDay.month,
    firstDay.day,
  ).subtract(Duration(days: firstDay.weekday - 1));

  int weekNum = 1;
  while (true) {
    if (currentMonday.year == normalizedMonday.year &&
        currentMonday.month == normalizedMonday.month &&
        currentMonday.day == normalizedMonday.day) {
      break;
    }
    currentMonday = currentMonday.add(const Duration(days: 7));
    weekNum++;
    if (weekNum > 6) break;
  }

  final isTr = loc.startsWith('tr');
  final monthName = DateFormat.MMMM(loc).format(month);
  return isTr ? '$monthName • $weekNum. Hafta' : '$monthName • Week $weekNum';
}

Future<DateTime?> showWeekPickerSheet({
  required BuildContext context,
  required DateTime initialWeekStart,
  ThemeVariant? variant,
}) {
  final locale = Localizations.localeOf(context).toString();
  final isTr = locale.startsWith('tr');
  DateTime mondayOf(DateTime day) =>
      DateTime(day.year, day.month, day.day - day.weekday + 1);
  final chosen = mondayOf(initialWeekStart);
  final now = mondayOf(DateTime.now());
  // A week belongs to the month its Thursday is in.
  final thursday = DateTime(chosen.year, chosen.month, chosen.day + 3);
  var month = DateTime(thursday.year, thursday.month);

  String range(DateTime start) {
    final end = DateTime(start.year, start.month, start.day + 6);
    final long = DateFormat.MMMM(locale), short = DateFormat.MMM(locale);
    return start.month == end.month
        ? '${start.day} - ${end.day} ${long.format(start)}'
        : '${start.day} ${short.format(start)} - ${end.day} ${short.format(end)}';
  }

  return showNatureSheet<DateTime>(
    context,
    title: isTr ? 'Hafta seç' : 'Choose a week',
    trailing: Builder(
      builder: (context) => ChoicePill(
        label: isTr ? 'Bu hafta' : 'This week',
        color: NaturePalette(context).accent,
        onTap: () => Navigator.pop(context, now),
      ),
    ),
    builder: (context, setState) {
      final p = NaturePalette(context);
      final first = mondayOf(month);
      final last = DateTime(month.year, month.month + 1, 0);
      final weeks = [
        for (var i = 0;
            !DateTime(first.year, first.month, first.day + i * 7).isAfter(last);
            i++)
          DateTime(first.year, first.month, first.day + i * 7),
      ];
      void move(int by) => setState(() {
            HapticFeedback.selectionClick();
            month = DateTime(month.year, month.month + by);
          });
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(DateFormat.yMMMM(locale).format(month),
                    style: FormText.heading(p)),
              ),
              IconButton(
                tooltip: isTr ? 'Önceki ay' : 'Previous month',
                onPressed: () => move(-1),
                icon: Icon(Icons.chevron_left_rounded, size: 28, color: p.ink),
              ),
              IconButton(
                tooltip: isTr ? 'Sonraki ay' : 'Next month',
                onPressed: () => move(1),
                icon: Icon(Icons.chevron_right_rounded, size: 28, color: p.ink),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ChoiceList<DateTime>(
            color: p.accent,
            selected: chosen,
            onSelected: (week) => Navigator.pop(context, week),
            choices: [
              for (final (i, week) in weeks.indexed)
                FormChoice(
                  week,
                  range(week),
                  detail: week == now
                      ? (isTr ? 'Bu hafta' : 'This week')
                      : (isTr ? '${i + 1}. hafta' : 'Week ${i + 1}'),
                ),
            ],
          ),
        ],
      );
    },
  );
}
