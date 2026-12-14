import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../data/room_service.dart';
import '../../domain/room_habit_model.dart';
import '../../domain/room_member_model.dart';
import '../../domain/room_score_model.dart';

/// Everything the room screens show about the current day.
class RoomToday {
  const RoomToday._({
    required this.members,
    required this.allHabits,
    required this.habits,
    required this.scores,
    required this.done,
    required this.loading,
  });

  static const empty = RoomToday._(
    members: [],
    allHabits: [],
    habits: [],
    scores: [],
    done: {},
    loading: true,
  );

  factory RoomToday.from({
    required List<RoomMember> members,
    required List<RoomHabit> habits,
    required Map<String, List<MemberProgress>> progress,
    DateTime? date,
  }) {
    final today = date ?? DateTime.now();
    final due = habits.where((h) => h.isScheduledForDate(today)).toList();
    final done = {for (final m in members) m.uid: 0};
    for (final h in due) {
      for (final p in progress[h.id] ?? const <MemberProgress>[]) {
        if (p.isCompletedToday && done.containsKey(p.uid)) {
          done[p.uid] = done[p.uid]! + 1;
        }
      }
    }
    return RoomToday._(
      members: members,
      allHabits: habits,
      habits: due,
      // Only what is due today, otherwise a habit that rests today would make
      // a perfect day impossible.
      scores: RoomMemberScore.computeScores(
        members: members,
        habits: due,
        habitProgressMap: progress,
      ),
      done: done,
      loading: false,
    );
  }

  final List<RoomMember> members;

  final List<RoomHabit> allHabits;

  /// Habits scheduled for today.
  final List<RoomHabit> habits;
  final List<RoomMemberScore> scores;

  /// Completed habits of today by member.
  final Map<String, int> done;
  final bool loading;

  int get teamDone => done.values.fold(0, (a, b) => a + b);
  int get teamGoal => members.length * habits.length;
  double get teamProgress => teamGoal == 0 ? 0 : teamDone / teamGoal;
  bool get teamFinished => teamGoal > 0 && teamDone >= teamGoal;

  double progressOf(String uid) =>
      habits.isEmpty ? 0 : (done[uid] ?? 0) / habits.length;
  int leftFor(String? uid) => habits.length - (done[uid] ?? 0);

  RoomMemberScore? scoreOf(String? uid) =>
      scores.where((s) => s.uid == uid).firstOrNull;
}

/// Follows a room live and rebuilds with its [RoomToday].
class RoomTodayBuilder extends StatefulWidget {
  const RoomTodayBuilder({
    super.key,
    required this.roomId,
    required this.builder,
  });

  final String roomId;
  final Widget Function(BuildContext context, RoomToday today) builder;

  @override
  State<RoomTodayBuilder> createState() => _RoomTodayBuilderState();
}

class _RoomTodayBuilderState extends State<RoomTodayBuilder> {
  List<RoomMember>? _members;
  List<RoomHabit>? _habits;
  final _progress = <String, List<MemberProgress>>{};
  final _subs = <StreamSubscription<Object?>>[];
  final _progressSubs = <String, StreamSubscription<Object?>>{};

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(RoomTodayBuilder old) {
    super.didUpdateWidget(old);
    if (old.roomId == widget.roomId) return;
    _cancel();
    _members = _habits = null;
    _progress.clear();
    _listen();
  }

  void _listen() {
    final service = RoomService.instance;
    _subs
      ..add(service.streamMembers(widget.roomId).listen(
            (m) => setState(() => _members = m),
            onError: (_) => setState(() => _members ??= const []),
          ))
      ..add(service.streamRoomHabits(widget.roomId).listen(
        (habits) {
          final ids = {for (final h in habits) h.id};
          for (final gone in _progressSubs.keys.toSet().difference(ids)) {
            _progressSubs.remove(gone)?.cancel();
            _progress.remove(gone);
          }
          for (final id in ids) {
            _progressSubs[id] ??= _follow(id);
          }
          setState(() => _habits = habits);
        },
        onError: (_) => setState(() => _habits ??= const []),
      ));
  }

  StreamSubscription<Object?> _follow(String habitId) {
    final service = RoomService.instance;
    _progress[habitId] =
        service.getHabitProgressInMemory(widget.roomId, habitId);
    return service.streamHabitProgress(widget.roomId, habitId).listen(
          (list) => setState(() => _progress[habitId] = list),
          onError: (_) {},
        );
  }

  void _cancel() {
    for (final s in _subs.followedBy(_progressSubs.values)) {
      s.cancel();
    }
    _subs.clear();
    _progressSubs.clear();
  }

  @override
  void dispose() {
    _cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final members = _members, habits = _habits;
    return widget.builder(
      context,
      members == null || habits == null
          ? RoomToday.empty
          : RoomToday.from(
              members: members, habits: habits, progress: _progress),
    );
  }
}
