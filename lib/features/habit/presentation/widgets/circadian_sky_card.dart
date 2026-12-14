import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../rhythm/domain/live_rhythm_model.dart';
import '../../../rhythm/domain/live_rhythm_repository.dart';
import '../../../rhythm/presentation/rhythm_onboarding_screen.dart';
import '../../../rhythm/presentation/rhythm_results_screen.dart';
import '../../../rhythm/presentation/rhythm_style.dart';
import '../../../rhythm/presentation/widgets/sky_painter.dart';

/// Where the day stands right now, told by a small living landscape.
class CircadianSkyCard extends StatefulWidget {
  const CircadianSkyCard({super.key, this.now = DateTime.now});

  final DateTime Function() now;

  @override
  State<CircadianSkyCard> createState() => _CircadianSkyCardState();
}

class _CircadianSkyCardState extends State<CircadianSkyCard>
    with TickerProviderStateMixin {
  late final AnimationController _travel = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 70),
  );
  late Animation<double> _hour;
  late DateTime _now = widget.now();
  Timer? _minute;
  bool _still = false;

  double get _clock => _now.hour + _now.minute / 60;

  @override
  void initState() {
    super.initState();
    // The sun (or moon) rises to where it is now when the card appears.
    _hour = Tween(begin: _clock - 3.5, end: _clock).animate(
      CurvedAnimation(parent: _travel, curve: Curves.easeOutCubic),
    );
    LiveRhythmRepository.instance.initialize();
    _minute = Timer.periodic(const Duration(minutes: 1), (_) {
      setState(() {
        _now = widget.now();
        _hour = AlwaysStoppedAnimation(_clock);
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _travel.value = 1;
      _drift.stop();
    } else {
      if (!_travel.isCompleted) _travel.forward();
      if (!_drift.isAnimating) _drift.repeat();
    }
  }

  @override
  void dispose() {
    _minute?.cancel();
    _travel.dispose();
    _drift.dispose();
    super.dispose();
  }

  void _open(RhythmProfile? profile) {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => profile == null
          ? const RhythmOnboardingScreen()
          : RhythmResultsScreen(profile: profile),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final theme = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: LiveRhythmRepository.instance,
      builder: (context, _) {
        final profile = LiveRhythmRepository.instance.profile;
        final ink = SkyTone.at(_clock).ink;
        final String title;
        final String body;
        if (profile == null) {
          title = isTr ? 'Vücut saatini tanı' : 'Meet your body clock';
          body = isTr
              ? 'Beş soruda odak, hareket ve dinlenme saatlerini bul.'
              : 'Five questions to find your focus, active and rest hours.';
        } else {
          final window = profile.getCurrentWindow(_now);
          final next = profile.nextChange(_now);
          final left = next.difference(_now);
          final h = left.inHours, m = left.inMinutes % 60;
          final time = [
            if (h > 0) isTr ? '$h sa' : '$h h',
            if (m > 0 || h == 0) isTr ? '$m dk' : '$m min',
          ].join(' ');
          title = window.title(isTr);
          body = isTr
              ? '$time sonra ${profile.getCurrentWindow(next).title(true).toLowerCase()}'
              : '${profile.getCurrentWindow(next).title(false)} in $time';
        }
        return Semantics(
          button: true,
          label: '$title. $body',
          excludeSemantics: true,
          child: GestureDetector(
            onTap: () => _open(profile),
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: CustomPaint(
                    painter: SkyPainter(hour: _hour, drift: _drift),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.titleLarge?.copyWith(
                          color: ink,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      SizedBox(
                        width: 225,
                        child: Text(
                          body,
                          maxLines: 2,
                          style: theme.bodyMedium?.copyWith(
                            color: ink.withValues(alpha: .82),
                            height: 1.25,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (profile != null)
                        _DayBar(profile: profile, hour: _clock),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The whole day in one line, with a marker at the current time.
class _DayBar extends StatelessWidget {
  const _DayBar({required this.profile, required this.hour});
  final RhythmProfile profile;
  final double hour;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 14,
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.centerLeft,
          children: [
            Row(
              children: [
                for (final part in profile.day)
                  Expanded(
                    flex: ((part.end - part.start) * 60).round(),
                    child: Container(
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color: Color.lerp(
                            part.window.color,
                            Colors.white,
                            hour >= part.start && hour < part.end ? .55 : .12),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
              ],
            ),
            Positioned(
              left: (box.maxWidth - 12) * hour / 24,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: profile
                        .getCurrentWindow(DateTime(
                            2024, 1, 1, hour.floor(), (hour % 1 * 60).floor()))
                        .color,
                    width: 3,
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
