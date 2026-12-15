import 'package:flutter/material.dart';
import 'package:mira/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

import '../../../mood/data/detailed_mood_repository.dart';
import '../../../mood/data/mood_models.dart';
import '../../../mood/presentation/mood_tone.dart';
import '../../../mood/presentation/mood_weather.dart';
import 'today_widgets.dart';

/// One tap records how today feels; the last seven days sit underneath.
class MoodTodayCard extends StatefulWidget {
  const MoodTodayCard({
    super.key,
    required this.onOpenDetails,
    required this.onOpenAnalysis,
    this.weather,
    this.inset = EdgeInsets.zero,
  });

  /// The weather of a day that has no mood yet.
  static const calm = 3.0;

  /// Is told the weather of today's mood.
  final ValueNotifier<double>? weather;

  /// What the page needs of the scene for itself.
  final EdgeInsets inset;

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

  /// Where the finger is while the strip is moved.
  double? _live;
  double? get _tone => _live ?? _entry?.value;
  double get _level => switch (_tone) {
        final tone? => MoodTone.weather(tone),
        null => MoodTodayCard.calm,
      };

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
    widget.weather?.value = _level;
  }

  void _slide(double tone) {
    setState(() => _live = tone);
    widget.weather?.value = _level;
  }

  Future<void> _pick(double tone) async {
    final old = _entry;
    _live = null;
    if (old != null && (old.value - tone).abs() < .005) {
      setState(() {});
      return;
    }
    final mood = MoodTone.level(tone);
    final entry = MoodEntry(
      id: old?.id ?? const Uuid().v4(),
      timestamp: DateTime.now(),
      mood: mood,
      tone: tone,
      // Emotions belong to the mood they were chosen for; the note stays.
      subEmotions: old?.mood == mood ? old!.subEmotions : const [],
      reason: old?.reason ?? ReasonCategory.other,
      journalText: old?.journalText ?? '',
    );
    setState(() => _byDay = {..._byDay, _today: entry});
    widget.weather?.value = _level;
    await _repo.saveForDay(entry);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isTr = l10n.localeName.startsWith('tr');
    final today = _today;
    final tone = _tone;
    final picked = tone == null ? null : MoodTone.level(tone);

    String name(MoodLevel m) => switch (m) {
          MoodLevel.terrible => l10n.moodTerrible,
          MoodLevel.bad => l10n.moodBad,
          MoodLevel.neutral => l10n.moodNeutral,
          MoodLevel.good => l10n.moodGood,
          MoodLevel.excellent => l10n.moodExcellent,
        };

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onOpenAnalysis,
      child: MoodWeatherScene(
        level: _level,
        ground: widget.inset.bottom + 64,
        shore: false,
        clear: widget.inset.top,
        builder: (context, weather) => Padding(
          padding: widget.inset + const EdgeInsets.fromLTRB(24, 8, 14, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            picked == null
                                ? (isTr
                                    ? 'Bugün nasılsın?'
                                    : 'How are you today?')
                                : '${isTr ? 'Bugün' : 'Today'}: ${name(picked)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: sceneTitle(weather.ink),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 24,
                          color: weather.ink.withValues(alpha: .7),
                          semanticLabel: l10n.moodAnalytics,
                        ),
                      ],
                    ),
                  ),
                  if (picked != null)
                    TextButton(
                      onPressed: widget.onOpenDetails,
                      style: TextButton.styleFrom(
                        foregroundColor: weather.ink,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: Text(
                        _entry?.journalText.isNotEmpty ?? false
                            ? (isTr ? 'Notu aç' : 'Open note')
                            : (isTr ? 'Not ekle' : 'Add note'),
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                ],
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 10, bottom: 6),
                child: MoodToneBar(
                  value: tone,
                  ink: weather.ink,
                  semanticLabel: isTr ? 'Bugünkü ruh halin' : 'Today\'s mood',
                  valueLabel: (tone) => name(MoodTone.level(tone)),
                  onChanged: _slide,
                  onChangeEnd: _pick,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
