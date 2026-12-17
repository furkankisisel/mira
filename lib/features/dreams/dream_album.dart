import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/media/media_store.dart';

/// What a picture of the album shows.
enum AlbumKind { board, compare }

/// One finished picture: a board as it was saved, or a dream next to what
/// came true.
class AlbumEntry {
  AlbumEntry({
    required this.id,
    required this.path,
    required this.kind,
    required this.source,
    required this.title,
    required this.createdAt,
    this.space,
  });

  final String id;
  final String path;
  final AlbumKind kind;

  /// The board it was made from, or the two boards of a comparison; a new
  /// picture of the same source takes the old one's place.
  final String source;
  final String title;

  /// 'sky' or 'garden' for a board.
  final String? space;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'path': path,
        'kind': kind.name,
        'source': source,
        'title': title,
        if (space != null) 'space': space,
        'createdAt': createdAt.toIso8601String(),
      };

  static AlbumEntry? fromJson(Object? json) {
    if (json is! Map) return null;
    final path = json['path'];
    final created = DateTime.tryParse('${json['createdAt']}');
    if (path is! String || path.isEmpty || created == null) return null;
    return AlbumEntry(
      id: '${json['id'] ?? created.microsecondsSinceEpoch}',
      path: path,
      kind: json['kind'] == 'compare' ? AlbumKind.compare : AlbumKind.board,
      source: '${json['source'] ?? ''}',
      title: '${json['title'] ?? ''}',
      space: json['space'] as String?,
      createdAt: created,
    );
  }
}

/// The album of finished pictures. They live in the app's own folder and
/// their list ends in a version, so the Drive backup carries both.
class DreamAlbum extends ChangeNotifier {
  DreamAlbum._();
  static final DreamAlbum instance = DreamAlbum._();

  static const key = 'dream_album_v1';

  List<AlbumEntry> _entries = const [];
  Future<void>? _loading;

  Future<void> load() => _loading ??= _read();

  Future<void> reload() {
    _loading = null;
    return load();
  }

  Future<void> _read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      final json = raw == null || raw.isEmpty ? const [] : jsonDecode(raw);
      _entries = [
        if (json is List)
          for (final e in json)
            if (AlbumEntry.fromJson(e) case final a?) a,
      ];
    } catch (e) {
      debugPrint('[Album] Could not read: $e');
      _entries = const [];
    }
    notifyListeners();
  }

  /// Newest first.
  List<AlbumEntry> get entries =>
      [..._entries]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  /// Keeps the picture at [png] in the album, in place of an older picture
  /// of the same [source] and [kind].
  Future<AlbumEntry?> keep(
    String png, {
    required AlbumKind kind,
    required String source,
    required String title,
    String? space,
    DateTime? now,
  }) async {
    await load();
    final kept = await MediaStore.instance.keep(png);
    if (kept == null || kept == png && !kept.contains(MediaStore.folderName)) {
      return null;
    }
    final at = now ?? DateTime.now();
    final entry = AlbumEntry(
      id: '${at.microsecondsSinceEpoch}',
      path: kept,
      kind: kind,
      source: source,
      title: title,
      space: space,
      createdAt: at,
    );
    final old = [
      for (final e in _entries)
        if (e.kind == kind && e.source == source) e,
    ];
    _entries = [
      entry,
      for (final e in _entries)
        if (!old.contains(e)) e,
    ];
    await _write();
    for (final e in old) {
      _delete(e.path);
    }
    return entry;
  }

  Future<void> remove(String id) async {
    await load();
    final gone = [
      for (final e in _entries)
        if (e.id == id) e,
    ];
    if (gone.isEmpty) return;
    _entries = [
      for (final e in _entries)
        if (e.id != id) e,
    ];
    await _write();
    for (final e in gone) {
      _delete(e.path);
    }
  }

  void _delete(String path) {
    if (!path.contains(MediaStore.folderName)) return;
    try {
      final f = File(path);
      if (f.existsSync()) f.deleteSync();
    } catch (_) {}
  }

  Future<void> _write() async {
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          key, jsonEncode([for (final e in _entries) e.toJson()]));
    } catch (e) {
      debugPrint('[Album] Could not save: $e');
    }
  }
}
