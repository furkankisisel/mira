import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'dream_model.dart';

/// The typefaces words can be set in. They come from Google Fonts and are
/// kept on the phone after the first use.
abstract final class DreamFonts {
  static const names = [
    'Outfit',
    'Playfair Display',
    'Caveat',
    'Pacifico',
    'Bebas Neue',
    'Abril Fatface',
    'Dancing Script',
    'Courier Prime',
    'Shrikhand',
    'Amatic SC',
    'Rubik Mono One',
    'Space Mono',
    'Righteous',
    'Lora',
    'Fraunces',
    'Caveat Brush',
  ];

  /// Off in tests, which cannot fetch fonts.
  static var online = true;

  static TextStyle style(int index, TextStyle base) {
    final name = names[index.clamp(0, names.length - 1)];
    if (!online) return base;
    try {
      return GoogleFonts.getFont(name, textStyle: base);
    } catch (_) {
      return base;
    }
  }
}

/// Colour filters for photos.
abstract final class DreamFilters {
  static const names = [
    ('Doğal', 'Natural'),
    ('Siyah beyaz', 'Mono'),
    ('Sepya', 'Sepia'),
    ('Yumuşak', 'Soft'),
    ('Sıcak', 'Warm'),
    ('Serin', 'Cool'),
    ('Gece', 'Night'),
    ('Canlı', 'Vivid'),
  ];

  static const _matrices = <List<double>?>[
    null,
    [
      .2126, .7152, .0722, 0, 0, //
      .2126, .7152, .0722, 0, 0,
      .2126, .7152, .0722, 0, 0,
      0, 0, 0, 1, 0,
    ],
    [
      .393, .769, .189, 0, 0, //
      .349, .686, .168, 0, 0,
      .272, .534, .131, 0, 0,
      0, 0, 0, 1, 0,
    ],
    [
      .8, .1, .1, 0, 34, //
      .1, .8, .1, 0, 30,
      .1, .1, .8, 0, 38,
      0, 0, 0, 1, 0,
    ],
    [
      1.12, 0, 0, 0, 8, //
      0, 1.04, 0, 0, 4,
      0, 0, .9, 0, -6,
      0, 0, 0, 1, 0,
    ],
    [
      .92, 0, 0, 0, -4, //
      0, 1.0, 0, 0, 2,
      0, 0, 1.14, 0, 12,
      0, 0, 0, 1, 0,
    ],
    [
      1.1, 0, 0, 0, -22, //
      0, 1.05, 0, 0, -22,
      0, 0, 1.2, 0, -12,
      0, 0, 0, 1, 0,
    ],
    [
      1.25, -.12, -.12, 0, 0, //
      -.12, 1.25, -.12, 0, 0,
      -.12, -.12, 1.25, 0, 0,
      0, 0, 0, 1, 0,
    ],
  ];

  static Widget apply(int index, Widget child) {
    final m = _matrices[index.clamp(0, _matrices.length - 1)];
    return m == null
        ? child
        : ColorFiltered(colorFilter: ColorFilter.matrix(m), child: child);
  }
}

/// Stickers that are drawn rather than emoji.
abstract final class DreamStickers {
  /// Drawn stickers take the colour the user picks.
  static const drawn = [
    'tape',
    'heart',
    'star',
    'sparkle',
    'circle',
    'arrow',
    'check',
    'sun',
    'moon',
    'flower',
    ..._iconNames,
    'scribble',
    'wave',
    'zigzag',
    'dots',
    'burst',
    'underline',
    'tile',
  ];

  static const _iconNames = [
    'heart_line',
    'star_line',
    'cloud',
    'bolt',
    'crown',
    'diamond',
    'music',
    'camera',
    'plane',
    'home',
    'paw',
    'coffee',
    'lotus',
    'leaf',
    'drop',
    'icecream',
    'cake',
    'party',
    'rocket',
    'palette',
    'gym',
    'meditate',
    'run',
    'book',
    'grad',
    'piggy',
    'trophy',
    'bubble',
    'pin',
    'clip',
    'bookmark',
    'fire',
    'infinity',
    'waves',
    'bloom',
    'flare',
    'beach',
    'tree',
    'mountain',
    'brush',
    'bulb',
    'key',
    'anchor',
    'flag',
    'place',
    'sail',
  ];

  static const icons = <String, IconData>{
    'heart': Icons.favorite_rounded,
    'star': Icons.star_rounded,
    'sparkle': Icons.auto_awesome_rounded,
    'sun': Icons.wb_sunny_rounded,
    'moon': Icons.nightlight_round,
    'flower': Icons.local_florist_rounded,
    'check': Icons.check_circle_rounded,
    'heart_line': Icons.favorite_border_rounded,
    'star_line': Icons.star_border_rounded,
    'cloud': Icons.cloud_rounded,
    'bolt': Icons.bolt_rounded,
    'crown': Icons.workspace_premium_rounded,
    'diamond': Icons.diamond_rounded,
    'music': Icons.music_note_rounded,
    'camera': Icons.photo_camera_rounded,
    'plane': Icons.flight_rounded,
    'home': Icons.home_rounded,
    'paw': Icons.pets_rounded,
    'coffee': Icons.local_cafe_rounded,
    'lotus': Icons.spa_rounded,
    'leaf': Icons.eco_rounded,
    'drop': Icons.water_drop_rounded,
    'icecream': Icons.icecream_rounded,
    'cake': Icons.cake_rounded,
    'party': Icons.celebration_rounded,
    'rocket': Icons.rocket_launch_rounded,
    'palette': Icons.palette_rounded,
    'gym': Icons.fitness_center_rounded,
    'meditate': Icons.self_improvement_rounded,
    'run': Icons.directions_run_rounded,
    'book': Icons.menu_book_rounded,
    'grad': Icons.school_rounded,
    'piggy': Icons.savings_rounded,
    'trophy': Icons.emoji_events_rounded,
    'bubble': Icons.chat_bubble_rounded,
    'pin': Icons.push_pin_rounded,
    'clip': Icons.attach_file_rounded,
    'bookmark': Icons.bookmark_rounded,
    'fire': Icons.local_fire_department_rounded,
    'infinity': Icons.all_inclusive_rounded,
    'waves': Icons.waves_rounded,
    'bloom': Icons.filter_vintage_rounded,
    'flare': Icons.flare_rounded,
    'beach': Icons.beach_access_rounded,
    'tree': Icons.park_rounded,
    'mountain': Icons.landscape_rounded,
    'brush': Icons.brush_rounded,
    'bulb': Icons.lightbulb_rounded,
    'key': Icons.key_rounded,
    'anchor': Icons.anchor_rounded,
    'flag': Icons.flag_rounded,
    'place': Icons.location_on_rounded,
    'sail': Icons.sailing_rounded,
  };

  /// Emoji in groups, for the sheet's tabs.
  static const emojiGroups = <(String, String, List<String>)>[
    (
      'Hayal',
      'Dream',
      [
        '✨', '💫', '⭐', '🌟', '🌙', '☀️', '🌈', '☁️', '🪐', '🌠', //
        '🔮', '🧿', '🪄', '🎯', '🗝️', '💎', '👑', '🦄', '🕊️', '🪽', //
      ]
    ),
    (
      'Kalp',
      'Love',
      [
        '💖', '💗', '💕', '💞', '💓', '❤️', '🧡', '💛', '💚', '💙', //
        '💜', '🤍', '🖤', '🤎', '💌', '💍', '💐', '🥰', '😍', '💋', //
      ]
    ),
    (
      'Doğa',
      'Nature',
      [
        '🌸', '🌷', '🌹', '🌺', '🌻', '🌼', '🪷', '🌿', '🍀', '🌱', //
        '🌳', '🌴', '🌵', '🍂', '🍁', '🌊', '🏔️', '🌋', '🦋', '🐝', //
        '🐞', '🐚', '🐶', '🐱', '🐰', '🦊', '🐻', '🐼', '🐢', '🐠', //
      ]
    ),
    (
      'Yaşam',
      'Life',
      [
        '🏃', '🧘', '🚴', '🏊', '💪', '🥗', '🍎', '🥑', '💧', '😴', //
        '📚', '✍️', '🎓', '💼', '💻', '📈', '💸', '💰', '🏆', '🥇', //
        '🎨', '📸', '🎹', '🎸', '🎧', '🎬', '🧶', '🪴', '🏡', '👶', //
      ]
    ),
    (
      'Seyahat',
      'Travel',
      [
        '✈️', '🧳', '🗺️', '🧭', '🏝️', '🏖️', '⛺', '🚗', '🚲', '🚆', //
        '🛳️', '🗽', '🗼', '🏰', '🕌', '🎡', '🎢', '🌍', '🌏', '📍', //
      ]
    ),
    (
      'Kutlama',
      'Party',
      [
        '🎉', '🎊', '🥳', '🎈', '🎁', '🎀', '🪩', '🥂', '🍾', '🎂', //
        '🧁', '🍓', '☕', '🍰', '🍩', '🍿', '🙌', '👏', '🙏', '😎', //
      ]
    ),
  ];

  static final emoji = [for (final (_, _, list) in emojiGroups) ...list];

  /// Ready words on paper, put down as text layers: the words, the face,
  /// the ink and the paper.
  static const labels = <(String, String, int, Color, Color?)>[
    ('2027', '2027', 4, Color(0xFFFFFFFF), Color(0xFF111111)),
    ('YAPTIM!', 'DID IT!', 4, Color(0xFF111111), Color(0xFFFFD23F)),
    ('HEDEF', 'GOAL', 9, Color(0xFFFFFFFF), Color(0xFFEE4266)),
    ('bir gün…', 'someday…', 2, Color(0xFF2B2622), null),
    ('şimdi', 'now', 3, Color(0xFFFF4FA3), null),
    ('✓ oldu', '✓ done', 7, Color(0xFF2B2622), Color(0xFFE5EFD9)),
    ('en iyi yılım', 'my best year', 6, Color(0xFF3A2328), Color(0xFFFBE3E8)),
    ('adım adım', 'step by step', 11, Color(0xFF111111), Color(0xFFFFFFFF)),
    ('hayal → gerçek', 'dream → real', 1, Color(0xFFFFFFFF), Color(0xFF540D6E)),
    ('SEN YAPARSIN', 'YOU GOT THIS', 10, Color(0xFF111111), Color(0xFF3BCEAC)),
    ('ilk kez', 'first time', 2, Color(0xFFC8553D), null),
    ('gurur', 'proud', 8, Color(0xFFFFFFFF), Color(0xFFF2A65A)),
    ('yeni ben', 'new me', 13, Color(0xFF2F4858), Color(0xFFCFE3F0)),
    ('devam!', 'keep going!', 12, Color(0xFFFFFFFF), Color(0xFF111111)),
    ('mutluluk', 'happiness', 15, Color(0xFFEE4266), null),
    ('ÇOK YAKINDA', 'COMING SOON', 4, Color(0xFFFFF4D6), Color(0xFF2B2350)),
    ('bu benim yılım', 'this is my year', 5, Color(0xFF111111), null),
    ('keşfet', 'explore', 14, Color(0xFF5F7F5A), Color(0xFFF3E9D2)),
  ];
}

/// Draws one board at [size]: the background, then every layer in order.
class DreamCanvas extends StatelessWidget {
  const DreamCanvas({
    super.key,
    required this.board,
    required this.size,
    this.layerBuilder,
  });

  final DreamBoard board;
  final Size size;

  /// Lets the editor wrap each layer, to pick and move it.
  final Widget Function(BoardLayer layer, Widget child)? layerBuilder;

  @override
  Widget build(BuildContext context) {
    final bg = board.background;
    return MediaQuery.withNoTextScaling(
      child: SizedBox.fromSize(
        size: size,
        child: ClipRect(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: bg.first,
              gradient: bg.length > 1
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: bg,
                    )
                  : null,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (final layer in board.layers)
                  placeLayer(
                    layer,
                    size,
                    layerBuilder?.call(
                            layer, LayerView(layer: layer, size: size)) ??
                        LayerView(layer: layer, size: size),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Puts [child] where [layer] sits on a board of [size].
Widget placeLayer(BoardLayer layer, Size size, Widget child) {
  final w = layer.width * size.width;
  return Positioned(
    left: layer.x * size.width - w / 2,
    top: layer.y * size.height,
    width: w,
    child: FractionalTranslation(
      translation: const Offset(0, -.5),
      child: Transform.rotate(angle: layer.rotation, child: child),
    ),
  );
}

/// What one layer looks like, [size] being the whole board's.
class LayerView extends StatelessWidget {
  const LayerView({super.key, required this.layer, required this.size});
  final BoardLayer layer;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final w = layer.width * size.width;
    return switch (layer.type) {
      LayerType.photo => _Photo(layer: layer, width: w),
      LayerType.text => _Words(layer: layer, width: w),
      LayerType.sticker => _Sticker(layer: layer, width: w),
    };
  }
}

ImageProvider? dreamImage(String? path) {
  if (path == null || path.isEmpty) return null;
  if (path.startsWith('assets/')) return AssetImage(path);
  final f = File(path);
  if (!f.existsSync()) return null;
  return ResizeImage(FileImage(f), width: 1080, allowUpscaling: false);
}

class _Photo extends StatelessWidget {
  const _Photo({required this.layer, required this.width});
  final BoardLayer layer;
  final double width;

  @override
  Widget build(BuildContext context) {
    final provider = dreamImage(layer.path);
    final circle = layer.frame == PhotoFrame.circle;
    final aspect = circle ? 1.0 : layer.aspect;
    Widget image = provider == null
        ? ColoredBox(
            color: Colors.black.withValues(alpha: .12),
            child: Icon(Icons.image_outlined,
                color: Colors.black.withValues(alpha: .3), size: width * .2),
          )
        : Image(
            image: provider,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, __, ___) =>
                ColoredBox(color: Colors.black.withValues(alpha: .12)),
          );
    image = DreamFilters.apply(layer.filter, image);
    final inner = SizedBox(width: width, height: width * aspect, child: image);
    final shadow = [
      BoxShadow(
          color: Colors.black.withValues(alpha: .28),
          blurRadius: width * .05,
          offset: Offset(0, width * .015)),
    ];
    switch (layer.frame) {
      case PhotoFrame.none:
        return inner;
      case PhotoFrame.circle:
        return DecoratedBox(
          decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: shadow),
          child: ClipOval(child: inner),
        );
      case PhotoFrame.rounded:
        return DecoratedBox(
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(width * .08),
              boxShadow: shadow),
          child: ClipRRect(
              borderRadius: BorderRadius.circular(width * .08), child: inner),
        );
      case PhotoFrame.white:
      case PhotoFrame.polaroid:
        final pad = width * .045;
        final bottom = layer.frame == PhotoFrame.polaroid ? pad * 4.2 : pad;
        return DecoratedBox(
          decoration: BoxDecoration(color: Colors.white, boxShadow: shadow),
          child: Padding(
            padding: EdgeInsets.fromLTRB(pad, pad, pad, bottom),
            child: SizedBox(
              width: width - 2 * pad,
              height: (width - 2 * pad) * aspect,
              child: image,
            ),
          ),
        );
    }
  }
}

class _Words extends StatelessWidget {
  const _Words({required this.layer, required this.width});
  final BoardLayer layer;
  final double width;

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      fontSize: 40,
      height: 1.1,
      color: layer.color,
      decoration: TextDecoration.none,
      fontWeight: FontWeight.w600,
    );
    final text = Text(
      (layer.text ?? '').isEmpty ? ' ' : layer.text!,
      textAlign: layer.align,
      style: DreamFonts.style(layer.font, base),
    );
    Widget body = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: layer.paper == null
          ? text
          : DecoratedBox(
              decoration: BoxDecoration(
                color: layer.paper,
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: .25),
                      blurRadius: 8,
                      offset: const Offset(0, 3)),
                ],
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                child: text,
              ),
            ),
    );
    return SizedBox(
      width: width,
      child: FittedBox(fit: BoxFit.scaleDown, child: body),
    );
  }
}

class _Sticker extends StatelessWidget {
  const _Sticker({required this.layer, required this.width});
  final BoardLayer layer;
  final double width;

  @override
  Widget build(BuildContext context) {
    final name = layer.sticker ?? '✨';
    final color = layer.color;
    if (DreamStickers.icons[name] case final icon?) {
      return Icon(icon, size: width, color: color);
    }
    final Widget art = switch (name) {
      'tape' => Container(
          width: width,
          height: width * .3,
          color: color.withValues(alpha: .78),
        ),
      'arrow' => Transform.rotate(
          angle: -math.pi / 8,
          child: Icon(Icons.trending_flat_rounded, size: width, color: color),
        ),
      'circle' => SizedBox.square(
          dimension: width,
          child: CustomPaint(painter: _Ring(color)),
        ),
      'scribble' || 'wave' || 'zigzag' || 'dots' || 'underline' => SizedBox(
          width: width,
          height: width * .36,
          child: CustomPaint(painter: _Line(name, color)),
        ),
      'tile' => Container(
          width: width,
          height: width,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(width * .08),
          ),
        ),
      'burst' => SizedBox.square(
          dimension: width,
          child: CustomPaint(painter: _Burst(color)),
        ),
      _ => SizedBox(
          width: width,
          child: FittedBox(
            child: Text(name,
                style: const TextStyle(
                    fontSize: 100, decoration: TextDecoration.none)),
          ),
        ),
    };
    return art;
  }
}

/// A ring drawn by hand, to circle something.
class _Ring extends CustomPainter {
  _Ring(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .05
      ..strokeCap = StrokeCap.round;
    final path = Path();
    final c = size.center(Offset.zero);
    final r = size.width * .42;
    for (var i = 0; i <= 64; i++) {
      final t = i / 64 * 2.15 * math.pi;
      final rr = r * (1 + .06 * math.sin(t * 3)) * (1 + .04 * t / math.pi);
      final p = c + Offset(math.cos(t - .4) * rr, math.sin(t - .4) * rr * .82);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_Ring old) => old.color != color;
}

/// Hand-drawn strokes: a scribble, a wave, a zigzag, dots, an underline.
class _Line extends CustomPainter {
  _Line(this.kind, this.color);
  final String kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .045
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (kind == 'dots') {
      final dot = Paint()..color = color;
      for (var i = 0; i < 5; i++) {
        canvas.drawCircle(Offset(w * (.1 + i * .2), h / 2), w * .05, dot);
      }
      return;
    }
    final path = Path();
    switch (kind) {
      case 'wave':
        path.moveTo(w * .04, h / 2);
        for (var i = 1; i <= 40; i++) {
          final x = w * (.04 + .92 * i / 40);
          path.lineTo(x, h / 2 + math.sin(i / 40 * 4 * math.pi) * h * .3);
        }
      case 'zigzag':
        path.moveTo(w * .04, h * .7);
        for (var i = 1; i <= 8; i++) {
          path.lineTo(w * (.04 + .92 * i / 8), i.isOdd ? h * .25 : h * .7);
        }
      case 'underline':
        path
          ..moveTo(w * .04, h * .55)
          ..quadraticBezierTo(w * .5, h * .35, w * .96, h * .5)
          ..moveTo(w * .12, h * .78)
          ..quadraticBezierTo(w * .55, h * .62, w * .86, h * .74);
      default:
        // A loose scribble of loops.
        path.moveTo(w * .04, h * .6);
        for (var i = 1; i <= 60; i++) {
          final t = i / 60;
          path.lineTo(
            w * (.04 + .92 * t) + math.cos(t * 9 * math.pi) * w * .04,
            h * .5 + math.sin(t * 9 * math.pi) * h * .32,
          );
        }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_Line old) => old.kind != kind || old.color != color;
}

/// A starburst badge, like a price sticker.
class _Burst extends CustomPainter {
  _Burst(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final outer = size.width / 2, inner = outer * .8;
    final path = Path();
    const points = 18;
    for (var i = 0; i < points * 2; i++) {
      final r = i.isEven ? outer : inner;
      final a = i / (points * 2) * 2 * math.pi - math.pi / 2;
      final p = c + Offset(math.cos(a) * r, math.sin(a) * r);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Burst old) => old.color != color;
}
