import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../design_system/nature/nature.dart';
import '../../../design_system/nature/nature_form.dart';
import '../../../design_system/nature/nature_page.dart';
import '../../../design_system/nature/nature_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/presentation/onboarding_story_widgets.dart';
import '../data/detailed_mood_repository.dart';
import '../data/mood_models.dart';
import '../mood_screen.dart';
import 'mood_tone.dart';
import 'mood_labels.dart';
import 'mood_weather.dart';

/// The weather of a month: how the sky was on the whole, how every day felt,
/// and what was behind it.
class MoodAnalyticsScreen extends StatefulWidget {
  const MoodAnalyticsScreen({super.key});

  @override
  State<MoodAnalyticsScreen> createState() => _MoodAnalyticsScreenState();
}

class _MoodAnalyticsScreenState extends State<MoodAnalyticsScreen> {
  final _repo = DetailedMoodRepository();
  List<MoodEntry> _all = const [];
  bool _loading = true;
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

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
    final all = await _repo.getAllMoodEntries();
    if (!mounted) return;
    setState(() {
      _all = [...all]..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      _loading = false;
    });
  }

  void _move(int months) {
    HapticFeedback.selectionClick();
    setState(() => _month = DateTime(_month.year, _month.month + months));
  }

  void _write([MoodEntry? entry]) => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => MoodScreen(entry: entry)),
      );

  Future<void> _delete(MoodEntry entry) async {
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final sure = await confirmNature(
      context,
      title: isTr ? 'Bu kayıt silinsin mi?' : 'Delete this entry?',
      detail: _date(entry.timestamp),
      action: AppLocalizations.of(context).delete,
    );
    if (sure) await _repo.deleteMoodEntry(entry.id);
  }

  String _date(DateTime day) {
    final locale = Localizations.localeOf(context).toString();
    return toBeginningOfSentenceCase(
        DateFormat.MMMMEEEEd(locale).format(day), locale);
  }

  void _open(MoodEntry entry) {
    final l10n = AppLocalizations.of(context);
    final isToday = DateUtils.isSameDay(entry.timestamp, DateTime.now());
    showNatureSheet<void>(
      context,
      title: entry.mood.label(l10n),
      detail: _date(entry.timestamp),
      trailing: MoodSwatch(entry.value, size: 52),
      builder: (context, _) {
        final p = NaturePalette(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (entry.journalText.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(entry.journalText,
                    style: TextStyle(fontSize: 18, height: 1.45, color: p.ink)),
              ),
            if (_about(entry, l10n) case final about when about.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(about,
                    style: FormText.detail(p).copyWith(fontSize: 16)),
              ),
            SheetAction(
              icon: Icons.edit_outlined,
              label: l10n.edit,
              onTap: () => _write(isToday ? null : entry),
            ),
            SheetAction(
              icon: Icons.delete_outline_rounded,
              label: l10n.delete,
              color: p.text(p.clay),
              onTap: () => _delete(entry),
            ),
          ],
        );
      },
    );
  }

  static String _about(MoodEntry entry, AppLocalizations l10n) => [
        for (final e in entry.subEmotions) e.label(l10n),
        if (entry.reason != ReasonCategory.other) entry.reason.label(l10n),
      ].join(', ');

  static String _verdict(double level, bool isTr) => switch (level) {
        >= 3.4 => isTr ? 'Güneşli bir ay' : 'A sunny month',
        >= 2.4 => isTr ? 'Çoğunlukla güneşli' : 'Mostly sunny',
        >= 1.7 => isTr ? 'Sakin ve bulutlu' : 'Still and cloudy',
        >= .9 => isTr ? 'Yağmurlu günler' : 'Rainy days',
        _ => isTr ? 'Fırtınalı bir ay' : 'A stormy month',
      };

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold();
    final l10n = AppLocalizations.of(context);
    final isTr = l10n.localeName.startsWith('tr');
    final p = NaturePalette(context);
    final locale = Localizations.localeOf(context).toString();
    final entries = [
      for (final e in _all)
        if (DateUtils.isSameMonth(e.timestamp, _month)) e
    ];
    final counts = [
      for (final m in MoodLevel.values) entries.where((e) => e.mood == m).length
    ];
    final level = entries.isEmpty
        ? 2.6
        : entries.fold<int>(0, (sum, e) => sum + e.mood.index) / entries.length;
    final days = {for (final e in entries) e.timestamp.day}.length;
    final most = MoodLevel.values[counts.lastIndexOf(counts.reduce(math.max))];
    final now = DateTime.now();
    final isNow = DateUtils.isSameMonth(_month, now);
    final hasToday = _all.any((e) => DateUtils.isSameDay(e.timestamp, now));

    final emotions = <SubEmotion, int>{};
    final reasons = <ReasonCategory, List<MoodLevel>>{};
    for (final e in entries) {
      for (final s in e.subEmotions) {
        emotions[s] = (emotions[s] ?? 0) + 1;
      }
      if (e.reason != ReasonCategory.other) {
        (reasons[e.reason] ??= []).add(e.mood);
      }
    }
    final topEmotions = emotions.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topReasons = reasons.entries.toList()
      ..sort((a, b) => b.value.length.compareTo(a.value.length));

    final weather = MoodWeather(level, dark: p.dark, seed: p.seed);
    return Scaffold(
      body: ScenePage(
        sky: weather.top,
        darkSky: weather.isDark,
        children: [
          MoodWeatherScene(
            level: level,
            builder: (context, weather) => Column(
              children: [
                SceneBar(
                  ink: weather.ink,
                  title: PeriodBar(
                    color: weather.ink,
                    label: toBeginningOfSentenceCase(
                        DateFormat.yMMMM(locale).format(_month), locale),
                    onMove: _move,
                    onPick: () =>
                        setState(() => _month = DateTime(now.year, now.month)),
                  ),
                  action: IconButton(
                    tooltip: isTr ? 'Bugünü yaz' : 'Write about today',
                    onPressed: _write,
                    icon: Icon(
                        hasToday ? Icons.edit_outlined : Icons.add_rounded),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 42, 28, 138),
                  child: Column(
                    children: [
                      Text(
                        entries.isEmpty
                            ? (isTr ? 'Henüz kayıt yok' : 'Nothing here yet')
                            : _verdict(level, isTr),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 34,
                          height: 1.15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -1.2,
                          color: weather.ink,
                        ),
                      ),
                      const SizedBox(height: 8),
                      BalancedText(
                        center: true,
                        entries.isEmpty
                            ? (isTr
                                ? 'Günlerini yazdıkça ayın havası burada belirir.'
                                : 'Write down your days and the weather of the month appears.')
                            : isTr
                                ? '$days gün yazdın, en çok “${most.label(l10n)}” dedin.'
                                : 'You wrote on $days days, most often “${most.label(l10n)}”.',
                        style: TextStyle(
                            fontSize: 17, height: 1.4, color: weather.ink),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _MoodCalendar(
                  month: _month,
                  // Newest first, so the newest of a day comes last and wins.
                  entries: {
                    for (final e in entries.reversed) e.timestamp.day: e
                  },
                  onEntry: _open,
                  onToday: _write,
                ),
                if (entries.isEmpty && isNow)
                  Padding(
                    padding: const EdgeInsets.only(top: 28),
                    child: OnboardingAction(
                      label: isTr ? 'Bugünü yaz' : 'Write about today',
                      onPressed: _write,
                    ),
                  ),
                if (entries.isNotEmpty) ...[
                  FormSection(
                    title: isTr ? 'Ayın bahçesi' : 'The garden of the month',
                    child: _MoodGarden(
                        key: ValueKey(_month), counts: counts, l10n: l10n),
                  ),
                  if (topEmotions.isNotEmpty)
                    FormSection(
                      title:
                          isTr ? 'En çok hissettiklerin' : 'What you felt most',
                      child: _Words(emotions: topEmotions, l10n: l10n),
                    ),
                  if (topReasons.isNotEmpty)
                    FormSection(
                      title: isTr ? 'Seni etkileyenler' : 'What affected you',
                      child: Column(
                        children: [
                          for (final (i, r) in topReasons.take(4).indexed) ...[
                            if (i > 0)
                              Divider(height: 1, thickness: 1, color: p.line),
                            _reason(p, l10n, isTr, r.key, r.value),
                          ],
                        ],
                      ),
                    ),
                  FormSection(
                    title: isTr ? 'Günlerin' : 'Your days',
                    child: Material(
                      color: p.card,
                      borderRadius: BorderRadius.circular(22),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (final (i, entry) in entries.indexed) ...[
                            if (i > 0)
                              Divider(
                                  height: 1,
                                  thickness: 1,
                                  indent: 74,
                                  endIndent: 16,
                                  color: p.line),
                            _day(p, l10n, entry),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _reason(NaturePalette p, AppLocalizations l10n, bool isTr,
      ReasonCategory reason, List<MoodLevel> moods) {
    final average = MoodLevel.values[
        (moods.fold<int>(0, (sum, m) => sum + m.index) / moods.length).round()];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reason.label(l10n), style: FormText.option(p)),
                const SizedBox(height: 2),
                Text(
                  isTr
                      ? '${moods.length} gün, ortalama “${average.label(l10n)}”'
                      : '${moods.length} ${moods.length == 1 ? 'day' : 'days'}, on average “${average.label(l10n)}”',
                  style: FormText.detail(p),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ExcludeSemantics(child: MoodSwatch(MoodTone.of(average), size: 38)),
        ],
      ),
    );
  }

  Widget _day(NaturePalette p, AppLocalizations l10n, MoodEntry entry) {
    final about = _about(entry, l10n);
    return InkWell(
      onTap: () => _open(entry),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Row(
          children: [
            MoodSwatch(entry.value, size: 42),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_date(entry.timestamp), style: FormText.option(p)),
                  const SizedBox(height: 2),
                  Text(
                    entry.journalText.isNotEmpty
                        ? entry.journalText
                        : about.isNotEmpty
                            ? about
                            : entry.mood.label(l10n),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: FormText.detail(p),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Every day of the month with the face it had.
class _MoodCalendar extends StatelessWidget {
  const _MoodCalendar({
    required this.month,
    required this.entries,
    required this.onEntry,
    required this.onToday,
  });
  final DateTime month;
  final Map<int, MoodEntry> entries;
  final ValueChanged<MoodEntry> onEntry;
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final material = MaterialLocalizations.of(context);
    final first = material.firstDayOfWeekIndex;
    final before = DateUtils.firstDayOffset(month.year, month.month, material);
    final count = DateUtils.getDaysInMonth(month.year, month.month);
    final today = DateUtils.dateOnly(DateTime.now());

    Widget day(int number) {
      final date = DateTime(month.year, month.month, number);
      final entry = entries[number];
      final isToday = date == today;
      return Semantics(
        button: entry != null || isToday,
        label: '${DateFormat.MMMMd(locale).format(date)}'
            '${entry == null ? '' : ', ${entry.mood.label(l10n)}'}',
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: entry != null
              ? () => onEntry(entry)
              : isToday
                  ? onToday
                  : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Column(
              children: [
                if (entry != null)
                  MoodSwatch(entry.value, size: 36)
                else
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: date.isAfter(today)
                          ? p.ink.withValues(alpha: .04)
                          : p.empty,
                    ),
                    child: isToday
                        ? Icon(Icons.add_rounded, size: 20, color: p.ink)
                        : null,
                  ),
                const SizedBox(height: 3),
                Text(
                  '$number',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.2,
                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                    color: isToday ? p.ink : p.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Text(
                  // 7 January 2024 was a Sunday.
                  DateFormat.E(locale)
                      .format(DateTime(2024, 1, 7 + (first + i) % 7)),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(fontSize: 13, color: p.muted),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (var week = 0; week * 7 < before + count; week++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: switch (week * 7 + i - before + 1) {
                    final n when n >= 1 && n <= count => day(n),
                    _ => const SizedBox.shrink(),
                  },
                ),
            ],
          ),
      ],
    );
  }
}

/// The moods as flowers: the more days a mood had, the taller it grew.
class _MoodGarden extends StatelessWidget {
  const _MoodGarden({super.key, required this.counts, required this.l10n});
  final List<int> counts;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final max = counts.reduce(math.max);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: growTime(context, 1200),
      curve: Curves.easeOutCubic,
      builder: (context, grown, _) => Column(
        children: [
          SizedBox(
            height: 178,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final mood in MoodLevel.values)
                  Expanded(
                    child: counts[mood.index] == 0
                        ? CustomPaint(
                            size: const Size(40, 10),
                            painter: _StemPainter(0, p.leaf, p.muted))
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              MoodSwatch(MoodTone.of(mood),
                                  size: 24 + 22 * grown),
                              CustomPaint(
                                size: Size(
                                    46,
                                    (22 + 108 * counts[mood.index] / max) *
                                        grown),
                                painter: _StemPainter(grown, p.leaf, p.muted),
                              ),
                            ],
                          ),
                  ),
              ],
            ),
          ),
          Container(
            height: 3,
            decoration: BoxDecoration(
              color: Color.lerp(p.clay, p.background, .45),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final mood in MoodLevel.values)
                Expanded(
                  child: Column(
                    children: [
                      Text('${counts[mood.index]}', style: FormText.heading(p)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child:
                              Text(mood.label(l10n), style: FormText.detail(p)),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StemPainter extends CustomPainter {
  _StemPainter(this.grown, this.color, this.seed);
  final double grown;
  final Color color;
  final Color seed;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    if (grown == 0) {
      canvas.drawCircle(Offset(x, size.height - 3), 3, Paint()..color = seed);
      return;
    }
    canvas.drawLine(
        Offset(x, size.height),
        Offset(x, -2),
        Paint()
          ..color = color
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round);
    for (var y = size.height - 14, left = false;
        y > 12;
        y -= 24, left = !left) {
      drawLeaf(
          canvas, Offset(x, y), left ? math.pi + .6 : -.6, 17 * grown, color);
    }
  }

  @override
  bool shouldRepaint(_StemPainter old) =>
      old.grown != grown || old.color != color;
}

/// The feelings in words; what came up more often is written larger.
class _Words extends StatelessWidget {
  const _Words({required this.emotions, required this.l10n});
  final List<MapEntry<SubEmotion, int>> emotions;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final most = emotions.first.value;
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final e in emotions.take(9))
          Semantics(
            label: '${e.key.label(l10n)}: ${e.value}',
            excludeSemantics: true,
            child: Text(
              e.key.label(l10n),
              style: TextStyle(
                fontSize:
                    16 + 14 * (most == 1 ? .3 : (e.value - 1) / (most - 1)),
                height: 1.3,
                fontWeight: FontWeight.w600,
                letterSpacing: -.4,
                color: Color.lerp(p.muted, p.ink, e.value / most),
              ),
            ),
          ),
      ],
    );
  }
}
