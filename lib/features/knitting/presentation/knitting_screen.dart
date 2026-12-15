import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../design_system/nature/nature.dart';
import '../../../design_system/nature/nature_form.dart';
import '../../../design_system/nature/nature_page.dart';
import '../../../design_system/nature/nature_sheet.dart';
import '../../onboarding/presentation/onboarding_story_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/growth_service.dart';
import '../../mood/mood_screen.dart';
import '../../mood/presentation/mood_labels.dart';
import '../../mood/presentation/mood_tone.dart';
import '../knitting_model.dart';
import '../knitting_repository.dart';
import 'knit_garment.dart';
import 'knit_motif.dart';
import 'knitting_labels.dart';

/// The knitting basket: what is on the needles, what today added to it, and
/// the wardrobe with everything that was finished.
class KnittingScreen extends StatefulWidget {
  const KnittingScreen({super.key});

  @override
  State<KnittingScreen> createState() => _KnittingScreenState();
}

class _KnittingScreenState extends State<KnittingScreen> {
  final _basket = KnittingRepository.instance;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _basket.initialize().then((_) {
      if (mounted) setState(() => _ready = true);
    });
  }

  Future<void> _choose() async {
    final words = KnitWords(context);
    var kind = _basket.piece.kind;
    final changed = await showNatureSheet<bool>(
      context,
      title: words.tr ? 'Ne örelim?' : 'What shall we knit?',
      detail: words.tr
          ? 'Rengini ruh halin, desenini son kaydın verir. Attığın ilmekler durur.'
          : 'Your mood gives the colour, your last entry the pattern. Your stitches stay.',
      builder: (context, setState) {
        final p = NaturePalette(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: KnitGarment(_sample(kind), size: 172)),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final value in GarmentKind.values)
                  ChoicePill(
                    label: words.name(value),
                    color: p.accent,
                    selected: value == kind,
                    onTap: () => setState(() => kind = value),
                  ),
              ],
            ),
          ],
        );
      },
      action: words.tr ? 'Bunu ör' : 'Knit this',
      onAction: () => true,
    );
    if (changed ?? false) await _basket.choose(kind);
  }

  /// How [kind] looks finished in the yarn and pattern of now.
  KnitPiece _sample(GarmentKind kind) => KnitPiece(
        kind: kind,
        yarn: _basket.piece.yarn,
        motif: _basket.piece.motif,
        size: 1,
        runs: [
          KnitRun(
              day: '', stitches: 1, tone: _basket.tone, emoji: _basket.emoji)
        ],
        finished: '',
      );

  Future<void> _hangUp() async {
    HapticFeedback.mediumImpact();
    GrowthService.instance.log('knit_finished');
    await _basket.hangUp();
    unawaited(GrowthService.instance.maybeAskForReview('knit_finished'));
  }

  final _sceneKey = GlobalKey();

  void _share(KnitPiece piece, KnitWords words) {
    GrowthService.instance.sharePicture(
      boundary: _sceneKey,
      what: 'knitting',
      text: words.tr
          ? 'Alışkanlıklarımla ${piece.days} günde bir ${words.name(piece.kind).toLowerCase()} ördüm. Her şerit bir günüm.'
          : 'I knitted this out of my habits in ${piece.days} ${piece.days == 1 ? 'day' : 'days'}. Every band is one of my days.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return Scaffold(
      body: ListenableBuilder(
        listenable: _basket,
        builder: (context, _) {
          final words = KnitWords(context);
          final wardrobe = [
            for (final piece in _basket.finished.reversed)
              if (piece.hung) piece
          ];
          return ScenePage(
            sky: KnitScene.sky(p),
            darkSky: p.dark,
            sceneHeight: 330,
            children: [
              RepaintBoundary(key: _sceneKey, child: _scene(p, words)),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _title(p, words),
                    FormSection(
                      title:
                          words.tr ? 'Bugünün ilmekleri' : 'Today\'s stitches',
                      detail: words.tr
                          ? 'Gün kaçırırsan örgün sökülmez, seni bekler.'
                          : 'Skip a day and nothing unravels. It waits for you.',
                      child: _today(p, words),
                    ),
                    FormSection(
                      title: words.tr ? 'Dolabın' : 'Your wardrobe',
                      detail: wardrobe.isEmpty
                          ? (words.tr
                              ? 'Biten her parça buraya asılır.'
                              : 'Everything you finish hangs here.')
                          : (words.tr
                              ? '${wardrobe.length} parça. Her şerit bir günün.'
                              : '${wardrobe.length == 1 ? '1 piece' : '${wardrobe.length} pieces'}. Every band is one of your days.'),
                      child: const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
              for (var i = 0; i == 0 || i < wardrobe.length; i += 3)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 22),
                  child: _Rail(
                    pieces: wardrobe.skip(i).take(3).toList(),
                    onTap: _show,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _scene(NaturePalette p, KnitWords words) {
    final piece = _basket.current;
    // As long as the rows take that are new since the last visit.
    final fresh = piece.stitches - _basket.shown;
    final clock = MediaQuery.paddingOf(context).top;
    return ClipPath(
      clipper: const ShoreClipper(),
      child: SizedBox(
        height: clock + 372,
        child: TweenAnimationBuilder<double>(
          key: ValueKey((_ready, _basket.finished.length, piece.finished)),
          tween: Tween(begin: _basket.shown / piece.size, end: piece.progress),
          duration: growTime(context, (700 + fresh * 45).clamp(700, 4200)),
          curve: Curves.easeInOutSine,
          onEnd: () {
            if (_ready) _basket.markShown();
          },
          builder: (context, progress, child) => KnitScene(
            piece: piece,
            progress: progress,
            ground: 78,
            yarn: piece.finished == null ? yarnOf(piece, _basket.tone) : null,
            basket: (size) => Rect.fromLTWH(20, size.height - 112, 92, 76),
            garment: (size) {
              const side = 232.0;
              return Rect.fromLTWH(
                  (size.width - side) / 2, clock + 62, side, side);
            },
            child: child!,
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: SceneBar(
              ink: p.ink,
              title: Text(
                words.tr ? 'Örgü sepeti' : 'Knitting basket',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -.3,
                    color: p.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _title(NaturePalette p, KnitWords words) {
    final piece = _basket.current;
    final done = piece.finished != null;
    final locale = Localizations.localeOf(context).toString();
    final String detail;
    if (done) {
      detail = _story(piece, words);
    } else {
      final percent =
          NumberFormat.percentPattern(locale).format(piece.progress);
      final days = piece.runs.isEmpty
          ? 0
          : ((piece.size - piece.stitches) * piece.days / piece.stitches)
              .ceil();
      detail = piece.runs.isEmpty
          ? (words.tr
              ? 'İlk ilmek için bir alışkanlığını tamamla.'
              : 'Complete a habit for the first stitch.')
          : words.tr
              ? '$percent tamam, bu hızla $days günde biter.'
              : '$percent done, about $days more ${days == 1 ? 'day' : 'days'} at this pace.';
    }
    return Column(
      children: [
        Text(
          words.title(piece),
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 28,
              height: 1.2,
              fontWeight: FontWeight.w600,
              letterSpacing: -.9,
              color: p.ink),
        ),
        const SizedBox(height: 4),
        BalancedText(detail,
            center: true, style: FormText.detail(p).copyWith(fontSize: 16)),
        const SizedBox(height: 14),
        if (done) ...[
          OnboardingAction(
            label: words.tr ? 'Dolaba as' : 'Hang it in the wardrobe',
            onPressed: _hangUp,
          ),
          const SizedBox(height: 10),
          ChoicePill(
            label: words.tr ? 'Paylaş' : 'Share',
            icon: Icons.ios_share_rounded,
            color: p.accent,
            onTap: () => _share(piece, words),
          ),
        ]
        else
          ChoicePill(
            label: words.tr ? 'Modeli değiştir' : 'Change the garment',
            icon: Icons.checkroom_outlined,
            color: p.accent,
            onTap: _choose,
          ),
      ],
    );
  }

  String _story(KnitPiece piece, KnitWords words) {
    final parts = [
      if (piece.habits > 0) words.habits(piece.habits),
      if (piece.minutes > 0) words.focus(piece.minutes),
      if (piece.entries > 0) words.entries(piece.entries),
    ];
    return words.tr
        ? '${piece.days} günde ördün: ${parts.join(', ')}.'
        : 'Knitted on ${piece.days} ${piece.days == 1 ? 'day' : 'days'}: ${parts.join(', ')}.';
  }

  Widget _today(NaturePalette p, KnitWords words) {
    final l10n = AppLocalizations.of(context);
    final day = _basket.today;
    final tone = _basket.tone, emoji = _basket.emoji;
    final yarn = yarnOf(_basket.piece, tone);
    final moves = words.tr ? 'Örgüyü ilerletir' : 'Moves the knitting on';
    final lines = <(Widget, String, String, Widget?, VoidCallback?)>[
      (
        _Ball(yarn),
        day.habits.isEmpty
            ? (words.tr ? 'Alışkanlıklar' : 'Habits')
            : words.habits(day.habits.length),
        moves,
        _count(p, day.habitStitches),
        null,
      ),
      (
        _Ball(yarn),
        day.minutes == 0
            ? (words.tr ? 'Odak süresi' : 'Focus time')
            : words.focus(day.minutes),
        moves,
        _count(p, day.focusStitches),
        null,
      ),
      (
        tone == null ? _Ball(p.empty) : MoodSwatch(tone, size: 32),
        tone == null
            ? (words.tr ? 'Ruh hali' : 'Mood')
            : '${words.tr ? 'Ruh halin' : 'Your mood'}: ${MoodTone.level(tone).label(l10n)}',
        words.tr ? 'İpin rengini verir' : 'Gives the colour of the yarn',
        Icon(Icons.chevron_right_rounded, size: 24, color: p.muted),
        () => Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => const MoodScreen())),
      ),
      (
        CustomPaint(
          size: const Size.square(32),
          painter: _PatternPainter(
              emoji == null
                  ? KnitPattern.builtIn[_basket.piece.motif]!
                  : EmojiPatterns.of(emoji) ??
                      KnitPattern.builtIn[_basket.piece.motif]!,
              yarn),
        ),
        emoji == null
            ? (words.tr ? 'Finans kaydı' : 'Finance entry')
            : (words.tr ? 'Son kaydın $emoji' : 'Your last entry $emoji'),
        words.tr
            ? 'Deseni verir, tutar önemli değil'
            : 'Gives the pattern, whatever the amount',
        null,
        null,
      ),
    ];
    return Material(
      color: p.card,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, (leading, label, detail, trailing, onTap))
              in lines.indexed) ...[
            if (i > 0)
              Divider(
                  height: 1,
                  thickness: 1,
                  indent: 64,
                  endIndent: 18,
                  color: p.line),
            InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 13, 14, 13),
                child: Row(
                  children: [
                    SizedBox.square(dimension: 32, child: leading),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: FormText.option(p)),
                          Text(detail, style: FormText.detail(p)),
                        ],
                      ),
                    ),
                    if (trailing != null) ...[
                      const SizedBox(width: 12),
                      trailing,
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _count(NaturePalette p, int stitches) => Padding(
        padding: const EdgeInsets.only(right: 4),
        child: Text(
          stitches == 0 ? '0' : '+$stitches',
          style: FormText.heading(p)
              .copyWith(color: stitches == 0 ? p.muted : p.ink),
        ),
      );

  void _show(KnitPiece piece) {
    final words = KnitWords(context);
    final locale = Localizations.localeOf(context).toString();
    String date(String day) =>
        DateFormat.MMMMd(locale).format(DateTime.parse(day));
    final from = date(piece.started ?? piece.finished!),
        to = date(piece.finished!);
    showNatureSheet<void>(
      context,
      title: words.name(piece.kind),
      detail: from == to ? to : '$from - $to',
      builder: (context, _) => Column(
        children: [
          KnitGarment(piece, size: 250),
          const SizedBox(height: 18),
          BalancedText(_story(piece, words),
              center: true,
              style: FormText.option(NaturePalette(context))
                  .copyWith(height: 1.4)),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _Ball extends StatelessWidget {
  const _Ball(this.color);
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size.square(32), painter: _BallPainter(color));
}

class _BallPainter extends CustomPainter {
  _BallPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => paintYarnBall(
      canvas, size.center(Offset.zero), size.shortestSide / 2, color);

  @override
  bool shouldRepaint(_BallPainter old) => old.color != color;
}

/// A round piece of fabric with the pattern on it.
class _PatternPainter extends CustomPainter {
  _PatternPainter(this.pattern, this.yarn)
      : super(repaint: EmojiPatterns.ready);
  final KnitPattern pattern;
  final Color yarn;

  @override
  void paint(Canvas canvas, Size size) =>
      paintPatternSwatch(canvas, Offset.zero & size, pattern, yarn);

  @override
  bool shouldRepaint(_PatternPainter old) =>
      old.pattern != pattern || old.yarn != yarn;
}

/// One rail of the wardrobe with room for three.
class _Rail extends StatelessWidget {
  const _Rail({required this.pieces, required this.onTap});
  final List<KnitPiece> pieces;
  final ValueChanged<KnitPiece> onTap;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final words = KnitWords(context);
    return LayoutBuilder(builder: (context, box) {
      final cell = box.maxWidth / 3;
      final side = math.min(cell - 10, 150.0);
      return CustomPaint(
        painter: _RailPainter(p, pieces.length),
        child: SizedBox(
          height: side + 34,
          child: Row(
            children: [
              for (var i = 0; i < 3; i++)
                SizedBox(
                  width: cell,
                  child: i >= pieces.length
                      ? null
                      : Semantics(
                          button: true,
                          label: words.name(pieces[i].kind),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => onTap(pieces[i]),
                            child: Padding(
                              padding: const EdgeInsets.only(top: 30),
                              child: Center(
                                  child: KnitGarment(pieces[i], size: side)),
                            ),
                          ),
                        ),
                ),
            ],
          ),
        ),
      );
    });
  }
}

class _RailPainter extends CustomPainter {
  _RailPainter(this.p, this.count);
  final NaturePalette p;
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    final wood = p.dark ? const Color(0xFF9A7850) : const Color(0xFFC79D68);
    for (var i = 0; i < 3; i++) {
      final x = size.width * (i + .5) / 3;
      final hook = Paint()
        ..color = p.ink.withValues(alpha: i < count ? .5 : .24)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(
          Path()
            ..moveTo(x - 4, 8)
            ..arcToPoint(Offset(x + 4, 8), radius: const Radius.circular(4))
            ..quadraticBezierTo(x + 4, 14, x, 17)
            ..lineTo(x, 22)
            ..moveTo(x, 22)
            ..lineTo(x - 26, 38)
            ..moveTo(x, 22)
            ..lineTo(x + 26, 38),
          hook);
      if (i >= count) {
        canvas.drawLine(Offset(x - 26, 38), Offset(x + 26, 38), hook);
      }
    }
    canvas.drawLine(
        const Offset(3, 7),
        Offset(size.width - 3, 7),
        Paint()
          ..color = wood
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_RailPainter old) =>
      old.count != count || old.p.dark != p.dark;
}

/// The way to the basket on the profile page: what was finished last and what
/// is on the needles.
class KnittingShelf extends StatelessWidget {
  const KnittingShelf({super.key});

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final words = KnitWords(context);
    final basket = KnittingRepository.instance;
    return ListenableBuilder(
      listenable: basket,
      builder: (context, _) {
        final pieces = [
          basket.piece,
          ...basket.finished.reversed.take(2),
        ];
        final count = basket.finished.length;
        return Material(
          color: p.card,
          borderRadius: BorderRadius.circular(22),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const KnittingScreen())),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
              child: Column(
                children: [
                  LayoutBuilder(
                    builder: (context, box) => Row(
                      children: [
                        for (var i = 0; i < 3; i++)
                          SizedBox(
                            width: box.maxWidth / 3,
                            child: i < pieces.length
                                ? Center(
                                    child: KnitGarment(pieces[i],
                                        size: math.min(
                                            box.maxWidth / 3 - 10, 110)))
                                : null,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(words.title(basket.current),
                                  style: FormText.option(p)),
                              Text(
                                count == 0
                                    ? (words.tr
                                        ? 'İlk parçan iğnelerde'
                                        : 'Your first piece is on the needles')
                                    : (words.tr
                                        ? '$count parça bitirdin'
                                        : '$count finished so far'),
                                style: FormText.detail(p),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded,
                          size: 24, color: p.muted),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
