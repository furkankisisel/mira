import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design_system/nature/nature.dart';
import '../../design_system/nature/nature_form.dart';
import '../../features/onboarding/presentation/onboarding_landscape.dart';
import '../../features/onboarding/presentation/onboarding_story_widgets.dart';
import '../../l10n/app_localizations.dart';
import 'wizard_scenes.dart';

/// Tüm oluşturma adımlarının ortak çerçevesi. What is being made is a plant on
/// the hill: it comes up with the name, flowers with the chosen emoji and
/// colour and grows with every answer.
class WizardScaffold extends StatefulWidget {
  const WizardScaffold({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.child,
    this.color,
    this.emoji,
    this.scene,
    this.onBack,
    this.onClose,
  });

  final int currentStep;
  final int totalSteps;
  final Widget child;

  /// The colour of the sky, the hills and the flower.
  final Color? color;

  /// The heart of the flower; only a bud without it.
  final String? emoji;

  /// Another place than the hill with the plant.
  final WizardScene? scene;
  final VoidCallback? onBack;
  final VoidCallback? onClose;

  @override
  State<WizardScaffold> createState() => _WizardScaffoldState();
}

class _WizardScaffoldState extends State<WizardScaffold> {
  final _scrolled = ValueNotifier<double>(0);

  static const _headerHeight = 56.0;

  @override
  void didUpdateWidget(WizardScaffold old) {
    super.didUpdateWidget(old);
    if (old.currentStep != widget.currentStep) _scrolled.value = 0;
  }

  @override
  void dispose() {
    _scrolled.dispose();
    super.dispose();
  }

  void _back() {
    HapticFeedback.lightImpact();
    (widget.onBack ?? widget.onClose ?? () => Navigator.pop(context))();
  }

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final strong = widget.color ?? p.leaf;
    final glide = growTime(context, 700);
    final top = MediaQuery.paddingOf(context).top;
    final last = widget.currentStep == widget.totalSteps - 1;
    final text = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.4);
    // The keyboard needs the room of the plant.
    final scene = MediaQuery.viewInsetsOf(context).bottom > 80
        ? 112.0
        : (widget.scene?.height(last) ?? (last ? 214.0 : 176.0)) * text;

    final ink =
        widget.scene?.ink(context, widget.currentStep.toDouble()) ?? p.ink;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: ink.computeLuminance() > .5
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: p.background,
        body: Stack(
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(end: scene),
              duration: growTime(context, 260),
              curve: Curves.easeOutCubic,
              builder: (context, scene, _) => TweenAnimationBuilder<double>(
                tween: Tween(end: widget.currentStep.toDouble()),
                duration: glide,
                curve: Curves.easeInOutCubic,
                builder: (context, step, _) => TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: strong),
                  duration: glide,
                  builder: (context, color, _) => ValueListenableBuilder(
                    valueListenable: _scrolled,
                    builder: (context, scrolled, _) {
                      final height = top + _headerHeight + scene;
                      if (widget.scene case final place?) {
                        return Transform.translate(
                          offset: Offset(0, -scrolled),
                          child: ExcludeSemantics(
                              child: place.build(context, height, step)),
                        );
                      }
                      return _Hillside(
                        colors: SideColors.of(p, color ?? strong),
                        height: height,
                        plant: scene - 34,
                        scrolled: scrolled,
                        phase: step * .8,
                        grown: (widget.currentStep + 1) / widget.totalSteps,
                        emoji: widget.emoji,
                      );
                    },
                  ),
                ),
              ),
            ),
            Column(
              children: [
                SizedBox(height: top),
                SizedBox(
                  height: _headerHeight,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 24, 0),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: widget.currentStep == 0
                              ? MaterialLocalizations.of(context)
                                  .closeButtonTooltip
                              : MaterialLocalizations.of(context)
                                  .backButtonTooltip,
                          onPressed: _back,
                          icon: Icon(
                            widget.currentStep == 0
                                ? Icons.close_rounded
                                : Icons.arrow_back_rounded,
                            color: ink,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _Steps(
                            current: widget.currentStep,
                            total: widget.totalSteps,
                            color: ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: _SceneHeight(
                    height: scene,
                    ink: ink,
                    child: NotificationListener<ScrollUpdateNotification>(
                      onNotification: (scroll) {
                        // Depth 0 turns the pages, deeper ones are text fields.
                        if (scroll.depth == 1 &&
                            scroll.metrics.axis == Axis.vertical) {
                          _scrolled.value = scroll.metrics.pixels;
                        }
                        return false;
                      },
                      child: MediaQuery.removePadding(
                        context: context,
                        removeTop: true,
                        child: widget.child,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// How far along we are: one quiet line in as many parts as there are steps.
class _Steps extends StatelessWidget {
  const _Steps(
      {required this.current, required this.total, required this.color});
  final int current;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '${current + 1} / $total',
        child: Row(
          children: [
            for (var i = 0; i < total; i++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: i == 0 ? 0 : 5),
                  child: AnimatedContainer(
                    duration: growTime(context, 320),
                    height: 4,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: i <= current ? .85 : .16),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
}

/// The hills with the plant on the near one.
class _Hillside extends StatelessWidget {
  const _Hillside({
    required this.colors,
    required this.height,
    required this.plant,
    required this.scrolled,
    required this.phase,
    required this.grown,
    required this.emoji,
  });
  final SideColors colors;
  final double height;
  final double plant;
  final double scrolled;
  final double phase;
  final double grown;
  final String? emoji;

  static const _right = 72.0;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final width = MediaQuery.sizeOf(context).width;
    final x = width - _right;
    final ground = height + HillBackdrop.groundAt(phase + x / width) + 3;
    return Stack(
      children: [
        HillBackdrop(colors: colors, height: height - scrolled, phase: phase),
        Positioned(
          left: x - 60,
          top: ground - plant - scrolled,
          width: 120,
          height: plant,
          child: ExcludeSemantics(
            child: IgnorePointer(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: grown),
                duration: growTime(context, 900),
                curve: Curves.easeOutBack,
                builder: (context, grown, _) => TweenAnimationBuilder<double>(
                  tween: Tween(end: emoji == null ? 0 : 1),
                  duration: growTime(context, 600),
                  curve: Curves.easeOutBack,
                  builder: (context, open, _) => NatureClock(
                    period: const Duration(seconds: 7),
                    builder: (context, time) => RepaintBoundary(
                      child: CustomPaint(
                        painter: _FlowerPainter(
                          grown: grown,
                          open: open,
                          time: time,
                          emoji: emoji,
                          petals: colors.strong,
                          petalsBack: Color.lerp(colors.strong, p.ink, .18)!,
                          leaf: p.dark
                              ? const Color(0xFF8FAF86)
                              : const Color(0xFF5E8058),
                          heart: p.dark
                              ? const Color(0xFF2B332F)
                              : const Color(0xFFFFFBF2),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FlowerPainter extends CustomPainter {
  _FlowerPainter({
    required this.grown,
    required this.open,
    required this.time,
    required this.emoji,
    required this.petals,
    required this.petalsBack,
    required this.leaf,
    required this.heart,
  }) : super(repaint: time);
  final double grown;
  final double open;
  final Animation<double> time;
  final String? emoji;
  final Color petals;
  final Color petalsBack;
  final Color leaf;
  final Color heart;

  @override
  void paint(Canvas canvas, Size size) {
    final wind = math.sin(time.value * 2 * math.pi);
    final foot = Offset(size.width / 2, size.height);
    final most = math.min(40.0, size.height * .27);
    final head = most * (.72 + .28 * grown) * open.clamp(0.0, 1.2);
    final reach = size.height - most * 1.12;
    final high = reach * (.34 + .66 * grown.clamp(0.0, 1.05));
    final top = foot + Offset(wind * 3.2 * grown - 4, -high);
    final bend = Offset(foot.dx + 9, foot.dy - high * .5);

    canvas.drawPath(
        Path()
          ..moveTo(foot.dx, foot.dy)
          ..quadraticBezierTo(bend.dx, bend.dy, top.dx, top.dy),
        Paint()
          ..color = leaf
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round);
    Offset on(double t) =>
        foot * ((1 - t) * (1 - t)) + bend * (2 * t * (1 - t)) + top * (t * t);
    for (final (at, side, from) in const [
      (.16, 1.0, .0),
      (.3, -1.0, .25),
      (.46, 1.0, .5),
      (.6, -1.0, .75),
    ]) {
      final out = ((grown - from) / .25).clamp(0.0, 1.0);
      drawLeaf(canvas, on(at), side > 0 ? -.55 + wind * .06 : math.pi + .5,
          30 * out * (1 - at * .35), leaf,
          width: 13 * out);
    }
    if (open < .05) {
      // A bud.
      drawLeaf(canvas, top + const Offset(0, 3), -math.pi / 2 - .35, 17, leaf,
          width: 10);
      drawLeaf(canvas, top + const Offset(0, 3), -math.pi / 2 + .45, 15, leaf,
          width: 9);
      return;
    }
    void ring(int count, double turn, double far, double radius, Color color) {
      final paint = Paint()..color = color;
      for (var i = 0; i < count; i++) {
        canvas.drawCircle(
            top + Offset.fromDirection(turn + i * 2 * math.pi / count, far),
            radius,
            paint);
      }
    }

    final turn = wind * .05 - math.pi / 2;
    ring(8, turn + math.pi / 8, head * .74, head * .34, petalsBack);
    ring(8, turn, head * .72, head * .33, petals);
    canvas.drawCircle(top, head * .74, Paint()..color = petals);
    canvas.drawCircle(top, head * .66, Paint()..color = heart);
    if (emoji case final emoji?) {
      final text = TextPainter(
        text: TextSpan(text: emoji, style: TextStyle(fontSize: head * .78)),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, top - Offset(text.width / 2, text.height / 2));
      text.dispose();
    }
  }

  @override
  bool shouldRepaint(_FlowerPainter old) =>
      old.grown != grown ||
      old.open != open ||
      old.emoji != emoji ||
      old.petals != petals ||
      old.leaf != leaf;
}

class _SceneHeight extends InheritedWidget {
  const _SceneHeight(
      {required this.height, required this.ink, required super.child});
  final double height;
  final Color ink;

  static _SceneHeight? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SceneHeight>();

  @override
  bool updateShouldNotify(_SceneHeight old) =>
      old.height != height || old.ink != ink;
}

/// Bir adım: the question stands in the sky next to the plant, the answers
/// on the ground below.
class WizardPage extends StatelessWidget {
  const WizardPage({
    super.key,
    required this.title,
    this.heading,
    this.subtitle,
    required this.child,
    this.bottomWidget,
  });

  final String title;

  /// Stands in the sky instead of [title], such as a choice.
  final Widget? heading;
  final String? subtitle;
  final Widget child;
  final Widget? bottomWidget;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final scene = _SceneHeight.of(context)?.height ?? 0;
    final ink = _SceneHeight.of(context)?.ink ?? p.ink;

    return Column(
      children: [
        Expanded(
          child: Stack(children: [
            SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AnimatedContainer(
                    duration: growTime(context, 260),
                    curve: Curves.easeOutCubic,
                    height: scene,
                    padding: const EdgeInsets.fromLTRB(24, 10, 0, 44),
                    alignment: Alignment.topLeft,
                    child: LayoutBuilder(
                      // A long question gets smaller instead of running into the
                      // hill.
                      builder: (context, box) => FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.topLeft,
                        child: SizedBox(
                          width: math.min(box.maxWidth - 132, 420),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (heading case final heading?)
                                heading
                              else
                                Semantics(
                                  header: true,
                                  child: BalancedText(
                                    title,
                                    style: TextStyle(
                                      fontSize: 29,
                                      height: 1.12,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: -.9,
                                      color: ink,
                                    ),
                                  ),
                                ),
                              if (subtitle case final text?
                                  when scene > 120) ...[
                                const SizedBox(height: 10),
                                BalancedText(
                                  text,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    height: 1.35,
                                    color: ink.withValues(alpha: .74),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                        child: SizedBox(width: double.infinity, child: child),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (bottomWidget != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 28,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          p.background.withValues(alpha: 0),
                          p.background,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ]),
        ),
        if (bottomWidget != null)
          SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 512),
                child: bottomWidget,
              ),
            ),
          ),
      ],
    );
  }
}

/// Bir sonraki adıma geçen ya da kaydeden düğme.
class WizardNavigationButtons extends StatelessWidget {
  const WizardNavigationButtons({
    super.key,
    required this.onNext,
    this.nextLabel,
    this.isNextEnabled = true,
    this.isLastStep = false,
  });

  final VoidCallback onNext;
  final String? nextLabel;
  final bool isNextEnabled;
  final bool isLastStep;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OnboardingAction(
      label: nextLabel ?? (isLastStep ? l10n.wizardFinish : l10n.wizardNext),
      onPressed: isNextEnabled
          ? () {
              HapticFeedback.lightImpact();
              onNext();
            }
          : null,
    );
  }
}
