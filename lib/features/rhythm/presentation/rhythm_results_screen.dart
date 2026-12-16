import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/app_localizations.dart';
import '../../onboarding/presentation/onboarding_story_widgets.dart';
import '../domain/live_rhythm_model.dart';
import 'rhythm_onboarding_screen.dart';
import 'rhythm_style.dart';
import 'rhythm_week_screen.dart';
import 'widgets/rhythm_sky.dart';

/// The result of the rhythm test: who you are in one sentence, your day on a
/// 24-hour dial, and what each part of it is good for.
class RhythmResultsScreen extends StatelessWidget {
  final RhythmProfile profile;

  const RhythmResultsScreen({super.key, required this.profile});

  void _done(BuildContext context) {
    HapticFeedback.selectionClick();
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushNamedAndRemoveUntil('/', (route) => false);
    }
  }

  /// The hour that suits the type, its name, and what it means.
  (double, String, String) _type(bool isTr) => switch (profile.chronoType) {
        ChronoType.morning => (
            8,
            isTr ? 'Sabah insanısın' : 'You are a morning person',
            isTr
                ? 'Yanıtlarına göre zihnin günün ilk yarısında daha açık. Dikkat isteyen işleri öğleden önceye, hafif olanları akşama bırakmak sana iyi gelebilir.'
                : 'Your answers suggest your mind is clearer in the first half of the day. Try demanding work before noon and lighter things in the evening.',
          ),
        ChronoType.evening => (
            21.8,
            isTr ? 'Akşam insanısın' : 'You are an evening person',
            isTr
                ? 'Yanıtlarına göre enerjin günün ikinci yarısında yükseliyor. Sabahı yumuşak tut, dikkat isteyen işleri öğleden sonraya bırak.'
                : 'Your answers suggest your energy rises in the second half of the day. Keep mornings gentle and save demanding work for the afternoon.',
          ),
        ChronoType.intermediate || ChronoType.variable => (
            13,
            isTr ? 'Dengeli bir ritmin var' : 'You have a balanced rhythm',
            isTr
                ? 'Yanıtlarına göre ne çok erkenci ne de gececisin. Zihnin çoğunlukla öğle saatlerine doğru açılıyor ve enerjin güne yayılıyor.'
                : 'Your answers suggest you are neither an early bird nor a night owl. Your mind tends to open up towards midday and your energy is spread over the day.',
          ),
      };

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalette(context);
    final l10n = AppLocalizations.of(context);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final media = MediaQuery.of(context);
    final (hour, title, description) = _type(isTr);

    return Scaffold(
      backgroundColor: palette.background,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          RhythmSky(
            hour: hour,
            from: hour - 3,
            height: media.padding.top + 190,
            builder: (context, ink) => AnnotatedRegion<SystemUiOverlayStyle>(
              value: ink.computeLuminance() > .5
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark,
              child: SafeArea(
                bottom: false,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                    child: IconButton(
                      onPressed: () => _done(context),
                      tooltip:
                          MaterialLocalizations.of(context).closeButtonTooltip,
                      color: ink,
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                          fontSize: 30,
                          height: 1.15,
                          letterSpacing: -.8,
                          fontWeight: FontWeight.w600,
                          color: palette.ink),
                    ),
                    const SizedBox(height: 12),
                    Text(description,
                        style: TextStyle(
                            fontSize: 16, height: 1.5, color: palette.ink)),
                    const SizedBox(height: 32),
                    _Dial(profile: profile),
                    const SizedBox(height: 28),
                    for (final (i, window) in RhythmWindow.values.indexed) ...[
                      if (i > 0) Divider(height: 1, color: palette.line),
                      _WindowRow(
                          window: window, range: profile.rangeOf(window)),
                    ],
                    const SizedBox(height: 20),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: palette.ink,
                        minimumSize: const Size.fromHeight(52),
                      ),
                      onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const RhythmWeekScreen())),
                      icon: const Icon(Icons.donut_large_rounded),
                      label: Text(isTr
                          ? 'Bu haftaki ritmini gör'
                          : 'See this week’s rhythm'),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      isTr
                          ? 'Bu kısa test tıbbi bir değerlendirme değil, bir başlangıç noktası. Sana uymuyorsa yeniden çözebilirsin.'
                          : 'This short test is a starting point, not a medical assessment. Take it again if the result does not feel right.',
                      style: TextStyle(
                          fontSize: 13, height: 1.45, color: palette.muted),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: palette.accent,
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 48),
                        ),
                        onPressed: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                              builder: (_) => const RhythmOnboardingScreen()),
                        ),
                        child: Text(
                            isTr ? 'Testi yeniden çöz' : 'Take the test again'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 16),
              child: OnboardingAction(
                label: l10n.rhythmResultGotIt,
                onPressed: () => _done(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WindowRow extends StatelessWidget {
  const _WindowRow({required this.window, required this.range});
  final RhythmWindow window;
  final TimeRange range;

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalette(context);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration:
                BoxDecoration(color: window.color, shape: BoxShape.circle),
            child: Icon(window.icon, size: 20, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 12,
                  children: [
                    Text(window.title(isTr),
                        style: TextStyle(
                            fontSize: 16.5,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                            color: palette.ink)),
                    Text(
                      '${clockLabel(range.startHour + range.startMinute / 60)} – '
                      '${clockLabel(range.endHour + range.endMinute / 60)}',
                      style: TextStyle(
                          fontSize: 15,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                          color: palette.ink,
                          fontFeatures: const [FontFeature.tabularFigures()]),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(window.advice(isTr),
                    style: TextStyle(
                        fontSize: 14.5, height: 1.4, color: palette.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A day as a ring: midnight at the top, noon at the bottom.
class _Dial extends StatelessWidget {
  const _Dial({required this.profile});
  final RhythmProfile profile;

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalette(context);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final now = DateTime.now();
    final hour = now.hour + now.minute / 60;
    return Semantics(
      label: isTr
          ? 'Günün 24 saatlik çizelgesi, şu an ${clockLabel(hour)}'
          : 'Your day on a 24-hour dial, now ${clockLabel(hour)}',
      child: ExcludeSemantics(
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Duration(
                milliseconds:
                    MediaQuery.disableAnimationsOf(context) ? 0 : 1300),
            curve: Curves.easeInOutCubic,
            builder: (context, shown, _) => SizedBox.square(
              dimension: 260,
              child: CustomPaint(
                painter: _DialPainter(
                  profile: profile,
                  hour: hour,
                  shown: shown,
                  track: palette.line,
                  ink: palette.ink,
                  muted: palette.muted,
                  background: palette.background,
                  family: DefaultTextStyle.of(context).style,
                ),
                child: Center(
                  child: SizedBox(
                    width: 130,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(isTr ? 'Şu an' : 'Now',
                              style: TextStyle(
                                  fontSize: 14, color: palette.muted)),
                          Text(
                            clockLabel(hour),
                            style: TextStyle(
                                fontSize: 36,
                                height: 1.15,
                                letterSpacing: -1,
                                fontWeight: FontWeight.w600,
                                color: palette.ink),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.profile,
    required this.hour,
    required this.shown,
    required this.track,
    required this.ink,
    required this.muted,
    required this.background,
    required this.family,
  });

  final RhythmProfile profile;
  final double hour;

  /// How much of the day has been drawn, 0 to 1.
  final double shown;
  final Color track;
  final Color ink;
  final Color muted;
  final Color background;
  final TextStyle family;

  static double _angle(double hour) => hour / 24 * 2 * math.pi - math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    const width = 20.0;
    final centre = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 36;
    final ring = Rect.fromCircle(center: centre, radius: radius);
    canvas.drawCircle(
        centre,
        radius,
        Paint()
          ..color = track
          ..style = PaintingStyle.stroke
          ..strokeWidth = width);

    // Rounded ends reach past the arc, so each one starts and stops earlier.
    const cap = width / 2 + 1.5;
    final inset = cap / radius / (2 * math.pi) * 24;
    for (final window in RhythmWindow.values) {
      final range = profile.rangeOf(window);
      final start = range.startHour + range.startMinute / 60;
      final length = ((range.endHour + range.endMinute / 60) - start + 24) % 24;
      final drawn = math.max(0.0, length - inset * 2) * shown;
      if (length == 0 || shown == 0) continue;
      canvas.drawArc(
          ring,
          _angle(start + inset),
          math.max(.001, drawn / 24 * 2 * math.pi),
          false,
          Paint()
            ..color = window.color
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = width);
      final middle =
          centre + Offset.fromDirection(_angle(start + length / 2), radius);
      if (shown > .85) {
        final icon = TextPainter(
          textDirection: TextDirection.ltr,
          text: TextSpan(
            text: String.fromCharCode(window.icon.codePoint),
            style: TextStyle(
                fontFamily: window.icon.fontFamily,
                package: window.icon.fontPackage,
                fontSize: 14,
                color: Colors.white.withValues(alpha: (shown - .85) / .15)),
          ),
        )..layout();
        icon.paint(canvas, middle - icon.size.center(Offset.zero));
      }
    }

    for (final h in [0, 6, 12, 18]) {
      final label = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
            text: h.toString().padLeft(2, '0'),
            style: family.copyWith(fontSize: 13, color: muted)),
      )..layout();
      label.paint(
          canvas,
          centre +
              Offset.fromDirection(_angle(h.toDouble()), radius + 24) -
              label.size.center(Offset.zero));
    }

    // Now
    final direction = _angle(hour);
    final from = centre + Offset.fromDirection(direction, radius - 15);
    final to = centre + Offset.fromDirection(direction, radius + 15);
    canvas.drawLine(
        from,
        to,
        Paint()
          ..color = background
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round);
    canvas.drawLine(
        from,
        to,
        Paint()
          ..color = ink
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.shown != shown ||
      old.hour != hour ||
      old.profile != profile ||
      old.ink != ink;
}
