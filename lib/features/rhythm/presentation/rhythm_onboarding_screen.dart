import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/app_localizations.dart';
import '../../onboarding/presentation/onboarding_story_widgets.dart';
import '../domain/live_rhythm_repository.dart';
import '../domain/rhythm_analyzer_service.dart';
import '../domain/rhythm_question.dart';
import '../domain/rhythm_questions.dart';
import 'rhythm_results_screen.dart';
import 'widgets/rhythm_sky.dart';

/// The rhythm test: five questions under a sky that follows the answers.
class RhythmOnboardingScreen extends StatefulWidget {
  const RhythmOnboardingScreen({super.key});

  @override
  State<RhythmOnboardingScreen> createState() => _RhythmOnboardingScreenState();
}

class _RhythmOnboardingScreenState extends State<RhythmOnboardingScreen> {
  int _index = 0;
  final Map<String, int> _answers = {};
  bool _saving = false;

  List<RhythmQuestion> get _questions => RhythmQuestions.questions;
  RhythmQuestion get _question => _questions[_index];

  /// The hour each question is about, and the hour each answer stands for.
  static const _hours = <String, (double, List<double>)>{
    'rmeq_wake_time': (7.2, [5.75, 7.1, 8.75, 10.4, 11.5]),
    'rmeq_morning_tiredness': (8, []),
    'rmeq_sleep_time': (21.5, [20.5, 21.6, 23.4, 1.1, 2.4]),
    'rmeq_peak_time': (13, [7, 11.5, 15.5, 19, 1]),
    'rmeq_subjective_type': (17, [7, 10, 18.5, 22]),
  };

  double get _hour {
    final (base, hours) = _hours[_question.id] ?? (12.0, const <double>[]);
    final answer = _answers[_question.id];
    return answer != null && answer < hours.length ? hours[answer] : base;
  }

  String _topic(bool isTr) => switch (_question.id) {
        'rmeq_wake_time' => isTr ? 'Uyanış' : 'Waking up',
        'rmeq_morning_tiredness' => isTr ? 'Sabah' : 'Morning',
        'rmeq_sleep_time' => isTr ? 'Uyku' : 'Sleep',
        'rmeq_peak_time' => isTr ? 'Enerji' : 'Energy',
        _ => isTr ? 'Sen' : 'You',
      };

  void _select(int answer) {
    if (_saving) return;
    HapticFeedback.selectionClick();
    setState(() => _answers[_question.id] = answer);
  }

  void _back() {
    if (_saving) return;
    if (_index > 0) {
      setState(() => _index--);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _next() {
    if (_saving || _answers[_question.id] == null) return;
    if (_index < _questions.length - 1) {
      setState(() => _index++);
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    setState(() => _saving = true);
    try {
      final profile = RhythmAnalyzerService().analyze(_answers);
      await LiveRhythmRepository.instance.saveProfile(profile);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
            builder: (_) => RhythmResultsScreen(profile: profile)),
        (route) => false,
      );
    } catch (e) {
      debugPrint('[RhythmTest] Could not save the profile: $e');
      if (!mounted) return;
      setState(() => _saving = false);
      final isTr = Localizations.localeOf(context).languageCode == 'tr';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(isTr
            ? 'Sonucun kaydedilemedi. Yanıtların burada; tekrar deneyebilirsin.'
            : 'Your result could not be saved. Your answers are still here; please try again.'),
      ));
    }
  }

  String _questionText(AppLocalizations l10n) => switch (_question.id) {
        'rmeq_wake_time' => l10n.rhythmQ1,
        'rmeq_morning_tiredness' => l10n.rhythmQ2,
        'rmeq_sleep_time' => l10n.rhythmQ3,
        'rmeq_peak_time' => l10n.rhythmQ4,
        'rmeq_subjective_type' => l10n.rhythmQ5,
        _ => _question.questionKey,
      };

  List<String> _answerTexts(AppLocalizations l10n) => switch (_question.id) {
        'rmeq_wake_time' => [
            l10n.rhythmA1_1,
            l10n.rhythmA1_2,
            l10n.rhythmA1_3,
            l10n.rhythmA1_4,
            l10n.rhythmA1_5,
          ],
        'rmeq_morning_tiredness' => [
            l10n.rhythmA2_1,
            l10n.rhythmA2_2,
            l10n.rhythmA2_3,
            l10n.rhythmA2_4,
          ],
        'rmeq_sleep_time' => [
            l10n.rhythmA3_1,
            l10n.rhythmA3_2,
            l10n.rhythmA3_3,
            l10n.rhythmA3_4,
            l10n.rhythmA3_5,
          ],
        'rmeq_peak_time' => [
            l10n.rhythmA4_1,
            l10n.rhythmA4_2,
            l10n.rhythmA4_3,
            l10n.rhythmA4_4,
            l10n.rhythmA4_5,
          ],
        'rmeq_subjective_type' => [
            l10n.rhythmA5_1,
            l10n.rhythmA5_2,
            l10n.rhythmA5_3,
            l10n.rhythmA5_4,
          ],
        _ => _question.answerKeys,
      };

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalette(context);
    final l10n = AppLocalizations.of(context);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final still = MediaQuery.disableAnimationsOf(context);
    final media = MediaQuery.of(context);
    final answers = _answerTexts(l10n);
    final selected = _answers[_question.id];
    final last = _index == _questions.length - 1;
    final showBack = _index > 0 || Navigator.of(context).canPop();

    return PopScope(
      canPop: _index == 0 && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: palette.background,
        body: Column(
          children: [
            RhythmSky(
              hour: _hour,
              height: media.padding.top +
                  (media.size.height * .25).clamp(140.0, 230.0),
              builder: (context, ink) => AnnotatedRegion<SystemUiOverlayStyle>(
                value: ink.computeLuminance() > .5
                    ? SystemUiOverlayStyle.light
                    : SystemUiOverlayStyle.dark,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (showBack)
                              IconButton(
                                onPressed: _back,
                                tooltip: MaterialLocalizations.of(context)
                                    .backButtonTooltip,
                                color: ink,
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                            const Spacer(),
                            TextButton(
                              onPressed: _saving
                                  ? null
                                  : () => Navigator.of(context)
                                      .pushNamedAndRemoveUntil(
                                          '/', (route) => false),
                              style: TextButton.styleFrom(foregroundColor: ink),
                              child: Text(l10n.rhythmTeaserSkip),
                            ),
                          ],
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 110, 4),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.topLeft,
                              child: Text(
                                _topic(isTr),
                                style: TextStyle(
                                    color: ink,
                                    fontSize: 30,
                                    height: 1.15,
                                    letterSpacing: -.8,
                                    fontWeight: FontWeight.w600),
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
            Expanded(
              child: SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                          child: Semantics(
                            label: '${_index + 1} / ${_questions.length}',
                            child: Row(
                              children: [
                                for (var i = 0; i < _questions.length; i++)
                                  Expanded(
                                    child: AnimatedContainer(
                                      duration: Duration(
                                          milliseconds: still ? 0 : 250),
                                      height: 4,
                                      margin: EdgeInsets.only(
                                          right: i == _questions.length - 1
                                              ? 0
                                              : 6),
                                      decoration: BoxDecoration(
                                        color: i <= _index
                                            ? palette.accent
                                            : palette.line,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: Duration(milliseconds: still ? 0 : 260),
                            child: ListView(
                              key: ValueKey(_index),
                              padding:
                                  const EdgeInsets.fromLTRB(24, 22, 24, 16),
                              children: [
                                Text(
                                  _questionText(l10n),
                                  style: TextStyle(
                                      fontSize: 21,
                                      height: 1.32,
                                      letterSpacing: -.3,
                                      fontWeight: FontWeight.w600,
                                      color: palette.ink),
                                ),
                                const SizedBox(height: 18),
                                for (final (i, text) in answers.indexed)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: _Answer(
                                      key:
                                          ValueKey('rhythm_${_question.id}_$i'),
                                      text: text,
                                      selected: selected == i,
                                      onTap: () => _select(i),
                                    ),
                                  ),
                                if (_index == 0) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    l10n.rhythmDisclaimer,
                                    style: TextStyle(
                                        fontSize: 13,
                                        height: 1.45,
                                        color: palette.muted),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                          child: OnboardingAction(
                            busy: _saving,
                            label: last
                                ? (isTr ? 'Ritmimi göster' : 'Show my rhythm')
                                : (isTr ? 'Devam et' : 'Continue'),
                            onPressed: selected == null ? null : _next,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Answer extends StatelessWidget {
  const _Answer({
    super.key,
    required this.text,
    required this.selected,
    required this.onTap,
  });
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalette(context);
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: Duration(milliseconds: still ? 0 : 180),
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? palette.selected : palette.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: selected ? palette.accent : palette.line, width: 1.4),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.3,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: palette.ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              if (selected)
                Icon(Icons.check_rounded, size: 20, color: palette.accent),
            ],
          ),
        ),
      ),
    );
  }
}
