import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../design_system/nature/nature.dart';
import '../../design_system/nature/nature_form.dart';
import '../../services/growth_service.dart';
import 'dream_album.dart';
import 'dream_model.dart';

bool _tr(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'tr';

ImageProvider _thumb(String path, int width) =>
    ResizeImage(FileImage(File(path)), width: width);

/// The album's pictures by month, newest first.
class AlbumSection extends StatelessWidget {
  const AlbumSection({super.key, required this.isTr, this.onPick});
  final bool isTr;

  /// Set while a picture is picked for a home screen widget: a tap picks it
  /// instead of opening it.
  final ValueChanged<AlbumEntry>? onPick;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final entries = [
      for (final e in DreamAlbum.instance.entries)
        if (File(e.path).existsSync()) e,
    ];
    if (entries.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(32, 28, 32, 0),
        child: Column(
          children: [
            Icon(Icons.photo_album_outlined, size: 52, color: p.muted),
            const SizedBox(height: 14),
            Text(
              isTr ? 'Albümün henüz boş' : 'Your album is empty',
              textAlign: TextAlign.center,
              style: FormText.option(p)
                  .copyWith(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              isTr
                  ? 'Bir panoyu kaydettiğinde ya da hayalini gerçekle karşılaştırdığında bitmiş hâli buraya eklenir ve yedeğine girer.'
                  : 'When you save a board or compare a dream with what came true, the finished picture comes here and into your backup.',
              textAlign: TextAlign.center,
              style: FormText.detail(p),
            ),
          ],
        ),
      );
    }
    final months = <DateTime, List<AlbumEntry>>{};
    for (final e in entries) {
      months
          .putIfAbsent(DateTime(e.createdAt.year, e.createdAt.month), () => [])
          .add(e);
    }
    final locale = isTr ? 'tr' : 'en';
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final MapEntry(key: month, value: list) in months.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 10),
              child: Text(
                DateFormat.yMMMM(locale).format(month),
                style: FormText.option(p).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            LayoutBuilder(
              builder: (context, box) {
                const gap = 10.0;
                final w = (box.maxWidth - 2 * gap) / 3;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final e in list)
                      _Tile(
                        entry: e,
                        width: w,
                        onTap: onPick != null
                            ? () => onPick!(e)
                            : () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => AlbumViewer(
                                        entries: entries,
                                        start: entries.indexOf(e)),
                                  ),
                                ),
                      ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.entry, required this.width, required this.onTap});
  final AlbumEntry entry;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isTr = _tr(context);
    final badge = switch ((entry.kind, entry.space)) {
      (AlbumKind.compare, _) => '🪁→🌷',
      (_, 'garden') => '🌷',
      _ => '🪁',
    };
    return Semantics(
      button: true,
      label:
          '${entry.title}, ${entry.kind == AlbumKind.compare ? (isTr ? 'karşılaştırma' : 'comparison') : DreamNames.of(entry.space == 'garden' ? DreamSpace.garden : DreamSpace.sky, isTr)}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: width,
            height: width * 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image(
                  image: _thumb(entry.path, 360),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const ColoredBox(color: Colors.black12),
                ),
                Positioned(
                  left: 6,
                  top: 6,
                  child: ExcludeSemantics(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: .45),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        child:
                            Text(badge, style: const TextStyle(fontSize: 11)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The album's pictures one by one, to share or delete.
class AlbumViewer extends StatefulWidget {
  const AlbumViewer({super.key, required this.entries, required this.start});
  final List<AlbumEntry> entries;
  final int start;

  @override
  State<AlbumViewer> createState() => _AlbumViewerState();
}

class _AlbumViewerState extends State<AlbumViewer> {
  late final _pages = PageController(initialPage: widget.start);
  late final _entries = [...widget.entries];
  late int _at = widget.start;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  AlbumEntry get _entry => _entries[_at];

  Future<void> _share() async {
    final isTr = _tr(context);
    final e = _entry;
    final result = await SharePlus.instance.share(ShareParams(
      files: [XFile(e.path, mimeType: 'image/png')],
      text: isTr
          ? '${e.title} ✨ #mira${e.createdAt.year}\n${GrowthService.storeLink}'
          : '${e.title} ✨ #mira${e.createdAt.year}\n${GrowthService.storeLink}',
    ));
    GrowthService.instance.log('share', {
      'what': 'dream_album',
      'kind': e.kind.name,
      'result': result.status.name,
    });
  }

  Future<void> _delete() async {
    final isTr = _tr(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isTr ? 'Albümden silinsin mi?' : 'Delete from the album?'),
        content: Text(isTr
            ? 'Bu resim albümden ve yedeğinden silinir. Panon yerinde kalır.'
            : 'This picture leaves the album and your backup. Your board stays.'),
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
    await DreamAlbum.instance.remove(_entry.id);
    if (!mounted) return;
    setState(() {
      _entries.removeAt(_at);
      if (_at >= _entries.length) _at = _entries.length - 1;
    });
    if (_entries.isEmpty) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isTr = _tr(context);
    if (_entries.isEmpty) return const Scaffold(backgroundColor: Colors.black);
    final e = _entry;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: Text(e.title),
          actions: [
            IconButton(
              tooltip: isTr ? 'Paylaş' : 'Share',
              onPressed: _share,
              icon: const Icon(Icons.ios_share_rounded),
            ),
            IconButton(
              tooltip: isTr ? 'Sil' : 'Delete',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: _entries.length,
                onPageChanged: (i) => setState(() => _at = i),
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image(
                        image: _thumb(_entries[i].path, 1080),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  DateFormat.yMMMMd(isTr ? 'tr' : 'en').format(e.createdAt),
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
