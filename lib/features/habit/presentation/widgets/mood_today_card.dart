import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:mira/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

import '../../../mood/data/detailed_mood_repository.dart';
import '../../../mood/data/mood_models.dart';
import '../../../mood/presentation/mood_face.dart';

/// One tap records how today feels; the last seven days sit underneath.
class MoodTodayCard extends StatefulWidget {
  const MoodTodayCard({
    super.key,
    required this.onOpenDetails,
    required this.onOpenAnalysis,
  });

  /// Opens the full mood screen, where a note and emotions can be added.
  final VoidCallback onOpenDetails;

  /// A tap anywhere but on a face shows how the mood went over time.
  final VoidCallback onOpenAnalysis;

  @override
  State<MoodTodayCard> createState() => _MoodTodayCardState();
}

class _MoodTodayCardState extends State<MoodTodayCard> {
  final _repo = DetailedMoodRepository();
  Map<DateTime, MoodEntry> _byDay = const {};

  DateTime get _today => DateUtils.dateOnly(DateTime.now());
  MoodEntry? get _entry => _byDay[_today];

  @override
  void initState() {
    super.initState();
    DetailedMoodRepository.changes.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    DetailedMoodRepository.changes.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final entries = await _repo.getAllMoodEntries();
    if (!mounted) return;
    setState(() {
      _byDay = {
        // Oldest first, so the newest entry of a day wins.
        for (final e in entries.reversed) DateUtils.dateOnly(e.timestamp): e,
      };
    });
  }

  Future<void> _pick(MoodLevel mood) async {
    final old = _entry;
    if (old?.mood == mood) {
      widget.onOpenAnalysis();
      return;
    }
    HapticFeedback.selectionClick();
    final entry = MoodEntry(
      id: old?.id ?? const Uuid().v4(),
      timestamp: DateTime.now(),
      mood: mood,
      // Emotions belong to the mood they were chosen for; the note stays.
      subEmotions: const [],
      reason: old?.reason ?? ReasonCategory.other,
      journalText: old?.journalText ?? '',
    );
    setState(() => _byDay = {..._byDay, _today: entry});
    await _repo.saveForDay(entry);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isTr = l10n.localeName.startsWith('tr');
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final today = _today;
    final picked = _entry?.mood;
    final still = MediaQuery.disableAnimationsOf(context);

    String name(MoodLevel m) => switch (m) {
          MoodLevel.terrible => l10n.moodTerrible,
          MoodLevel.bad => l10n.moodBad,
          MoodLevel.neutral => l10n.moodNeutral,
          MoodLevel.good => l10n.moodGood,
          MoodLevel.excellent => l10n.moodExcellent,
        };

    return Material(
      color: cs.surface,
      child: InkWell(
        onTap: widget.onOpenAnalysis,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      picked == null
                          ? (isTr ? 'Bugün nasılsın?' : 'How are you today?')
                          : '${isTr ? 'Bugün' : 'Today'}: ${name(picked)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: -.3,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 24,
                    color: cs.onSurfaceVariant,
                    semanticLabel: l10n.moodAnalytics,
                  ),
                ],
              ),
              Expanded(
                child: Row(
                  children: [
                    for (final mood in MoodLevel.values)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: mood == picked,
                          label: name(mood),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _pick(mood),
                            child: Center(
                              child: AnimatedScale(
                                scale: picked == null
                                    ? 1
                                    : mood == picked
                                        ? 1.14
                                        : .8,
                                duration:
                                    Duration(milliseconds: still ? 0 : 320),
                                curve: Curves.easeOutBack,
                                child: AnimatedOpacity(
                                  opacity: picked == null || mood == picked
                                      ? 1
                                      : .45,
                                  duration: const Duration(milliseconds: 200),
                                  child: MoodFace(mood, size: 46),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Row(
                children: [
                  for (var i = 6; i >= 0; i--)
                    _Day(
                      date: DateTime(today.year, today.month, today.day - i),
                      mood: _byDay[
                              DateTime(today.year, today.month, today.day - i)]
                          ?.mood,
                    ),
                  const Spacer(),
                  TextButton(
                    onPressed: widget.onOpenDetails,
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      textStyle: theme.textTheme.labelLarge
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    child: Text(_entry?.journalText.isNotEmpty ?? false
                        ? (isTr ? 'Notu aç' : 'Open note')
                        : (isTr ? 'Not ekle' : 'Add note')),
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

class _Day extends StatelessWidget {
  const _Day({required this.date, required this.mood});
  final DateTime date;
  final MoodLevel? mood;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();
    return Padding(
      padding: const EdgeInsets.only(right: 9),
      child: Column(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: mood?.faceColor ?? cs.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            DateFormat.E(locale).format(date).characters.first,
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontSize: 10.5,
              height: 1.1,
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
