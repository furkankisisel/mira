import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/media/media_store.dart';

/// What a picture is for.
enum MemoryKind {
  /// A picture of what a goal should look like, for the vision board.
  dream,

  /// A picture taken when a habit was done: the proof of the way.
  moment,
}

class MemoryPhoto {
  const MemoryPhoto({
    required this.id,
    required this.path,
    required this.kind,
    required this.takenAt,
    this.goalId,
    this.habitId,
  });

  final String id;
  final String path;
  final MemoryKind kind;
  final DateTime takenAt;
  final String? goalId;
  final String? habitId;

  MemoryPhoto copyWith({String? path}) => MemoryPhoto(
        id: id,
        path: path ?? this.path,
        kind: kind,
        takenAt: takenAt,
        goalId: goalId,
        habitId: habitId,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'path': path,
        'kind': kind.name,
        'takenAt': takenAt.toIso8601String(),
        if (goalId != null) 'goalId': goalId,
        if (habitId != null) 'habitId': habitId,
      };

  static MemoryPhoto? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'], path = json['path'];
    final at = DateTime.tryParse('${json['takenAt']}');
    final kind = MemoryKind.values.asNameMap()['${json['kind']}'];
    if (id is! String || path is! String || at == null || kind == null) {
      return null;
    }
    return MemoryPhoto(
      id: id,
      path: path,
      kind: kind,
      takenAt: at,
      goalId: json['goalId'] as String?,
      habitId: json['habitId'] as String?,
    );
  }
}

/// The pictures of dreams and of days, kept in the app's own folder so the
/// Drive backup carries them.
class MemoryRepository extends ChangeNotifier {
  MemoryRepository._();
  static final MemoryRepository instance = MemoryRepository._();

  /// Ends in a version, so backups carry it.
  static const key = 'memory_photos_v1';

  List<MemoryPhoto> _items = const [];
  Future<void>? _loading;

  Future<void> load() => _loading ??= _read();

  Future<void> reload() {
    _loading = null;
    return load();
  }

  Future<void> _read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _items = decode(prefs.getString(key));
    } catch (e) {
      debugPrint('[Memories] Could not read: $e');
      _items = const [];
    }
    notifyListeners();
  }

  static List<MemoryPhoto> decode(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    final json = jsonDecode(raw);
    if (json is! List) return const [];
    return [
      for (final e in json)
        if (MemoryPhoto.fromJson(e) case final p?) p,
    ]..sort((a, b) => b.takenAt.compareTo(a.takenAt));
  }

  /// Every picture, newest first.
  List<MemoryPhoto> get all => List.unmodifiable(_items);

  /// Pictures whose file is still on this phone, newest first.
  List<MemoryPhoto> get usable => [
        for (final p in _items)
          if (p.path.startsWith('assets/') || File(p.path).existsSync()) p,
      ];

  List<MemoryPhoto> dreamsOf(String goalId) => [
        for (final p in usable)
          if (p.kind == MemoryKind.dream && p.goalId == goalId) p,
      ];

  List<MemoryPhoto> momentsOf(String habitId) => [
        for (final p in usable)
          if (p.kind == MemoryKind.moment && p.habitId == habitId) p,
      ];

  /// The moment of [habitId] on [day], if one was kept.
  MemoryPhoto? momentOn(String habitId, DateTime day) {
    for (final p in momentsOf(habitId)) {
      if (_sameDay(p.takenAt, day)) return p;
    }
    return null;
  }

  /// Pictures taken between [from] and [to], both days counted.
  List<MemoryPhoto> between(DateTime from, DateTime to) {
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day + 1);
    return [
      for (final p in usable)
        if (!p.takenAt.isBefore(start) && p.takenAt.isBefore(end)) p,
    ];
  }

  /// Keeps the picture at [path] in the app and remembers it.
  Future<MemoryPhoto?> add({
    required String path,
    required MemoryKind kind,
    String? goalId,
    String? habitId,
    DateTime? takenAt,
  }) async {
    await load();
    final kept = await MediaStore.instance.keep(path);
    if (kept == null) return null;
    final photo = MemoryPhoto(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      path: kept,
      kind: kind,
      takenAt: takenAt ?? DateTime.now(),
      goalId: goalId,
      habitId: habitId,
    );
    // One moment a day for a habit: a new one takes the old one's place.
    final old = kind == MemoryKind.moment && habitId != null
        ? momentOn(habitId, photo.takenAt)
        : null;
    _items = [
      photo,
      for (final p in _items)
        if (p.id != old?.id) p,
    ];
    await _save();
    if (old != null) _deleteFile(old.path);
    return photo;
  }

  Future<void> remove(String id) async {
    await load();
    final gone = _items.where((p) => p.id == id).firstOrNull;
    if (gone == null) return;
    _items = [
      for (final p in _items)
        if (p.id != id) p,
    ];
    await _save();
    _deleteFile(gone.path);
  }

  /// Forgets the pictures of a goal or a habit that was deleted.
  Future<void> forget({String? goalId, String? habitId}) async {
    await load();
    final gone = [
      for (final p in _items)
        if ((goalId != null && p.goalId == goalId) ||
            (habitId != null && p.habitId == habitId))
          p,
    ];
    if (gone.isEmpty) return;
    _items = [
      for (final p in _items)
        if (!gone.contains(p)) p,
    ];
    await _save();
    for (final p in gone) {
      _deleteFile(p.path);
    }
  }

  void _deleteFile(String path) {
    if (!MediaStore.isFilePath(path)) return;
    try {
      final f = File(path);
      if (f.existsSync()) f.deleteSync();
    } catch (_) {}
  }

  Future<void> _save() async {
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          key, jsonEncode([for (final p in _items) p.toJson()]));
    } catch (e) {
      debugPrint('[Memories] Could not save: $e');
    }
  }

  @visibleForTesting
  void setForTest(List<MemoryPhoto> items) {
    _loading = Future.value();
    _items = [...items]..sort((a, b) => b.takenAt.compareTo(a.takenAt));
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

/// Lets the user take or pick one picture, made small enough to keep many.
Future<String?> pickMemoryPicture(ImageSource source) async {
  try {
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1440,
      maxHeight: 1440,
      imageQuality: 82,
    );
    return file?.path;
  } catch (e) {
    debugPrint('[Memories] Could not pick: $e');
    return null;
  }
}
