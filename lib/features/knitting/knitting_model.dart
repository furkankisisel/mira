import 'dart:math' as math;

enum GarmentKind { sweater, beanie, scarf, mittens, socks }

/// The pattern of a piece until a finance entry gives it one.
enum KnitMotif { hearts, firs, diamonds, waves, stars, dots }

/// Stitches knitted one after another with the same yarn and pattern. A new
/// mood or a new finance entry starts a new run.
class KnitRun {
  const KnitRun({
    required this.day,
    required this.stitches,
    this.tone,
    this.emoji,
  });

  /// YYYY-MM-DD
  final String day;
  final int stitches;

  /// The colour of the mood at the time, 0 (worst) to 1 (best).
  final double? tone;

  /// The category of the last finance entry, which the pattern is made from.
  final String? emoji;

  bool sameLook(double? tone, String? emoji) =>
      this.tone == tone && this.emoji == emoji;

  KnitRun grown(int by) =>
      KnitRun(day: day, stitches: stitches + by, tone: tone, emoji: emoji);

  Map<String, dynamic> toJson() => {
        'd': day,
        's': stitches,
        if (tone != null) 't': tone,
        if (emoji != null) 'e': emoji,
      };

  factory KnitRun.fromJson(Map<String, dynamic> m) => KnitRun(
        day: m['d'] as String,
        stitches: (m['s'] as num).toInt(),
        tone: (m['t'] as num?)?.toDouble(),
        emoji: m['e'] as String?,
      );
}

/// What a day did for a piece, to tell its story later.
class KnitTally {
  const KnitTally({this.habits = 0, this.minutes = 0, this.entries = 0});
  final int habits;
  final int minutes;
  final int entries;

  bool get isEmpty => habits == 0 && minutes == 0 && entries == 0;

  List<int> toJson() => [habits, minutes, entries];

  factory KnitTally.fromJson(List<dynamic> m) => KnitTally(
        habits: (m[0] as num).toInt(),
        minutes: (m[1] as num).toInt(),
        entries: (m[2] as num).toInt(),
      );
}

class KnitPiece {
  const KnitPiece({
    required this.kind,
    required this.yarn,
    required this.motif,
    required this.size,
    this.runs = const [],
    this.log = const {},
    this.finished,
    this.hung = false,
  });
  final GarmentKind kind;

  /// The yarn of the stitches knitted before any mood was chosen.
  final int yarn;
  final KnitMotif motif;

  /// How many stitches it takes.
  final int size;
  final List<KnitRun> runs;

  /// What each day did, by day.
  final Map<String, KnitTally> log;

  /// The day of the last stitch.
  final String? finished;

  /// Whether the user has seen it finished and hung it up.
  final bool hung;

  int get stitches => runs.fold(0, (sum, run) => sum + run.stitches);
  double get progress => (stitches / size).clamp(0.0, 1.0);
  int get habits => log.values.fold(0, (sum, day) => sum + day.habits);
  int get minutes => log.values.fold(0, (sum, day) => sum + day.minutes);
  int get entries => log.values.fold(0, (sum, day) => sum + day.entries);

  /// The days on which it grew.
  int get days => {for (final run in runs) run.day}.length;
  String? get started => runs.firstOrNull?.day;

  KnitPiece copyWith({
    GarmentKind? kind,
    List<KnitRun>? runs,
    Map<String, KnitTally>? log,
    String? finished,
    bool? hung,
  }) =>
      KnitPiece(
        kind: kind ?? this.kind,
        yarn: yarn,
        motif: motif,
        size: size,
        runs: runs ?? this.runs,
        log: log ?? this.log,
        finished: finished ?? this.finished,
        hung: hung ?? this.hung,
      );

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        'yarn': yarn,
        'motif': motif.name,
        'size': size,
        'runs': [for (final run in runs) run.toJson()],
        'log': {
          for (final MapEntry(:key, :value) in log.entries) key: value.toJson()
        },
        if (finished != null) 'finished': finished,
        if (hung) 'hung': true,
      };

  factory KnitPiece.fromJson(Map<String, dynamic> m) => KnitPiece(
        kind: GarmentKind.values.asNameMap()[m['kind']] ?? GarmentKind.sweater,
        yarn: (m['yarn'] as num?)?.toInt() ?? 0,
        motif: KnitMotif.values.asNameMap()[m['motif']] ?? KnitMotif.hearts,
        size: math.max(1, (m['size'] as num?)?.toInt() ?? KnitDay.pieceSize),
        runs: [
          for (final run in m['runs'] as List? ?? const [])
            KnitRun.fromJson((run as Map).cast<String, dynamic>())
        ],
        log: {
          for (final MapEntry(:key, :value)
              in ((m['log'] as Map?) ?? const {}).entries)
            key as String: KnitTally.fromJson(value as List),
        },
        finished: m['finished'] as String?,
        hung: m['hung'] == true,
      );
}

/// Everything that was done on one day. Habits and focus time knit; the first
/// habit counts most, so a quiet day knits too and nobody gets ahead by
/// ticking off a long list.
class KnitDay {
  KnitDay(this.day);
  final String day;
  final habits = <String>{};
  int seconds = 0;
  int entries = 0;

  /// What was knitted today, into any piece.
  int knitted = 0;

  /// What already belongs to a piece that was finished on this day.
  int usedHabits = 0;
  int usedMinutes = 0;
  int usedEntries = 0;

  /// About a week of ordinary days.
  static const pieceSize = 200;

  /// The first one is done after three or four days.
  static const firstSize = 90;

  int get minutes => seconds ~/ 60;
  int get habitStitches =>
      habits.isEmpty ? 0 : math.min(38, 14 + 6 * (habits.length - 1));
  int get focusStitches => math.min(24, (minutes * .4).round());
  int get stitches => habitStitches + focusStitches;

  KnitTally get tally => KnitTally(
        habits: math.max(0, habits.length - usedHabits),
        minutes: math.max(0, minutes - usedMinutes),
        entries: math.max(0, entries - usedEntries),
      );

  void useUp() {
    usedHabits = habits.length;
    usedMinutes = minutes;
    usedEntries = entries;
  }

  Map<String, dynamic> toJson() => {
        'day': day,
        'habits': habits.toList(),
        'seconds': seconds,
        'entries': entries,
        'knitted': knitted,
        'used': [usedHabits, usedMinutes, usedEntries],
      };

  factory KnitDay.fromJson(Map<String, dynamic> m) {
    final used = (m['used'] as List?)?.cast<num>() ?? const [0, 0, 0];
    return KnitDay(m['day'] as String)
      ..habits.addAll(((m['habits'] as List?) ?? const []).cast<String>())
      ..seconds = (m['seconds'] as num?)?.toInt() ?? 0
      ..entries = (m['entries'] as num?)?.toInt() ?? 0
      ..knitted = (m['knitted'] as num?)?.toInt() ?? 0
      ..usedHabits = used[0].toInt()
      ..usedMinutes = used[1].toInt()
      ..usedEntries = used[2].toInt();
  }
}
