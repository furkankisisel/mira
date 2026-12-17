import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';

import '../../design_system/nature/nature.dart';
import '../../design_system/nature/nature_sheet.dart';
import '../../services/growth_service.dart';
import 'dream_album.dart';
import 'dream_canvas.dart';
import 'dream_create.dart';
import 'dream_editor_screen.dart';
import 'dream_model.dart';
import 'dream_repository.dart';

bool _tr(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'tr';

/// What a pair of boards is about, for the heading.
String periodLabel(DreamPeriod p, bool tr) => switch (p.kind) {
      PeriodKind.year => '${p.year}',
      PeriodKind.month => '${monthName(p.month!, tr)} ${p.year}',
      PeriodKind.free => '',
    };

/// Shows [board] next to its partner of the other space, ready to share.
/// When it has none, the user picks one.
Future<void> compareDreams(BuildContext context, DreamBoard board) async {
  final repo = DreamRepository.instance;
  var other = repo.partnerOf(board);
  final isTr = _tr(context);
  final otherSpace =
      board.space == DreamSpace.sky ? DreamSpace.garden : DreamSpace.sky;
  if (other == null) {
    final choices = repo.of(otherSpace);
    if (choices.isEmpty) {
      final make = await showNatureSheet<bool>(
        context,
        title: isTr ? 'Karşılaştıracak pano yok' : 'Nothing to compare with',
        detail: board.space == DreamSpace.sky
            ? (isTr
                ? 'Bu hayalin gerçekleşenlerini ${DreamNames.of(DreamSpace.garden, true)}’ye ekleyince ikisini yan yana paylaşabilirsin.'
                : 'Once what came true is in your ${DreamNames.of(DreamSpace.garden, false)}, share both side by side.')
            : (isTr
                ? 'Önce ${DreamNames.of(DreamSpace.sky, true)}’e bir hayal panosu as.'
                : 'Hang a dream board in your ${DreamNames.of(DreamSpace.sky, false)} first.'),
        builder: (_, __) => const SizedBox.shrink(),
        action: isTr ? 'Şimdi oluştur' : 'Make one now',
        onAction: () => true,
      );
      if (make == true && context.mounted) {
        await startDreamBoard(context, otherSpace, period: board.period);
      }
      return;
    }
    other = await showNatureSheet<DreamBoard>(
      context,
      title: isTr ? 'Hangisiyle karşılaştıralım?' : 'Compare with which?',
      builder: (sheet, setState) => SizedBox(
        height: 230,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            for (final b in choices)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.pop(sheet, b),
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Column(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: FittedBox(
                            child: DreamCanvas(
                                board: b,
                                size: const Size(
                                    DreamBoard.width, DreamBoard.height)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: 110,
                        child: Text(b.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: FormTextFallback.small(context)),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (other == null) return;
  }
  if (!context.mounted) return;
  final sky = board.space == DreamSpace.sky ? board : other;
  final garden = board.space == DreamSpace.sky ? other : board;
  await Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => CompareScreen(sky: sky, garden: garden),
  ));
}

/// Plain small text for sheets.
abstract final class FormTextFallback {
  static TextStyle small(BuildContext context) =>
      TextStyle(fontSize: 12.5, color: NaturePalette(context).muted);
}

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key, required this.sky, required this.garden});
  final DreamBoard sky, garden;

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  final _poster = GlobalKey();
  var _busy = false;
  var _look = 0;

  Future<void> _share() async {
    if (_busy) return;
    final isTr = _tr(context);
    setState(() => _busy = true);
    try {
      for (final b in [widget.sky, widget.garden]) {
        for (final p in b.photos) {
          final i = dreamImage(p);
          if (i != null) {
            try {
              await precacheImage(i, context);
            } catch (_) {}
          }
        }
      }
      await WidgetsBinding.instance.endOfFrame;
      final file = await renderBoard(_poster, 'mira_dream_to_real');
      if (file == null || !mounted) return;
      await _keep(file.path);
      if (!mounted) return;
      final period = periodLabel(widget.sky.period, isTr);
      final result = await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        text: isTr
            ? '$period hayal ettim → yaşadım ✨ #hayaldengerçeğe #mira${widget.sky.period.year}\n${GrowthService.storeLink}'
            : '$period I dreamed it → I lived it ✨ #dreamtoreality #mira${widget.sky.period.year}\n${GrowthService.storeLink}',
      ));
      GrowthService.instance.log('share', {
        'what': 'dream_compare',
        'look': _look,
        'result': result.status.name,
      });
      if (result.status != ShareResultStatus.dismissed) {
        GrowthService.instance.maybeAskForReview('dream_compare');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Puts the picture in the album, in place of this pair's last one.
  Future<void> _keep(String png) => DreamAlbum.instance.keep(png,
      kind: AlbumKind.compare,
      source: '${widget.sky.id}|${widget.garden.id}',
      title: widget.sky.title);

  Future<void> _saveToAlbum() async {
    if (_busy) return;
    final isTr = _tr(context);
    setState(() => _busy = true);
    try {
      for (final b in [widget.sky, widget.garden]) {
        for (final p in b.photos) {
          final i = dreamImage(p);
          if (i != null) {
            try {
              await precacheImage(i, context);
            } catch (_) {}
          }
        }
      }
      await WidgetsBinding.instance.endOfFrame;
      final file = await renderBoard(_poster, 'mira_dream_to_real');
      if (file != null) await _keep(file.path);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(isTr ? 'Albüme kaydedildi' : 'Saved to the album')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTr = _tr(context);
    final p = NaturePalette(context);
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        surfaceTintColor: Colors.transparent,
        title: Text(isTr ? 'Hayalden gerçeğe' : 'Dream to reality'),
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
              child: Center(
                child: FittedBox(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: RepaintBoundary(
                      key: _poster,
                      child: ComparePoster(
                        sky: widget.sky,
                        garden: widget.garden,
                        look: _look,
                        tr: isTr,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Row(
                children: [
                  IconButton.filledTonal(
                    tooltip: isTr ? 'Görünümü değiştir' : 'Change the look',
                    onPressed: () => setState(
                        () => _look = (_look + 1) % ComparePoster.looks),
                    icon: const Icon(Icons.style_outlined),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: isTr ? 'Albüme kaydet' : 'Save to the album',
                    onPressed: _busy ? null : _saveToAlbum,
                    icon: const Icon(Icons.photo_album_outlined),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(54),
                          shape: const StadiumBorder()),
                      onPressed: _busy ? null : _share,
                      icon: _busy
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.ios_share_rounded),
                      label: Text(isTr ? 'Paylaş' : 'Share'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The two boards on one story: the dream, then what came true.
class ComparePoster extends StatelessWidget {
  const ComparePoster({
    super.key,
    required this.sky,
    required this.garden,
    required this.look,
    required this.tr,
  });

  static const looks = 3;
  final DreamBoard sky, garden;
  final int look;
  final bool tr;

  @override
  Widget build(BuildContext context) {
    final (bg, ink, accent) = switch (look) {
      1 => (
          const [Color(0xFF141428), Color(0xFF2B2350)],
          Colors.white,
          const Color(0xFFFF4FA3)
        ),
      2 => (
          const [Color(0xFFE9F0E1), Color(0xFFD3E0C6)],
          const Color(0xFF26331F),
          const Color(0xFFB86F5A)
        ),
      _ => (
          const [Color(0xFFF3E9D2)],
          const Color(0xFF2B2622),
          const Color(0xFFF6C9D0)
        ),
    };
    final period = periodLabel(sky.period, tr);
    TextStyle face(double size,
        {FontWeight w = FontWeight.w700, bool italic = false}) {
      final base = TextStyle(
          fontSize: size,
          height: 1,
          color: ink,
          fontWeight: w,
          fontStyle: italic ? FontStyle.italic : FontStyle.normal,
          decoration: TextDecoration.none);
      if (!DreamFonts.online) return base;
      try {
        return italic
            ? GoogleFonts.playfairDisplay(textStyle: base)
            : GoogleFonts.abrilFatface(textStyle: base);
      } catch (_) {
        return base;
      }
    }

    Widget board(DreamBoard b, String label, double tilt) => Transform.rotate(
          angle: tilt,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                color: Colors.white,
                child: SizedBox(
                  width: 132,
                  height: 132 * 16 / 9,
                  child: FittedBox(
                    child: DreamCanvas(
                        board: b,
                        size: const Size(DreamBoard.width, DreamBoard.height)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                color: accent,
                child: Text(label,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: accent.computeLuminance() > .45
                            ? const Color(0xFF231F1C)
                            : Colors.white,
                        decoration: TextDecoration.none)),
              ),
            ],
          ),
        );

    return MediaQuery.withNoTextScaling(
      child: Container(
        width: DreamBoard.width,
        height: DreamBoard.height,
        decoration: BoxDecoration(
          color: bg.first,
          gradient: bg.length > 1
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: bg)
              : null,
        ),
        padding: const EdgeInsets.fromLTRB(20, 44, 20, 22),
        child: Column(
          children: [
            if (period.isNotEmpty) Text(period, style: face(58)),
            const SizedBox(height: 8),
            Text(tr ? 'hayal ettim, yaşadım' : 'I dreamed it, I lived it',
                style: face(19, w: FontWeight.w500, italic: true)),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                board(sky, tr ? 'hayal' : 'dream', -.04),
                Padding(
                  padding: const EdgeInsets.only(top: 108),
                  child: Icon(Icons.east_rounded, color: ink, size: 22),
                ),
                board(garden, tr ? 'gerçek' : 'real', .035),
              ],
            ),
            const Spacer(),
            Text(tr ? 'mira ile hazırlandı' : 'made with mira',
                style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w600,
                    color: ink.withValues(alpha: .55),
                    decoration: TextDecoration.none)),
          ],
        ),
      ),
    );
  }
}
