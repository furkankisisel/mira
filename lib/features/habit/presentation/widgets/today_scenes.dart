import 'dart:async';
import 'dart:io' as io;
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../design_system/nature/biome.dart';
import '../../../../design_system/nature/nature.dart';
import '../../../../design_system/nature/nature_form.dart';
import '../../../../design_system/nature/nature_sheet.dart';
import '../../../rhythm/presentation/widgets/sky_painter.dart';
import '../../../schedule/domain/schedule_event.dart';
import '../../../schedule/domain/weekly_schedule_repository.dart';
import '../../../vision/data/vision_model.dart';
import '../../../vision/data/vision_repository.dart';
import '../../domain/habit_repository.dart';
import 'today_widgets.dart';

double _hourNow() {
  final now = DateTime.now();
  return now.hour + now.minute / 60;
}

/// The goals that are still running.
List<Vision> runningVisions(List<Vision> all) {
  final today = DateUtils.dateOnly(DateTime.now());
  return [
    for (final goal in all)
      if (goal.endDate == null ||
          !DateUtils.dateOnly(goal.endDate!).isBefore(today))
        goal
  ];
}

/// How far a goal has come, from its habits and its steps. The same number
/// as on the goals page.
double visionProgress(Vision goal) =>
    VisionRepository.instance.progressOf(goal);

/// One goal on the Today page. Its plant grows with it. The person picks
/// which goal stands here; a tap opens the goals.
class VisionScene extends StatefulWidget {
  const VisionScene({super.key, required this.inset, required this.onOpen});
  final EdgeInsets inset;
  final VoidCallback onOpen;

  static const _key = 'today_vision_id';

  /// The goal that stands on the Today page, shared with the goals page.
  static final chosen = ValueNotifier<String?>(null);
  static bool _read = false;

  /// Reads the stored choice once.
  static Future<void> load() async {
    if (_read) return;
    _read = true;
    chosen.value ??= (await SharedPreferences.getInstance()).getString(_key);
  }

  /// Puts [id] on the Today page.
  static Future<void> show(String id) async {
    chosen.value = id;
    await (await SharedPreferences.getInstance()).setString(_key, id);
  }

  /// Dreams are drawn in the night sky of the theme's place.
  static const _hour = 21.5;
  static Color sky(BuildContext context) => Biome.at(context).tone(_hour).top;
  static const ink = Color(0xFFF6F3EC);

  @override
  State<VisionScene> createState() => _VisionSceneState();
}

class _VisionSceneState extends State<VisionScene> {
  @override
  void initState() {
    super.initState();
    // The goals are read when their page is first opened; this may be first.
    if (VisionRepository.instance.visions.isEmpty) {
      unawaited(VisionRepository.instance.initialize());
    }
    unawaited(VisionScene.load());
  }

  Future<void> _choose(List<Vision> goals, Vision now) async {
    final p = NaturePalette(context);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    unawaited(HapticFeedback.selectionClick());
    final picked = await showNatureSheet<String>(
      context,
      title: isTr ? 'Burada hangi hedef dursun?' : 'Which goal stands here?',
      builder: (sheet, _) => ChoiceList<String>(
        color: p.accent,
        selected: now.id,
        choices: [
          for (final goal in goals)
            FormChoice(goal.id, goal.title,
                leading: GoalCover(goal: goal, size: 40)),
        ],
        onSelected: (id) => Navigator.pop(sheet, id),
      ),
    );
    if (picked == null || !mounted) return;
    await VisionScene.show(picked);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable:
            Listenable.merge([HabitRepository.instance, VisionScene.chosen]),
        builder: (context, _) => StreamBuilder<List<Vision>>(
          stream: VisionRepository.instance.stream,
          initialData: VisionRepository.instance.visions,
          builder: (context, snap) => _scene(runningVisions(snap.data ?? [])),
        ),
      );

  Widget _scene(List<Vision> goals) {
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final seed = NaturePalette(context).seed;
    const ink = VisionScene.ink;
    final goal = goals.isEmpty
        ? null
        : goals.firstWhere((g) => g.id == VisionScene.chosen.value,
            orElse: () => goals.first);
    final progress = goal == null ? 0.0 : visionProgress(goal);
    final percent = (progress * 100).round();
    return Semantics(
      button: true,
      label: goal == null
          ? (isTr ? 'Bir hedef koy' : 'Set a goal')
          : '${goal.title}, ${isTr ? '%$percent' : '$percent%'}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onOpen,
        child: NatureClock(
          builder: (context, time) => CustomPaint(
            painter: DreamPainter(
                place: Biome.of(seed),
                grown: goal == null ? 0 : progress,
                time: time),
            child: Padding(
              padding: widget.inset.copyWith(left: 24, right: 24),
              child: Stack(
                children: [
                  FractionallySizedBox(
                    widthFactor: .66,
                    child: ExcludeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            goal?.title ??
                                (isTr ? 'Bir hayal kur' : 'Dream something'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: sceneTitle(ink),
                          ),
                          const SizedBox(height: 10),
                          if (goal != null)
                            Row(
                              children: [
                                GoalCover(goal: goal, size: 30),
                                const SizedBox(width: 10),
                                Text(
                                  isTr ? '%$percent' : '$percent%',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: ink.withValues(alpha: .82),
                                  ),
                                ),
                              ],
                            )
                          else
                            Icon(Icons.add_rounded,
                                size: 28, color: ink.withValues(alpha: .8)),
                        ],
                      ),
                    ),
                  ),
                  if (goals.length > 1)
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                        tooltip: isTr ? 'Hedefi değiştir' : 'Change goal',
                        onPressed: () => _choose(goals, goal!),
                        icon: Icon(Icons.swap_horiz_rounded,
                            color: ink.withValues(alpha: .8)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GoalCover extends StatelessWidget {
  const GoalCover({super.key, required this.goal, required this.size});
  final Vision goal;
  final double size;

  @override
  Widget build(BuildContext context) {
    final emoji = (goal.emoji ?? '').isEmpty ? '🎯' : goal.emoji!;
    final sign = Center(
      child: Text(emoji,
          textScaler: TextScaler.noScaling,
          style: TextStyle(fontSize: size * .5)),
    );
    final path = (goal.coverImage ?? '').trim();
    final ImageProvider? cover = path.isEmpty
        ? null
        : path.startsWith('http')
            ? NetworkImage(path)
            : path.startsWith('assets/')
                ? AssetImage(path)
                : FileImage(io.File(path)) as ImageProvider;
    return ClipOval(
      child: ColoredBox(
        color: Color(goal.colorValue).withValues(alpha: .3),
        child: SizedBox.square(
          dimension: size,
          child: cover == null
              ? sign
              : Image(
                  image: ResizeImage(cover, width: (size * 4).round()),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => sign,
                ),
        ),
      ),
    );
  }
}

/// A dream as a constellation over the place of the theme at night. Every
/// step towards the goal lights the next star; the last, largest star is the
/// dream itself and shines once it is reached.
class DreamPainter extends CustomPainter {
  DreamPainter({required this.place, required this.grown, required this.time})
      : super(repaint: time);
  final Biome place;
  final double grown;
  final Animation<double> time;

  static const _path = [
    (.07, .86), (.19, .77), (.31, .81), (.43, .69), (.53, .62), //
    (.62, .52), (.7, .5), (.77, .42), (.86, .4),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final tone = place.tone(VisionScene._hour);
    final t = time.value * 2 * math.pi;
    canvas.drawRect(
        box,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [tone.top, tone.bottom],
          ).createShader(box));

    // Far stars that twinkle.
    final random = math.Random(7);
    for (var i = 0; i < 46; i++) {
      final at = Offset(random.nextDouble() * size.width,
          random.nextDouble() * size.height * .85);
      final twinkle = .35 + .3 * math.sin(t * 2 + i * 1.7);
      canvas.drawCircle(at, .6 + random.nextDouble() * .9,
          Paint()..color = Colors.white.withValues(alpha: twinkle));
    }

    // Now and then a star falls.
    final fall = time.value * 3 % 1;
    if (fall < .12) {
      final k = fall / .12;
      final head =
          Offset(size.width * (.25 + .4 * k), size.height * (.1 + .16 * k));
      canvas.drawLine(
          head,
          head - Offset(size.width * .09, size.height * .036),
          Paint()
            ..shader = LinearGradient(colors: [
              Colors.white.withValues(alpha: .9 * (1 - k)),
              Colors.white.withValues(alpha: 0),
            ]).createShader(Rect.fromPoints(
                head, head - Offset(size.width * .09, size.height * .036)))
            ..strokeWidth = 1.6
            ..strokeCap = StrokeCap.round);
    }

    // The land of the place lies dark below.
    final top = size.height * .9;
    final land = Path()..moveTo(0, size.height);
    for (var i = 0; i <= 48; i++) {
      final u = i / 48;
      land.lineTo(size.width * u, place.farLine(u, top, 10, .4));
    }
    canvas.drawPath(
        land..lineTo(size.width, size.height), Paint()..color = tone.hillBack);

    final stars = [
      for (final (x, y) in _path) Offset(size.width * x, size.height * y)
    ];
    final n = stars.length - 1;
    final reached = grown.clamp(0.0, 1.0) * n;
    final lit = place.bloom;
    final line = Paint()
      ..color = lit.withValues(alpha: .75)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final faint = Paint()
      ..color = Colors.white.withValues(alpha: .16)
      ..strokeWidth = 1;
    for (var i = 0; i < n; i++) {
      canvas.drawLine(stars[i], stars[i + 1], faint);
      final part = (reached - i).clamp(0.0, 1.0);
      if (part > 0) {
        canvas.drawLine(
            stars[i], Offset.lerp(stars[i], stars[i + 1], part)!, line);
      }
    }
    for (var i = 0; i < n; i++) {
      final on = i <= reached;
      final glow = .5 + .5 * math.sin(t * 3 + i);
      if (on) {
        canvas.drawCircle(stars[i], 6 + glow * 2,
            Paint()..color = lit.withValues(alpha: .22));
      }
      canvas.drawCircle(
          stars[i],
          on ? 3 : 2,
          Paint()
            ..color = on ? Colors.white : Colors.white.withValues(alpha: .4));
    }

    // The dream.
    final dream = stars.last;
    final done = grown >= .999;
    final pulse = 1 + .15 * math.sin(t * 4);
    final r = (done ? 15.0 : 10.0) * pulse;
    canvas.drawCircle(
        dream, r * 1.6, Paint()..color = lit.withValues(alpha: done ? .3 : .1));
    final sparkle = Path();
    for (var i = 0; i < 8; i++) {
      final p = dream +
          Offset.fromDirection(
              i * math.pi / 4 - math.pi / 2, i.isEven ? r : r * .32);
      i == 0 ? sparkle.moveTo(p.dx, p.dy) : sparkle.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(sparkle..close(),
        Paint()..color = done ? lit : Colors.white.withValues(alpha: .55));
  }

  @override
  bool shouldRepaint(DreamPainter old) =>
      old.place != place || old.grown != grown;
}

/// The week on the Today page: a line of seven flags, one for each day,
/// coloured by what is planned, and the next things to come. Habits are
/// not here, they stand below. A tap opens the week.
class WeekScene extends StatefulWidget {
  const WeekScene({super.key, required this.inset, required this.onOpen});
  final EdgeInsets inset;
  final VoidCallback onOpen;

  /// The sky behind the flags.
  /// The sky of the hour.
  static Color sky(BuildContext context) => SkyTone.of(context, _hourNow()).top;

  @override
  State<WeekScene> createState() => _WeekSceneState();
}

class _WeekSceneState extends State<WeekScene> {
  static final _repo = WeeklyScheduleRepository.instance;

  @override
  void initState() {
    super.initState();
    unawaited(_repo.initialize());
  }

  DateTime get _monday {
    final now = DateUtils.dateOnly(DateTime.now());
    return now.subtract(Duration(days: now.weekday - 1));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _repo,
        builder: (context, _) {
          final events = [
            for (final e in _repo.getEventsForWeek(_monday))
              if (!e.isHabit) e
          ];
          return _scene(events);
        },
      );

  Widget _scene(List<ScheduleEvent> events) {
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final now = DateTime.now();
    final minutes = now.hour * 60 + now.minute;
    final next = [
      for (final e in events)
        if (e.dayOfWeek > now.weekday ||
            (e.dayOfWeek == now.weekday &&
                e.endHour * 60 + e.endMinute > minutes))
          e
    ]..sort((a, b) {
        final day = a.dayOfWeek.compareTo(b.dayOfWeek);
        return day != 0
            ? day
            : (a.startHour * 60 + a.startMinute)
                .compareTo(b.startHour * 60 + b.startMinute);
      });
    final days = isTr
        ? const ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz']
        : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final ink = WeekScene.sky(context).computeLuminance() < .28
        ? const Color(0xFFF6F3EC)
        : const Color(0xFF26302F);
    String when(ScheduleEvent e) {
      final time = '${e.startHour.toString().padLeft(2, '0')}:'
          '${e.startMinute.toString().padLeft(2, '0')}';
      return e.dayOfWeek == now.weekday
          ? time
          : '${days[e.dayOfWeek - 1]} $time';
    }

    final colors = <int, Color>{
      for (final e in events.reversed) e.dayOfWeek: e.color,
    };
    return Semantics(
      button: true,
      label: isTr ? 'Bu hafta' : 'This week',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onOpen,
        child: NatureClock(
          builder: (context, time) => CustomPaint(
            painter: _BuntingPainter(
              sky: WeekScene.sky(context),
              skyBottom: SkyTone.of(context, _hourNow()).bottom,
              line: ink.withValues(alpha: .45),
              empty: ink.withValues(alpha: .22),
              mark: NaturePalette(context).accent,
              colors: [for (var d = 1; d <= 7; d++) colors[d]],
              today: now.weekday - 1,
              time: time,
            ),
            child: Padding(
              padding: widget.inset.copyWith(left: 24, right: 24),
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (next.isEmpty)
                      Text(isTr ? 'Hafta boş' : 'A free week',
                          style: sceneTitle(ink))
                    else
                      for (final e in next.take(3))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                    color: e.color, shape: BoxShape.circle),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  '${e.emoji ?? ''} ${e.title}'.trim(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: ink),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(when(e),
                                  style: TextStyle(
                                      fontSize: 15,
                                      color: ink.withValues(alpha: .75))),
                            ],
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BuntingPainter extends CustomPainter {
  _BuntingPainter({
    required this.sky,
    required this.skyBottom,
    required this.line,
    required this.empty,
    required this.mark,
    required this.colors,
    required this.today,
    required this.time,
  }) : super(repaint: time);
  final Color sky;
  final Color skyBottom;
  final Color line;
  final Color empty;

  /// Today, when nothing is planned for it.
  final Color mark;
  final List<Color?> colors;
  final int today;
  final Animation<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    canvas.drawRect(
        box,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [sky, skyBottom],
          ).createShader(box));
    // A string hangs across the bottom, a flag for each day of the week.
    final y = size.height - 112;
    final sag = 16.0;
    double at(double u) => y + math.sin(u * math.pi) * sag;
    final path = Path()..moveTo(0, at(0));
    for (var i = 1; i <= 40; i++) {
      path.lineTo(size.width * i / 40, at(i / 40));
    }
    canvas.drawPath(
        path,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4);
    final t = time.value * 2 * math.pi;
    for (var d = 0; d < 7; d++) {
      final u = (d + 1) / 8;
      final x = size.width * u;
      final top = at(u);
      final w = d == today ? 30.0 : 22.0;
      final h = d == today ? 34.0 : 26.0;
      canvas
        ..save()
        ..translate(x, top)
        ..rotate(math.sin(t + d * .9) * .06);
      canvas.drawPath(
          Path()
            ..moveTo(-w / 2, 0)
            ..lineTo(w / 2, 0)
            ..lineTo(0, h)
            ..close(),
          Paint()..color = colors[d] ?? (d == today ? mark : empty));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BuntingPainter old) =>
      old.sky != sky ||
      old.skyBottom != skyBottom ||
      old.mark != mark ||
      old.today != today ||
      !_same(old.colors, colors) ||
      old.line != line;

  static bool _same(List<Color?> a, List<Color?> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return a.length == b.length;
  }
}
