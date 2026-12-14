enum TimerDialMode {
  stopwatch,
  countdown,
  pomodoro,
}

/// How far a session has come and what the sky looks like at that point. Work
/// is a day from sunrise to the evening, a break is a night.
class TimerScene {
  TimerScene({
    required TimerDialMode mode,
    required Duration duration,
    Duration? total,
    required bool isWorkPhase,
  })  : night = mode == TimerDialMode.pomodoro && !isWorkPhase,
        ring = mode == TimerDialMode.stopwatch
            ? duration.inMilliseconds % 60000 / 60000
            : _done(duration, total),
        day = mode == TimerDialMode.stopwatch
            // A day lasts an hour, and then the next one begins.
            ? duration.inMilliseconds % 3600000 / 3600000
            : _done(duration, total);

  final bool night;

  /// How much of the vine has grown: a minute of the stopwatch or the session.
  final double ring;

  /// Where the sun or the moon stands, 0 to 1.
  final double day;

  double get hour => night ? 21.5 + 7 * day : 7.6 + 10.2 * day;

  static double _done(Duration left, Duration? total) =>
      total == null || total.inMilliseconds <= 0
          ? 0
          : (1 - left.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
}
