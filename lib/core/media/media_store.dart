import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Permanent home for pictures the user adds to the app.
///
/// `ImagePicker` hands back a file in a cache folder the system may empty at
/// any time, so every picture is copied here before its path is stored. The
/// folder also defines what goes into the Drive backup.
class MediaStore {
  MediaStore._();
  static final MediaStore instance = MediaStore._();

  static const folderName = 'mira_media';

  /// Stands in for this device's folder inside a backup, so paths still work
  /// after restoring on another phone.
  static const portablePrefix = 'mira-media://';

  static final _managedPath = RegExp(
    r'''[^"']*[/\\]mira_media[/\\]([A-Za-z0-9_.-]+)''',
  );

  Directory? _dir;

  @visibleForTesting
  set debugDirectory(Directory? dir) => _dir = dir;

  Future<Directory> directory() async {
    final cached = _dir;
    if (cached != null) return cached;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/$folderName');
    await dir.create(recursive: true);
    return _dir = dir;
  }

  static bool isFilePath(String path) =>
      path.startsWith('/') || path.contains('\\') || path.contains(':/');

  static String _nameOf(String path) => path.split(RegExp(r'[/\\]')).last;

  /// Copies [path] into the app and returns the new location. Bundled assets,
  /// files already stored here and files that no longer exist come back as is.
  Future<String?> keep(String? path) async {
    if (path == null || path.isEmpty || !isFilePath(path)) return path;
    try {
      final dir = await directory();
      final managed = _managedPath.firstMatch(path);
      if (managed != null) {
        // The app's folder can move between installs (always on iOS).
        final here = '${dir.path}/${managed.group(1)}';
        return here != path && File(here).existsSync() ? here : path;
      }
      final source = File(path);
      if (!source.existsSync()) return path;
      final name = _nameOf(path);
      final dot = name.lastIndexOf('.');
      final rawExt = dot == -1 ? '' : name.substring(dot + 1).toLowerCase();
      final ext = RegExp(r'^[a-z0-9]{2,5}$').hasMatch(rawExt) ? rawExt : 'jpg';
      final target =
          '${dir.path}/img_${DateTime.now().microsecondsSinceEpoch}_${name.hashCode.toUnsigned(32)}.$ext';
      await source.copy(target);
      return target;
    } catch (e) {
      debugPrint('[MediaStore] Could not keep image: $e');
      return path;
    }
  }

  /// Names of the stored pictures mentioned anywhere in [text].
  static Set<String> namesIn(String text) => {
    for (final m in _managedPath.allMatches(text))
      m.group(1)!,
    for (final m in RegExp(
      '${RegExp.escape(portablePrefix)}([A-Za-z0-9_.-]+)',
    ).allMatches(text))
      m.group(1)!,
  };

  /// Replaces this device's folder with [portablePrefix].
  static String toPortable(String text) => text.replaceAllMapped(
        _managedPath,
        (m) => '$portablePrefix${m.group(1)}',
      );

  Future<String> fromPortable(String text) async {
    if (!text.contains(portablePrefix)) return text;
    final dir = (await directory()).path.replaceAll('\\', '/');
    return text.replaceAll(portablePrefix, '$dir/');
  }

  Future<File> fileFor(String name) async =>
      File('${(await directory()).path}/${_nameOf(name)}');
}
