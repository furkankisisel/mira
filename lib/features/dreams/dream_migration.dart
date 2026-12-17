import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../memories/memory_repository.dart';
import '../vision/data/vision_model.dart';
import '../vision/data/vision_repository.dart';
import 'dream_model.dart';
import 'dream_templates.dart';

/// The goals of the old goals page become one dream board in the sky, once:
/// their covers and dream photos, with their titles written on it.
abstract final class DreamMigration {
  /// Ends in a version, so a backup says the move was made.
  static const doneKey = 'dreams_from_goals_v1';

  /// The board made from the goals, or null when there is nothing to move or
  /// it was moved before.
  static Future<DreamBoard?> run({bool tr = true, DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(doneKey) ?? false) return null;
    try {
      final goals = await _goals();
      await prefs.setBool(doneKey, true);
      if (goals.isEmpty) return null;
      await MemoryRepository.instance.load();
      return await boardFrom(goals, tr: tr, now: now);
    } catch (e) {
      debugPrint('[Dreams] Goals not moved: $e');
      return null;
    }
  }

  static Future<List<Vision>> _goals() async {
    final repo = VisionRepository.instance;
    if (repo.visions.isEmpty) await repo.initialize();
    return repo.visions;
  }

  /// One sky board from [goals]. Only photos that are on the phone go on it.
  static Future<DreamBoard> boardFrom(List<Vision> goals,
      {bool tr = true, DateTime? now}) async {
    final when = now ?? DateTime.now();
    final paths = <String>[];
    void take(String? p) {
      final path = (p ?? '').trim();
      if (path.isEmpty ||
          path.startsWith('http') ||
          path.startsWith('assets/') ||
          paths.contains(path)) {
        return;
      }
      if (File(path).existsSync()) paths.add(path);
    }

    for (final g in goals) {
      take(g.coverImage);
    }
    for (final g in goals) {
      for (final m in MemoryRepository.instance.dreamsOf(g.id)) {
        take(m.path);
      }
    }
    final photos = <TemplatePhoto>[
      for (final p in paths.take(8)) (path: p, aspect: await photoAspect(p)),
    ];
    final year = when.year;
    final titles = [
      for (final g in goals)
        if (g.title.trim().isNotEmpty) g.title.trim(),
    ];
    final template = DreamTemplate.forSpace(DreamSpace.sky).first;
    final input = TemplateInput(
      space: DreamSpace.sky,
      title: tr ? '$year hayalim' : 'My $year dream',
      subtitle: _joined(titles),
      photos: photos,
      tr: tr,
      seed: year,
    );
    return template.build(input, now: when)
      ..period = DreamPeriod.year(year)
      ..title = tr ? '$year hayalim' : 'My $year dream';
  }

  /// The goals' names on one line, as many as fit.
  static String _joined(List<String> titles) {
    final out = StringBuffer();
    for (final t in titles) {
      final next = out.isEmpty ? t : ' · $t';
      if (out.length + next.length > 60) break;
      out.write(next);
    }
    return out.toString();
  }
}
