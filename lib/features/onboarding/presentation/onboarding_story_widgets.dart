import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import 'onboarding_art.dart';
import 'onboarding_landscape.dart';

class OnboardingPalette {
  OnboardingPalette(BuildContext context)
      : dark = Theme.of(context).brightness == Brightness.dark;
  final bool dark;
  Color get background =>
      dark ? const Color(0xFF1D2423) : const Color(0xFFF8FAF9);
  Color get ink => dark ? const Color(0xFFF0F2ED) : const Color(0xFF252C29);
  Color get muted => dark ? const Color(0xFFB3BDB7) : const Color(0xFF717A74);
  Color get line => dark ? const Color(0xFF3D4741) : const Color(0xFFE2E7E2);
  Color get selected =>
      dark ? const Color(0xFF3C4A3F) : const Color(0xFFE9EFE6);
  Color get card => dark ? const Color(0xFF252D2B) : Colors.white;
  Color get accent => dark ? const Color(0xFFC5D6B9) : const Color(0xFF5C7355);
}

class OnboardingScene extends StatefulWidget {
  const OnboardingScene(
      {super.key, required this.art, required this.height, this.disc});
  final OnboardingArt art;
  final double height;

  /// The colour of the round window behind the scene.
  final Color? disc;

  @override
  State<OnboardingScene> createState() => _OnboardingSceneState();
}

class _OnboardingSceneState extends State<OnboardingScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _time.stop();
      _time.value = .27; // a moment at which every scene is complete
    } else if (!_time.isAnimating) {
      _time.repeat();
    }
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size(double.infinity, widget.height),
            painter: OnboardingArtPainter(
              art: widget.art,
              time: _time,
              dark: OnboardingPalette(context).dark,
              disc: widget.disc,
            ),
          ),
        ),
      );
}

class OnboardingAnswerScale extends StatelessWidget {
  const OnboardingAnswerScale(
      {super.key,
      required this.questionId,
      required this.answers,
      required this.selected,
      required this.onSelected,
      required this.colors});
  final String questionId;
  final List<String> answers;
  final int? selected;
  final ValueChanged<int>? onSelected;
  final SideColors colors;

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalette(context);
    final still = MediaQuery.disableAnimationsOf(context);
    final middle = (answers.length - 1) / 2;
    final edge = TextStyle(color: palette.muted, fontSize: 13, height: 1.35);
    return Column(children: [
      Stack(alignment: Alignment.center, children: [
        Positioned.fill(
          child: FractionallySizedBox(
            widthFactor: 1 - 1 / answers.length,
            heightFactor: 3 / 64,
            child: ColoredBox(color: colors.field),
          ),
        ),
        Row(
          children: [
            for (var i = 0; i < answers.length; i++)
              Expanded(
                child: Semantics(
                  label: answers[i],
                  enabled: onSelected != null,
                  onTap: onSelected == null ? null : () => onSelected!(i),
                  selected: selected == i,
                  inMutuallyExclusiveGroup: true,
                  button: true,
                  child: ExcludeSemantics(
                    child: GestureDetector(
                      key: ValueKey('answer_${questionId}_$i'),
                      behavior: HitTestBehavior.opaque,
                      onTap: onSelected == null ? null : () => onSelected!(i),
                      child: SizedBox(
                        height: 64,
                        child: Center(
                          child: _AnswerDot(
                            size: 32 + 10 * (i - middle).abs(),
                            colors: colors,
                            selected: selected == i,
                            still: still,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ]),
      const SizedBox(height: 4),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Text(answers.first, style: edge)),
        const SizedBox(width: 40),
        Expanded(
            child: Text(answers.last, textAlign: TextAlign.end, style: edge)),
      ]),
      const SizedBox(height: 14),
      Semantics(
        liveRegion: true,
        child: Text(selected == null ? '' : answers[selected!],
            textAlign: TextAlign.center,
            style: TextStyle(
                color: palette.ink, fontSize: 15, fontWeight: FontWeight.w600)),
      ),
    ]);
  }
}

class _AnswerDot extends StatelessWidget {
  const _AnswerDot({
    required this.size,
    required this.colors,
    required this.selected,
    required this.still,
  });
  final double size;
  final SideColors colors;
  final bool selected;
  final bool still;

  @override
  Widget build(BuildContext context) => AnimatedScale(
        scale: selected ? 1.08 : 1,
        duration: Duration(milliseconds: still ? 0 : 260),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: Duration(milliseconds: still ? 0 : 180),
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? colors.strong : colors.field,
            border: Border.all(color: colors.strong, width: 1.6),
          ),
          child: selected
              ? Icon(Icons.check_rounded,
                  size: size * .5, color: OnboardingPalette(context).background)
              : null,
        ),
      );
}

class OnboardingAction extends StatelessWidget {
  const OnboardingAction(
      {super.key, required this.label, this.onPressed, this.busy = false});
  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalette(context);
    return FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: palette.ink,
        foregroundColor: palette.background,
        disabledBackgroundColor: palette.line,
        disabledForegroundColor: palette.muted,
        minimumSize: const Size(double.infinity, 54),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: const StadiumBorder(),
      ),
      child: busy
          ? SizedBox(
              width: 20,
              height: 20,
              child:
                  CircularProgressIndicator(strokeWidth: 2, color: palette.ink))
          // Styled here, so that the font of the app stays.
          : Text(label,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
    );
  }
}

/// Shared entry point for first launch and for retaking the questionnaire.
class OnboardingWelcome extends StatelessWidget {
  const OnboardingWelcome({super.key, required this.onStart, this.onSkip});
  final VoidCallback onStart;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalette(context);
    final l10n = AppLocalizations.of(context);
    final colors = SideColors(palette, null);
    return Scaffold(
      backgroundColor: palette.background,
      body: Column(
        children: [
          Expanded(
            child: LayoutBuilder(builder: (context, box) {
              final top = MediaQuery.paddingOf(context).top;
              final horizon =
                  top + ((box.maxHeight - top) * .6).clamp(250.0, 480.0);
              return SingleChildScrollView(
                child: Stack(children: [
                  HillBackdrop(colors: colors, height: horizon),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Column(children: [
                        SizedBox(height: top + 8),
                        SizedBox(
                          height: 48,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(28, 0, 16, 0),
                            child: Row(children: [
                              Text('mira',
                                  textScaler: TextScaler.noScaling,
                                  style: TextStyle(
                                      fontSize: 25,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -1,
                                      color: palette.ink)),
                              const SizedBox(width: 12),
                              if (onSkip != null)
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: TextButton(
                                          onPressed: onSkip,
                                          child: Text(l10n.skipTest,
                                              style: TextStyle(
                                                  color: palette.ink))),
                                    ),
                                  ),
                                ),
                            ]),
                          ),
                        ),
                        const SizedBox(height: 8),
                        OnboardingScene(
                            art: OnboardingArt.sunrise,
                            disc: colors.disc,
                            height: horizon - top - 78),
                        const SizedBox(height: 34),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 30),
                          child: Column(children: [
                            Text(l10n.onboardingStoryWelcomeTitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 31,
                                    height: 1.15,
                                    letterSpacing: -.9,
                                    fontWeight: FontWeight.w600,
                                    color: palette.ink)),
                            const SizedBox(height: 14),
                            Text(l10n.onboardingStoryWelcomeBody,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 16,
                                    height: 1.5,
                                    color: palette.muted)),
                            const SizedBox(height: 16),
                          ]),
                        ),
                      ]),
                    ),
                  ),
                ]),
              );
            }),
          ),
          SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 24, 16),
                child: Column(children: [
                  Text(l10n.onboardingStoryNote,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: palette.muted)),
                  const SizedBox(height: 14),
                  OnboardingAction(
                      label: l10n.startJourney, onPressed: onStart),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
