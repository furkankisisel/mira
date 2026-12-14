import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/onboarding_question.dart';
import '../domain/onboarding_result.dart';
import '../data/onboarding_repository.dart';
import 'ai_character_result_screen.dart';
import 'onboarding_art.dart';
import 'onboarding_landscape.dart';
import 'onboarding_story_widgets.dart';
import '../domain/personality_report.dart';
import '../domain/starter_plan.dart';
import '../../vision/domain/ai_vision_dto.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen(
      {super.key, this.isRetake = false, this.showWelcome = true});
  final bool isRetake;
  final bool showWelcome;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final Map<String, int> _answers = {};
  late int _currentPage = widget.showWelcome ? 0 : 1;
  bool _busy = false;
  bool _transitioning = false;
  bool _backwards = false;

  /// How far the question is scrolled, so that the hills scroll along.
  final _scrolled = ValueNotifier<double>(0);

  @override
  void dispose() {
    _scrolled.dispose();
    super.dispose();
  }

  Future<void> _goTo(int page) async {
    if (_busy ||
        _transitioning ||
        page < 0 ||
        page > OnboardingQuestions.questions.length) return;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    setState(() {
      _backwards = page < _currentPage;
      _currentPage = page;
      _scrolled.value = 0;
      _transitioning = true;
    });
    await Future<void>.delayed(Duration(milliseconds: reduceMotion ? 0 : 360));
    if (mounted) setState(() => _transitioning = false);
  }

  void _back() {
    if (_busy || _transitioning) return;
    if (_currentPage == 1 && !widget.showWelcome) {
      Navigator.of(context).maybePop();
    } else {
      _goTo(_currentPage - 1);
    }
  }

  String _getQuestionText(BuildContext context, String key) {
    final l10n = AppLocalizations.of(context);
    switch (key) {
      case 'onboardingQ1':
        return l10n.onboardingQ1;
      case 'onboardingQ2':
        return l10n.onboardingQ2;
      case 'onboardingQ3':
        return l10n.onboardingQ3;
      case 'onboardingQ4':
        return l10n.onboardingQ4;
      case 'onboardingQ5':
        return l10n.onboardingQ5;
      case 'onboardingQ6':
        return l10n.onboardingQ6;
      case 'onboardingQ7':
        return l10n.onboardingQ7;
      case 'onboardingQ8':
        return l10n.onboardingQ8;
      case 'onboardingQ9':
        return l10n.onboardingQ9;
      case 'onboardingQ10':
        return l10n.onboardingQ10;
      case 'onboardingQ11':
        return l10n.onboardingQ11;
      case 'onboardingQ12':
        return l10n.onboardingQ12;
      default:
        return key;
    }
  }

  String _getAnswerText(BuildContext context, String key) {
    final l10n = AppLocalizations.of(context);
    switch (key) {
      case 'likertStronglyDisagree':
        return l10n.likertStronglyDisagree;
      case 'likertDisagree':
        return l10n.likertDisagree;
      case 'likertNeutral':
        return l10n.likertNeutral;
      case 'likertAgree':
        return l10n.likertAgree;
      case 'likertStronglyAgree':
        return l10n.likertStronglyAgree;
      default:
        return key;
    }
  }

  Future<void> _finishOnboarding() async {
    if (_busy || _answers.length != OnboardingQuestions.questions.length)
      return;
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    setState(() => _busy = true);
    try {
      final answers = [
        for (final q in OnboardingQuestions.questions) _answers[q.id]!,
      ];
      final plan = AiVisionDto.tryFromJson(
          StarterPlan.build(answers, languageCode: languageCode))!;
      final traitScores = OnboardingResult.calculateTraitScores(
          OnboardingQuestions.questions, _answers);
      await OnboardingRepository().saveOnboardingResult(OnboardingResult(
        characterType: OnboardingResult.calculateCharacterType(traitScores),
        traitScores: traitScores,
        completedAt: DateTime.now(),
      ));
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => AiCharacterResultScreen(
          result: plan,
          report: PersonalityReport.of(answers, languageCode: languageCode),
        ),
      ));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.onboardingStoryError)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalette(context);
    final l10n = AppLocalizations.of(context);
    final firstPage = widget.showWelcome ? 0 : 1;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return PopScope(
      canPop: !_busy && !_transitioning && _currentPage == firstPage,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_busy) _back();
      },
      child: _currentPage == 0
          ? OnboardingWelcome(onStart: () => _goTo(1))
          : _test(context, palette, l10n, reduceMotion),
    );
  }

  Widget _test(BuildContext context, OnboardingPalette palette,
      AppLocalizations l10n, bool reduceMotion) {
    final total = OnboardingQuestions.questions.length;
    final last = _currentPage == total;
    final colors =
        SideColors(palette, PersonalityReport.sideOfQuestion(_currentPage - 1));
    final glide = Duration(milliseconds: reduceMotion ? 0 : 700);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          palette.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: palette.background,
        body: Column(children: [
          Expanded(
            child: LayoutBuilder(builder: (context, box) {
              final top = MediaQuery.paddingOf(context).top;
              const header = 56.0;
              final scene =
                  ((box.maxHeight - top - header) * .47).clamp(150.0, 340.0);
              return Stack(children: [
                _hills(colors, glide, top + header + scene + 30),
                Positioned.fill(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Column(children: [
                        SizedBox(height: top),
                        SizedBox(
                          height: header,
                          child: _header(context, colors, glide, total),
                        ),
                        Expanded(
                          child: ClipRect(
                            child:
                                NotificationListener<ScrollUpdateNotification>(
                              onNotification: (notification) {
                                _scrolled.value = notification.metrics.pixels;
                                return false;
                              },
                              child: AnimatedSwitcher(
                                duration: Duration(
                                    milliseconds: reduceMotion ? 0 : 350),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                transitionBuilder: (child, animation) =>
                                    FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                            begin: Offset(
                                                _backwards ? -.08 : .08, 0),
                                            end: Offset.zero)
                                        .animate(animation),
                                    child: child,
                                  ),
                                ),
                                child: _questionBody(context,
                                    key: ValueKey(_currentPage),
                                    scene: scene,
                                    colors: colors),
                              ),
                            ),
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
              ]);
            }),
          ),
          SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 24, 16),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  if (_busy) ...[
                    Text(l10n.onboardingStoryLoading,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: palette.muted, fontSize: 13)),
                    const SizedBox(height: 12),
                  ],
                  OnboardingAction(
                    label:
                        last ? l10n.onboardingStoryResult : l10n.continueButton,
                    busy: _busy,
                    onPressed: _transitioning ||
                            !_answers.containsKey(OnboardingQuestions
                                .questions[_currentPage - 1].id)
                        ? null
                        : () => last
                            ? _finishOnboarding()
                            : _goTo(_currentPage + 1),
                  ),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  /// Every question is a little further along the same hills, in the colour of
  /// the side it asks about.
  Widget _hills(SideColors colors, Duration glide, double height) =>
      TweenAnimationBuilder<double>(
        tween: Tween(end: _currentPage * .8),
        duration: glide,
        curve: Curves.easeInOutCubic,
        builder: (context, phase, _) => TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: colors.strong),
          duration: glide,
          builder: (context, strong, _) => ValueListenableBuilder(
            valueListenable: _scrolled,
            builder: (context, scrolled, _) => HillBackdrop(
              colors: SideColors.of(colors.palette, strong ?? colors.strong),
              phase: phase,
              height: height - scrolled,
            ),
          ),
        ),
      );

  Widget _header(
      BuildContext context, SideColors colors, Duration glide, int total) {
    final palette = colors.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 24, 0),
      child: Row(children: [
        IconButton(
          tooltip: AppLocalizations.of(context).back,
          onPressed: _busy || _transitioning ? null : _back,
          icon: Icon(Icons.arrow_back_rounded, color: palette.ink),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            value: '$_currentPage / $total',
            child: ExcludeSemantics(
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: _currentPage / total),
                duration: glide,
                curve: Curves.easeOutCubic,
                builder: (context, done, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: done,
                    minHeight: 6,
                    color: palette.ink,
                    backgroundColor: colors.disc,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Text('${_currentPage.toString().padLeft(2, '0')} / $total',
            textScaler:
                MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
            style: TextStyle(
                fontSize: 13.5,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: palette.ink)),
      ]),
    );
  }

  Widget _questionBody(BuildContext context,
      {required Key key, required double scene, required SideColors colors}) {
    final palette = colors.palette;
    final index = _currentPage - 1;
    final question = OnboardingQuestions.questions[index];
    return SingleChildScrollView(
      key: key,
      primary: false,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        OnboardingScene(
          art: OnboardingArt.questions[index],
          height: scene,
          disc: colors.disc,
        ),
        const SizedBox(height: 40),
        ConstrainedBox(
          // Three lines, so that the answers stay where they are.
          constraints: BoxConstraints(
              minHeight: MediaQuery.textScalerOf(context).scale(24) * 1.25 * 3),
          child: Text(
            _getQuestionText(context, question.questionKey),
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 24,
                height: 1.25,
                letterSpacing: -.5,
                fontWeight: FontWeight.w600,
                color: palette.ink),
          ),
        ),
        const SizedBox(height: 12),
        OnboardingAnswerScale(
          questionId: question.id,
          colors: colors,
          answers: question.answerKeys
              .map((key) => _getAnswerText(context, key))
              .toList(),
          selected: _answers[question.id],
          onSelected: _busy || _transitioning
              ? null
              : (answerIndex) {
                  HapticFeedback.selectionClick();
                  setState(() => _answers[question.id] = answerIndex);
                },
        ),
      ]),
    );
  }
}
