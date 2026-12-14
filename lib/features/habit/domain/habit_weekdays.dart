/// Weekdays of a habit are stored as 1..7 (Monday..Sunday), like
/// [DateTime.weekday]. Everything that writes or reads them goes through here.
library;

/// Marks a stored habit whose weekdays already use 1..7. Records without it
/// come from versions that also wrote 0..6.
const weekdayBaseKey = 'weekdayBase';
const weekdayBase = 1;

const everyWeekday = [1, 2, 3, 4, 5, 6, 7];

/// Whether a weekly habit with the given [weekdays] is due on [date].
/// Without a selection it is due every day.
bool isDueOnWeekday(List<int>? weekdays, DateTime date) =>
    weekdays == null || weekdays.isEmpty || weekdays.contains(date.weekday);

/// Whether [json] holds weekdays that still need [weekdaysFromStored].
bool hasLegacyWeekdays(Map<String, dynamic> json) =>
    json['selectedWeekdays'] is List && json[weekdayBaseKey] != weekdayBase;

/// Reads the weekdays of a stored personal or room habit as 1..7, converting
/// records from before [weekdayBaseKey] existed.
List<int>? weekdaysFromStored(Map<String, dynamic> json) {
  final raw = json['selectedWeekdays'];
  if (raw is! List) return null;
  final days = raw.whereType<num>().map((e) => e.toInt()).toSet();
  final Iterable<int> converted;
  if (!hasLegacyWeekdays(json)) {
    converted = days;
  } else if (_startsAtZero(json, days)) {
    converted = days.map((d) => d + 1);
  } else if (_scheduledWeekdays(json).isNotEmpty) {
    // A 0 is left over from opening the habit in the other editor; the dates
    // were generated without it.
    converted = days;
  } else {
    // Older versions added "today" as 0..6 to every list. In a 1..7 list only
    // the 0 is recognisable: Monday.
    converted = days.map((d) => d == 0 ? DateTime.monday : d);
  }
  return converted.where((d) => d >= 1 && d <= 7).toSet().toList()..sort();
}

/// Tells the two old forms apart by what each screen stored next to the days.
bool _startsAtZero(Map<String, dynamic> json, Set<int> days) {
  if (days.contains(7)) return false;

  // Only 1..7 screens generated dates. One edit path kept the old 0..6 days
  // next to new dates, so the dates decide.
  final scheduled = _scheduledWeekdays(json);
  if (scheduled.isNotEmpty) {
    return !days.containsAll(scheduled) &&
        days.map((d) => d + 1).toSet().containsAll(scheduled);
  }

  final type = json['frequencyType']?.toString() ?? '';
  if (type.startsWith('FrequencyType.')) return false; // the full editors
  if (type == 'weekly') return true; // the creation wizards

  if (type == 'specificWeekdays') {
    final frequency = json['frequency'];
    // Vision habits have no frequency. 'daily' with chosen days was only
    // written by the first AI version, which used 1..7.
    if (frequency == null || frequency == 'daily') return false;

    // AI and onboarding habits switched from 1..7 to 0..6 in an update and
    // look the same otherwise, so the creation date decides.
    final created = DateTime.tryParse(json['startDate']?.toString() ?? '');
    final fromOnboarding =
        RegExp(r'^\d{13}_\d+$').hasMatch(json['id']?.toString() ?? '');
    final switchedOn =
        fromOnboarding ? DateTime(2026, 10, 1) : DateTime(2026, 1, 21);
    return created == null || !created.isBefore(switchedOn);
  }
  return days.contains(0);
}

Set<int> _scheduledWeekdays(Map<String, dynamic> json) {
  final dates = json['scheduledDates'];
  if (dates is! List) return const {};
  return dates
      .map((d) => DateTime.tryParse(d.toString())?.weekday)
      .whereType<int>()
      .toSet();
}
