import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dream_migration.dart';

import '../../core/media/media_store.dart';
import '../memories/memory_repository.dart';
import 'dream_model.dart';

/// The boards of the sky and the garden. Their photos live in the app's own
/// folder, so the Drive backup carries them.
class DreamRepository extends ChangeNotifier {
  DreamRepository._();
  static final DreamRepository instance = DreamRepository._();

  /// Ends in a version, so backups carry it.
  static const key = 'dream_boards_v1';

  List<DreamBoard> _boards = const [];
  Future<void>? _loading;

  Future<void> load() => _loading ??= _read();

  Future<void> reload() {
    _loading = null;
    return load();
  }

  Future<void> _read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _boards = decode(prefs.getString(key));
      if (migrateGoals) await _moveGoals();
    } catch (e) {
      debugPrint('[Dreams] Could not read: $e');
      _boards = const [];
    }
    notifyListeners();
  }

  /// Whether the goals of the old goals page are moved in on first read.
  /// Tests that have nothing to do with it turn it off.
  @visibleForTesting
  static bool migrateGoals = true;

  Future<void> _moveGoals() async {
    final tr = PlatformDispatcher.instance.locale.languageCode == 'tr';
    final board = await DreamMigration.run(tr: tr);
    if (board == null) return;
    for (final l in board.layers) {
      if (l.type == LayerType.photo && l.path != null) {
        l.path = await keepPhoto(l.path!);
      }
    }
    _boards = [board, ..._boards];
    await _write();
  }

  static List<DreamBoard> decode(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    final json = jsonDecode(raw);
    if (json is! List) return const [];
    return [
      for (final e in json)
        if (DreamBoard.fromJson(e) case final b?) b,
    ];
  }

  /// The boards of [space], newest first.
  List<DreamBoard> of(DreamSpace space) => [
        for (final b in _boards)
          if (b.space == space) b,
      ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  List<DreamBoard> get all => List.unmodifiable(_boards);

  DreamBoard? byId(String id) {
    for (final b in _boards) {
      if (b.id == id) return b;
    }
    return null;
  }

  /// The board of the other space about the same span, to compare with.
  DreamBoard? partnerOf(DreamBoard board) {
    final other =
        board.space == DreamSpace.sky ? DreamSpace.garden : DreamSpace.sky;
    for (final b in of(other)) {
      if (b.period.kind != PeriodKind.free && b.period.same(board.period)) {
        return b;
      }
    }
    return null;
  }

  /// Keeps [path] in the app and returns where it now is.
  Future<String> keepPhoto(String path) async =>
      await MediaStore.instance.keep(path) ?? path;

  /// Saves [board], new or changed.
  Future<void> save(DreamBoard board) async {
    await load();
    for (final l in board.layers) {
      if (l.type == LayerType.photo && l.path != null) {
        l.path = await keepPhoto(l.path!);
      }
    }
    board.updatedAt = DateTime.now();
    final before = byId(board.id);
    _boards = [
      board,
      for (final b in _boards)
        if (b.id != board.id) b,
    ];
    await _write();
    if (before != null) _dropUnused(before.photos);
  }

  Future<void> remove(String id) async {
    await load();
    final gone = byId(id);
    if (gone == null) return;
    _boards = [
      for (final b in _boards)
        if (b.id != id) b,
    ];
    await _write();
    _dropUnused(gone.photos);
  }

  /// Deletes the files among [paths] no board shows any more.
  void _dropUnused(Iterable<String> paths) {
    final used = {
      for (final b in _boards) ...b.photos,
      // Moments of habits keep their own files.
      for (final m in MemoryRepository.instance.all) m.path,
    };
    for (final p in paths) {
      if (used.contains(p) || !MediaStore.isFilePath(p)) continue;
      if (!p.contains(MediaStore.folderName)) continue;
      try {
        final f = File(p);
        if (f.existsSync()) f.deleteSync();
      } catch (_) {}
    }
  }

  Future<void> _write() async {
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          key, jsonEncode([for (final b in _boards) b.toJson()]));
    } catch (e) {
      debugPrint('[Dreams] Could not save: $e');
    }
  }

  @visibleForTesting
  void setForTest(List<DreamBoard> boards) {
    _loading = Future.value();
    _boards = [...boards];
  }
}
