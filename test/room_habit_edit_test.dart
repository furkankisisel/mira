import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mira/features/social/domain/room_habit_model.dart';
import 'package:mocktail/mocktail.dart';

// ignore: subtype_of_sealed_class
class _Doc extends Mock implements DocumentSnapshot<Map<String, dynamic>> {}

void main() {
  final created = DateTime(2026, 3, 5, 14, 30);

  RoomHabit read(Map<String, dynamic> data) {
    final doc = _Doc();
    when(() => doc.id).thenReturn('h');
    when(doc.data).thenReturn(data);
    return RoomHabit.fromFirestore(doc);
  }

  RoomHabit habit(String title, {String by = 'owner', DateTime? at}) =>
      RoomHabit(id: 'h', title: title, createdBy: by, createdAt: at ?? created);

  test('an edited habit can be read back and keeps its creation', () {
    final existing = read(habit('walk').toJson());
    // The habit screen edits without passing the creation date along.
    final edited = habit('run', by: 'other', at: DateTime(2026, 9, 9));

    final stored = {
      ...existing.toJson(),
      ...edited.toUpdateJson(existing),
    };

    expect(stored['createdAt'], Timestamp.fromDate(created));

    final after = read(stored);
    expect(after.title, 'run');
    expect(after.createdAt, created);
    expect(after.createdBy, 'owner');
    expect(after.startDate, '2026-03-05');
  });

  test('a createdAt stored as text is read, and the next edit repairs it', () {
    final broken = habit('walk').toJson()
      ..['createdAt'] = created.toIso8601String();

    final existing = read(broken);
    expect(existing.createdAt, created);
    expect(existing.startDate, '2026-03-05');
    expect(habit('run').toUpdateJson(existing)['createdAt'],
        Timestamp.fromDate(created));
  });

  test('a missing or unreadable createdAt does not break the room', () {
    for (final value in [null, 'not a date', 5]) {
      final before = DateTime.now();
      final result = read(habit('walk').toJson()..['createdAt'] = value);
      expect(result.createdAt.isBefore(before), isFalse, reason: '$value');
    }
  });
}
