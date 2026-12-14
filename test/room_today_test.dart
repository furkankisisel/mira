import 'package:flutter_test/flutter_test.dart';
import 'package:mira/features/social/domain/room_habit_model.dart';
import 'package:mira/features/social/domain/room_member_model.dart';
import 'package:mira/features/social/presentation/widgets/room_scene.dart';
import 'package:mira/features/social/presentation/widgets/room_today.dart';

void main() {
  final now = DateTime.now();
  RoomMember member(String uid) =>
      RoomMember(uid: uid, displayName: uid, joinedAt: DateTime(2026));
  RoomHabit habit(String id, {DateTime? from}) => RoomHabit(
      id: id, title: id, createdBy: 'a', createdAt: from ?? DateTime(2026));
  MemberProgress done(String uid, {DateTime? at}) => MemberProgress(
      uid: uid,
      displayName: uid,
      value: 1,
      target: 1,
      isCompleted: true,
      lastUpdated: at ?? now);

  test('counts today for members still in the room', () {
    final today = RoomToday.from(
      members: [member('a'), member('b')],
      habits: [
        habit('walk'),
        habit('read'),
        habit('later', from: now.add(const Duration(days: 3))),
      ],
      progress: {
        'walk': [done('a'), done('left the room')],
        'read': [
          done('a'),
          done('b', at: now.subtract(const Duration(days: 1))),
        ],
      },
    );
    expect(today.habits, hasLength(2));
    expect(today.allHabits, hasLength(3));
    expect((today.teamDone, today.teamGoal), (2, 4));
    expect(today.progressOf('a'), 1);
    expect(today.leftFor('b'), 2);
    expect(today.scores.first.uid, 'a');
    // A habit that starts later does not spoil the perfect day bonus.
    expect(today.scores.first.totalPoints, 50 + 50 + 35);
  });

  test('a room without tasks is neither finished nor divided by zero', () {
    final today = RoomToday.from(
        members: [member('a')], habits: const [], progress: const {});
    expect(today.teamProgress, 0);
    expect(today.teamFinished, isFalse);
    expect(today.progressOf('a'), 0);
  });

  test('climbers at the same height never overlap and stay on the trail', () {
    for (final p in [
      [1.0, 1.0, 1.0, 1.0, 1.0, 1.0],
      [0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
      [1.0, .5, .5, 0.0, 0.0, 0.0],
    ]) {
      final at = RoomScene.place(p, 520, 24);
      for (var i = 1; i < at.length; i++) {
        expect(at[i - 1] - at[i], greaterThanOrEqualTo(24));
      }
      expect(at.last, greaterThan(0));
      expect(at.first, lessThanOrEqualTo(520));
    }
  });
}
