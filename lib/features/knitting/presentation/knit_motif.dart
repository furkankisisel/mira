import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../knitting_model.dart';

/// A small picture made of stitches: '.' is the yarn, 'a' the colour of the
/// pattern and 'b' a shade between the two.
class KnitPattern {
  const KnitPattern(this.lines);
  final List<String> lines;

  int get height => lines.length;
  int get width => lines.first.length;

  /// What is at column [x] of line [y], counted from the top.
  String at(int x, int y) => lines[y][x];

  static const builtIn = {
    KnitMotif.hearts: KnitPattern([
      '.aa.aa.',
      'aaaaaaa',
      'aaaaaaa',
      '.aaaaa.',
      '..aaa..',
      '...a...',
    ]),
    KnitMotif.firs: KnitPattern([
      '...a...',
      '..aaa..',
      '.aaaaa.',
      '..aaa..',
      '.aaaaa.',
      'aaaaaaa',
      '...b...',
    ]),
    KnitMotif.diamonds: KnitPattern([
      '...a...',
      '..aba..',
      '.ab.ba.',
      'ab...ba',
      '.ab.ba.',
      '..aba..',
      '...a...',
    ]),
    KnitMotif.waves: KnitPattern([
      'aa...aa',
      '.aa.aa.',
      '..aaa..',
      'b..a..b',
      'bb...bb',
    ]),
    KnitMotif.stars: KnitPattern([
      'a..a..a',
      '.a.a.a.',
      '..aaa..',
      'aaabaaa',
      '..aaa..',
      '.a.a.a.',
      'a..a..a',
    ]),
    KnitMotif.dots: KnitPattern([
      '.a...a.',
      'aba.aba',
      '.a...a.',
    ]),
  };
}

/// Turns an emoji into a pattern: its shape becomes stitches, its light and
/// dark parts two colours. The emoji itself is never shown on the fabric.
abstract final class EmojiPatterns {
  /// Grows each time a pattern is ready, so fabric can draw again.
  static final ready = ValueNotifier(0);
  static final _made = <String, KnitPattern>{};
  static final _making = <String>{};

  static const _side = 8;

  /// The pattern of [emoji], or null while it is still being made.
  static KnitPattern? of(String emoji) {
    final pattern = _made[emoji];
    if (pattern == null && _making.add(emoji)) _make(emoji);
    return pattern;
  }

  static Future<void> _make(String emoji) async {
    try {
      const px = 72;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final text = TextPainter(
        text: TextSpan(text: emoji, style: const TextStyle(fontSize: 56)),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset((px - text.width) / 2, (px - text.height) / 2));
      text.dispose();
      final image = await recorder.endRecording().toImage(px, px);
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      final pattern = data == null ? null : read(data, px);
      if (pattern != null) {
        _made[emoji] = pattern;
        ready.value++;
      }
    } catch (e) {
      debugPrint('[Knitting] No pattern from $emoji: $e');
    }
  }

  /// The pattern in the picture [rgba] of [px] by [px] pixels.
  @visibleForTesting
  static KnitPattern? read(ByteData rgba, int px) {
    int alpha(int x, int y) => rgba.getUint8((y * px + x) * 4 + 3);
    double light(int x, int y) {
      final i = (y * px + x) * 4;
      return (rgba.getUint8(i) * .3 +
              rgba.getUint8(i + 1) * .59 +
              rgba.getUint8(i + 2) * .11) /
          255;
    }

    // Where the drawing is.
    var left = px, top = px, right = -1, bottom = -1;
    for (var y = 0; y < px; y++) {
      for (var x = 0; x < px; x++) {
        if (alpha(x, y) > 60) {
          left = math.min(left, x);
          right = math.max(right, x);
          top = math.min(top, y);
          bottom = math.max(bottom, y);
        }
      }
    }
    if (right < 0) return null;
    final box = math.max(right - left, bottom - top) + 1;
    final cell = box / _side;
    final x0 = (left + right + 1) / 2 - box / 2;
    final y0 = (top + bottom + 1) / 2 - box / 2;

    final covered = List.filled(_side * _side, false);
    final shade = List.filled(_side * _side, 0.0);
    for (var cy = 0; cy < _side; cy++) {
      for (var cx = 0; cx < _side; cx++) {
        var on = 0, all = 0;
        var sum = 0.0;
        for (var y = (y0 + cy * cell).floor(); y < y0 + (cy + 1) * cell; y++) {
          for (var x = (x0 + cx * cell).floor();
              x < x0 + (cx + 1) * cell;
              x++) {
            all++;
            if (x < 0 || y < 0 || x >= px || y >= px) continue;
            if (alpha(x, y) > 128) {
              on++;
              sum += light(x, y);
            }
          }
        }
        if (all > 0 && on / all > .42) {
          covered[cy * _side + cx] = true;
          shade[cy * _side + cx] = sum / on;
        }
      }
    }
    final lit = [
      for (var i = 0; i < covered.length; i++)
        if (covered[i]) shade[i]
    ]..sort();
    if (lit.isEmpty) return null;
    // The darker parts are drawn in the in-between colour, when there is a
    // clear difference; a plain shape stays one colour.
    final middle = lit[lit.length ~/ 2];
    final split = lit.last - lit.first > .18;
    final lines = [
      for (var cy = 0; cy < _side; cy++)
        [
          for (var cx = 0; cx < _side; cx++)
            !covered[cy * _side + cx]
                ? '.'
                : split && shade[cy * _side + cx] < middle - .06
                    ? 'b'
                    : 'a'
        ].join()
    ];
    // Without empty lines above and below.
    while (lines.isNotEmpty && !lines.first.contains(RegExp('[ab]'))) {
      lines.removeAt(0);
    }
    while (lines.isNotEmpty && !lines.last.contains(RegExp('[ab]'))) {
      lines.removeLast();
    }
    return lines.isEmpty ? null : KnitPattern(lines);
  }
}
