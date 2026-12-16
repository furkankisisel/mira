import 'dart:async';
import 'dart:io' as io;
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../design_system/nature/nature.dart';
import '../../../design_system/nature/nature_form.dart';
import '../../../design_system/nature/nature_page.dart';
import '../../../design_system/nature/nature_sheet.dart';
import '../../../services/growth_service.dart';
import '../data/vision_model.dart';
import '../data/vision_repository.dart';
import 'vision_cards.dart';

/// The looks a shared board can have.
enum BoardLook { collage, night, words }

/// Opens the page that turns the goals into one picture to post.
Future<void> shareVisionBoard(BuildContext context, List<Vision> goals) =>
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => VisionShareScreen(goals: goals),
    ));

/// The words that go with a shared board, before the store link.
String shareText({required bool isTr, required int year}) => isTr
    ? '$year vizyon panom ✨ #visionboard #$year #mira$year'
    : 'My $year vision board ✨ #visionboard #$year #mira$year';

/// The year a board is for: in the last weeks of a year, the next one.
int boardYear([DateTime? now]) {
  final d = now ?? DateTime.now();
  return d.month == 12 ? d.year + 1 : d.year;
}

class VisionShareScreen extends StatefulWidget {
  const VisionShareScreen({super.key, required this.goals});
  final List<Vision> goals;

  @override
  State<VisionShareScreen> createState() => _VisionShareScreenState();
}

class _VisionShareScreenState extends State<VisionShareScreen> {
  final _poster = GlobalKey();
  final _shareButton = GlobalKey();
  var _look = BoardLook.collage;
  var _story = true;
  var _progress = false;
  var _busy = false;
  late final Set<String> _picked = {
    for (final g in widget.goals.take(6)) g.id,
  };

  bool get _isTr => Localizations.localeOf(context).languageCode == 'tr';

  List<Vision> get _goals => [
        for (final g in widget.goals)
          if (_picked.contains(g.id)) g
      ];

  Future<void> _share() async {
    if (_busy) return;
    setState(() => _busy = true);
    final isTr = _isTr;
    try {
      for (final g in _goals) {
        final image = boardImageOf(g);
        if (image == null) continue;
        try {
          await precacheImage(image, context);
        } catch (_) {}
      }
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          _poster.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image =
          await boundary.toImage(pixelRatio: 1080 / BoardPoster.width);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (bytes == null) return;
      final dir = await getTemporaryDirectory();
      final file = io.File(
          '${dir.path}/mira_vision_board_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
      if (!mounted) return;
      final box = _shareButton.currentContext?.findRenderObject() as RenderBox?;
      final year = boardYear();
      final result = await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        text: '${shareText(isTr: isTr, year: year)}\n'
            '${GrowthService.storeLink}',
        sharePositionOrigin:
            box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ));
      final growth = GrowthService.instance;
      unawaited(growth.log('share', {
        'what': 'vision_board',
        'format': _story ? 'story' : 'post',
        'look': _look.name,
        'goals': _goals.length,
        'result': result.status.name,
      }));
      if (result.status != ShareResultStatus.dismissed) {
        unawaited(growth.maybeAskForReview('vision_share'));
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

  Future<void> _chooseGoals() async {
    final isTr = _isTr;
    await showNatureSheet<void>(
      context,
      title: isTr ? 'Panoda neler olsun?' : 'What goes on the board?',
      detail: isTr ? 'En fazla 6 hedef sığar.' : 'Up to 6 goals fit.',
      builder: (sheet, setSheet) {
        final p = NaturePalette(context);
        return Column(
          children: [
            for (final g in widget.goals)
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  final on = _picked.contains(g.id);
                  if (!on && _picked.length >= 6) return;
                  setSheet(() => on ? _picked.remove(g.id) : _picked.add(g.id));
                  setState(() {});
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Row(
                    children: [
                      Text((g.emoji ?? '').isEmpty ? '✨' : g.emoji!,
                          style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 14),
                      Expanded(child: Text(g.title, style: FormText.option(p))),
                      ChoiceRing(
                          selected: _picked.contains(g.id),
                          color: Color(g.colorValue)),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final isTr = _isTr;
    final goals = _goals;
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SceneBar(
              ink: p.ink,
              title: Text(
                isTr ? 'Panonu paylaş' : 'Share your board',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -.3,
                    color: p.ink),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: Center(
                  child: FittedBox(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withValues(alpha: .28),
                              blurRadius: 30,
                              offset: const Offset(0, 14)),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: RepaintBoundary(
                          key: _poster,
                          child: BoardPoster(
                            goals: goals,
                            look: _look,
                            story: _story,
                            progress: _progress,
                            tr: isTr,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(
                  24, 18, 24, MediaQuery.paddingOf(context).bottom + 16),
              decoration: BoxDecoration(
                color: p.card,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final (look, name) in [
                          (BoardLook.collage, isTr ? 'Kolaj' : 'Collage'),
                          (BoardLook.night, isTr ? 'Gece' : 'Night'),
                          (BoardLook.words, isTr ? 'Sözler' : 'Words'),
                        ]) ...[
                          ChoicePill(
                            label: name,
                            selected: _look == look,
                            color: p.accent,
                            onTap: () => setState(() => _look = look),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextTabs(
                    labels: isTr
                        ? const ['Hikâye 9:16', 'Gönderi 4:5']
                        : const ['Story 9:16', 'Post 4:5'],
                    selected: _story ? 0 : 1,
                    onSelected: (i) => setState(() => _story = i == 0),
                    color: p.accent,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                            isTr ? 'İlerlemeyi göster' : 'Show progress',
                            style: FormText.option(p)),
                      ),
                      NatureSwitch(
                        value: _progress,
                        label: isTr ? 'İlerlemeyi göster' : 'Show progress',
                        onChanged: (v) => setState(() => _progress = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton.filledTonal(
                        tooltip: isTr ? 'Hedefleri seç' : 'Pick the goals',
                        onPressed:
                            widget.goals.length > 1 ? _chooseGoals : null,
                        icon: const Icon(Icons.checklist_rounded),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          key: _shareButton,
                          onPressed: goals.isEmpty || _busy ? null : _share,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(54),
                            shape: const StadiumBorder(),
                          ),
                          icon: _busy
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.ios_share_rounded),
                          label: Text(
                            isTr ? 'Paylaş' : 'Share',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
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

/// The picture of a goal, when it has one that can be read.
ImageProvider? boardImageOf(Vision goal) {
  final path = (goal.coverImage ?? '').trim();
  if (path.isEmpty) return null;
  if (path.startsWith('http')) return NetworkImage(path);
  if (path.startsWith('assets/')) return AssetImage(path);
  final file = io.File(path);
  return file.existsSync() ? FileImage(file) : null;
}

/// The board as one picture, drawn at [width] points wide.
class BoardPoster extends StatelessWidget {
  const BoardPoster({
    super.key,
    required this.goals,
    required this.look,
    required this.story,
    required this.progress,
    required this.tr,
  });

  static const width = 360.0;
  final List<Vision> goals;
  final BoardLook look;
  final bool story;
  final bool progress;
  final bool tr;

  @override
  Widget build(BuildContext context) {
    final height = story ? width * 16 / 9 : width * 5 / 4;
    final year = boardYear();
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: SizedBox(
        width: width,
        height: height,
        child: switch (look) {
          BoardLook.collage => _Collage(
              goals: goals,
              year: year,
              story: story,
              progress: progress,
              tr: tr),
          BoardLook.night => _Night(
              goals: goals,
              year: year,
              story: story,
              progress: progress,
              tr: tr),
          BoardLook.words => _Words(
              goals: goals,
              year: year,
              story: story,
              progress: progress,
              tr: tr),
        },
      ),
    );
  }
}

String _percent(Vision g, bool tr) {
  final n = (VisionRepository.instance.progressOf(g) * 100).round();
  return tr ? '%$n' : '$n%';
}

class _Signature extends StatelessWidget {
  const _Signature({required this.color, required this.tr});
  final Color color;
  final bool tr;

  @override
  Widget build(BuildContext context) => Text(
        tr ? 'mira ile hazırlandı' : 'made with mira',
        textAlign: TextAlign.center,
        style: TextStyle(
            fontSize: 9.5,
            letterSpacing: 1.6,
            fontWeight: FontWeight.w600,
            color: color),
      );
}

/// Photos pinned on paper, each with a piece of tape.
class _Collage extends StatelessWidget {
  const _Collage({
    required this.goals,
    required this.year,
    required this.story,
    required this.progress,
    required this.tr,
  });
  final List<Vision> goals;
  final int year;
  final bool story;
  final bool progress;
  final bool tr;

  static const paper = Color(0xFFF2EBDF);
  static const ink = Color(0xFF2B2622);

  @override
  Widget build(BuildContext context) {
    final shown = goals.take(story ? 6 : 4).toList();
    final columns = shown.length <= 1 ? 1 : 2;
    final rows = (shown.length / columns).ceil().clamp(1, 3);
    final habits = <String>{
      for (final g in shown)
        for (final h in goalHabits(g)) h.title,
    }.take(5).toList();
    final roomy = rows < (story ? 3 : 2) && habits.isNotEmpty;
    return ColoredBox(
      color: paper,
      child: Padding(
        padding: EdgeInsets.fromLTRB(22, story ? 46 : 26, 22, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$year',
                style: const TextStyle(
                    fontSize: 64,
                    height: .95,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -3,
                    color: ink)),
            Text(tr ? 'vizyon panom' : 'vision board',
                style: TextStyle(
                    fontSize: 20,
                    fontStyle: FontStyle.italic,
                    letterSpacing: -.3,
                    color: ink.withValues(alpha: .7))),
            const SizedBox(height: 14),
            Expanded(
              flex: roomy ? 3 : 1,
              child: LayoutBuilder(builder: (context, box) {
                final w = box.maxWidth / columns;
                final h = box.maxHeight / rows;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (final (i, g) in shown.indexed)
                      Positioned(
                        left: (i % columns) * w,
                        top: (i ~/ columns) * h,
                        width: w,
                        height: h,
                        child: Transform.rotate(
                          angle: [-.06, .05, .035, -.045, -.03, .06][i % 6],
                          child: Padding(
                            padding: const EdgeInsets.all(7),
                            child:
                                _Polaroid(goal: g, progress: progress, tr: tr),
                          ),
                        ),
                      ),
                  ],
                );
              }),
            ),
            if (roomy)
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 22, 4, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr ? 'her gün' : 'every day',
                          style: TextStyle(
                              fontSize: 15,
                              fontStyle: FontStyle.italic,
                              color: ink.withValues(alpha: .6))),
                      const SizedBox(height: 6),
                      for (final h in habits)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text('— $h',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -.4,
                                  color: ink)),
                        ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 10),
            _Signature(color: ink.withValues(alpha: .45), tr: tr),
          ],
        ),
      ),
    );
  }
}

class _Polaroid extends StatelessWidget {
  const _Polaroid(
      {required this.goal, required this.progress, required this.tr});
  final Vision goal;
  final bool progress;
  final bool tr;

  @override
  Widget build(BuildContext context) {
    final color = Color(goal.colorValue);
    final image = boardImageOf(goal);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(3),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: .16),
                    blurRadius: 8,
                    offset: const Offset(0, 4)),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(7, 7, 7, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ClipRect(
                      child: image == null
                          ? _Tile(goal: goal, color: color)
                          : Image(
                              image: image,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  _Tile(goal: goal, color: color),
                            ),
                    ),
                  ),
                  SizedBox(
                    height: 34,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            goal.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 11.5,
                                height: 1.15,
                                fontWeight: FontWeight.w600,
                                color: _Collage.ink),
                          ),
                        ),
                        if (progress)
                          Text(_percent(goal, tr),
                              style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color.lerp(color, Colors.black, .35))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // The tape.
        Positioned(
          top: -7,
          left: 0,
          right: 0,
          child: Center(
            child: Transform.rotate(
              angle: .08,
              child: Container(
                width: 44,
                height: 14,
                color: const Color(0xFFE9D9A6).withValues(alpha: .82),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.goal, required this.color});
  final Vision goal;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(color, Colors.white, .35)!,
              Color.lerp(color, Colors.black, .1)!,
            ],
          ),
        ),
        child: Center(
          child: Text((goal.emoji ?? '').isEmpty ? '✨' : goal.emoji!,
              style: const TextStyle(fontSize: 36)),
        ),
      );
}

/// Every goal is a star in a night sky, the farther along the brighter.
class _Night extends StatelessWidget {
  const _Night({
    required this.goals,
    required this.year,
    required this.story,
    required this.progress,
    required this.tr,
  });
  final List<Vision> goals;
  final int year;
  final bool story;
  final bool progress;
  final bool tr;

  static const ink = Color(0xFFF6F3EC);

  @override
  Widget build(BuildContext context) {
    final shown = goals.take(story ? 6 : 5).toList();
    return CustomPaint(
      painter: _NightPainter(seed: goals.length),
      child: Padding(
        padding: EdgeInsets.fromLTRB(26, story ? 54 : 30, 26, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr ? '$year için\ndileklerim' : 'Wishes\nfor $year',
                style: const TextStyle(
                    fontSize: 38,
                    height: 1.05,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1.4,
                    color: ink)),
            const Spacer(),
            for (final g in shown)
              Padding(
                padding: EdgeInsets.only(bottom: story ? 16 : 10),
                child: Row(
                  children: [
                    _Star(
                        color: Color.lerp(
                            Color(g.colorValue), const Color(0xFFFFF1C9), .45)!,
                        size:
                            10 + 10 * VisionRepository.instance.progressOf(g)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        '${(g.emoji ?? '').isEmpty ? '' : '${g.emoji}  '}${g.title}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                            letterSpacing: -.2,
                            color: ink),
                      ),
                    ),
                    if (progress)
                      Text(_percent(g, tr),
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: ink.withValues(alpha: .7))),
                  ],
                ),
              ),
            SizedBox(height: story ? 40 : 12),
            _Signature(color: ink.withValues(alpha: .45), tr: tr),
          ],
        ),
      ),
    );
  }
}

class _Star extends StatelessWidget {
  const _Star({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 22,
        child: Center(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(
                    color: color.withValues(alpha: .7),
                    blurRadius: size,
                    spreadRadius: size * .2),
              ],
            ),
          ),
        ),
      );
}

class _NightPainter extends CustomPainter {
  const _NightPainter({required this.seed});
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0E1630), Color(0xFF2A2350), Color(0xFF5A3F63)],
          stops: [0, .62, 1],
        ).createShader(rect),
    );
    final random = math.Random(7 + seed);
    final dot = Paint();
    for (var i = 0; i < 140; i++) {
      final o = Offset(random.nextDouble() * size.width,
          random.nextDouble() * size.height * .9);
      dot.color =
          Colors.white.withValues(alpha: .25 + random.nextDouble() * .6);
      canvas.drawCircle(o, .4 + random.nextDouble() * 1.1, dot);
    }
    // A moon behind the words.
    final moon = Offset(size.width * .8, size.height * .14);
    canvas.drawCircle(moon, 30,
        Paint()..color = const Color(0xFFFFF1C9).withValues(alpha: .9));
    canvas.drawCircle(moon + const Offset(11, -6), 27,
        Paint()..color = const Color(0xFF131B36));
    // The hills at the bottom.
    final hill = Path()..moveTo(0, size.height);
    for (var x = 0.0; x <= size.width; x += 4) {
      hill.lineTo(
          x,
          size.height * .93 +
              math.sin(x / size.width * 4 + 1) * size.height * .018);
    }
    hill
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(hill, Paint()..color = const Color(0xFF1B1530));
  }

  @override
  bool shouldRepaint(_NightPainter old) => old.seed != seed;
}

/// Big words on colour, one goal after another.
class _Words extends StatelessWidget {
  const _Words({
    required this.goals,
    required this.year,
    required this.story,
    required this.progress,
    required this.tr,
  });
  final List<Vision> goals;
  final int year;
  final bool story;
  final bool progress;
  final bool tr;

  @override
  Widget build(BuildContext context) {
    final shown = goals.take(story ? 6 : 4).toList();
    final first =
        shown.isEmpty ? const Color(0xFF7A5C93) : Color(shown.first.colorValue);
    final ground = Color.lerp(first, const Color(0xFF1D1A17), .72)!;
    const ink = Color(0xFFF6F3EC);
    return ColoredBox(
      color: ground,
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, story ? 50 : 28, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr ? '$year BENİM YILIM' : '$year IS MY YEAR',
                style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 3,
                    fontWeight: FontWeight.w700,
                    color: ink.withValues(alpha: .7))),
            const SizedBox(height: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final g in shown)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Flexible(
                            child: Text(
                              g.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: story ? 34 : 28,
                                  height: 1.02,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1.2,
                                  color: Color.lerp(
                                      Color(g.colorValue), ink, .45)),
                            ),
                          ),
                          if (progress) ...[
                            const SizedBox(width: 8),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(_percent(g, tr),
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: ink.withValues(alpha: .6))),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Text(
              tr ? 'Her gün küçük bir adım.' : 'One small step a day.',
              style: TextStyle(
                  fontSize: 15,
                  fontStyle: FontStyle.italic,
                  color: ink.withValues(alpha: .75)),
            ),
            const SizedBox(height: 14),
            _Signature(color: ink.withValues(alpha: .4), tr: tr),
          ],
        ),
      ),
    );
  }
}
