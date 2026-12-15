import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mira/features/knitting/knitting_model.dart';
import 'package:mira/features/knitting/knitting_repository.dart';
import 'package:mira/features/knitting/presentation/knit_motif.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final basket = KnittingRepository.instance;
  var now = DateTime(2026, 12, 14, 10);

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'finance_categories_v1': jsonEncode([
        {'id': 'food', 'emoji': '🍕'},
        {'id': 'pay', 'emoji': '💼'},
        {'id': 'plain', 'emoji': ''},
      ]),
    });
    now = DateTime(2026, 12, 14, 10);
    basket.clock = () => now;
    await basket.reload();
  });
  tearDown(() => basket.clock = DateTime.now);

  /// A day worth 62: 38 + 24, more than any ordinary one.
  Future<void> fullDay() async {
    for (var i = 0; i < 5; i++) {
      await basket.habitDone('h$i', now);
    }
    await basket.focused(const Duration(minutes: 60));
  }

  test('a habit counts once a day and goes away when it is undone', () async {
    await basket.habitDone('a', now);
    await basket.habitDone('a', now);
    expect(basket.piece.stitches, 14);
    await basket.habitDone('b', now);
    expect(basket.piece.stitches, 20);
    await basket.habitUndone('a', now);
    await basket.habitUndone('b', now);
    expect(basket.piece.stitches, 0);
    expect(basket.piece.runs, isEmpty);
    expect(basket.piece.log, isEmpty);
  });

  test('habits and focus have a limit, mood and finance knit nothing',
      () async {
    for (var i = 0; i < 30; i++) {
      await basket.habitDone('h$i', now);
      await basket.financeEntry('food');
    }
    await basket.moodOn(now, .9);
    await basket.focused(const Duration(hours: 9));
    expect(basket.today.habitStitches, 38);
    expect(basket.today.focusStitches, 24);
    expect(basket.piece.stitches, 62);
  });

  test('short focus times add up', () async {
    for (var i = 0; i < 4; i++) {
      await basket.focused(const Duration(seconds: 150));
    }
    expect(basket.today.minutes, 10);
    expect(basket.piece.log['2026-12-14']!.minutes, 10);
    expect(basket.today.focusStitches, 4);
  });

  test('what comes next is knitted in the colour and pattern of now', () async {
    await basket.habitDone('a', now);
    await basket.moodOn(now, .2);
    // Nothing changes until the next stitch.
    expect(basket.piece.runs.single.tone, isNull);
    await basket.habitDone('b', now);
    await basket.financeEntry('food');
    await basket.habitDone('c', now);
    await basket.habitDone('d', now);
    final runs = basket.piece.runs;
    expect(runs.map((run) => run.stitches), [14, 6, 12]);
    expect(runs.map((run) => run.tone), [null, .2, .2]);
    expect(runs.map((run) => run.emoji), [null, null, '🍕']);
    expect(basket.piece.log['2026-12-14']!.entries, 1);

    // Undoing takes the last stitches back, from the newest run.
    await basket.habitUndone('d', now);
    await basket.habitUndone('c', now);
    expect(basket.piece.runs.map((run) => run.stitches), [14, 6]);

    // A category without emoji leaves the pattern as it is.
    await basket.financeEntry('plain');
    await basket.financeEntry(null);
    expect(basket.emoji, '🍕');
  });

  test('only the mood of today colours the yarn', () async {
    await basket.moodOn(now.subtract(const Duration(days: 1)), .1);
    expect(basket.tone, isNull);
    await basket.moodOn(now, .8);
    await basket.moodOn(now, null);
    expect(basket.tone, .8);
    await basket.moodOn(now, 3);
    expect(basket.tone, 1);
  });

  test('a missed day takes nothing away', () async {
    await basket.habitDone('a', now);
    now = now.add(const Duration(days: 9));
    expect(basket.today.stitches, 0);
    expect(basket.piece.stitches, 14);
    await basket.habitDone('a', now);
    expect(basket.piece.stitches, 28);
    expect(basket.piece.days, 2);
    // Yesterday's habit can no longer be taken out of what is knitted.
    await basket.habitUndone('a', now.subtract(const Duration(days: 9)));
    expect(basket.piece.stitches, 28);
  });

  test('the rest of the day begins the next piece', () async {
    await fullDay();
    now = now.add(const Duration(days: 1));
    await fullDay();
    final done = basket.finished.single;
    expect(done.stitches, KnitDay.firstSize);
    expect(done.finished, '2026-12-15');
    // It was finished by the fourth habit; the fifth went to the next one.
    expect(done.habits, 9);
    expect(basket.piece.stitches, 2 * 62 - KnitDay.firstSize);
    expect(basket.piece.kind, GarmentKind.sweater);
    expect(basket.waiting, done);

    // Undoing the whole day never unravels what is finished.
    for (var i = 0; i < 5; i++) {
      await basket.habitUndone('h$i', now);
    }
    expect(basket.finished.single.stitches, KnitDay.firstSize);
    expect(basket.piece.stitches, 0);
    // And doing it again does not knit it twice.
    for (var i = 0; i < 5; i++) {
      await basket.habitDone('h$i', now);
    }
    expect(basket.piece.stitches, 2 * 62 - KnitDay.firstSize);

    await basket.hangUp();
    expect(basket.waiting, isNull);
  });

  test('everything is still there after a restart', () async {
    await basket.moodOn(now, .6);
    await basket.financeEntry('pay');
    await fullDay();
    now = now.add(const Duration(days: 1));
    await fullDay();
    await basket.hangUp();
    await basket.choose(GarmentKind.socks);
    await basket.reload();
    expect(basket.finished.single.hung, isTrue);
    expect(basket.finished.single.runs.first.emoji, '💼');
    expect(basket.piece.kind, GarmentKind.socks);
    expect(basket.piece.stitches, 34);
    expect(basket.tone, .6);
    expect(basket.emoji, '💼');
    // Today is remembered too, so nothing counts twice.
    await basket.habitDone('h0', now);
    expect(basket.piece.stitches, 34);
  });

  test('a clock that was wrong does not hold up the knitting', () async {
    now = DateTime(2031);
    await basket.habitDone('a', now);
    now = DateTime(2026, 12, 14);
    await basket.habitDone('a', now);
    expect(basket.piece.stitches, 28);
    now = DateTime(2026, 12, 13);
    await basket.habitDone('a', now);
    expect(basket.today.day, '2026-12-14');
    expect(basket.piece.runs, hasLength(2));
  });

  test('unreadable data starts an empty basket', () async {
    SharedPreferences.setMockInitialValues({'knitting_v1': '{"finished":7}'});
    await basket.reload();
    expect(basket.finished, isEmpty);
    expect(basket.piece.stitches, 0);
  });

  group('an emoji becomes a pattern', () {
    /// A picture of [px] pixels, drawn by [paint] as (alpha, light).
    ByteData picture(int px, (int, int)? Function(int x, int y) paint) {
      final data = ByteData(px * px * 4);
      for (var y = 0; y < px; y++) {
        for (var x = 0; x < px; x++) {
          final (alpha, light) = paint(x, y) ?? (0, 0);
          final i = (y * px + x) * 4;
          data
            ..setUint8(i, light)
            ..setUint8(i + 1, light)
            ..setUint8(i + 2, light)
            ..setUint8(i + 3, alpha);
        }
      }
      return data;
    }

    test('its shape fills the stitches', () {
      // A square in the middle with a dark lower half.
      final pattern = EmojiPatterns.read(
          picture(64, (x, y) {
            if (x < 16 || x >= 48 || y < 16 || y >= 48) return null;
            return (255, y < 32 ? 230 : 40);
          }),
          64)!;
      expect(pattern.width, 8);
      expect(pattern.height, 8);
      expect(pattern.lines.first, 'aaaaaaaa');
      expect(pattern.lines.last, 'bbbbbbbb');
    });

    test('a round shape leaves the corners empty', () {
      final pattern = EmojiPatterns.read(
          picture(64, (x, y) {
            final dx = x - 32, dy = y - 32;
            return dx * dx + dy * dy < 24 * 24 ? (255, 200) : null;
          }),
          64)!;
      expect(pattern.at(0, 0), '.');
      expect(pattern.at(3, 3), 'a');
      expect(pattern.lines.join(), isNot(contains('b')));
    });

    test('an empty picture gives none', () {
      expect(EmojiPatterns.read(picture(64, (x, y) => null), 64), isNull);
    });
  });
}
