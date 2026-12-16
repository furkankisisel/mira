import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../ui/premium_gate.dart';
import '../../../../design_system/nature/nature.dart';
import '../../../../design_system/nature/nature_form.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers/premium_provider.dart';
import '../../../rhythm/domain/live_rhythm_repository.dart';
import '../../../rhythm/domain/live_rhythm_model.dart';
import '../../domain/habit_model.dart';

List<String> weekdayNames(AppLocalizations l10n) => [
      l10n.mondayShort,
      l10n.tuesdayShort,
      l10n.wednesdayShort,
      l10n.thursdayShort,
      l10n.fridayShort,
      l10n.saturdayShort,
      l10n.sundayShort,
    ];

String rhythmWindowName(AppLocalizations l10n, RhythmWindow window) =>
    switch (window) {
      RhythmWindow.focus => l10n.rhythmWindowFocus,
      RhythmWindow.energy => l10n.rhythmWindowEnergy,
      RhythmWindow.light => l10n.rhythmWindowLight,
      RhythmWindow.reflection => l10n.rhythmWindowReflection,
    };

/// "Haftalık: Pzt, Çar".
String frequencyFact(AppLocalizations l10n, String frequency,
    Set<int> weeklyDays, Set<int> monthDays, int periodicDays) {
  final names = weekdayNames(l10n);
  String days(String name, Iterable<String> days) =>
      days.isEmpty ? name : '$name: ${days.join(', ')}';
  return switch (frequency) {
    'weekly' => days(l10n.weekly,
        (weeklyDays.toList()..sort()).map((day) => names[day - 1])),
    'monthly' =>
      days(l10n.monthly, (monthDays.toList()..sort()).map((day) => '$day')),
    'periodic' => l10n.everyXDays(periodicDays),
    _ => l10n.daily,
  };
}

/// How often; the days are asked for inside the chosen answer. Changes the
/// two sets itself.
class FrequencyChoice extends StatelessWidget {
  const FrequencyChoice({
    super.key,
    required this.frequency,
    required this.weeklyDays,
    required this.monthDays,
    required this.periodicDays,
    required this.color,
    required this.onFrequency,
    required this.onPeriodicDays,
    required this.onDays,
  });
  final String frequency;
  final Set<int> weeklyDays;
  final Set<int> monthDays;
  final int periodicDays;
  final Color color;
  final ValueChanged<String> onFrequency;
  final ValueChanged<int> onPeriodicDays;
  final VoidCallback onDays;

  void _toggle(Set<int> days, int day) {
    if (!days.remove(day)) days.add(day);
    onDays();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ChoiceList<String>(
      color: color,
      selected: frequency,
      onSelected: onFrequency,
      choices: [
        FormChoice('daily', l10n.daily,
            detail: l10n.dailyDesc, leading: RhythmGlyph.daily(color: color)),
        FormChoice('weekly', l10n.weekly,
            detail: l10n.weeklyDesc, leading: RhythmGlyph.weekly(color: color)),
        FormChoice('monthly', l10n.monthly,
            detail: l10n.monthlyDesc,
            leading: RhythmGlyph.monthly(color: color)),
        FormChoice('periodic', l10n.periodic,
            detail: l10n.periodicDesc,
            leading: RhythmGlyph.periodic(color: color)),
      ],
      more: (value) => switch (value) {
        'weekly' => WeekdayPicker(
            names: weekdayNames(l10n),
            selected: weeklyDays,
            color: color,
            onToggle: (day) => _toggle(weeklyDays, day),
          ),
        'monthly' => MonthDayPicker(
            selected: monthDays,
            color: color,
            onToggle: (day) => _toggle(monthDays, day),
          ),
        'periodic' => NumberStepper(
            value: periodicDays,
            label: l10n.everyXDays(periodicDays),
            min: 2,
            max: 30,
            onChanged: onPeriodicDays,
          ),
        _ => null,
      },
    );
  }
}

/// The part of the day that suits the habit, for premium.
class RhythmWindowChoice extends StatelessWidget {
  const RhythmWindowChoice({
    super.key,
    required this.selected,
    required this.color,
    required this.onSelected,
  });
  final RhythmWindow? selected;
  final Color color;
  final ValueChanged<RhythmWindow?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isPremium = context.read<PremiumProvider>().isPremium;
    return FormSection(
      title: l10n.rhythmWindowStepTitle,
      detail: LiveRhythmRepository.instance.hasProfile
          ? l10n.rhythmWindowStepSubtitle
          : l10n.rhythmWindowNoProfileHint,
      trailing: isPremium
          ? null
          : Icon(Icons.lock_outline_rounded,
              size: 20, color: NaturePalette(context).muted),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final window in RhythmWindow.values)
            ChoicePill(
              label: rhythmWindowName(l10n, window),
              color: color,
              selected: isPremium && selected == window,
              onTap: () async {
                if (!isPremium) {
                  await requirePremium(context, source: 'habit');
                  return;
                }
                onSelected(selected == window ? null : window);
              },
            ),
        ],
      ),
    );
  }
}

/// Name and description, with a few names to start from.
class HabitNameFields extends StatelessWidget {
  const HabitNameFields({
    super.key,
    required this.name,
    required this.description,
    required this.color,
    required this.onChanged,
    required this.onIdea,
    required this.onSubmitted,
  });
  final TextEditingController name;
  final TextEditingController description;
  final Color color;
  final VoidCallback onChanged;

  /// Called with the emoji of the idea that was taken over.
  final ValueChanged<String> onIdea;
  final VoidCallback onSubmitted;

  static const _tr = [
    ('📚', 'Kitap oku'),
    ('💧', 'Su iç'),
    ('🏃', 'Yürüyüş yap'),
    ('🧘', 'Meditasyon'),
    ('💤', 'Erken uyu'),
    ('🎵', 'Müzik çal'),
  ];
  static const _en = [
    ('📚', 'Read a book'),
    ('💧', 'Drink water'),
    ('🏃', 'Take a walk'),
    ('🧘', 'Meditate'),
    ('💤', 'Sleep early'),
    ('🎵', 'Play music'),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isTr = l10n.localeName.startsWith('tr');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LineField(
          controller: name,
          hint: l10n.habitNameHint,
          color: color,
          large: true,
          textInputAction: TextInputAction.next,
          onChanged: (_) => onChanged(),
          onSubmitted: (_) => onSubmitted(),
        ),
        const SizedBox(height: 10),
        LineField(
          controller: description,
          hint: l10n.descriptionHintOptional,
          color: color,
          maxLines: 3,
        ),
        FormSection(
          title: isTr ? 'Birkaç fikir' : 'A few ideas',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (emoji, title) in isTr ? _tr : _en)
                ChoicePill(
                  emoji: emoji,
                  label: title,
                  color: color,
                  selected: name.text.trim() == title,
                  onTap: () {
                    name.text = title;
                    onIdea(emoji);
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The frequency of the habit wizards that [habit] has, or null when its days
/// are of a kind the wizards cannot show (days of the year, a list of dates).
String? wizardFrequencyOf(Habit habit) {
  if (habit.scheduledDates?.isNotEmpty ?? false) return null;
  return switch (habit.frequencyType) {
    null || 'daily' || 'FrequencyType.daily' => 'daily',
    'weekly' || 'specificWeekdays' || 'FrequencyType.specificWeekdays' =>
      'weekly',
    'monthly' || 'specificMonthDays' || 'FrequencyType.specificMonthDays' =>
      'monthly',
    'periodic' || 'FrequencyType.periodic' => 'periodic',
    _ => null,
  };
}

/// Whether [habit] is changed with the wizard it was made with. Habits of a
/// room or of a goal have their own screens.
bool wizardCanEdit(Habit habit) =>
    !habit.isRoomHabit &&
    habit.linkedVisionId == null &&
    wizardFrequencyOf(habit) != null;

/// The day in a stored `YYYY-MM-DD` text.
DateTime? habitDay(String? text) =>
    text == null || text.isEmpty ? null : DateTime.tryParse(text);
