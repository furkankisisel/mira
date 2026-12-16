import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design_system/theme/theme_tint.dart';
import '../../../rhythm/domain/live_rhythm_model.dart';
import '../../domain/habit_model.dart';
import '../../domain/habit_repository.dart';
import '../../../rhythm/domain/live_rhythm_repository.dart';
import '../../../rhythm/presentation/rhythm_onboarding_screen.dart';
import '../../../rhythm/presentation/rhythm_results_screen.dart';
import '../../../rhythm/presentation/rhythm_style.dart';
import '../../../rhythm/presentation/widgets/sky_painter.dart';
import 'today_widgets.dart';

/// Where the day stands right now, told by a small living landscape.
class CircadianSkyCard extends StatefulWidget {
  const CircadianSkyCard({
    super.key,
    this.now = DateTime.now,
    this.inset = EdgeInsets.zero,
  });

  final DateTime Function() now;

  /// What the page needs of the scene for itself.
  final EdgeInsets inset;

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
    return ListenableBuilder(
      listenable: Listenable.merge(
          [LiveRhythmRepository.instance, HabitRepository.instance]),
      builder: (context, _) {
        final profile = LiveRhythmRepository.instance.profile;
        final ink = SkyTone.of(context, _clock).ink;
        final String title;
        final String body;
        var waiting = const <Habit>[];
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
          waiting = [
            for (final h in HabitRepository.instance.habits)
              if (h.rhythmWindow == window &&
                  !h.isCompleted &&
                  h.isScheduledForDate(_now))
                h,
          ];
          body = isTr
              ? '$time sonra ${profile.getCurrentWindow(next).title(true).toLowerCase()}'
              : '${profile.getCurrentWindow(next).title(false)} in $time';
        }
        return Semantics(
          button: true,
          label: [
            title,
            body,
            for (final h in waiting) h.title,
          ].join('. '),
          excludeSemantics: true,
          child: GestureDetector(
            onTap: () => _open(profile),
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: CustomPaint(
                    painter: SkyPainter(
                      hour: _hour,
                      drift: _drift,
                      seed: ThemeTint.of(context),
                      groundHeight: widget.inset.bottom + 42,
                      clear: widget.inset.top,
                    ),
                  ),
                ),
                Padding(
                  padding:
                      widget.inset + const EdgeInsets.fromLTRB(24, 14, 24, 6),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: FractionallySizedBox(
                      widthFactor: .62,
                      alignment: Alignment.topLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(title, maxLines: 3, style: sceneTitle(ink)),
                          const SizedBox(height: 4),
                          Text(body,
                              maxLines: 2,
                              style: TextStyle(
                                  color: ink.withValues(alpha: .8),
                                  fontSize: 13,
                                  height: 1.3)),
                          if (waiting.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              [
                                for (final h in waiting.take(2))
                                  '${h.emoji ?? '•'} ${h.title}',
                                if (waiting.length > 2)
                                  isTr
                                      ? '+${waiting.length - 2} daha'
                                      : '+${waiting.length - 2} more',
                              ].join('\n'),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: ink,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  height: 1.4),
                            ),
                          ],
                        ],
                      ),
                    ),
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
