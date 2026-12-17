import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'dream_model.dart';

/// A photo to lay out, with its height over its width.
typedef TemplatePhoto = ({String? path, double aspect});

/// What a template is filled with.
class TemplateInput {
  const TemplateInput({
    required this.space,
    required this.title,
    required this.subtitle,
    required this.photos,
    this.seed = 1,
    this.tr = true,
  });

  final bool tr;
  final DreamSpace space;
  final String title;
  final String subtitle;
  final List<TemplatePhoto> photos;
  final int seed;
}

/// The colours of a template.
class TemplatePalette {
  const TemplatePalette(this.id, this.background, this.ink, this.papers);
  final String id;
  final List<Color> background;
  final Color ink;
  final List<Color> papers;

  /// Ink that reads on [paper].
  Color inkOn(Color paper) =>
      paper.computeLuminance() > .45 ? const Color(0xFF231F1C) : Colors.white;

  static const cream = TemplatePalette(
      'cream',
      [Color(0xFFF3E9D2)],
      Color(0xFF2B2622),
      [
        Color(0xFFFFFFFF),
        Color(0xFFF6C9D0),
        Color(0xFFCFE3F0),
        Color(0xFF1F1D1B)
      ]);
  static const blush = TemplatePalette(
      'blush',
      [Color(0xFFFBE3E8), Color(0xFFF7CAD3)],
      Color(0xFF3A2328),
      [Color(0xFFFFFFFF), Color(0xFFFFE9A8), Color(0xFFF4A6B8)]);
  static const night = TemplatePalette(
      'night',
      [Color(0xFF141428), Color(0xFF2B2350)],
      Color(0xFFFFFFFF),
      [Color(0xFFFF4FA3), Color(0xFF4FE3FF), Color(0xFFF5F542)]);
  static const sage = TemplatePalette(
      'sage',
      [Color(0xFFE9F0E1), Color(0xFFD3E0C6)],
      Color(0xFF26331F),
      [Color(0xFFFFFFFF), Color(0xFFF3E9D2), Color(0xFFB86F5A)]);
  static const sunset = TemplatePalette(
      'sunset',
      [Color(0xFFFFD3A5), Color(0xFFFD6585)],
      Color(0xFF3B1F2B),
      [Color(0xFFFFFFFF), Color(0xFFFFF4D6), Color(0xFF540D6E)]);
  static const mono = TemplatePalette(
      'mono',
      [Color(0xFFF4F1EA)],
      Color(0xFF111111),
      [Color(0xFF111111), Color(0xFFFFFFFF), Color(0xFFD8D2C4)]);
  static const sky = TemplatePalette(
      'sky',
      [Color(0xFF9FC5E8), Color(0xFFF6D6E3)],
      Color(0xFF1E2D38),
      [Color(0xFFFFFFFF), Color(0xFFFFF7D6), Color(0xFFCFE3F0)]);
  static const lilac = TemplatePalette(
      'lilac',
      [Color(0xFFE8DDF7), Color(0xFFD5C4F0)],
      Color(0xFF2E2440),
      [Color(0xFFFFFFFF), Color(0xFFFFF4D6), Color(0xFFC3A6E8)]);
  static const ocean = TemplatePalette(
      'ocean',
      [Color(0xFFCFE8F5), Color(0xFF7FB8D9)],
      Color(0xFF13324A),
      [Color(0xFFFFFFFF), Color(0xFFFFF7D6), Color(0xFFF6C9D0)]);
  static const peach = TemplatePalette(
      'peach',
      [Color(0xFFFFE8D6)],
      Color(0xFF4A2C20),
      [Color(0xFFFFFFFF), Color(0xFFFFD3A5), Color(0xFFC8553D)]);
  static const forest = TemplatePalette(
      'forest',
      [Color(0xFF2F4A35), Color(0xFF1E3324)],
      Color(0xFFF4F1EA),
      [Color(0xFFF3E9D2), Color(0xFFFFE9A8), Color(0xFFB8D8BA)]);
  static const neon = TemplatePalette(
      'neon',
      [Color(0xFF0B0B16), Color(0xFF1A0B2E)],
      Color(0xFFFFFFFF),
      [Color(0xFFFF2FD6), Color(0xFF39FF14), Color(0xFF00E5FF)]);
  static const butter = TemplatePalette(
      'butter',
      [Color(0xFFFFF4D6)],
      Color(0xFF3A3020),
      [Color(0xFFFFFFFF), Color(0xFFFFD23F), Color(0xFFFF8FB8)]);
  static const cork = TemplatePalette(
      'cork',
      [Color(0xFFC9A57F)],
      Color(0xFF2B2622),
      [Color(0xFFFFFFFF), Color(0xFFFFF7D6), Color(0xFFFFE1E6)]);
}

/// A ready layout the user starts from.
class DreamTemplate {
  const DreamTemplate({
    required this.id,
    required this.tr,
    required this.en,
    required this.layout,
    required this.palette,
  });

  final String id;
  final String tr, en;
  final String layout;
  final TemplatePalette palette;

  String name(bool isTr) => isTr ? tr : en;

  /// A board in this template, filled with [input].
  DreamBoard build(TemplateInput input, {String? id, DateTime? now}) {
    final made = _Maker(input, palette);
    switch (layout) {
      case 'scatter':
        made.scatter();
      case 'grid':
        made.grid();
      case 'magazine':
        made.magazine();
      case 'hero':
        made.hero();
      case 'film':
        made.film();
      case 'arch':
        made.arch();
      case 'stars':
        made.stars();
      case 'notes':
        made.notes();
      case 'collage':
        made.collage();
      case 'booth':
        made.booth();
      case 'postcard':
        made.postcard();
      case 'stack':
        made.stack();
      case 'moodboard':
        made.moodboard();
      case 'poster':
        made.poster();
    }
    final at = now ?? DateTime.now();
    return DreamBoard(
      id: id ?? '${at.microsecondsSinceEpoch}',
      space: input.space,
      title: input.title,
      period: const DreamPeriod.free(),
      background: palette.background,
      layers: made.layers,
      createdAt: at,
      template: this.id,
    );
  }

  static const _layouts = [
    ('scatter', 'Dağınık', 'Scattered'),
    ('magazine', 'Dergi', 'Magazine'),
    ('grid', 'Izgara', 'Grid'),
    ('hero', 'Kahraman', 'Hero'),
    ('notes', 'Günlük', 'Journal'),
    ('arch', 'Kemer', 'Arches'),
    ('stars', 'Yıldızlar', 'Stars'),
    ('film', 'Film', 'Film'),
    ('collage', 'Mozaik', 'Mosaic'),
    ('booth', 'Fotoğraf kabini', 'Photo booth'),
    ('postcard', 'Kartpostal', 'Postcard'),
    ('stack', 'Polaroid yığını', 'Polaroid pile'),
    ('moodboard', 'Mood board', 'Mood board'),
    ('poster', 'Poster', 'Poster'),
  ];

  /// The layouts, for filtering: id and name.
  static List<(String, String, String)> get layouts => _layouts;

  static const _palettes = {
    'scatter': [
      TemplatePalette.cork,
      TemplatePalette.blush,
      TemplatePalette.sage,
      TemplatePalette.lilac,
    ],
    'magazine': [
      TemplatePalette.cream,
      TemplatePalette.blush,
      TemplatePalette.sunset,
      TemplatePalette.neon,
    ],
    'grid': [
      TemplatePalette.cream,
      TemplatePalette.mono,
      TemplatePalette.night,
      TemplatePalette.peach,
    ],
    'hero': [
      TemplatePalette.sage,
      TemplatePalette.sky,
      TemplatePalette.sunset,
      TemplatePalette.ocean,
    ],
    'notes': [
      TemplatePalette.cream,
      TemplatePalette.cork,
      TemplatePalette.blush,
      TemplatePalette.butter,
    ],
    'arch': [
      TemplatePalette.blush,
      TemplatePalette.sage,
      TemplatePalette.sky,
      TemplatePalette.peach,
    ],
    'stars': [
      TemplatePalette.night,
      TemplatePalette.sky,
      TemplatePalette.sunset,
      TemplatePalette.forest,
    ],
    'film': [
      TemplatePalette.night,
      TemplatePalette.mono,
      TemplatePalette.cream,
      TemplatePalette.lilac,
    ],
    'collage': [
      TemplatePalette.mono,
      TemplatePalette.lilac,
      TemplatePalette.peach,
    ],
    'booth': [
      TemplatePalette.blush,
      TemplatePalette.ocean,
      TemplatePalette.butter,
    ],
    'postcard': [
      TemplatePalette.cream,
      TemplatePalette.sky,
      TemplatePalette.peach,
    ],
    'stack': [
      TemplatePalette.cork,
      TemplatePalette.forest,
      TemplatePalette.lilac,
    ],
    'moodboard': [
      TemplatePalette.sage,
      TemplatePalette.butter,
      TemplatePalette.neon,
    ],
    'poster': [
      TemplatePalette.neon,
      TemplatePalette.sunset,
      TemplatePalette.ocean,
    ],
  };

  static const _paletteNames = {
    'cream': ('Krem', 'Cream'),
    'blush': ('Pembe', 'Blush'),
    'night': ('Gece', 'Night'),
    'sage': ('Adaçayı', 'Sage'),
    'sunset': ('Gün batımı', 'Sunset'),
    'mono': ('Gazete', 'Newsprint'),
    'sky': ('Gökyüzü', 'Sky'),
    'cork': ('Mantar', 'Cork'),
    'lilac': ('Lila', 'Lilac'),
    'ocean': ('Okyanus', 'Ocean'),
    'peach': ('Şeftali', 'Peach'),
    'forest': ('Orman', 'Forest'),
    'neon': ('Neon', 'Neon'),
    'butter': ('Tereyağı', 'Butter'),
  };

  /// Every template: each layout in its palettes.
  static final all = <DreamTemplate>[
    for (final (layout, tr, en) in _layouts)
      for (final p in _palettes[layout]!)
        DreamTemplate(
          id: '$layout-${p.id}',
          tr: '$tr · ${_paletteNames[p.id]!.$1}',
          en: '$en · ${_paletteNames[p.id]!.$2}',
          layout: layout,
          palette: p,
        ),
  ];

  static DreamTemplate byId(String? id) =>
      all.firstWhere((t) => t.id == id, orElse: () => all.first);

  /// Templates that suit [space] first.
  static List<DreamTemplate> forSpace(DreamSpace space) {
    final first = space == DreamSpace.sky
        ? const {'stars', 'hero', 'arch', 'magazine', 'poster', 'postcard'}
        : const {'scatter', 'notes', 'grid', 'film', 'collage', 'booth'};
    return [
      for (final t in all)
        if (first.contains(t.layout)) t,
      for (final t in all)
        if (!first.contains(t.layout)) t,
    ];
  }
}

/// Builds the layers of one template.
class _Maker {
  _Maker(this.input, this.palette) : random = math.Random(input.seed);
  final TemplateInput input;
  final TemplatePalette palette;
  final math.Random random;
  final layers = <BoardLayer>[];
  var _n = 0;

  String _id() => 'l${input.seed}_${_n++}';
  double _tilt(double max) => (random.nextDouble() - .5) * 2 * max;
  Color _paper([int? i]) => palette.papers[
      (i ?? random.nextInt(palette.papers.length)) % palette.papers.length];

  /// The photos, at least [min] of them, with empty frames to fill.
  List<TemplatePhoto> _photos(int min, [int? max]) {
    final list = [...input.photos];
    while (list.length < min) {
      list.add((path: null, aspect: 1.0));
    }
    return max == null ? list : list.take(max).toList();
  }

  void photo(TemplatePhoto p, double x, double y, double w,
      {double rotation = 0,
      PhotoFrame frame = PhotoFrame.none,
      double? aspect,
      int filter = 0}) {
    layers.add(BoardLayer(
      id: _id(),
      type: LayerType.photo,
      x: x,
      y: y,
      width: w,
      rotation: rotation,
      path: p.path,
      aspect: aspect ?? p.aspect.clamp(.6, 1.6),
      frame: frame,
      filter: filter,
    ));
  }

  void words(String text, double x, double y, double w,
      {int font = 0,
      Color? color,
      Color? paper,
      double rotation = 0,
      TextAlign align = TextAlign.center}) {
    if (text.trim().isEmpty) return;
    layers.add(BoardLayer(
      id: _id(),
      type: LayerType.text,
      x: x,
      y: y,
      width: w,
      rotation: rotation,
      text: text,
      font: font,
      color: color ?? (paper == null ? palette.ink : palette.inkOn(paper)),
      paper: paper,
      align: align,
    ));
  }

  void sticker(String name, double x, double y, double w,
      {Color? color, double rotation = 0}) {
    layers.add(BoardLayer(
      id: _id(),
      type: LayerType.sticker,
      x: x,
      y: y,
      width: w,
      rotation: rotation,
      sticker: name,
      color: color ?? palette.ink,
    ));
  }

  /// Letters cut from magazines, each its own layer.
  /// Returns where the last line ends, down the board.
  double cutTitle(String text, double y, {double size = .12}) {
    var lines = text.split('\n');
    // A long title is cut into two lines at the middle space.
    if (lines.length == 1 &&
        lines.first.length > 8 &&
        lines.first.contains(' ')) {
      final t = lines.first;
      final mid = t.length ~/ 2;
      var at = -1;
      for (var i = 0; i < t.length; i++) {
        if (t[i] == ' ' && (at == -1 || (i - mid).abs() < (at - mid).abs())) {
          at = i;
        }
      }
      lines = [t.substring(0, at), t.substring(at + 1)];
    }
    final longest = lines.map((l) => l.characters.length).fold(1, math.max);
    final step = math.min(size * .95, .9 / longest);
    // A letter is about as tall as it is wide, plus room between lines.
    final lineHeight = step * DreamBoard.width / DreamBoard.height * 1.45;
    for (final (li, line) in lines.indexed) {
      final chars = line.characters.toList();
      final start = .5 - step * (chars.length - 1) / 2;
      for (final (i, ch) in chars.indexed) {
        if (ch == ' ') continue;
        final paper = _paper();
        words(ch, start + i * step, y + li * lineHeight, step * 1.02,
            font: const [5, 1, 7, 4, 8, 10, 14][random.nextInt(7)],
            paper: paper,
            rotation: _tilt(.14));
      }
    }
    return y + (lines.length - .5) * lineHeight;
  }

  String get _sub => input.subtitle;
  bool get _tr => input.tr;
  String get _title => input.title;

  void scatter() {
    final ps = _photos(4, 8);
    final spots = [
      (.3, .27),
      (.72, .22),
      (.28, .55),
      (.73, .5),
      (.32, .8),
      (.7, .8),
      (.5, .4),
      (.5, .66),
    ];
    final w = ps.length <= 4 ? .48 : .4;
    for (final (i, p) in ps.indexed) {
      final (x, y) = spots[i % spots.length];
      photo(p, x + _tilt(.03), y + _tilt(.02), w,
          rotation: _tilt(.12), frame: PhotoFrame.polaroid, aspect: 1);
      sticker('tape', x + _tilt(.04), y - w * .5 * 9 / 16 - .015, .16,
          color: const Color(0xFFE9D9A6), rotation: _tilt(.25));
    }
    words(_title, .5, .085, .82,
        font: 2, paper: _paper(0), rotation: _tilt(.04));
    words(_sub, .5, .955, .7, font: 2, rotation: _tilt(.03));
    sticker('🌸', .88, .93, .12);
    sticker('✨', .1, .14, .1);
  }

  void grid() {
    final ps = _photos(6, 6);
    const cols = 2;
    final cell = 1 / cols;
    final rowH = cell * DreamBoard.width / DreamBoard.height;
    for (final (i, p) in ps.indexed) {
      final r = i ~/ cols, c = i % cols;
      // Two rows above the title, the rest below.
      final top = r < 2 ? r * rowH : r * rowH + .18;
      photo(p, cell * (c + .5), top + rowH / 2, cell, aspect: 1);
    }
    words(_title.toUpperCase(), .5, 2 * rowH + .07, .9,
        font: 4, paper: _paper(0), rotation: _tilt(.02));
    words(_sub, .5, 2 * rowH + .145, .7, font: 1);
  }

  void magazine() {
    final ps = _photos(5, 9);
    final rects = [
      (.28, .12, .58),
      (.78, .15, .46),
      (.22, .62, .5),
      (.74, .63, .56),
      (.5, .86, .62),
      (.16, .86, .34),
      (.86, .88, .34),
      (.55, .14, .3),
      (.45, .62, .3),
    ];
    for (final (i, p) in ps.indexed) {
      final (x, y, w) = rects[i % rects.length];
      photo(p, x, y, w,
          rotation: _tilt(.05), aspect: .9 + random.nextDouble() * .4);
    }
    final end = cutTitle(_title, .33, size: .13);
    words(_sub, .5, end + .045, .74,
        font: 1, paper: _paper(1), rotation: _tilt(.03));
    for (final (x, y, w) in [(.82, .44, .16), (.12, .38, .14)]) {
      sticker(const ['✨', '🦋', '💫', '🌙'][random.nextInt(4)], x, y, w);
    }
  }

  void hero() {
    final ps = _photos(4);
    photo(ps.first, .5, .3, .86, frame: PhotoFrame.rounded, aspect: .82);
    words(_title, .5, .66, .84, font: 6);
    words(_sub, .5, .74, .6, font: 1);
    final rest = ps.skip(1).take(4).toList();
    final w = .8 / math.max(3, rest.length);
    for (final (i, p) in rest.indexed) {
      photo(p, .5 + (i - (rest.length - 1) / 2) * (w + .03), .87, w,
          frame: PhotoFrame.circle);
    }
    sticker('sparkle', .86, .06, .1, color: _paper(1));
  }

  void film() {
    final ps = _photos(4, 5);
    final n = ps.length;
    final h = .82 / n;
    final w = h * DreamBoard.height / DreamBoard.width * .92;
    // The strip.
    layers.add(BoardLayer(
      id: _id(),
      type: LayerType.sticker,
      x: .36,
      y: .5,
      width: w + .14,
      sticker: 'tape',
      color: const Color(0xFF0B0B0B),
    ));
    layers.last.rotation = math.pi / 2;
    layers.last.width = 1.1;
    for (final (i, p) in ps.indexed) {
      final y = .09 + h * (i + .5);
      photo(p, .36, y, w, aspect: .78, filter: palette.id == 'mono' ? 1 : 0);
      words('${i + 1}', .36 - w / 2 - .06, y, .05,
          font: 11, color: const Color(0xFFF5C542));
    }
    words(_title, .82, .5, .9,
        font: 4,
        rotation: -math.pi / 2,
        color: palette.id == 'night' ? Colors.white : palette.ink);
    words(_sub, .82, .9, .3, font: 11, color: palette.papers.first);
  }

  void arch() {
    final ps = _photos(4, 6);
    for (final (i, p) in ps.indexed) {
      final left = i.isEven;
      final y = .24 + (i ~/ 2) * .26 + (left ? 0 : .1);
      photo(p, left ? .28 : .72, y, .42,
          frame: PhotoFrame.rounded, aspect: 1.02);
    }
    words(_title, .5, .06, .7, font: 13, align: TextAlign.center);
    words(_sub, .5, .955, .6, font: 2);
    sticker('flower', .9, .95, .1, color: _paper(2));
  }

  void stars() {
    final ps = _photos(3, 7);
    final spots = [
      (.3, .32, .4),
      (.72, .42, .34),
      (.36, .62, .3),
      (.7, .7, .26),
      (.22, .82, .22),
      (.78, .88, .2),
      (.5, .88, .16)
    ];
    for (final (i, p) in ps.indexed) {
      final (x, y, w) = spots[i % spots.length];
      photo(p, x, y, w, frame: PhotoFrame.circle);
    }
    words(_title, .46, .1, .76, font: 3, color: Colors.white);
    words(_sub, .5, .17, .6,
        font: 1, color: Colors.white.withValues(alpha: .85));
    for (var i = 0; i < 9; i++) {
      sticker(i.isEven ? 'sparkle' : 'star', random.nextDouble(),
          .22 + random.nextDouble() * .74, .04 + random.nextDouble() * .05,
          color: i % 3 == 0 ? palette.papers.last : Colors.white);
    }
    sticker('moon', .9, .05, .08, color: const Color(0xFFFFF1B8));
  }

  void notes() {
    final ps = _photos(3, 4);
    for (final (i, p) in ps.indexed) {
      final left = i.isEven;
      final y = .2 + i * .22;
      photo(p, left ? .3 : .7, y, .44,
          frame: PhotoFrame.white, rotation: _tilt(.06), aspect: .8);
      sticker('tape', left ? .3 : .7, y - .13, .14,
          color: _paper(1).withValues(alpha: 1), rotation: _tilt(.3));
      final sky = input.space == DreamSpace.sky;
      final note = sky
          ? (_tr
              ? ['bir gün…', 'yakında', 'neden olmasın?', 'hayalim']
              : ['someday…', 'soon', 'why not?', 'my dream'])
          : (_tr
              ? ['yaptım ✓', 'oldu!', 'ilk kez', 'gurur']
              : ['did it ✓', 'it happened!', 'first time', 'so proud']);
      words(note[i % note.length], left ? .75 : .25, y, .34,
          font: 2, rotation: _tilt(.08));
    }
    words(_title, .5, .055, .8,
        font: 2, paper: _paper(0), rotation: _tilt(.03));
    words(_sub, .5, .955, .7, font: 15);
  }

  /// Photo height on the board, as a share of its height.
  double _h(double w, double aspect) =>
      w * aspect * DreamBoard.width / DreamBoard.height;

  void collage() {
    final ps = _photos(6, 6);
    // A big square and two small ones above the title, mirrored below.
    const big = 2 / 3, small = 1 / 3;
    final bh = _h(big, 1), sh = _h(small, 1);
    final spots = [
      (big / 2, bh / 2, big),
      (1 - small / 2, sh / 2, small),
      (1 - small / 2, sh * 1.5, small),
      (1 - big / 2, 1 - bh / 2, big),
      (small / 2, 1 - sh * 1.5, small),
      (small / 2, 1 - sh / 2, small),
    ];
    for (final (i, p) in ps.indexed) {
      final (x, y, w) = spots[i];
      photo(p, x, y, w, aspect: 1, filter: palette.id == 'mono' ? 1 : 0);
    }
    words(_title.toUpperCase(), .5, .47, .9,
        font: 4, paper: _paper(0), rotation: _tilt(.03));
    words(_sub, .5, .545, .66, font: 1, paper: _paper(2));
  }

  void booth() {
    final ps = _photos(4, 4);
    const w = .42, aspect = .75;
    final h = _h(w, aspect);
    // The white strip of a photo booth.
    sticker('tape', .5, .53, 1.6,
        color: Colors.white, rotation: math.pi / 2 + .03);
    for (final (i, p) in ps.indexed) {
      photo(p, .5, .17 + h / 2 + i * (h + .014), w,
          aspect: aspect, rotation: .03, filter: i == 3 ? 1 : 0);
    }
    words(_title, .5, .07, .84, font: 2, rotation: _tilt(.03));
    words(_sub, .5, .965, .6, font: 11);
    sticker('heart', .15, .3, .1, color: _paper(2), rotation: -.2);
    sticker('sparkle', .86, .62, .1, color: _paper(1));
    sticker('✨', .14, .8, .1);
  }

  void postcard() {
    final ps = _photos(1, 4);
    photo(ps.first, .5, .28, .9, frame: PhotoFrame.white, aspect: .74);
    // The stamp in the corner, with its postmark.
    if (ps.length > 1) {
      photo(ps[1], .8, .56, .22,
          frame: PhotoFrame.white, aspect: 1.15, rotation: .08);
    } else {
      sticker('burst', .8, .56, .22, color: _paper(2), rotation: .1);
    }
    sticker('wave', .62, .6, .26, color: palette.ink.withValues(alpha: .45));
    words(_title, .36, .68, .6, font: 2, align: TextAlign.left);
    words(_sub, .36, .745, .56, font: 15, align: TextAlign.left);
    for (var i = 0; i < 3; i++) {
      sticker('underline', .36, .79 + i * .035, .58,
          color: palette.ink.withValues(alpha: .25));
    }
    final rest = ps.skip(2).toList();
    for (final (i, p) in rest.indexed) {
      photo(p, .3 + i * .4, .9, .3,
          frame: PhotoFrame.polaroid, aspect: 1, rotation: _tilt(.1));
    }
  }

  void stack() {
    final ps = _photos(3, 6);
    final n = ps.length;
    for (final (i, p) in ps.indexed) {
      final t = n == 1 ? .5 : i / (n - 1);
      photo(p, .36 + t * .28 + _tilt(.03), .18 + t * .5, .58,
          frame: PhotoFrame.polaroid,
          aspect: 1,
          rotation: (i.isEven ? -1 : 1) * (.06 + random.nextDouble() * .08));
    }
    sticker('clip', .3, .07, .12, color: _paper(1), rotation: -.3);
    words(_title, .5, .87, .86, font: 3, color: palette.ink);
    words(_sub, .5, .945, .66, font: 1, paper: _paper(0));
  }

  void moodboard() {
    final ps = _photos(6, 6);
    const cell = .3;
    final ch = _h(cell, 1);
    const cols = [.183, .5, .817];
    final rows = [.3, .3 + ch + .02, .3 + 2 * (ch + .02)];
    // Three tiles are colour with a word on them, the rest photos.
    const wordTiles = {1, 5, 6};
    final sky = input.space == DreamSpace.sky;
    final notes = sky
        ? (_tr ? ['hayal', 'cesaret', 'özgür'] : ['dream', 'brave', 'free'])
        : (_tr ? ['yaptım', 'gurur', 'mutlu'] : ['did it', 'proud', 'happy']);
    var p = 0, w = 0;
    for (var i = 0; i < 9; i++) {
      final x = cols[i % 3], y = rows[i ~/ 3];
      if (wordTiles.contains(i)) {
        final paper = palette.papers[(w + 1) % palette.papers.length];
        sticker('tile', x, y, cell, color: paper);
        words(notes[w % notes.length], x, y, cell * .8,
            font: const [6, 9, 13][w % 3], color: palette.inkOn(paper));
        w++;
      } else {
        photo(ps[p++ % ps.length], x, y, cell,
            frame: PhotoFrame.rounded, aspect: 1);
      }
    }
    words(_title, .5, .1, .86, font: 6);
    words(_sub, .5, .17, .7, font: 1);
    sticker('sparkle', .9, .9, .08, color: _paper(2));
    sticker('dots', .5, .93, .3, color: palette.ink.withValues(alpha: .4));
  }

  void poster() {
    final ps = _photos(1, 3);
    final lines = _title.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final shown = lines.take(3).toList();
    for (final (i, word) in shown.indexed) {
      words(word.toUpperCase(), .5, .065 + i * .085, .94,
          font: i.isEven ? 4 : 9,
          color: i == 1 ? palette.papers.first : palette.ink);
    }
    photo(ps.first, .5, 1 - _h(1, 1.2) / 2, 1, aspect: 1.2);
    for (final (i, p) in ps.skip(1).indexed) {
      photo(p, i == 0 ? .2 : .8, .9, .28,
          frame: PhotoFrame.polaroid, aspect: 1, rotation: i == 0 ? -.1 : .1);
    }
    words(_sub, .5, .345, .7, font: 1, paper: _paper(1), rotation: -.03);
  }
}

/// The height over the width of the picture at [path], read without
/// decoding the whole picture.
Future<double> photoAspect(String path) async {
  try {
    final buffer = await ui.ImmutableBuffer.fromFilePath(path);
    final d = await ui.ImageDescriptor.encoded(buffer);
    final a = d.height / d.width;
    d.dispose();
    buffer.dispose();
    return a.isFinite && a > 0 ? a : 1;
  } catch (_) {
    return 1;
  }
}
