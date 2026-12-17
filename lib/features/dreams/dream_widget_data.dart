import 'dart:convert';
import 'dart:io';

import 'dream_album.dart';
import 'dream_model.dart';

/// What the home screen widget of the sky and the garden shows: the boards
/// that have a finished picture, the sky's first, newest first in each.
abstract final class DreamWidgetData {
  /// The stored key; the widget reads it as `flutter.dream_widget`.
  static const key = 'dream_widget';

  /// At most this many boards, so the widget stays light.
  static const limit = 12;

  static List<Map<String, String>> boards(
    List<DreamBoard> sky,
    List<DreamBoard> garden,
    List<AlbumEntry> album, {
    bool Function(String path)? exists,
  }) {
    final there = exists ?? (p) => File(p).existsSync();
    final pictures = <String, AlbumEntry>{};
    for (final e in album) {
      if (e.kind != AlbumKind.board) continue;
      final known = pictures[e.source];
      if (known == null || e.createdAt.isAfter(known.createdAt)) {
        pictures[e.source] = e;
      }
    }
    return [
      for (final b in [...sky, ...garden])
        if (pictures[b.id] case final pic? when there(pic.path))
          {
            'id': b.id,
            'path': pic.path,
            'title': b.title,
            'space': b.space.name,
          },
    ].take(limit).toList();
  }

  static String encode(List<Map<String, String>> boards) => jsonEncode(boards);

  /// Where the picture picked for a widget is kept. Android tells its widgets
  /// apart; on iOS every widget of the sky and the garden shows the same.
  static String pickKey(int? widgetId) =>
      widgetId == null ? 'dream_widget_pick' : 'dream_widget_pick_$widgetId';

  /// The newest board alone, for iOS, whose widget can read only files the
  /// app copied into the shared folder.
  static const newestKey = 'dream_widget_newest';

  /// What a widget needs of a picked picture: [path] is where the widget can
  /// read it, kind and source let the app find it again once it changes.
  static Map<String, String> pick(AlbumEntry entry, String path) => {
        'path': path,
        'title': entry.title,
        'space': entry.space ?? '',
        'kind': entry.kind.name,
        'source': entry.source,
      };

  /// The album's current picture for a pick made earlier: a board saved
  /// again replaces its picture. Null once it is gone.
  static AlbumEntry? current(Object? pick, List<AlbumEntry> album) {
    if (pick is! Map) return null;
    AlbumEntry? found;
    for (final e in album) {
      if (e.kind.name != pick['kind'] || e.source != pick['source']) continue;
      if (found == null || e.createdAt.isAfter(found.createdAt)) found = e;
    }
    return found;
  }
}

/// The app was opened from a widget to pick what it shows.
class DreamWidgetPick {
  const DreamWidgetPick(this.widgetId);

  /// The Android widget the pick is for; null on iOS.
  final int? widgetId;
}
