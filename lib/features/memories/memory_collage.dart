import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'memory_repository.dart';
import 'memory_widgets.dart';

/// How a title is set.
enum TitleMode {
  /// Letters cut from magazines, each on its own scrap.
  cut,

  /// Large italic letters written straight on the wall.
  script,

  /// Capitals printed on one wide strip of paper.
  stamp,

  /// White capitals punched into black label tape.
  label,

  /// Bright letters that glow, as neon.
  glow,
}

ColorFilter _matrix(List<double> m) => ColorFilter.matrix(m);

const _grey = <double>[
  .2126, .7152, .0722, 0, 0, //
  .2126, .7152, .0722, 0, 0,
  .2126, .7152, .0722, 0, 0,
  0, 0, 0, 1, 0,
];
const _sepia = <double>[
  .393, .769, .189, 0, 0, //
  .349, .686, .168, 0, 0,
  .272, .534, .131, 0, 0,
  0, 0, 0, 1, 0,
];
const _soft = <double>[
  .8, .1, .1, 0, 34, //
  .1, .8, .1, 0, 30,
  .1, .1, .8, 0, 38,
  0, 0, 0, 1, 0,
];
const _warm = <double>[
  1.12, 0, 0, 0, 8, //
  0, 1.04, 0, 0, 4,
  0, 0, .9, 0, -6,
  0, 0, 0, 1, 0,
];
const _night = <double>[
  1.1, 0, 0, 0, -22, //
  0, 1.05, 0, 0, -22,
  0, 0, 1.2, 0, -12,
  0, 0, 0, 1, 0,
];

/// One look of the photo wall.
class CollageStyle {
  const CollageStyle({
    required this.id,
    required this.tr,
    required this.en,
    required this.background,
    required this.papers,
    this.filter,
    this.frame = 0,
    this.frameColor = const Color(0xFFFFFFFF),
    this.gap = 0,
    this.tilt = 1,
    this.columns = 4,
    this.tape = false,
    this.title = TitleMode.cut,
    this.letters = const [null, 'serif', 'monospace'],
    this.words = const [null, 'serif'],
  });

  final String id;
  final String tr, en;
  final Color background;

  /// Paper and ink colours for the words and the title.
  final List<(Color, Color)> papers;
  final List<double>? filter;

  /// A border round each photo, as on prints.
  final double frame;
  final Color frameColor;

  /// Room between photos.
  final double gap;

  /// How much photos and papers lean, 0 for none.
  final double tilt;
  final int columns;

  /// A piece of tape on each paper.
  final bool tape;
  final TitleMode title;
  final List<String?> letters;
  final List<String?> words;

  String name(bool isTr) => isTr ? tr : en;

  static const all = <CollageStyle>[
    CollageStyle(
      id: 'magazine',
      tr: 'Dergi',
      en: 'Magazine',
      background: Color(0xFFF3E9D2),
      papers: [
        (Color(0xFFFFFFFF), Color(0xFF231F1C)),
        (Color(0xFFF6C9D0), Color(0xFF3A2328)),
        (Color(0xFFF3E9D2), Color(0xFF2B2622)),
        (Color(0xFF1F1D1B), Color(0xFFFFFFFF)),
        (Color(0xFFCFE3F0), Color(0xFF1E2D38)),
        (Color(0xFFE5EFD9), Color(0xFF26331F)),
      ],
    ),
    CollageStyle(
      id: 'polaroid',
      tr: 'Polaroid',
      en: 'Polaroid',
      background: Color(0xFFC9A57F),
      papers: [
        (Color(0xFFFFFFFF), Color(0xFF2B2622)),
        (Color(0xFFFFF7D6), Color(0xFF2B2622)),
        (Color(0xFFFFE1E6), Color(0xFF3A2328)),
      ],
      frame: 5,
      gap: 7,
      tilt: 1.8,
      columns: 3,
      tape: true,
      title: TitleMode.label,
      words: ['serif'],
    ),
    CollageStyle(
      id: 'pastel',
      tr: 'Pastel',
      en: 'Pastel',
      background: Color(0xFFFBEFF3),
      papers: [
        (Color(0xFFE8DDF7), Color(0xFF3D3355)),
        (Color(0xFFD7F2E6), Color(0xFF24443A)),
        (Color(0xFFFFE3D3), Color(0xFF5A3424)),
        (Color(0xFFD9EAFB), Color(0xFF233A52)),
        (Color(0xFFFFFFFF), Color(0xFF6B5D73)),
      ],
      filter: _soft,
      frame: 3,
      gap: 3,
      tilt: .5,
      title: TitleMode.script,
      words: ['serif'],
    ),
    CollageStyle(
      id: 'newspaper',
      tr: 'Gazete',
      en: 'Newspaper',
      background: Color(0xFFE9E5DC),
      papers: [
        (Color(0xFFF4F1EA), Color(0xFF111111)),
        (Color(0xFF111111), Color(0xFFF4F1EA)),
        (Color(0xFFD8D2C4), Color(0xFF111111)),
        (Color(0xFFFFFFFF), Color(0xFF111111)),
      ],
      filter: _grey,
      gap: 1,
      tilt: .8,
      letters: ['serif', 'monospace', null],
      words: ['monospace', 'serif'],
    ),
    CollageStyle(
      id: 'neon',
      tr: 'Neon gece',
      en: 'Neon night',
      background: Color(0xFF0D0C14),
      papers: [
        (Color(0xFF16152A), Color(0xFFFF4FA3)),
        (Color(0xFF16152A), Color(0xFF4FE3FF)),
        (Color(0xFFFF4FA3), Color(0xFF0D0C14)),
        (Color(0xFFF5F542), Color(0xFF0D0C14)),
      ],
      filter: _night,
      gap: 2,
      tilt: .6,
      title: TitleMode.glow,
      words: [null],
    ),
    CollageStyle(
      id: 'retro',
      tr: 'Retro film',
      en: 'Retro film',
      background: Color(0xFFE8D9BF),
      papers: [
        (Color(0xFFF4E6C8), Color(0xFF5A3B1F)),
        (Color(0xFFC8553D), Color(0xFFFFF3E0)),
        (Color(0xFF2F4858), Color(0xFFF4E6C8)),
        (Color(0xFFF2A65A), Color(0xFF3B2412)),
      ],
      filter: _sepia,
      gap: 2,
      tilt: .7,
      title: TitleMode.stamp,
      words: ['serif'],
    ),
    CollageStyle(
      id: 'summer',
      tr: 'Yaz',
      en: 'Summer',
      background: Color(0xFFFFF4D6),
      papers: [
        (Color(0xFFFFD23F), Color(0xFF1B1B1B)),
        (Color(0xFFEE4266), Color(0xFFFFFFFF)),
        (Color(0xFF3BCEAC), Color(0xFF0B3D2E)),
        (Color(0xFF540D6E), Color(0xFFFFFFFF)),
        (Color(0xFFFFFFFF), Color(0xFF1B1B1B)),
      ],
      filter: _warm,
      tilt: 1.2,
    ),
    CollageStyle(
      id: 'forest',
      tr: 'Orman',
      en: 'Forest',
      background: Color(0xFFE9F0E1),
      papers: [
        (Color(0xFF5F7F5A), Color(0xFFFFFFFF)),
        (Color(0xFFE5EFD9), Color(0xFF26331F)),
        (Color(0xFFB86F5A), Color(0xFFFFFFFF)),
        (Color(0xFFF3E9D2), Color(0xFF2B2622)),
      ],
      frame: 3,
      frameColor: Color(0xFFF3E9D2),
      gap: 4,
      tilt: .6,
      columns: 3,
      title: TitleMode.script,
      words: ['serif'],
    ),
    CollageStyle(
      id: 'minimal',
      tr: 'Sade',
      en: 'Minimal',
      background: Color(0xFFFFFFFF),
      papers: [
        (Color(0xFFFFFFFF), Color(0xFF111111)),
        (Color(0xFF111111), Color(0xFFFFFFFF)),
      ],
      gap: 4,
      tilt: 0,
      title: TitleMode.label,
      letters: [null],
      words: [null],
    ),
    CollageStyle(
      id: 'noir',
      tr: 'Siyah beyaz',
      en: 'Black & white',
      background: Color(0xFF101010),
      papers: [
        (Color(0xFF101010), Color(0xFFFFFFFF)),
        (Color(0xFFFFFFFF), Color(0xFF101010)),
      ],
      filter: _grey,
      gap: 2,
      tilt: .4,
      title: TitleMode.stamp,
      words: ['serif'],
    ),
  ];
}

/// A dense wall of photos with words on paper laid over it and a title in
/// the middle, drawn in one of the [CollageStyle]s.
class MemoryCollage extends StatelessWidget {
  const MemoryCollage({
    super.key,
    required this.photos,
    required this.words,
    required this.title,
    required this.subtitle,
    required this.width,
    required this.height,
    this.style = const CollageStyle(
      id: 'magazine',
      tr: 'Dergi',
      en: 'Magazine',
      background: Color(0xFFF3E9D2),
      papers: [(Color(0xFFFFFFFF), Color(0xFF231F1C))],
    ),
    this.seed = 7,
  });

  final List<MemoryPhoto> photos;
  final List<String> words;

  /// A line break starts a new line.
  final String title;
  final String subtitle;
  final double width;
  final double height;
  final CollageStyle style;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final st = style;
    final tiles = layoutCollage(
      columns: st.columns,
      width: width,
      height: height,
      photos: photos.length,
      words: words.length,
      seed: seed,
    );
    final random = math.Random(seed);
    // Each shuffle tells the words in another order, too.
    final told = [...words]..shuffle(math.Random(seed * 7 + 1));
    var photo = 0, word = 0;
    final under = <Widget>[], over = <Widget>[];

    Widget picture(MemoryPhoto p) {
      Widget image = memoryImage(p);
      if (st.filter != null) {
        image = ColorFiltered(colorFilter: _matrix(st.filter!), child: image);
      }
      return DecoratedBox(
        decoration: BoxDecoration(
          color: st.frameColor,
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: .25),
                blurRadius: st.frame > 0 ? 6 : 4,
                offset: const Offset(0, 1.5)),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(st.frame, st.frame, st.frame,
              st.frame * (st.columns == 3 ? 3.2 : 1)),
          child: image,
        ),
      );
    }

    Rect cellRect(Rect r) => st.gap == 0 ? r.inflate(2) : r.deflate(st.gap / 2);

    for (final t in tiles) {
      if (t.title) continue;
      final wantsWord = t.word && word < told.length;
      if (!wantsWord && photos.isNotEmpty) {
        final p = photos[photo % photos.length];
        photo++;
        under.add(Positioned.fromRect(
          rect: cellRect(t.rect),
          child: Transform.rotate(
            angle: (random.nextDouble() - .5) * .05 * st.tilt,
            child: picture(p),
          ),
        ));
      } else {
        final text = told.isEmpty ? '✦' : told[word % told.length];
        word++;
        final (paper, ink) = st.papers[random.nextInt(st.papers.length)];
        final r = t.rect;
        final strip = Rect.fromCenter(
          center: r.center,
          width: r.width * (.78 + random.nextDouble() * .2),
          height: math.min(r.height * .62, 64),
        );
        over.add(Positioned.fromRect(
          rect: strip,
          child: Transform.rotate(
            angle: (random.nextDouble() - .5) * .14 * st.tilt,
            child: _Paper(
              text: text,
              paper: paper,
              ink: ink,
              family: st.words[random.nextInt(st.words.length)],
              tape: st.tape,
              glow: st.title == TitleMode.glow,
            ),
          ),
        ));
        if (photos.isNotEmpty) {
          final p = photos[photo % photos.length];
          photo++;
          under.add(Positioned.fromRect(
            rect: cellRect(r),
            child: Transform.rotate(
              angle: (random.nextDouble() - .5) * .05 * st.tilt,
              child: picture(p),
            ),
          ));
        }
      }
    }
    final titleTile = tiles.firstWhere((t) => t.title);
    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        width: width,
        height: height,
        child: ClipRect(
          child: Stack(
            children: [
              Positioned.fill(child: ColoredBox(color: st.background)),
              ...under,
              ...over,
              Positioned.fromRect(
                rect: titleTile.rect,
                child: _Title(
                    title: title,
                    subtitle: subtitle,
                    style: st,
                    seed: seed + 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One cell of the collage wall.
class CollageTile {
  const CollageTile(this.rect, {this.word = false, this.title = false});
  final Rect rect;
  final bool word;
  final bool title;
}

/// Packs the wall: a title band across the middle, then cells of one, two
/// or four squares, bigger when there are few photos. About one cell in
/// four carries a word.
List<CollageTile> layoutCollage({
  required int columns,
  required double width,
  required double height,
  required int photos,
  required int words,
  int seed = 7,
}) {
  final cell = width / columns;
  final rows = (height / cell).ceil();
  final taken = List.generate(rows, (_) => List.filled(columns, false));
  final tiles = <CollageTile>[];
  final random = math.Random(seed);
  // The title: the full width, two rows, a little above the middle.
  final titleRow = math.max(0, (rows * .42).floor() - 1);
  final titleRect = Rect.fromLTWH(0, titleRow * cell, width, 2 * cell);
  tiles.add(CollageTile(titleRect, title: true));
  final free = rows * columns;
  final big = (1 - photos / math.max(1, free) * 1.4).clamp(.12, .7);
  for (var r = 0; r < rows; r++) {
    for (var c = 0; c < columns; c++) {
      if (taken[r][c]) continue;
      bool fits(int w, int h) {
        if (c + w > columns || r + h > rows) return false;
        for (var y = r; y < r + h; y++) {
          for (var x = c; x < c + w; x++) {
            if (taken[y][x]) return false;
          }
        }
        return true;
      }

      var (w, h) = (1, 1);
      if (random.nextDouble() < big) {
        final options = [(2, 2), (2, 1), (1, 2)]..shuffle(random);
        for (final o in options) {
          if (fits(o.$1, o.$2)) {
            (w, h) = o;
            break;
          }
        }
      }
      for (var y = r; y < r + h; y++) {
        for (var x = c; x < c + w; x++) {
          taken[y][x] = true;
        }
      }
      tiles.add(
          CollageTile(Rect.fromLTWH(c * cell, r * cell, w * cell, h * cell)));
    }
  }
  // Words go on evenly spread cells: about one in three, more when there
  // are few photos to show.
  // Not under the title, where they would be hidden.
  final open = [
    for (final (i, t) in tiles.indexed)
      if (!t.title && !t.rect.deflate(1).overlaps(titleRect)) i,
  ];
  final cells = open.length;
  final want =
      math.min(words, math.max(2, (cells / (photos < 6 ? 2 : 3)).round()));
  if (want == 0 || cells == 0) return tiles;
  final step = cells / want;
  final marked = {
    for (var i = 0; i < math.min(want, cells); i++)
      open[(step * i + step / 2).floor().clamp(0, cells - 1)],
  };
  return [
    for (final (i, t) in tiles.indexed)
      marked.contains(i) ? CollageTile(t.rect, word: true) : t,
  ];
}

class _Paper extends StatelessWidget {
  const _Paper({
    required this.text,
    required this.paper,
    required this.ink,
    required this.family,
    required this.tape,
    required this.glow,
  });
  final String text;
  final Color paper, ink;
  final String? family;
  final bool tape, glow;

  @override
  Widget build(BuildContext context) {
    final serif = family == 'serif';
    final body = DecoratedBox(
      decoration: BoxDecoration(
        color: paper,
        boxShadow: [
          BoxShadow(
              color: glow
                  ? ink.withValues(alpha: .45)
                  : Colors.black.withValues(alpha: .3),
              blurRadius: glow ? 10 : 5,
              offset: glow ? Offset.zero : const Offset(0, 2)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: LayoutBuilder(builder: (context, box) {
          final style = DefaultTextStyle.of(context).style.merge(TextStyle(
                fontFamily: family,
                fontSize: 15,
                height: 1.1,
                fontStyle: serif ? FontStyle.italic : FontStyle.normal,
                fontWeight: serif ? FontWeight.w500 : FontWeight.w700,
                color: ink,
                shadows: glow
                    ? [Shadow(color: ink.withValues(alpha: .8), blurRadius: 8)]
                    : null,
                decoration: TextDecoration.none,
              ));
          // Wide enough for the longest word, so none is cut in two;
          // the whole strip shrinks instead.
          var widest = 0.0;
          for (final w in text.split(' ')) {
            final tp = TextPainter(
              text: TextSpan(text: w, style: style),
              textDirection: TextDirection.ltr,
              textScaler: TextScaler.noScaling,
            )..layout();
            widest = math.max(widest, tp.width * 1.08 + 6);
          }
          return Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: math.max(box.maxWidth, widest),
                child: Text(text,
                    textAlign: TextAlign.center, maxLines: 3, style: style),
              ),
            ),
          );
        }),
      ),
    );
    if (!tape) return body;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: body),
        Positioned(
          top: -6,
          left: 0,
          right: 0,
          child: Center(
            child: Transform.rotate(
              angle: -.06,
              child: Container(
                  width: 36,
                  height: 12,
                  color: const Color(0xFFE9D9A6).withValues(alpha: .85)),
            ),
          ),
        ),
      ],
    );
  }
}

/// The title of the wall, set the way its style wants.
class _Title extends StatelessWidget {
  const _Title({
    required this.title,
    required this.subtitle,
    required this.style,
    required this.seed,
  });
  final String title, subtitle;
  final CollageStyle style;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final random = math.Random(seed);
    final st = style;
    final lines = title.split('\n');
    final (paper, ink) = st.papers.first;
    final (accent, accentInk) = st.papers[math.min(1, st.papers.length - 1)];

    Widget cutLetter(String ch) {
      if (ch == ' ') return const SizedBox(width: 10);
      final (p, i) = st.papers[random.nextInt(st.papers.length)];
      return Transform.rotate(
        angle: (random.nextDouble() - .5) * .22 * math.max(.4, st.tilt),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 1),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
          decoration: BoxDecoration(
            color: p,
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: .3),
                  blurRadius: 3,
                  offset: const Offset(0, 1.5)),
            ],
          ),
          child: Text(
            ch,
            style: TextStyle(
              fontFamily: st.letters[random.nextInt(st.letters.length)],
              fontSize: 34 + random.nextDouble() * 8,
              height: 1.05,
              fontWeight: random.nextBool() ? FontWeight.w900 : FontWeight.w500,
              fontStyle:
                  random.nextInt(4) == 0 ? FontStyle.italic : FontStyle.normal,
              color: i,
            ),
          ),
        ),
      );
    }

    final Widget heading = switch (st.title) {
      TitleMode.cut => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final line in lines)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [for (final ch in line.characters) cutLetter(ch)],
              ),
          ],
        ),
      TitleMode.script => Text(
          lines.join(' '),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 54,
            height: 1,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w600,
            letterSpacing: -1.5,
            color: accentInk == const Color(0xFFFFFFFF) ? accent : accentInk,
            shadows: const [
              Shadow(color: Colors.white, blurRadius: 0, offset: Offset(2, 2)),
              Shadow(color: Colors.white, blurRadius: 14),
            ],
          ),
        ),
      TitleMode.stamp => Transform.rotate(
          angle: -.015 * st.tilt,
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 12),
            decoration: BoxDecoration(
              color: paper,
              border: Border.all(color: ink, width: 2),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: .35),
                    blurRadius: 8,
                    offset: const Offset(0, 3)),
              ],
            ),
            child: Text(
              lines.join(' ').toUpperCase(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 34,
                height: 1,
                letterSpacing: 4,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
          ),
        ),
      TitleMode.label => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, line) in lines.indexed)
              Transform.rotate(
                angle: (i.isEven ? -.025 : .02) * math.max(.3, st.tilt),
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 3),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF151515),
                    borderRadius: BorderRadius.circular(3),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: .35),
                          blurRadius: 5,
                          offset: const Offset(0, 2)),
                    ],
                  ),
                  child: Text(
                    line.toUpperCase(),
                    style: TextStyle(
                      fontFamily: st.letters.first ?? 'monospace',
                      fontSize: 34,
                      height: 1.1,
                      letterSpacing: 5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      TitleMode.glow => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, line) in lines.indexed)
              Text(
                line,
                style: TextStyle(
                  fontSize: 50,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                  color: Colors.white,
                  shadows: [
                    for (final r in [4.0, 12.0, 28.0])
                      Shadow(
                          color: st.papers[i % st.papers.length].$2,
                          blurRadius: r),
                  ],
                ),
              ),
          ],
        ),
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              heading,
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 8),
                Transform.rotate(
                  angle: -.02 * st.tilt,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    color: accent,
                    child: Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: accentInk,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
