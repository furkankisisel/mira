import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mira/core/media/media_store.dart';
import 'package:mira/features/backup/backup_data_service.dart';
import 'package:mira/features/memories/memory_collage.dart';
import 'package:mira/features/memories/memory_repository.dart';
import 'package:mira/features/memories/moment_prompt.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory dir;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final base = await Directory.systemTemp.createTemp('mira_memories');
    dir = Directory('${base.path}/${MediaStore.folderName}')..createSync();
    MediaStore.instance.debugDirectory = dir;
    await MemoryRepository.instance.reload();
  });

  tearDown(() async {
    MediaStore.instance.debugDirectory = null;
    if (dir.parent.existsSync()) await dir.parent.delete(recursive: true);
  });

  Future<String> picture(String name) async {
    final f = File('${dir.parent.path}/$name');
    await f.writeAsBytes([1, 2, 3]);
    return f.path;
  }

  test('photos are kept in the app, one moment a day per habit', () async {
    final repo = MemoryRepository.instance;
    final day = DateTime(2026, 12, 16, 9);
    final first = await repo.add(
        path: await picture('a.jpg'),
        kind: MemoryKind.moment,
        habitId: 'run',
        takenAt: day);
    expect(first!.path, startsWith(dir.path));
    final second = await repo.add(
        path: await picture('b.jpg'),
        kind: MemoryKind.moment,
        habitId: 'run',
        takenAt: day.add(const Duration(hours: 8)));
    expect(repo.momentsOf('run').map((p) => p.id), [second!.id]);
    expect(File(first.path).existsSync(), isFalse);
    await repo.add(
        path: await picture('c.jpg'), kind: MemoryKind.dream, goalId: 'g1');
    expect(repo.dreamsOf('g1'), hasLength(1));
    expect(repo.momentOn('run', day), isNotNull);
  });

  test('removing and forgetting deletes the files', () async {
    final repo = MemoryRepository.instance;
    final a = await repo.add(
        path: await picture('d.jpg'), kind: MemoryKind.dream, goalId: 'g1');
    final b = await repo.add(
        path: await picture('e.jpg'), kind: MemoryKind.dream, goalId: 'g2');
    await repo.remove(a!.id);
    expect(File(a.path).existsSync(), isFalse);
    await repo.forget(goalId: 'g2');
    expect(repo.all, isEmpty);
    expect(File(b!.path).existsSync(), isFalse);
  });

  test('the list survives a reload and goes into backups by name', () async {
    final repo = MemoryRepository.instance;
    final a = await repo.add(
        path: await picture('f.jpg'), kind: MemoryKind.moment, habitId: 'h');
    await repo.reload();
    expect(repo.all.single.path, a!.path);
    expect(BackupDataService.includes(MemoryRepository.key), isTrue);
    final raw = (await SharedPreferences.getInstance())
        .getString(MemoryRepository.key)!;
    final portable = MediaStore.toPortable(raw);
    expect(portable, contains(MediaStore.portablePrefix));
    expect(MediaStore.namesIn(portable), {a.path.split(RegExp(r'[/\\]')).last});
  });

  test('a broken list is read as far as it goes', () {
    final list = MemoryRepository.decode(
        '[{"id":"1","path":"assets/x.png","kind":"dream","takenAt":"2026-12-01T10:00:00.000"},{"id":2},"x"]');
    expect(list.single.id, '1');
    expect(MemoryRepository.decode('{}'), isEmpty);
  });

  group('a photo is asked for', () {
    final now = DateTime(2026, 12, 16);
    test('on milestone days', () {
      expect(
          MomentPrompt.reasonFor(
              streak: 30, linkedToGoal: false, lastMoment: null, now: now),
          MomentReason.milestone);
      expect(
          MomentPrompt.reasonFor(
              streak: 31, linkedToGoal: false, lastMoment: null, now: now),
          isNull);
    });
    test('weekly for habits that carry a goal', () {
      expect(
          MomentPrompt.reasonFor(
              streak: 3, linkedToGoal: true, lastMoment: null, now: now),
          MomentReason.goal);
      expect(
          MomentPrompt.reasonFor(
              streak: 3,
              linkedToGoal: true,
              lastMoment: now.subtract(const Duration(days: 3)),
              now: now),
          isNull);
      expect(
          MomentPrompt.reasonFor(
              streak: 1, linkedToGoal: true, lastMoment: null, now: now),
          isNull);
    });
  });

  test('every style has paper to write on and a name', () {
    expect(CollageStyle.all.map((s) => s.id).toSet(),
        hasLength(CollageStyle.all.length));
    for (final s in CollageStyle.all) {
      expect(s.papers, isNotEmpty);
      expect(s.name(true), isNotEmpty);
      expect(s.name(false), isNotEmpty);
    }
  });

  test('the collage wall is covered without overlaps', () {
    for (final (w, h) in [(360.0, 640.0), (360.0, 450.0)]) {
      for (final (photos, columns) in [
        (0, 4),
        (3, 4),
        (12, 4),
        (40, 4),
        (5, 3),
        (20, 3)
      ]) {
        final tiles = layoutCollage(
            columns: columns, width: w, height: h, photos: photos, words: 5);
        expect(tiles.where((t) => t.title), hasLength(1));
        final title = tiles.firstWhere((t) => t.title).rect;
        expect(tiles.where((t) => t.word && t.rect.deflate(1).overlaps(title)),
            isEmpty);
        final cells = tiles.where((t) => !t.title).toList();
        var area = 0.0;
        for (final (i, a) in cells.indexed) {
          area += a.rect.width * a.rect.height;
          for (final b in cells.skip(i + 1)) {
            final o = a.rect.intersect(b.rect);
            expect(o.width <= .01 || o.height <= .01, isTrue,
                reason: '$w×$h, $photos photos');
          }
        }
        final rows = (h / (w / columns)).ceil();
        expect(area, closeTo(w * rows * w / columns, 1));
      }
    }
  });
}
