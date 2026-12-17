import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../services/growth_service.dart';
import '../memories/memory_repository.dart';
import '../memories/memory_widgets.dart';
import 'dream_album.dart';
import 'dream_backgrounds.dart';
import 'dream_canvas.dart';
import 'dream_model.dart';
import 'dream_repository.dart';
import 'dream_templates.dart';

bool _tr(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'tr';

const _ink = Color(0xFFF4F1EA);
const _bar = Color(0xFF17161A);
const _swatches = [
  Color(0xFFFFFFFF),
  Color(0xFF111111),
  Color(0xFFF6C9D0),
  Color(0xFFFF4FA3),
  Color(0xFFEE4266),
  Color(0xFFC8553D),
  Color(0xFFF2A65A),
  Color(0xFFFFD23F),
  Color(0xFFFFF4D6),
  Color(0xFFE5EFD9),
  Color(0xFF3BCEAC),
  Color(0xFF5F7F5A),
  Color(0xFFCFE3F0),
  Color(0xFF4FE3FF),
  Color(0xFF2F4858),
  Color(0xFF540D6E),
  Color(0xFFE8DDF7),
  Color(0xFFC9A57F),
];

/// Opens [board] to change it. Returns the saved board, or null.
Future<DreamBoard?> editDreamBoard(BuildContext context, DreamBoard board) =>
    Navigator.of(context).push<DreamBoard>(MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => DreamEditorScreen(board: board),
    ));

class DreamEditorScreen extends StatefulWidget {
  const DreamEditorScreen({super.key, required this.board});
  final DreamBoard board;

  @override
  State<DreamEditorScreen> createState() => _DreamEditorScreenState();
}

class _DreamEditorScreenState extends State<DreamEditorScreen> {
  late DreamBoard _board = widget.board.copy();
  final _undo = <String>[];
  final _redo = <String>[];
  final _poster = GlobalKey();
  String? _selected;
  var _changed = false;
  var _busy = false;

  /// The last touch began on a layer, so letting go keeps it picked.
  var _downOnLayer = false;

  /// The touch began on the layer that was already picked: letting go
  /// without moving it puts it down.
  var _downOnPicked = false;

  // The gesture under way.
  BoardLayer? _moving;
  late Offset _startFocal;
  late double _startX, _startY, _startWidth, _startRotation;
  Size _size = const Size(DreamBoard.width, DreamBoard.height);

  BoardLayer? get _layer {
    for (final l in _board.layers) {
      if (l.id == _selected) return l;
    }
    return null;
  }

  String _newId() => 'l${DateTime.now().microsecondsSinceEpoch}';

  /// Remembers the board as it is, before a change.
  void _remember() {
    _undo.add(_encode());
    if (_undo.length > 60) _undo.removeAt(0);
    _redo.clear();
    _changed = true;
  }

  String _encode() => jsonEncode(_board.toJson());

  void _restore(String json) {
    final b = DreamBoard.fromJson(jsonDecode(json));
    if (b != null) _board = b;
  }

  void _doUndo() {
    if (_undo.isEmpty) return;
    _redo.add(_encode());
    setState(() => _restore(_undo.removeLast()));
  }

  void _doRedo() {
    if (_redo.isEmpty) return;
    _undo.add(_encode());
    setState(() => _restore(_redo.removeLast()));
  }

  void _change(VoidCallback f) {
    _remember();
    setState(f);
  }

  // ── Gestures ──

  void _onScaleStart(ScaleStartDetails d) {
    final l = _layer;
    if (l == null) return;
    _remember();
    _moving = l;
    _startFocal = d.focalPoint;
    _startX = l.x;
    _startY = l.y;
    _startWidth = l.width;
    _startRotation = l.rotation;
  }

  void _onScaleUpdate(ScaleUpdateDetails d) {
    final l = _moving;
    if (l == null) return;
    final delta = d.focalPoint - _startFocal;
    setState(() {
      var x = _startX + delta.dx / _size.width;
      var y = _startY + delta.dy / _size.height;
      // Snaps to the middle, so things line up.
      if ((x - .5).abs() < .015) x = .5;
      if ((y - .5).abs() < .01) y = .5;
      l.x = x.clamp(-.2, 1.2);
      l.y = y.clamp(-.2, 1.2);
      l.width = (_startWidth * d.scale).clamp(.04, 2.0);
      var r = _startRotation + d.rotation;
      for (final s in [0.0, math.pi / 2, -math.pi / 2, math.pi]) {
        if ((r - s).abs() < .06) r = s;
      }
      l.rotation = r;
    });
  }

  void _onScaleEnd(ScaleEndDetails d) {
    _moving = null;
    _downOnLayer = false;
    _downOnPicked = false;
  }

  // ── Adding ──

  Future<void> _addPhotos() async {
    final isTr = _tr(context);
    final fromMoments = _board.space == DreamSpace.garden &&
        MemoryRepository.instance.usable.isNotEmpty;
    final source = await _ask<String>(isTr ? 'Fotoğraf ekle' : 'Add photos', [
      (
        'gallery',
        Icons.photo_library_outlined,
        isTr ? 'Galeriden seç' : 'From gallery'
      ),
      (
        'camera',
        Icons.photo_camera_outlined,
        isTr ? 'Fotoğraf çek' : 'Take a photo'
      ),
      if (fromMoments)
        (
          'moments',
          Icons.local_florist_outlined,
          isTr ? 'Anlarımdan seç' : 'From my moments'
        ),
    ]);
    if (source == null) return;
    final paths = <String>[];
    if (source == 'moments') {
      if (!mounted) return;
      paths.addAll(await _pickMoments(context));
    } else if (source == 'camera') {
      final p = await pickMemoryPicture(ImageSource.camera);
      if (p != null) paths.add(p);
    } else {
      try {
        final files = await ImagePicker().pickMultiImage(
            maxWidth: 1440, maxHeight: 1440, imageQuality: 85, limit: 12);
        paths.addAll(files.map((f) => f.path));
      } catch (_) {}
    }
    if (paths.isEmpty) return;
    final kept = [
      for (final p in paths) await DreamRepository.instance.keepPhoto(p),
    ];
    final aspects = [for (final p in kept) await photoAspect(p)];
    // An empty frame of the template is filled first.
    final empty = [
      for (final l in _board.layers)
        if (l.type == LayerType.photo && dreamImage(l.path) == null) l,
    ];
    _change(() {
      for (final (i, p) in kept.indexed) {
        if (i < empty.length) {
          empty[i].path = p;
          if (empty[i].frame != PhotoFrame.circle) {
            empty[i].aspect = aspects[i].clamp(.6, 1.6);
          }
          _selected = empty[i].id;
        } else {
          final l = BoardLayer(
            id: '${_newId()}$i',
            type: LayerType.photo,
            x: .5 + (i % 3 - 1) * .08,
            y: .45 + (i ~/ 3) * .06,
            width: .5,
            rotation: (i.isEven ? -1 : 1) * .04,
            path: p,
            aspect: aspects[i].clamp(.4, 2.2),
            frame: PhotoFrame.white,
          );
          _board.layers.add(l);
          _selected = l.id;
        }
      }
    });
  }

  Future<void> _addText([BoardLayer? editing]) async {
    final isTr = _tr(context);
    final result = await showModalBottomSheet<_TextResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black.withValues(alpha: .86),
      builder: (_) => _TextSheet(
        text: editing?.text ?? '',
        font: editing?.font ?? 0,
        color: editing?.color ?? Colors.white,
        paper: editing?.paper,
        align: editing?.align ?? TextAlign.center,
        hint: isTr ? 'Bir şey yaz…' : 'Write something…',
      ),
    );
    if (result == null || result.text.trim().isEmpty) return;
    _change(() {
      if (editing != null) {
        editing
          ..text = result.text
          ..font = result.font
          ..color = result.color
          ..paper = result.paper
          ..align = result.align;
      } else {
        final l = BoardLayer(
          id: _newId(),
          type: LayerType.text,
          x: .5,
          y: .45,
          width: .7,
          text: result.text,
          font: result.font,
          color: result.color,
          paper: result.paper,
          align: result.align,
        );
        _board.layers.add(l);
        _selected = l.id;
      }
    });
  }

  Future<void> _addSticker() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: _bar,
      isScrollControlled: true,
      builder: (_) => const _StickerSheet(),
    );
    if (picked == null) return;
    if (picked.startsWith('label:')) {
      final i = int.tryParse(picked.substring(6)) ?? 0;
      final (tr, en, font, ink, paper) = DreamStickers.labels[i];
      _change(() {
        final l = BoardLayer(
          id: _newId(),
          type: LayerType.text,
          x: .5,
          y: .42,
          width: .46,
          rotation: -.06,
          text: _tr(context) ? tr : en,
          font: font,
          color: ink,
          paper: paper,
        );
        _board.layers.add(l);
        _selected = l.id;
      });
      return;
    }
    _change(() {
      final drawn = DreamStickers.drawn.contains(picked);
      final l = BoardLayer(
        id: _newId(),
        type: LayerType.sticker,
        x: .5,
        y: .4,
        width: picked == 'tape' ? .3 : .22,
        rotation: picked == 'tape' ? -.2 : 0,
        sticker: picked,
        color: picked == 'tape'
            ? const Color(0xFFE9D9A6)
            : (drawn ? const Color(0xFFFF4FA3) : Colors.white),
      );
      _board.layers.add(l);
      _selected = l.id;
    });
  }

  Future<void> _pickBackground() async {
    final picked = await showModalBottomSheet<List<Color>>(
      context: context,
      backgroundColor: _bar,
      isScrollControlled: true,
      builder: (ctx) =>
          BackgroundSheet(current: _board.background, tr: _tr(context)),
    );
    if (picked != null) _change(() => _board.background = picked);
  }

  Future<void> _pickTemplate() async {
    final isTr = _tr(context);
    final photos = <TemplatePhoto>[
      for (final l in _board.layers)
        if (l.type == LayerType.photo && l.path != null)
          (path: l.path, aspect: l.aspect),
    ];
    final title = _board.title;
    final picked = await showModalBottomSheet<DreamTemplate>(
      context: context,
      backgroundColor: _bar,
      isScrollControlled: true,
      builder: (ctx) => _TemplateSheet(
        space: _board.space,
        input: TemplateInput(
          space: _board.space,
          title: title,
          subtitle: _subtitleOf(_board, isTr),
          photos: photos,
          tr: isTr,
        ),
      ),
    );
    if (picked == null) return;
    _change(() {
      final made = picked.build(TemplateInput(
        space: _board.space,
        title: _board.title,
        subtitle: _subtitleOf(_board, isTr),
        photos: photos,
        tr: isTr,
        seed: DateTime.now().millisecond,
      ));
      _board
        ..layers = made.layers
        ..background = made.background
        ..template = picked.id;
      _selected = null;
    });
  }

  // ── The layer that is picked ──

  void _front() => _change(() {
        final l = _layer!;
        _board.layers
          ..remove(l)
          ..add(l);
      });

  void _back() => _change(() {
        final l = _layer!;
        _board.layers
          ..remove(l)
          ..insert(0, l);
      });

  void _duplicate() => _change(() {
        final l = _layer!.copy(id: _newId());
        l
          ..x = (l.x + .05).clamp(0, 1)
          ..y = (l.y + .03).clamp(0, 1);
        _board.layers.add(l);
        _selected = l.id;
      });

  void _delete() => _change(() {
        _board.layers.removeWhere((l) => l.id == _selected);
        _selected = null;
      });

  Future<void> _replacePhoto() async {
    final p = await pickMemoryPicture(ImageSource.gallery);
    if (p == null) return;
    final kept = await DreamRepository.instance.keepPhoto(p);
    final a = await photoAspect(kept);
    _change(() {
      final l = _layer!;
      l.path = kept;
      if (l.frame != PhotoFrame.circle) l.aspect = a.clamp(.4, 2.2);
    });
  }

  // ── Saving and sharing ──

  /// The board as a picture, once its photos are drawn.
  Future<File?> _picture() async {
    for (final p in _board.photos) {
      final i = dreamImage(p);
      if (i != null) {
        try {
          await precacheImage(i, context);
        } catch (_) {}
      }
    }
    await WidgetsBinding.instance.endOfFrame;
    return renderBoard(_poster, 'mira_${_board.space.name}');
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _selected = null;
    });
    try {
      await DreamRepository.instance.save(_board);
      _changed = false;
      // The finished picture goes into the album, in place of the last one.
      try {
        final png = await _picture();
        if (png != null) {
          await DreamAlbum.instance.keep(png.path,
              kind: AlbumKind.board,
              source: _board.id,
              title: _board.title,
              space: _board.space.name);
        }
      } catch (e) {
        debugPrint('[Album] Board not kept: $e');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (mounted) Navigator.of(context).pop(_board);
  }

  Future<void> _share() async {
    if (_busy) return;
    final isTr = _tr(context);
    setState(() {
      _busy = true;
      _selected = null;
    });
    try {
      final file = await _picture();
      if (file == null || !mounted) return;
      final result = await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        text: '${shareLine(_board, isTr)}\n${GrowthService.storeLink}',
      ));
      final growth = GrowthService.instance;
      growth.log('share', {
        'what': 'dream_board',
        'space': _board.space.name,
        'template': _board.template ?? 'none',
        'layers': _board.layers.length,
        'result': result.status.name,
      });
      if (result.status != ShareResultStatus.dismissed) {
        growth.maybeAskForReview('dream_share');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _confirmLeave() async {
    if (!_changed) return true;
    final isTr = _tr(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isTr ? 'Değişiklikler kaydedilmedi' : 'Not saved yet'),
        content: Text(isTr
            ? 'Çıkarsan bu panoda yaptığın değişiklikler kaybolur.'
            : 'Leave now and the changes to this board are lost.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(isTr ? 'Kaydetmeden çık' : 'Leave')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(isTr ? 'Kalmaya devam et' : 'Keep editing')),
        ],
      ),
    );
    return leave ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final isTr = _tr(context);
    final layer = _layer;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmLeave() && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Column(
              children: [
                _topBar(isTr),
                Expanded(
                  // A tap around the board puts the picked layer down.
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _selected = null),
                    child: LayoutBuilder(builder: (context, box) {
                      final scale = math.min(box.maxWidth / DreamBoard.width,
                          box.maxHeight / DreamBoard.height);
                      _size = Size(
                          DreamBoard.width * scale, DreamBoard.height * scale);
                      return Center(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (!_downOnLayer || _downOnPicked) {
                              setState(() => _selected = null);
                            }
                            _downOnLayer = false;
                            _downOnPicked = false;
                          },
                          onScaleStart: _onScaleStart,
                          onScaleUpdate: _onScaleUpdate,
                          onScaleEnd: _onScaleEnd,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: FittedBox(
                              child: RepaintBoundary(
                                key: _poster,
                                child: DreamCanvas(
                                  board: _board,
                                  size: const Size(
                                      DreamBoard.width, DreamBoard.height),
                                  layerBuilder: (l, child) => Listener(
                                    behavior: HitTestBehavior.opaque,
                                    onPointerDown: (_) {
                                      _downOnLayer = true;
                                      _downOnPicked = _selected == l.id;
                                      if (_selected != l.id) {
                                        setState(() => _selected = l.id);
                                      }
                                    },
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onDoubleTap: l.type == LayerType.text
                                          ? () => _addText(l)
                                          : null,
                                      child: DecoratedBox(
                                        position: DecorationPosition.foreground,
                                        decoration: BoxDecoration(
                                          border: l.id == _selected && !_busy
                                              ? Border.all(
                                                  color: Colors.white,
                                                  width: 1.5)
                                              : null,
                                        ),
                                        child: child,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 8),
                // The board's own tools stay, so the template can always be
                // changed; a picked layer brings its tools above them.
                if (layer != null) _layerTools(layer, isTr),
                _tools(isTr),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar(bool isTr) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
        child: Row(
          children: [
            IconButton(
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              color: _ink,
              onPressed: () async {
                if (await _confirmLeave() && mounted) {
                  Navigator.of(context).pop();
                }
              },
              icon: const Icon(Icons.close_rounded),
            ),
            IconButton(
              tooltip: isTr ? 'Geri al' : 'Undo',
              color: _ink,
              onPressed: _undo.isEmpty ? null : _doUndo,
              icon: const Icon(Icons.undo_rounded),
            ),
            IconButton(
              tooltip: isTr ? 'Yinele' : 'Redo',
              color: _ink,
              onPressed: _redo.isEmpty ? null : _doRedo,
              icon: const Icon(Icons.redo_rounded),
            ),
            const Spacer(),
            IconButton(
              tooltip: isTr ? 'Paylaş' : 'Share',
              color: _ink,
              onPressed: _busy ? null : _share,
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: _ink))
                  : const Icon(Icons.ios_share_rounded),
            ),
            const SizedBox(width: 4),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _ink,
                foregroundColor: Colors.black,
                minimumSize: const Size(0, 44),
              ),
              onPressed: _save,
              child: Text(isTr ? 'Kaydet' : 'Save'),
            ),
          ],
        ),
      );

  Widget _tool(IconData icon, String label, VoidCallback onTap,
          {bool danger = false, double minWidth = 64}) =>
      InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: minWidth, minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon,
                    color: danger ? const Color(0xFFFF8A80) : _ink, size: 24),
                const SizedBox(height: 4),
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    softWrap: false,
                    style: TextStyle(
                        color: danger ? const Color(0xFFFF8A80) : _ink,
                        fontSize: 11.5)),
              ],
            ),
          ),
        ),
      );

  Widget _strip(List<Widget> tools, {bool dark = true}) => Container(
        // The picked layer's tools sit a shade lighter, above the board's.
        color: dark ? _bar : const Color(0xFF26242B),
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(children: tools),
        ),
      );

  /// The board's own tools share the width, so all of them are always on
  /// screen; the template comes first.
  Widget _tools(bool isTr) => Container(
        color: _bar,
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            for (final (icon, label, onTap) in [
              (
                Icons.dashboard_customize_outlined,
                isTr ? 'Şablon' : 'Template',
                _pickTemplate
              ),
              (
                Icons.add_photo_alternate_outlined,
                isTr ? 'Fotoğraf' : 'Photo',
                _addPhotos
              ),
              (Icons.text_fields_rounded, isTr ? 'Yazı' : 'Text', _addText),
              (
                Icons.emoji_emotions_outlined,
                isTr ? 'Çıkartma' : 'Sticker',
                _addSticker
              ),
              (
                Icons.format_color_fill_rounded,
                isTr ? 'Arka plan' : 'Backdrop',
                _pickBackground
              ),
            ])
              Expanded(child: _tool(icon, label, onTap, minWidth: 0)),
          ],
        ),
      );

  Widget _layerTools(BoardLayer l, bool isTr) => _strip(dark: false, [
        _tool(Icons.check_rounded, isTr ? 'Bitti' : 'Done',
            () => setState(() => _selected = null)),
        if (l.type == LayerType.text) ...[
          _tool(Icons.edit_outlined, isTr ? 'Düzenle' : 'Edit',
              () => _addText(l)),
          _tool(Icons.palette_outlined, isTr ? 'Renk' : 'Colour',
              () => _pickColor((c) => l.color = c ?? l.color)),
          _tool(Icons.sticky_note_2_outlined, isTr ? 'Kâğıt' : 'Paper',
              () => _pickColor((c) => l.paper = c, allowNone: true)),
        ],
        if (l.type == LayerType.photo) ...[
          _tool(Icons.swap_horiz_rounded, isTr ? 'Değiştir' : 'Replace',
              _replacePhoto),
          _tool(Icons.crop_square_rounded, isTr ? 'Çerçeve' : 'Frame',
              () => _pickFrame(l)),
          _tool(Icons.auto_fix_high_outlined, isTr ? 'Filtre' : 'Filter',
              () => _pickFilter(l)),
        ],
        if (l.type == LayerType.sticker &&
            DreamStickers.drawn.contains(l.sticker))
          _tool(Icons.palette_outlined, isTr ? 'Renk' : 'Colour',
              () => _pickColor((c) => l.color = c ?? l.color)),
        _tool(Icons.flip_to_front_rounded, isTr ? 'Öne' : 'Front', _front),
        _tool(Icons.flip_to_back_rounded, isTr ? 'Arkaya' : 'Back', _back),
        _tool(Icons.copy_rounded, isTr ? 'Kopyala' : 'Copy', _duplicate),
        _tool(Icons.delete_outline_rounded, isTr ? 'Sil' : 'Delete', _delete,
            danger: true),
      ]);

  Future<void> _pickColor(void Function(Color?) set,
      {bool allowNone = false}) async {
    final isTr = _tr(context);
    final picked = await showModalBottomSheet<(Color?,)>(
      context: context,
      backgroundColor: _bar,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              if (allowNone)
                _Dot(
                  color: null,
                  label: isTr ? 'Kâğıtsız' : 'None',
                  onTap: () => Navigator.pop(ctx, (null,)),
                ),
              for (final c in _swatches)
                _Dot(color: c, onTap: () => Navigator.pop(ctx, (c,))),
            ],
          ),
        ),
      ),
    );
    if (picked != null) _change(() => set(picked.$1));
  }

  Future<void> _pickFrame(BoardLayer l) async {
    final isTr = _tr(context);
    final picked = await _ask<PhotoFrame>(isTr ? 'Çerçeve' : 'Frame', [
      (PhotoFrame.none, Icons.crop_free_rounded, isTr ? 'Yok' : 'None'),
      (
        PhotoFrame.white,
        Icons.crop_square_rounded,
        isTr ? 'Beyaz kenar' : 'White edge'
      ),
      (PhotoFrame.polaroid, Icons.photo_outlined, 'Polaroid'),
      (
        PhotoFrame.rounded,
        Icons.rounded_corner_rounded,
        isTr ? 'Yuvarlak köşe' : 'Rounded'
      ),
      (PhotoFrame.circle, Icons.circle_outlined, isTr ? 'Daire' : 'Circle'),
    ]);
    if (picked != null) _change(() => l.frame = picked);
  }

  Future<void> _pickFilter(BoardLayer l) async {
    final isTr = _tr(context);
    final picked = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: _bar,
      builder: (ctx) => SafeArea(
        child: SizedBox(
          height: 132,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            children: [
              for (final (i, (tr, en)) in DreamFilters.names.indexed)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.pop(ctx, i),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox.square(
                            dimension: 64,
                            child: DreamFilters.apply(
                              i,
                              dreamImage(l.path) == null
                                  ? const ColoredBox(color: Colors.grey)
                                  : Image(
                                      image: dreamImage(l.path)!,
                                      fit: BoxFit.cover),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(isTr ? tr : en,
                            style: TextStyle(
                                color: l.filter == i
                                    ? Colors.white
                                    : Colors.white70,
                                fontSize: 12,
                                fontWeight: l.filter == i
                                    ? FontWeight.w700
                                    : FontWeight.w400)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) _change(() => l.filter = picked);
  }

  Future<T?> _ask<T>(String title, List<(T, IconData, String)> options) =>
      showModalBottomSheet<T>(
        context: context,
        backgroundColor: _bar,
        builder: (ctx) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                child: Text(title,
                    style: const TextStyle(
                        color: _ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w600)),
              ),
              for (final (value, icon, label) in options)
                ListTile(
                  leading: Icon(icon, color: _ink),
                  title: Text(label, style: const TextStyle(color: _ink)),
                  onTap: () => Navigator.pop(ctx, value),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
}

/// The words a shared board goes out with, before the store link.
String shareLine(DreamBoard b, bool tr) {
  final year =
      b.period.kind == PeriodKind.free ? DateTime.now().year : b.period.year;
  return b.space == DreamSpace.sky
      ? (tr
          ? '${b.title} ✨ #visionboard #mira$year'
          : '${b.title} ✨ #visionboard #mira$year')
      : (tr
          ? '${b.title} 🌿 #hayaldengerçeğe #mira$year'
          : '${b.title} 🌿 #dreamtoreality #mira$year');
}

/// A line under the title that suits [b].
String _subtitleOf(DreamBoard b, bool tr) => b.space == DreamSpace.sky
    ? (tr ? 'hayal et, başla, sürdür' : 'dream it, start it, keep it')
    : (tr ? 'birer birer gerçek oldu' : 'one by one, it came true');

/// Draws the board under [key] at story size and keeps it as a file.
Future<File?> renderBoard(GlobalKey key, String name) async {
  final boundary =
      key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null) return null;
  final image = await boundary.toImage(pixelRatio: 1080 / boundary.size.width);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  if (bytes == null) return null;
  final dir = await getTemporaryDirectory();
  final file =
      File('${dir.path}/${name}_${DateTime.now().millisecondsSinceEpoch}.png');
  await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
  return file;
}

Future<List<String>> _pickMoments(BuildContext context) async {
  final moments = MemoryRepository.instance.usable
      .where((p) => p.kind == MemoryKind.moment)
      .take(60)
      .toList();
  final picked = <String>{};
  final isTr = _tr(context);
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: _bar,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(ctx).height * .7,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(isTr ? 'Anlarından seç' : 'Pick moments',
                          style: const TextStyle(
                              color: _ink,
                              fontSize: 18,
                              fontWeight: FontWeight.w600)),
                    ),
                    FilledButton(
                      onPressed: picked.isEmpty
                          ? null
                          : () => Navigator.pop(ctx, true),
                      child: Text(isTr
                          ? '${picked.length} ekle'
                          : 'Add ${picked.length}'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 4,
                  padding: const EdgeInsets.all(8),
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                  children: [
                    for (final m in moments)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => picked.contains(m.path)
                            ? picked.remove(m.path)
                            : picked.add(m.path)),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            memoryImage(m),
                            if (picked.contains(m.path))
                              const ColoredBox(
                                color: Color(0x66000000),
                                child: Icon(Icons.check_circle_rounded,
                                    color: Colors.white),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return ok == true ? picked.toList() : const [];
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.onTap, this.label});
  final Color? color;
  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white38, width: 1.5),
            ),
            child: color == null
                ? const Icon(Icons.block_rounded,
                    color: Colors.white70, size: 20)
                : null,
          ),
        ),
      );
}

class _TextResult {
  const _TextResult(this.text, this.font, this.color, this.paper, this.align);
  final String text;
  final int font;
  final Color color;
  final Color? paper;
  final TextAlign align;
}

/// Writing a text: the words with their face, colour, paper and alignment,
/// shown as they will look.
class _TextSheet extends StatefulWidget {
  const _TextSheet({
    required this.text,
    required this.font,
    required this.color,
    required this.paper,
    required this.align,
    required this.hint,
  });
  final String text;
  final int font;
  final Color color;
  final Color? paper;
  final TextAlign align;
  final String hint;

  @override
  State<_TextSheet> createState() => _TextSheetState();
}

class _TextSheetState extends State<_TextSheet> {
  late final _controller = TextEditingController(text: widget.text);
  late int _font = widget.font;
  late Color _color = widget.color;
  late Color? _paper = widget.paper;
  late TextAlign _align = widget.align;
  var _paperMode = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _done() => Navigator.pop(
      context, _TextResult(_controller.text, _font, _color, _paper, _align));

  @override
  Widget build(BuildContext context) {
    final isTr = _tr(context);
    final style = DreamFonts.style(
      _font,
      TextStyle(fontSize: 30, color: _color, fontWeight: FontWeight.w600),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  color: _ink,
                  tooltip: isTr ? 'Hizala' : 'Align',
                  onPressed: () => setState(() => _align = switch (_align) {
                        TextAlign.center => TextAlign.left,
                        TextAlign.left => TextAlign.right,
                        _ => TextAlign.center,
                      }),
                  icon: Icon(switch (_align) {
                    TextAlign.left => Icons.format_align_left_rounded,
                    TextAlign.right => Icons.format_align_right_rounded,
                    _ => Icons.format_align_center_rounded,
                  }),
                ),
                IconButton(
                  color: _paperMode ? Colors.amberAccent : _ink,
                  tooltip: isTr ? 'Kâğıt rengi' : 'Paper colour',
                  onPressed: () => setState(() => _paperMode = !_paperMode),
                  icon: const Icon(Icons.sticky_note_2_outlined),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _done,
                  child: Text(isTr ? 'Bitti' : 'Done',
                      style: const TextStyle(
                          color: _ink, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              color: _paper,
              child: TextField(
                controller: _controller,
                autofocus: true,
                maxLines: 4,
                minLines: 1,
                textAlign: _align,
                cursorColor: _color,
                style: style,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: widget.hint,
                  hintStyle:
                      style.copyWith(color: _color.withValues(alpha: .4)),
                ),
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final (i, name) in DreamFonts.names.indexed)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        selected: _font == i,
                        onSelected: (_) => setState(() => _font = i),
                        label: Text(
                          'Aa',
                          style: DreamFonts.style(
                              i, const TextStyle(fontSize: 18)),
                        ),
                        tooltip: name,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                children: [
                  if (_paperMode)
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: _Dot(
                          color: null,
                          label: isTr ? 'Kâğıtsız' : 'None',
                          onTap: () => setState(() => _paper = null)),
                    ),
                  for (final c in _swatches)
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: _Dot(
                        color: c,
                        onTap: () => setState(() {
                          if (_paperMode) {
                            _paper = c;
                            // Ink that reads on the new paper.
                            if ((c.computeLuminance() -
                                        _color.computeLuminance())
                                    .abs() <
                                .3) {
                              _color = c.computeLuminance() > .45
                                  ? const Color(0xFF111111)
                                  : Colors.white;
                            }
                          } else {
                            _color = c;
                          }
                        }),
                      ),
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

/// Stickers in tabs: drawn ones that take a colour, ready words, emoji.
class _StickerSheet extends StatefulWidget {
  const _StickerSheet();

  @override
  State<_StickerSheet> createState() => _StickerSheetState();
}

class _StickerSheetState extends State<_StickerSheet> {
  var _tab = 0;

  @override
  Widget build(BuildContext context) {
    final isTr = _tr(context);
    final tabs = [
      isTr ? 'Çizim' : 'Drawn',
      isTr ? 'Etiket' : 'Labels',
      for (final (tr, en, _) in DreamStickers.emojiGroups) isTr ? tr : en,
    ];
    final Widget body;
    if (_tab == 0) {
      body = GridView.count(
        crossAxisCount: 6,
        padding: const EdgeInsets.all(16),
        children: [
          for (final s in DreamStickers.drawn)
            InkWell(
              onTap: () => Navigator.pop(context, s),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Center(
                  child: LayerView(
                    layer: BoardLayer(
                      id: s,
                      type: LayerType.sticker,
                      width: 1,
                      sticker: s,
                      color: s == 'tape'
                          ? const Color(0xFFE9D9A6)
                          : const Color(0xFFFF8FB8),
                    ),
                    size: const Size(36, 36),
                  ),
                ),
              ),
            ),
        ],
      );
    } else if (_tab == 1) {
      body = SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 10,
          runSpacing: 12,
          children: [
            for (final (i, (tr, en, font, ink, paper))
                in DreamStickers.labels.indexed)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.pop(context, 'label:$i'),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: paper,
                    border: paper == null
                        ? Border.all(color: Colors.white24)
                        : null,
                  ),
                  child: Text(
                    isTr ? tr : en,
                    style: DreamFonts.style(
                      font,
                      TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: paper == null && ink.computeLuminance() < .3
                            ? Colors.white
                            : ink,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    } else {
      final (_, _, list) = DreamStickers.emojiGroups[_tab - 2];
      body = GridView.count(
        crossAxisCount: 6,
        padding: const EdgeInsets.all(16),
        children: [
          for (final e in list)
            InkWell(
              onTap: () => Navigator.pop(context, e),
              child:
                  Center(child: Text(e, style: const TextStyle(fontSize: 30))),
            ),
        ],
      );
    }
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .6,
        child: Column(
          children: [
            SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                children: [
                  for (final (i, t) in tabs.indexed)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(t),
                        selected: _tab == i,
                        onSelected: (_) => setState(() => _tab = i),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class _TemplateSheet extends StatelessWidget {
  const _TemplateSheet({required this.space, required this.input});
  final DreamSpace space;
  final TemplateInput input;

  @override
  Widget build(BuildContext context) {
    final isTr = _tr(context);
    final templates = DreamTemplate.forSpace(space);
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .72,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text(isTr ? 'Şablon seç' : 'Pick a template',
                  style: const TextStyle(
                      color: _ink, fontSize: 18, fontWeight: FontWeight.w600)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                  isTr
                      ? 'Fotoğrafların yeni şablona yerleşir; yazıları sonra değiştirebilirsin.'
                      : 'Your photos move into the new template; change the words after.',
                  style: const TextStyle(color: Colors.white60, fontSize: 13)),
            ),
            Expanded(
              child: TemplateGrid(
                templates: templates,
                input: input,
                onPick: (t) => Navigator.pop(context, t),
                isTr: isTr,
                dark: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Live previews of [templates], filled with [input].
class TemplateGrid extends StatefulWidget {
  const TemplateGrid({
    super.key,
    required this.templates,
    required this.input,
    required this.onPick,
    required this.isTr,
    this.dark = false,
  });

  final List<DreamTemplate> templates;
  final TemplateInput input;
  final ValueChanged<DreamTemplate> onPick;
  final bool isTr;
  final bool dark;

  @override
  State<TemplateGrid> createState() => _TemplateGridState();
}

class _TemplateGridState extends State<TemplateGrid> {
  /// The layout shown, or null for all.
  String? _layout;

  @override
  Widget build(BuildContext context) {
    final isTr = widget.isTr;
    final templates = [
      for (final t in widget.templates)
        if (_layout == null || t.layout == _layout) t,
    ];
    final present = {for (final t in widget.templates) t.layout};
    Widget chip(String? id, String label) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(label),
            selected: _layout == id,
            onSelected: (_) => setState(() => _layout = id),
          ),
        );
    return Column(
      children: [
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            children: [
              chip(
                  null,
                  isTr
                      ? 'Tümü (${widget.templates.length})'
                      : 'All (${widget.templates.length})'),
              for (final (id, tr, en) in DreamTemplate.layouts)
                if (present.contains(id)) chip(id, isTr ? tr : en),
            ],
          ),
        ),
        Expanded(child: _grid(templates)),
      ],
    );
  }

  Widget _grid(List<DreamTemplate> templates) {
    final input = widget.input;
    final onPick = widget.onPick;
    final isTr = widget.isTr;
    final dark = widget.dark;
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 9 / 18.6,
        mainAxisSpacing: 14,
        crossAxisSpacing: 12,
      ),
      itemCount: templates.length,
      itemBuilder: (context, i) {
        final t = templates[i];
        final board = t.build(input, id: 'preview');
        return Semantics(
          button: true,
          label: t.name(isTr),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onPick(t),
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: FittedBox(
                      child: IgnorePointer(
                        child: DreamCanvas(
                          board: board,
                          size: const Size(DreamBoard.width, DreamBoard.height),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(t.name(isTr),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 11.5, color: dark ? Colors.white70 : null)),
              ],
            ),
          ),
        );
      },
    );
  }
}
