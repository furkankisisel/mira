import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'knitting_model.dart';

/// Turns what the user does into knitting. What is finished is never undone,
/// and a day without a stitch takes nothing away.
class KnittingRepository extends ChangeNotifier {
  KnittingRepository._();
  static final instance = KnittingRepository._();

  static const _key = 'knitting_v1';

  /// What comes next when the user does not choose: a sweater every other time.
  static const _order = [
    GarmentKind.beanie,
    GarmentKind.sweater,
    GarmentKind.scarf,
    GarmentKind.sweater,
    GarmentKind.socks,
    GarmentKind.sweater,
    GarmentKind.mittens,
    GarmentKind.sweater,
  ];

  @visibleForTesting
  DateTime Function() clock = DateTime.now;

  Future<void>? _loading;
  final _done = <KnitPiece>[];
  late KnitPiece _piece = _next();
  late KnitDay _day = KnitDay(_key0);

  /// How much of the piece the user has seen; the rest is knitted before their
  /// eyes on the next visit.
  int _shown = 0;

  /// The colour of the last mood and the emoji of the last finance entry:
  /// what is knitted next is knitted with them.
  double? _tone;
  String? _emoji;
  double? get tone => _tone;
  String? get emoji => _emoji;

  String get _key0 => dayKey(clock());

  /// Finished pieces, the oldest first.
  List<KnitPiece> get finished => List.unmodifiable(_done);

  /// What is on the needles.
  KnitPiece get piece => _piece;

  /// Finished, but not yet looked at.
  KnitPiece? get waiting => _done.where((piece) => !piece.hung).firstOrNull;

  /// The piece to look at now.
  KnitPiece get current => waiting ?? _piece;
  int get shown => math.min(_shown, current.stitches);

  /// What was done today.
  KnitDay get today => _dayOver ? KnitDay(_key0) : _day;

  /// Flying west can bring yesterday back; that day stays open then. A clock
  /// that was wrong by more must not hold up the knitting.
  bool get _dayOver {
    final ahead = DateTime.parse(_day.day).difference(DateTime.parse(_key0));
    return ahead.isNegative || ahead.inHours > 36;
  }

  static String dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> initialize() => _loading ??= _load();

  Future<void> reload() {
    _loading = null;
    return initialize();
  }

  Future<void> _load() async {
    _done.clear();
    _piece = _next();
    _day = KnitDay(_key0);
    _shown = 0;
    _tone = null;
    _emoji = null;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        final done = [
          for (final piece in m['finished'] as List)
            KnitPiece.fromJson((piece as Map).cast<String, dynamic>())
        ];
        final piece =
            KnitPiece.fromJson((m['piece'] as Map).cast<String, dynamic>());
        final day = KnitDay.fromJson((m['day'] as Map).cast<String, dynamic>());
        _done.addAll(done);
        _piece = piece;
        _day = day;
        _shown = (m['shown'] as num?)?.toInt() ?? 0;
        _tone = (m['tone'] as num?)?.toDouble();
        _emoji = m['emoji'] as String?;
      } catch (e) {
        debugPrint('[Knitting] Could not read the basket: $e');
      }
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key,
        jsonEncode({
          'finished': [for (final piece in _done) piece.toJson()],
          'piece': _piece.toJson(),
          'day': _day.toJson(),
          'shown': _shown,
          if (_tone != null) 'tone': _tone,
          if (_emoji != null) 'emoji': _emoji,
        }));
  }

  KnitPiece _next() {
    final i = _done.length;
    return KnitPiece(
      kind: _order[i % _order.length],
      yarn: i,
      motif: KnitMotif.values[i % KnitMotif.values.length],
      size: i == 0 ? KnitDay.firstSize : KnitDay.pieceSize,
    );
  }

  Future<void> _change(void Function(KnitDay day) change) async {
    await initialize();
    if (_dayOver) _day = KnitDay(_key0);
    change(_day);
    _knit();
    notifyListeners();
    await _save();
  }

  /// Knits what today added since the last time, with the yarn and pattern
  /// of now, or unravels today's last stitches when something was undone.
  /// Finished pieces are never unravelled.
  void _knit() {
    final day = _day;
    var more = day.stitches - day.knitted;
    while (more > 0) {
      final take = math.min(more, _piece.size - _piece.stitches);
      final runs = [..._piece.runs];
      final last = runs.lastOrNull;
      if (last != null && last.day == day.day && last.sameLook(_tone, _emoji)) {
        runs.last = last.grown(take);
      } else {
        runs.add(
            KnitRun(day: day.day, stitches: take, tone: _tone, emoji: _emoji));
      }
      _piece = _piece.copyWith(runs: runs);
      day.knitted += take;
      more -= take;
      _tally();
      if (_piece.stitches >= _piece.size) {
        _done.add(_piece.copyWith(finished: day.day));
        day.useUp();
        _piece = _next();
      }
    }
    if (more < 0) {
      final runs = [..._piece.runs];
      while (more < 0 && runs.isNotEmpty && runs.last.day == day.day) {
        final take = math.min(-more, runs.last.stitches);
        final last = runs.removeLast();
        if (take < last.stitches) runs.add(last.grown(-take));
        day.knitted -= take;
        more += take;
      }
      _piece = _piece.copyWith(runs: runs);
    }
    _tally();
  }

  /// Writes down what today did for the piece on the needles.
  void _tally() {
    final tally = _day.tally;
    final knitted = _piece.runs.any((run) => run.day == _day.day);
    _piece = _piece.copyWith(log: {
      for (final MapEntry(:key, :value) in _piece.log.entries)
        if (key != _day.day) key: value,
      if (knitted || !tally.isEmpty) _day.day: tally,
    });
  }

  static String _habitKey(String id, DateTime when, String today) =>
      dayKey(when) == today ? id : '$id@${dayKey(when)}';

  Future<void> habitDone(String id, DateTime when) =>
      _change((day) => day.habits.add(_habitKey(id, when, day.day)));

  Future<void> habitUndone(String id, DateTime when) =>
      _change((day) => day.habits.remove(_habitKey(id, when, day.day)));

  Future<void> focused(Duration time) =>
      _change((day) => day.seconds += time.inSeconds);

  /// A finance entry gives the pattern from here on; its amount does not
  /// matter.
  Future<void> financeEntry(String? categoryId) async {
    final emoji = await _emojiOf(categoryId);
    await _change((day) {
      day.entries++;
      if (emoji != null) _emoji = emoji;
    });
  }

  static Future<String?> _emojiOf(String? categoryId) async {
    if (categoryId == null) return null;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('finance_categories_v1');
      if (raw == null) return null;
      for (final category in jsonDecode(raw) as List) {
        if (category is Map && category['id'] == categoryId) {
          final emoji = category['emoji'];
          return emoji is String && emoji.trim().isNotEmpty ? emoji : null;
        }
      }
    } catch (e) {
      debugPrint('[Knitting] No emoji for $categoryId: $e');
    }
    return null;
  }

  /// [tone] is where the mood of [when] was chosen on the strip of colours.
  /// Only today's mood dyes the yarn; a deleted one leaves the yarn as it is.
  Future<void> moodOn(DateTime when, double? tone) async {
    if (tone == null || dayKey(when) != _key0) return;
    await _change((_) => _tone = tone.clamp(0.0, 1.0));
  }

  /// What is on the needles can become something else at any time.
  Future<void> choose(GarmentKind kind) async {
    await initialize();
    _piece = _piece.copyWith(kind: kind);
    notifyListeners();
    await _save();
  }

  /// The user has watched the knitting up to here.
  Future<void> markShown() async {
    if (_shown == current.stitches) return;
    _shown = current.stitches;
    await _save();
  }

  /// Puts the finished piece into the wardrobe.
  Future<void> hangUp() async {
    final i = _done.indexWhere((piece) => !piece.hung);
    if (i < 0) return;
    _done[i] = _done[i].copyWith(hung: true);
    _shown = 0;
    notifyListeners();
    await _save();
  }
}
