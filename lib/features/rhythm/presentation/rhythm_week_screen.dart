import 'dart:async';
import 'dart:io' as io;
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../services/growth_service.dart';
import '../../onboarding/presentation/onboarding_story_widgets.dart';
import '../domain/live_rhythm_model.dart';
import '../domain/live_rhythm_repository.dart';
import '../domain/rhythm_insights.dart';
import '../domain/rhythm_log.dart';
import 'rhythm_style.dart';
import 'widgets/rhythm_sky.dart';

/// The week of rhythm: when things got done, in which part of the day, and
/// how the windows moved. It can be shared as a picture.
class RhythmWeekScreen extends StatefulWidget {
  const RhythmWeekScreen({super.key});

  @override
  State<RhythmWeekScreen> createState() => _RhythmWeekScreenState();
}

class _RhythmWeekScreenState extends State<RhythmWeekScreen> {
  final _poster = GlobalKey();
  final _shareButton = GlobalKey();
  WeekRhythm? _week;
  var _busy = false;

  Map<RhythmWindow, TimeRange> get _windows => {
        for (final w in RhythmWindow.values)
          w: LiveRhythmRepository.instance.rangeOf(w),
      };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await LiveRhythmRepository.instance.initialize();
    await RhythmLog.instance.load();
    if (!mounted) return;
    setState(() => _week = RhythmInsights.week(
          log: RhythmLog.instance.all,
          windows: _windows,
          now: DateTime.now(),
        ));
  }

  Future<void> _share(bool isTr) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          _poster.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 1080 / WeekPoster.width);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (bytes == null) return;
      final dir = await getTemporaryDirectory();
      final file = io.File(
          '${dir.path}/mira_rhythm_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
      if (!mounted) return;
      final box = _shareButton.currentContext?.findRenderObject() as RenderBox?;
      final result = await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        text:
            '${isTr ? 'Bu haftaki ritmim 🌗 #mira #alışkanlık' : 'My rhythm this week 🌗 #mira #habits'}\n${GrowthService.storeLink}',
        sharePositionOrigin:
            box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ));
      final growth = GrowthService.instance;
      unawaited(growth.log('share', {
        'what': 'rhythm_week',
        'result': result.status.name,
      }));
      if (result.status != ShareResultStatus.dismissed) {
        unawaited(growth.maybeAskForReview('rhythm_share'));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(isTr
              ? 'Resim hazırlanamadı, bir daha dener misin?'
              : 'The picture could not be made, try again?'),
        ));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalette(context);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final media = MediaQuery.of(context);
    final week = _week;
    final hour = (week?.bestHour ?? DateTime.now().hour).toDouble() + 1;
    final shift = LiveRhythmRepository.instance.lastShift;
    final enough = week != null && week.done >= 3;

    return Scaffold(
      backgroundColor: palette.background,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          RhythmSky(
            hour: hour,
            from: hour - 4,
            height: media.padding.top + 170,
            builder: (context, ink) => AnnotatedRegion<SystemUiOverlayStyle>(
              value: ink.computeLuminance() > .5
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 24, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        tooltip:
                            MaterialLocalizations.of(context).backButtonTooltip,
                        color: ink,
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            isTr ? 'Haftanın ritmi' : 'Your week’s rhythm',
                            style: TextStyle(
                                color: ink,
                                fontSize: 24,
                                height: 1.15,
                                letterSpacing: -.5,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                child: week == null
                    ? const Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (!enough)
                            Text(
                              isTr
                                  ? 'Bu hafta ritmini çizecek kadar iz yok henüz. Alışkanlıklarını işaretledikçe hangi saatlerde daha çok iş çıkardığını burada göreceksin.'
                                  : 'There is not enough this week to draw your rhythm yet. As you tick off habits, you will see here when you get the most done.',
                              style: TextStyle(
                                  fontSize: 16,
                                  height: 1.5,
                                  color: palette.ink),
                            )
                          else ...[
                            Center(
                              child: FittedBox(
                                child: RepaintBoundary(
                                  key: _poster,
                                  child: WeekPoster(
                                      week: week,
                                      windows: _windows,
                                      isTr: isTr),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            for (final w in RhythmWindow.values)
                              _WindowLine(
                                window: w,
                                count: week.perWindow[w] ?? 0,
                                total: week.done,
                                isTr: isTr,
                              ),
                          ],
                          if (shift.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            Text(
                              isTr
                                  ? 'Ritmin seni izleyerek kaydı'
                                  : 'Your rhythm moved with you',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: palette.ink),
                            ),
                            const SizedBox(height: 8),
                            for (final e in shift.entries)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Text(
                                  isTr
                                      ? '${e.key.title(true)}: ${_start(e.value.$1)} → ${_start(e.value.$2)}'
                                      : '${e.key.title(false)}: ${_start(e.value.$1)} → ${_start(e.value.$2)}',
                                  style: TextStyle(
                                      fontSize: 15,
                                      height: 1.4,
                                      color: palette.ink),
                                ),
                              ),
                          ],
                          const SizedBox(height: 16),
                          Text(
                            isTr
                                ? 'Canlı Ritim, alışkanlıklarını hangi saatte işaretlediğine bakar ve haftada bir zaman dilimlerini sana doğru yarım adım kaydırır.'
                                : 'Live Rhythm looks at when you tick off your habits and, once a week, moves your windows half a step towards you.',
                            style: TextStyle(
                                fontSize: 13,
                                height: 1.45,
                                color: palette.muted),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: !enough
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 24, 16),
                child: FilledButton.icon(
                  key: _shareButton,
                  style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52)),
                  onPressed: _busy ? null : () => _share(isTr),
                  icon: _busy
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.ios_share_rounded),
                  label: Text(isTr ? 'Ritmini paylaş' : 'Share your rhythm'),
                ),
              ),
            ),
    );
  }

  static String _start(TimeRange r) =>
      RhythmInsights.clock(r.startHour * 60 + r.startMinute);
}

class _WindowLine extends StatelessWidget {
  const _WindowLine({
    required this.window,
    required this.count,
    required this.total,
    required this.isTr,
  });

  final RhythmWindow window;
  final int count, total;
  final bool isTr;

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalette(context);
    final share = total == 0 ? 0.0 : count / total;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(window.icon, color: window.color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(window.title(isTr),
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: palette.ink)),
                    ),
                    Text('$count',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: palette.ink)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: share,
                    minHeight: 6,
                    color: window.color,
                    backgroundColor: window.color.withValues(alpha: .15),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The week as a 4:5 picture: a 24-hour ring of what got done each hour.
class WeekPoster extends StatelessWidget {
  const WeekPoster({
    super.key,
    required this.week,
    required this.windows,
    required this.isTr,
  });

  static const width = 360.0;

  final WeekRhythm week;
  final Map<RhythmWindow, TimeRange> windows;
  final bool isTr;

  @override
  Widget build(BuildContext context) {
    const paper = Color(0xFFF6F1E7);
    const ink = Color(0xFF2E3B36);
    const muted = Color(0xFF6E7A72);
    final best = week.bestHour;
    final change = week.doneBefore == 0
        ? null
        : ((week.done - week.doneBefore) / week.doneBefore * 100).round();
    final locale = isTr ? 'tr' : 'en';
    final end = week.from.add(const Duration(days: 6));
    final dates =
        '${DateFormat.MMMd(locale).format(week.from)} – ${DateFormat.MMMd(locale).format(end)}';
    return MediaQuery.withNoTextScaling(
      child: Container(
        width: width,
        height: width * 5 / 4,
        color: paper,
        padding: const EdgeInsets.fromLTRB(26, 26, 26, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(dates.toUpperCase(),
                style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w600,
                    color: muted)),
            const SizedBox(height: 6),
            Text(
              best == null
                  ? (isTr ? 'Haftamın ritmi' : 'My week’s rhythm')
                  : (isTr
                      ? 'En verimli saatlerim ${_h(best)}–${_h(best + 2)}'
                      : 'My best hours: ${_h(best)}–${_h(best + 2)}'),
              style: const TextStyle(
                  fontSize: 22,
                  height: 1.2,
                  letterSpacing: -.4,
                  fontWeight: FontWeight.w600,
                  color: ink),
            ),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: CustomPaint(
                    painter: _RingPainter(
                        perHour: week.perHour, windows: windows, ink: ink),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${week.done}',
                              style: const TextStyle(
                                  fontSize: 40,
                                  height: 1,
                                  fontWeight: FontWeight.w600,
                                  color: ink)),
                          const SizedBox(height: 4),
                          Text(isTr ? 'adım atıldı' : 'steps taken',
                              style:
                                  const TextStyle(fontSize: 12, color: muted)),
                          if (change != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              change >= 0
                                  ? (isTr
                                      ? 'geçen haftadan %$change fazla'
                                      : '$change% more than last week')
                                  : (isTr
                                      ? 'geçen haftadan %${-change} az'
                                      : '${-change}% less than last week'),
                              style:
                                  const TextStyle(fontSize: 11, color: muted),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                for (final w in RhythmWindow.values)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                            color: w.color, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 5),
                      Text(w.title(isTr),
                          style: const TextStyle(fontSize: 10.5, color: ink)),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 10),
            const Text('Mira',
                style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600,
                    color: muted)),
          ],
        ),
      ),
    );
  }

  static String _h(int hour) => '${(hour % 24).toString().padLeft(2, '0')}:00';
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.perHour,
    required this.windows,
    required this.ink,
  });

  final List<int> perHour;
  final Map<RhythmWindow, TimeRange> windows;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final outer = size.shortestSide / 2 - 14;
    final inner = outer * .52;
    final most = math.max(1, RhythmInsights.maxOf(perHour));
    const step = 2 * math.pi / 24;
    final track = Paint()
      ..color = ink.withValues(alpha: .07)
      ..style = PaintingStyle.stroke
      ..strokeWidth = outer - inner;
    canvas.drawCircle(c, (outer + inner) / 2, track);
    for (var h = 0; h < 24; h++) {
      final angle = -math.pi / 2 + h * step + step / 2;
      final at = DateTime(2000, 1, 1, h, 30);
      final window = RhythmInsights.windowAt(windows, at);
      final color = window?.color ?? ink.withValues(alpha: .3);
      final n = perHour[h];
      final length = n == 0 ? 3.0 : 6 + (outer - inner - 6) * n / most;
      final paint = Paint()
        ..color = n == 0 ? color.withValues(alpha: .25) : color
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round;
      final dir = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(c + dir * inner, c + dir * (inner + length), paint);
    }
    // Hour marks at 0, 6, 12 and 18.
    for (final h in const [0, 6, 12, 18]) {
      final angle = -math.pi / 2 + h * step;
      final dir = Offset(math.cos(angle), math.sin(angle));
      final tp = TextPainter(
        text: TextSpan(
            text: h.toString().padLeft(2, '0'),
            style: TextStyle(fontSize: 10, color: ink.withValues(alpha: .6))),
        textDirection: ui.TextDirection.ltr,
      )..layout();
      tp.paint(
          canvas, c + dir * (outer + 9) - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.perHour != perHour || old.windows != windows || old.ink != ink;
}
