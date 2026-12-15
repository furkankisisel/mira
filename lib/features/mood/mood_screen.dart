import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../design_system/nature/nature.dart';
import '../../design_system/nature/nature_form.dart';
import '../../design_system/nature/nature_page.dart';
import '../../l10n/app_localizations.dart';
import '../onboarding/presentation/onboarding_story_widgets.dart';
import 'data/detailed_mood_repository.dart';
import 'data/mood_models.dart';
import 'presentation/mood_analytics_screen.dart';
import 'presentation/mood_labels.dart';
import 'presentation/mood_tone.dart';
import 'presentation/mood_weather.dart';

/// Asks how the day feels. The sky is the answer: it rains on a bad day and
/// the sun rises with the mood.
class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key, this.entry});

  /// An earlier entry to change; without one this is about today.
  final MoodEntry? entry;

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  final _repo = DetailedMoodRepository();
  final _note = TextEditingController();
  bool _loading = true;
  bool _allEmotions = false;

  /// Where the strip stands; null until it was touched.
  double? _tone;

  /// The finger was lifted once: the rest of the questions may come.
  bool _settled = false;
  MoodLevel? get _mood => switch (_tone) {
        final tone? => MoodTone.level(tone),
        null => null,
      };
  Set<SubEmotion> _emotions = {};
  ReasonCategory? _reason;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var entry = widget.entry;
    if (entry == null) {
      final today = await _repo.getMoodEntriesForDate(DateTime.now());
      if (today.isNotEmpty) entry = today.first;
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (entry == null) return;
      _tone = entry.value;
      _settled = true;
      _emotions = entry.subEmotions.toSet();
      _reason = entry.reason == ReasonCategory.other ? null : entry.reason;
      _note.text = entry.journalText;
    });
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _slide(double tone) => setState(() {
        _tone = tone;
        // What does not belong to the new mood is dropped.
        _emotions =
            _emotions.intersection(_fitting(MoodTone.level(tone)).toSet());
      });

  void _release(double tone) {
    _slide(tone);
    setState(() => _settled = true);
  }

  Future<void> _save() async {
    final tone = _tone;
    if (tone == null) return;
    HapticFeedback.mediumImpact();
    final old = widget.entry;
    final entry = MoodEntry(
      id: old?.id ?? const Uuid().v4(),
      timestamp: old?.timestamp ?? DateTime.now(),
      mood: MoodTone.level(tone),
      tone: tone,
      subEmotions: _emotions.toList(),
      reason: _reason ?? ReasonCategory.other,
      journalText: _note.text.trim(),
    );
    await (old == null
        ? _repo.saveForDay(entry)
        : _repo.updateMoodEntry(entry));
    if (mounted) Navigator.of(context).pop();
  }

  static List<SubEmotion> _fitting(MoodLevel mood) => switch (mood) {
        MoodLevel.terrible || MoodLevel.bad => const [
            SubEmotion.sad,
            SubEmotion.stressed,
            SubEmotion.anxious,
            SubEmotion.angry,
            SubEmotion.exhausted,
            SubEmotion.lonely,
            SubEmotion.hurt,
            SubEmotion.overwhelmed,
            SubEmotion.helpless,
            SubEmotion.hopeless,
            SubEmotion.drained,
            SubEmotion.demoralized,
            SubEmotion.regretful,
            SubEmotion.insecure,
            SubEmotion.guilty,
          ],
        MoodLevel.neutral => const [
            SubEmotion.calm,
            SubEmotion.tired,
            SubEmotion.ordinary,
            SubEmotion.bored,
            SubEmotion.indecisive,
            SubEmotion.distracted,
            SubEmotion.empty,
            SubEmotion.numb,
            SubEmotion.confused,
          ],
        MoodLevel.good || MoodLevel.excellent => const [
            SubEmotion.happy,
            SubEmotion.peaceful,
            SubEmotion.grateful,
            SubEmotion.motivated,
            SubEmotion.hopeful,
            SubEmotion.energetic,
            SubEmotion.proud,
            SubEmotion.excited,
            SubEmotion.cheerful,
            SubEmotion.enthusiastic,
            SubEmotion.determined,
            SubEmotion.confident,
            SubEmotion.loving,
            SubEmotion.amazing,
            SubEmotion.euphoric,
            SubEmotion.blessed,
            SubEmotion.unstoppable,
          ],
      };

  static String _comfort(MoodLevel mood, bool isTr) => switch (mood) {
        MoodLevel.excellent => isTr
            ? 'Gökyüzü açık. Bu günün tadını çıkar.'
            : 'Clear skies. Enjoy this day.',
        MoodLevel.good =>
          isTr ? 'Güneş yüzünü gösteriyor.' : 'The sun is showing its face.',
        MoodLevel.neutral => isTr
            ? 'Sakin, puslu bir gün. O da olur.'
            : 'A still, hazy day. That is fine too.',
        MoodLevel.bad => isTr
            ? 'Biraz yağmur var. Kendine nazik davran.'
            : 'A little rain. Be gentle with yourself.',
        MoodLevel.terrible => isTr
            ? 'Her fırtına diner. Kendine zaman ver.'
            : 'Every storm passes. Give yourself time.',
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isTr = l10n.localeName.startsWith('tr');
    final mood = _mood;
    return Scaffold(
      body: _loading
          ? const SizedBox.shrink()
          : Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final text = MediaQuery.textScalerOf(context).scale(1);
                      final small = (330 +
                              40 * text.clamp(1.0, 1.6) +
                              MediaQuery.paddingOf(context).top)
                          .clamp(0.0, box.maxHeight);
                      final weather = MoodWeather(
                          MoodTone.weather(_tone ?? .75),
                          dark: NaturePalette(context).dark,
                          seed: NaturePalette(context).seed);
                      return ScenePage(
                        sky: weather.top,
                        darkSky: weather.isDark,
                        bottom: 24,
                        children: [
                          // The sky is the whole question, and makes room for
                          // the rest once it is answered.
                          AnimatedContainer(
                            duration: growTime(context, 620),
                            curve: Curves.easeInOutCubic,
                            height: _settled ? small : box.maxHeight,
                            child: _scene(l10n, isTr),
                          ),
                          if (_settled && mood != null)
                            _questions(l10n, isTr, mood),
                        ],
                      );
                    },
                  ),
                ),
                if (_settled)
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                      child: OnboardingAction(
                          label: l10n.moodSave, onPressed: _save),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _scene(AppLocalizations l10n, bool isTr) {
    final mood = _mood;
    final locale = Localizations.localeOf(context).toString();
    final old = widget.entry;
    final title =
        mood?.label(l10n) ?? (isTr ? 'Bugün nasılsın?' : 'How are you today?');
    return MoodWeatherScene(
      level: MoodTone.weather(_tone ?? .75),
      ground: 120,
      shore: _settled,
      builder: (context, weather) => Column(
        children: [
          SceneBar(
            ink: weather.ink,
            title: Text(
              toBeginningOfSentenceCase(
                  DateFormat.MMMMEEEEd(locale)
                      .format(old?.timestamp ?? DateTime.now()),
                  locale),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: weather.ink),
            ),
            action: old != null
                ? null
                : IconButton(
                    tooltip: l10n.moodAnalytics,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                          builder: (_) => const MoodAnalyticsScreen()),
                    ),
                    icon: const Icon(Icons.calendar_month_outlined),
                  ),
          ),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: MediaQuery.sizeOf(context).width - 56,
                  child: AnimatedSwitcher(
                    duration: growTime(context, 380),
                    child: Column(
                      key: ValueKey(mood),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 38,
                              height: 1.15,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -1.3,
                              color: weather.ink,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        BalancedText(
                          center: true,
                          mood == null
                              ? (isTr
                                  ? 'Şeridi kaydır, hava sana uysun.'
                                  : 'Slide along the colours, the weather follows.')
                              : _comfort(mood, isTr),
                          style: TextStyle(
                              fontSize: 17, height: 1.4, color: weather.ink),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 34),
            child: MoodToneBar(
              value: _tone,
              ink: weather.ink,
              worst: l10n.moodTerrible,
              best: l10n.moodExcellent,
              semanticLabel: isTr ? 'Ruh hali' : 'Mood',
              valueLabel: (tone) => MoodTone.level(tone).label(l10n),
              onChanged: _slide,
              onChangeEnd: _release,
            ),
          ),
        ],
      ),
    );
  }

  Widget _questions(AppLocalizations l10n, bool isTr, MoodLevel mood) {
    final p = NaturePalette(context);
    final all = _fitting(mood);
    // What was chosen further down stays in sight.
    final emotions = _allEmotions
        ? all
        : [
            for (final (i, e) in all.indexed)
              if (i < 7 || _emotions.contains(e)) e
          ];
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: growTime(context, 700),
      curve: const Interval(.4, 1),
      builder: (context, shown, child) => Opacity(opacity: shown, child: child),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FormSection(
              first: true,
              title: isTr ? 'Hangi duygular var?' : 'Which feelings are there?',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final emotion in emotions)
                    ChoicePill(
                      label: emotion.label(l10n),
                      color: MoodTone.color(_tone ?? .5),
                      selected: _emotions.contains(emotion),
                      onTap: () => setState(() => _emotions.contains(emotion)
                          ? _emotions.remove(emotion)
                          : _emotions.add(emotion)),
                    ),
                  if (emotions.length < all.length)
                    TextButton(
                      onPressed: () => setState(() => _allEmotions = true),
                      style:
                          TextButton.styleFrom(minimumSize: const Size(48, 46)),
                      child: Text(
                        isTr ? 'Daha fazla' : 'More',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: p.text(p.accent)),
                      ),
                    ),
                ],
              ),
            ),
            FormSection(
              title: isTr ? 'Seni ne etkiledi?' : 'What affected you?',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final reason in ReasonCategory.values)
                    if (reason != ReasonCategory.other)
                      ChoicePill(
                        label: reason.label(l10n),
                        color: MoodTone.color(_tone ?? .5),
                        selected: _reason == reason,
                        onTap: () => setState(
                            () => _reason = _reason == reason ? null : reason),
                      ),
                ],
              ),
            ),
            FormSection(
              title: isTr ? 'Aklında kalsın' : 'Worth remembering',
              child: LineField(
                controller: _note,
                hint: isTr ? 'Bugünden bir cümle' : 'A sentence about today',
                color: p.accent,
                maxLines: 6,
                keyboardType: TextInputType.multiline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
