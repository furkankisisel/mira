import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../design_system/nature/nature.dart';
import '../../design_system/nature/nature_form.dart';
import '../../design_system/nature/nature_page.dart';
import '../../design_system/nature/nature_sheet.dart';
import '../../services/growth_service.dart';
import '../../services/home_widget_service.dart';
import '../notifications/services/notification_service.dart';
import 'dream_album.dart';
import 'dream_album_view.dart';
import 'dream_canvas.dart';
import 'dream_compare.dart';
import 'dream_create.dart';
import 'dream_editor_screen.dart';
import 'dream_model.dart';
import 'dream_repository.dart';
import 'dream_widget_data.dart';

bool _tr(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'tr';

/// Opens the sky and the garden; with [pick], to pick what a home screen
/// widget shows.
Future<void> openDreams(BuildContext context,
        {DreamSpace space = DreamSpace.sky, DreamWidgetPick? pick}) =>
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => DreamsScreen(initial: space, pick: pick),
    ));

/// The sky, where dream boards hang, and the garden, where what came true
/// blooms.
class DreamsScreen extends StatefulWidget {
  const DreamsScreen({super.key, this.initial = DreamSpace.sky, this.pick});
  final DreamSpace initial;

  /// Set when the app was opened from a home screen widget to pick what it
  /// shows: a tap on a board or an album picture puts it on the widget.
  final DreamWidgetPick? pick;

  @override
  State<DreamsScreen> createState() => _DreamsScreenState();
}

class _DreamsScreenState extends State<DreamsScreen> {
  late var _space = widget.initial;

  /// The album tab is open, in place of the boards.
  var _album = false;
  final _repo = DreamRepository.instance;

  static const _skyTop = Color(0xFF8FBCE0);
  static const _skyLow = Color(0xFFF5D7E1);
  static const ink = Color(0xFF1E2D38);

  @override
  void initState() {
    super.initState();
    _repo.load();
    DreamAlbum.instance.load();
    NotificationService.instance.scheduleDreamReminder();
  }

  /// Pairs of boards about the same span, newest first.
  List<(DreamBoard, DreamBoard)> get _pairs => [
        for (final s in _repo.of(DreamSpace.sky))
          if (_repo.partnerOf(s) case final g?) (s, g),
      ];

  /// Puts [entry] on the widget the screen was opened for, then goes back to
  /// the home screen to show it there.
  Future<void> _pickForWidget(AlbumEntry entry) async {
    final isTr = _tr(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    await HomeWidgetService.instance
        .pickDreamForWidget(widget.pick?.widgetId, entry);
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(
      content: Text(isTr ? 'Widget\'a kondu' : 'Now on your widget'),
    ));
    navigator.pop();
    await HomeWidgetService.instance.leaveToHomeScreen();
  }

  @override
  Widget build(BuildContext context) {
    final isTr = _tr(context);
    final p = NaturePalette(context);
    final top = MediaQuery.paddingOf(context).top;
    final picking = widget.pick != null;
    return Scaffold(
      backgroundColor: p.background,
      body: ListenableBuilder(
        listenable: Listenable.merge([_repo, DreamAlbum.instance]),
        builder: (context, _) {
          final boards = _repo.of(_space);
          final pairs = _pairs;
          return ScenePage(
            sky: _skyTop,
            darkSky: false,
            sceneHeight: 250,
            bottom: 96,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: top + 250),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: NatureClock(
                        builder: (context, time) => CustomPaint(
                          painter: _HeavenPainter(
                              time: time, space: _space, ground: p.background),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: top, bottom: 64),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SceneBar(
                            ink: ink,
                            title: Text(
                              '${DreamNames.of(DreamSpace.sky, isTr)} & ${DreamNames.of(DreamSpace.garden, isTr)}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: ink),
                            ),
                            action: picking
                                ? null
                                : IconButton(
                                    tooltip: isTr ? 'Yeni pano' : 'New board',
                                    color: ink,
                                    onPressed: () =>
                                        startDreamBoard(context, _space),
                                    icon: const Icon(Icons.add_rounded),
                                  ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                            child: Text(
                                _album
                                    ? (isTr ? 'Albüm' : 'Album')
                                    : DreamNames.of(_space, isTr),
                                style: const TextStyle(
                                    fontSize: 44,
                                    height: 1,
                                    letterSpacing: -1.5,
                                    fontWeight: FontWeight.w700,
                                    color: ink)),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                            child: Text(
                                _album
                                    ? (isTr
                                        ? 'Kaydettiğin panolar ve karşılaştırmalar burada durur.'
                                        : 'The boards and comparisons you saved stay here.')
                                    : DreamNames.tagline(_space, isTr),
                                style: TextStyle(
                                    fontSize: 15,
                                    color: ink.withValues(alpha: .75))),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
                child: TextTabs(
                  labels: [
                    DreamNames.of(DreamSpace.sky, isTr),
                    DreamNames.of(DreamSpace.garden, isTr),
                    isTr ? 'Albüm' : 'Album',
                  ],
                  selected: _album ? 2 : _space.index,
                  onSelected: (i) => setState(() {
                    _album = i == 2;
                    if (i < 2) _space = DreamSpace.values[i];
                  }),
                  color: p.accent,
                ),
              ),
              if (picking) _PickBanner(isTr: isTr),
              if (_album)
                AlbumSection(
                    isTr: isTr, onPick: picking ? _pickForWidget : null)
              else ...[
                if (pairs.isNotEmpty && !picking)
                  _CompareBanner(pair: pairs.first, isTr: isTr),
                if (boards.isEmpty)
                  _Empty(space: _space, isTr: isTr)
                else
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: NatureClock(
                      running: _space == DreamSpace.sky,
                      builder: (context, time) => LayoutBuilder(
                        builder: (context, box) => Wrap(
                          spacing: 16,
                          runSpacing: 22,
                          children: [
                            for (final (i, b) in boards.indexed)
                              _BoardTile(
                                board: b,
                                index: i,
                                time: time,
                                width: (box.maxWidth - 16) / 2,
                                onPick: picking ? _pickForWidget : null,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
      floatingActionButton: _album || picking
          ? null
          : FloatingActionButton.extended(
              onPressed: () => startDreamBoard(context, _space),
              icon: const Icon(Icons.add_rounded),
              label: Text(_space == DreamSpace.sky
                  ? (isTr ? 'Hayal as' : 'Hang a dream')
                  : (isTr ? 'Gerçeği ek' : 'Plant what came true')),
            ),
    );
  }
}

/// Says what a tap does while a picture is picked for a widget.
class _PickBanner extends StatelessWidget {
  const _PickBanner({required this.isTr});
  final bool isTr;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.accent.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
          child: Row(
            children: [
              Icon(Icons.widgets_outlined, color: p.accent),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  isTr
                      ? 'Widget\'ta ne görünsün? Gök\'ten, Bahçe\'den ya da Albüm\'den birine dokun.'
                      : 'What should your widget show? Tap a board in the sky, the garden or the album.',
                  style: FormText.option(p),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.space, required this.isTr});
  final DreamSpace space;
  final bool isTr;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final sky = space == DreamSpace.sky;
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 0),
      child: Column(
        children: [
          Text(sky ? '🪁' : '🌱', style: const TextStyle(fontSize: 56)),
          const SizedBox(height: 14),
          Text(
            sky
                ? (isTr ? 'Gökyüzün henüz boş' : 'Your sky is empty')
                : (isTr ? 'Bahçen tohum bekliyor' : 'Your garden is waiting'),
            textAlign: TextAlign.center,
            style: FormText.option(p)
                .copyWith(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            sky
                ? (isTr
                    ? 'Bu yılın hayalini ya da bu ayın hedefini fotoğraflarla anlat. Şablonlardan birini seç, üstüne yazı ve çıkartma koy.'
                    : 'Tell this year’s dream or this month’s goal in photos. Pick a template, add words and stickers.')
                : (isTr
                    ? 'Hayallerinden gerçek olanları buraya ek. Yıl sonunda ikisini yan yana paylaşırsın.'
                    : 'Plant what came true here. At the end of the year, share both side by side.'),
            textAlign: TextAlign.center,
            style: FormText.detail(p),
          ),
        ],
      ),
    );
  }
}

class _CompareBanner extends StatelessWidget {
  const _CompareBanner({required this.pair, required this.isTr});
  final (DreamBoard, DreamBoard) pair;
  final bool isTr;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final (sky, garden) = pair;
    final period = periodLabel(sky.period, isTr);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Material(
        color: p.card,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => CompareScreen(sky: sky, garden: garden))),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
            child: Row(
              children: [
                const Text('🪁 → 🌷', style: TextStyle(fontSize: 22)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          isTr
                              ? '$period: hayalden gerçeğe'
                              : '$period: dream to reality',
                          style: FormText.option(p)
                              .copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(
                          isTr
                              ? 'İkisini yan yana paylaş'
                              : 'Share them side by side',
                          style: FormText.detail(p)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: p.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BoardTile extends StatefulWidget {
  const _BoardTile({
    required this.board,
    required this.index,
    required this.time,
    required this.width,
    this.onPick,
  });
  final DreamBoard board;
  final int index;
  final Animation<double> time;
  final double width;

  /// Set while a picture is picked for a widget; a tap picks this board.
  final ValueChanged<AlbumEntry>? onPick;

  @override
  State<_BoardTile> createState() => _BoardTileState();
}

class _BoardTileState extends State<_BoardTile> {
  final _picture = GlobalKey();

  /// Boards whose picture is being drawn, so no two tiles draw the same.
  static final _drawing = <String, Future<void>>{};

  DreamBoard get board => widget.board;
  int get index => widget.index;
  Animation<double> get time => widget.time;
  double get width => widget.width;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _keepPicture());
  }

  /// A board made before the album, or never saved from the editor, has no
  /// finished picture; the home screen widget shows only boards that do.
  Future<void> _keepPicture() {
    final id = board.id;
    // The block, not an arrow: remove() hands back this same future, and a
    // whenComplete that returns it would wait for itself forever.
    return _drawing[id] ??= _draw().whenComplete(() {
      _drawing.remove(id);
    });
  }

  AlbumEntry? get _albumPicture {
    AlbumEntry? found;
    for (final e in DreamAlbum.instance.entries) {
      if (e.kind != AlbumKind.board || e.source != board.id) continue;
      if (found == null || e.createdAt.isAfter(found.createdAt)) found = e;
    }
    return found;
  }

  Future<void> _draw() async {
    final album = DreamAlbum.instance;
    await album.load();
    if (_albumPicture != null || !mounted) return;
    try {
      for (final p in board.photos) {
        final i = dreamImage(p);
        if (i == null || !mounted) continue;
        try {
          await precacheImage(i, context);
        } catch (_) {}
      }
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      final boundary =
          _picture.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null || !boundary.hasSize) return;
      final image = await boundary.toImage(pixelRatio: 540 / width);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (bytes == null) return;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/mira_board_${board.id}.png');
      await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
      await album.keep(file.path,
          kind: AlbumKind.board,
          source: board.id,
          title: board.title,
          space: board.space.name,
          now: board.updatedAt);
    } catch (e) {
      debugPrint('[Dreams] Board picture not kept: $e');
    }
  }

  Future<void> _pick() async {
    await _keepPicture();
    final picture = _albumPicture;
    if (picture != null && mounted) widget.onPick?.call(picture);
  }

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final sky = board.space == DreamSpace.sky;
    final thumb = ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: width,
        height: width * 16 / 9,
        child: FittedBox(
          child: IgnorePointer(
            child: RepaintBoundary(
              key: _picture,
              child: DreamCanvas(
                board: board,
                size: const Size(DreamBoard.width, DreamBoard.height),
              ),
            ),
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      label: board.title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPick != null
            ? _pick
            : () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => DreamViewer(boardId: board.id),
                )),
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (sky)
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                            color: p.ink.withValues(alpha: .55),
                            shape: BoxShape.circle),
                      ),
                      Container(
                          width: 1.2,
                          height: 14,
                          color: p.ink.withValues(alpha: .4)),
                    ],
                  ),
                ),
              AnimatedBuilder(
                animation: time,
                builder: (context, child) => Transform.rotate(
                  angle: sky
                      ? math.sin(time.value * 2 * math.pi + index * 1.7) * .03
                      : 0,
                  alignment: Alignment.topCenter,
                  child: child,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: .18),
                          blurRadius: 12,
                          offset: const Offset(0, 6)),
                    ],
                  ),
                  child: thumb,
                ),
              ),
              if (!sky)
                SizedBox(
                  height: 14,
                  child: CustomPaint(painter: _Grass(seed: index)),
                ),
              const SizedBox(height: 8),
              Text(board.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      FormText.option(p).copyWith(fontWeight: FontWeight.w600)),
              if (periodLabel(board.period, _tr(context)).isNotEmpty)
                Text(periodLabel(board.period, _tr(context)),
                    style: FormText.detail(p)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A board on its own, to look at, change, share or compare.
class DreamViewer extends StatefulWidget {
  const DreamViewer({super.key, required this.boardId});
  final String boardId;

  @override
  State<DreamViewer> createState() => _DreamViewerState();
}

class _DreamViewerState extends State<DreamViewer> {
  final _poster = GlobalKey();
  var _busy = false;

  Future<void> _share(DreamBoard b) async {
    if (_busy) return;
    final isTr = _tr(context);
    setState(() => _busy = true);
    try {
      for (final path in b.photos) {
        final i = dreamImage(path);
        if (i != null) {
          try {
            await precacheImage(i, context);
          } catch (_) {}
        }
      }
      await WidgetsBinding.instance.endOfFrame;
      final file = await renderBoard(_poster, 'mira_${b.space.name}');
      if (file == null || !mounted) return;
      final result = await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        text: '${shareLine(b, isTr)}\n${GrowthService.storeLink}',
      ));
      GrowthService.instance.log('share', {
        'what': 'dream_board',
        'space': b.space.name,
        'template': b.template ?? 'none',
        'result': result.status.name,
      });
      if (result.status != ShareResultStatus.dismissed) {
        GrowthService.instance.maybeAskForReview('dream_share');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(DreamBoard b) async {
    final isTr = _tr(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isTr ? 'Pano silinsin mi?' : 'Delete this board?'),
        content: Text(isTr
            ? '“${b.title}” ve içindeki fotoğraflar Mira’dan silinir. Galerindeki kopyalar kalır.'
            : '“${b.title}” and its photos are removed from Mira. Your gallery keeps its copies.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel)),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(isTr ? 'Sil' : 'Delete')),
        ],
      ),
    );
    if (ok != true) return;
    await DreamRepository.instance.remove(b.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isTr = _tr(context);
    return ListenableBuilder(
      listenable: DreamRepository.instance,
      builder: (context, _) {
        final b = DreamRepository.instance.byId(widget.boardId);
        if (b == null) return const Scaffold(backgroundColor: Colors.black);
        Widget action(IconData icon, String label, VoidCallback? onTap) =>
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    children: [
                      Icon(icon, color: Colors.white),
                      const SizedBox(height: 4),
                      Text(label,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            );
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              title: Text(b.title),
            ),
            body: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Center(
                      child: FittedBox(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: RepaintBoundary(
                            key: _poster,
                            child: DreamCanvas(
                              board: b,
                              size: const Size(
                                  DreamBoard.width, DreamBoard.height),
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
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                    child: Row(
                      children: [
                        action(Icons.edit_outlined, isTr ? 'Düzenle' : 'Edit',
                            () => editDreamBoard(context, b)),
                        action(
                            Icons.compare_rounded,
                            isTr ? 'Karşılaştır' : 'Compare',
                            () => compareDreams(context, b)),
                        action(
                            Icons.ios_share_rounded,
                            isTr ? 'Paylaş' : 'Share',
                            _busy ? null : () => _share(b)),
                        action(Icons.delete_outline_rounded,
                            isTr ? 'Sil' : 'Delete', () => _delete(b)),
                      ],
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

/// The sky over the page: clouds that drift, and in the garden, hills
/// with flowers.
class _HeavenPainter extends CustomPainter {
  _HeavenPainter(
      {required this.time, required this.space, required this.ground})
      : super(repaint: time);
  final Animation<double> time;
  final DreamSpace space;
  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_DreamsScreenState._skyTop, _DreamsScreenState._skyLow],
        ).createShader(rect),
    );
    final t = time.value;
    // Sun, low and warm.
    canvas.drawCircle(Offset(size.width * .82, size.height * .58), 34,
        Paint()..color = const Color(0xFFFFE3A3).withValues(alpha: .9));
    final cloud = Paint()..color = Colors.white.withValues(alpha: .82);
    for (final (i, (y, s)) in [(.42, 1.0), (.62, .7), (.3, .55)].indexed) {
      final x = ((t + i * .37) % 1) * (size.width + 160) - 80;
      final c = Offset(x, size.height * y);
      for (final (dx, dy, r) in [
        (0.0, 0.0, 22.0),
        (24.0, -8.0, 18.0),
        (-22.0, 4.0, 15.0),
        (44.0, 4.0, 13.0)
      ]) {
        canvas.drawCircle(c + Offset(dx * s, dy * s), r * s, cloud);
      }
    }
    if (space == DreamSpace.sky) {
      // A kite with its tail.
      final k = Offset(size.width * .66, size.height * .36) +
          Offset(math.sin(t * 2 * math.pi) * 6, math.cos(t * 4 * math.pi) * 4);
      final kite = Path()
        ..moveTo(k.dx, k.dy - 18)
        ..lineTo(k.dx + 13, k.dy)
        ..lineTo(k.dx, k.dy + 22)
        ..lineTo(k.dx - 13, k.dy)
        ..close();
      canvas.drawPath(kite, Paint()..color = const Color(0xFFFF7FA8));
      final tail = Path()..moveTo(k.dx, k.dy + 22);
      for (var i = 1; i <= 6; i++) {
        tail.lineTo(k.dx + math.sin(t * 8 + i) * 6, k.dy + 22 + i * 9);
      }
      canvas.drawPath(
          tail,
          Paint()
            ..color = const Color(0xFF1E2D38).withValues(alpha: .45)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4);
    }
    // The ground the page rests on.
    final hills = Path()..moveTo(0, size.height);
    for (var x = 0.0; x <= size.width; x += 8) {
      final y = size.height -
          (space == DreamSpace.garden ? 46 : 20) -
          math.sin(x / size.width * math.pi * 2.2 + .6) * 12;
      hills.lineTo(x, y);
    }
    hills
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
        hills,
        Paint()
          ..color = space == DreamSpace.garden
              ? const Color(0xFF9FBF8A)
              : Colors.white.withValues(alpha: .5));
    if (space == DreamSpace.garden) {
      final r = math.Random(4);
      for (var i = 0; i < 14; i++) {
        final x = r.nextDouble() * size.width;
        final y = size.height - 24 - r.nextDouble() * 22;
        final sway = math.sin(t * 2 * math.pi + i) * 2;
        canvas.drawLine(
            Offset(x, y + 12),
            Offset(x + sway, y),
            Paint()
              ..color = const Color(0xFF5F7F5A)
              ..strokeWidth = 1.6);
        canvas.drawCircle(
            Offset(x + sway, y),
            4,
            Paint()
              ..color = const [
                Color(0xFFFF8FB8),
                Color(0xFFFFE3A3),
                Colors.white,
                Color(0xFFE8DDF7)
              ][i % 4]);
      }
    }
    canvas.drawRect(Rect.fromLTWH(0, size.height - 1, size.width, 1),
        Paint()..color = ground);
  }

  @override
  bool shouldRepaint(_HeavenPainter old) =>
      old.space != space || old.ground != ground;
}

class _Grass extends CustomPainter {
  _Grass({required this.seed});
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.Random(seed);
    final paint = Paint()
      ..color = const Color(0xFF7FA37A)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (var x = 2.0; x < size.width; x += 5 + r.nextDouble() * 4) {
      canvas.drawLine(
          Offset(x, 0),
          Offset(x + r.nextDouble() * 3 - 1.5,
              size.height * (.4 + r.nextDouble() * .6)),
          paint);
    }
  }

  @override
  bool shouldRepaint(_Grass old) => false;
}
