import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mira/core/media/media_store.dart';
import 'package:mira/features/backup/backup_data_service.dart';
import 'package:mira/features/backup/drive_backup_service.dart';
import 'package:mira/features/vision/data/vision_model.dart';
import 'package:mira/features/vision/data/vision_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Just enough of Drive to store, list and return files.
class _FakeDrive {
  final files = <String, ({String name, List<int> bytes})>{};
  String? token = 'good';
  int status403 = 0;

  Future<http.Response> handle(http.Request r) async {
    if (status403 > 0) {
      status403--;
      return _json({
        'error': {
          'code': 403,
          'message': 'Request had insufficient authentication scopes.',
        },
      }, 403);
    }
    if (r.headers['Authorization'] != 'Bearer $token') {
      return _json({
        'error': {'code': 401, 'message': 'Invalid Credentials'},
      }, 401);
    }
    if (r.method == 'POST') {
      // multipart/related with a base64 media part
      final parts = r.body.split(RegExp(r'--[^\r\n]+\r\n'));
      final meta = parts.firstWhere((p) => p.contains('"name"'));
      final name = RegExp('"name":"([^"]+)"').firstMatch(meta)!.group(1)!;
      final media = parts.firstWhere((p) => p.contains('base64'));
      final encoded = media
          .substring(media.indexOf('\r\n\r\n'))
          .split('--')
          .first
          .replaceAll(RegExp(r'\s'), '');
      final id = 'f${files.length + 1}';
      files[id] = (name: name, bytes: base64.decode(encoded));
      return _json({'id': id});
    }
    if (r.url.queryParameters['alt'] == 'media') {
      return http.Response.bytes(files[r.url.pathSegments.last]!.bytes, 200,
          headers: {'content-type': 'application/octet-stream'});
    }
    expect(r.url.queryParameters['spaces'], 'appDataFolder');
    return _json({
      'files': [
        for (final f in files.entries.toList().reversed)
          {
            'id': f.key,
            'name': f.value.name,
            'modifiedTime': '2026-01-01T00:00:00.000Z',
          },
      ],
    });
  }

  http.Response _json(Object body, [int status = 200]) =>
      http.Response(jsonEncode(body), status,
          headers: {'content-type': 'application/json'});
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late Directory phone;

  setUp(() {
    root = Directory.systemTemp.createTempSync('mira');
    phone = Directory('${root.path}/a/mira_media')..createSync(recursive: true);
    MediaStore.instance.debugDirectory = phone;
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() {
    MediaStore.instance.debugDirectory = null;
    root.deleteSync(recursive: true);
  });

  File pickedFromGallery() =>
      File('${root.path}/picked.jpg')..writeAsBytesSync([1, 2, 3]);

  Vision vision(String? cover) => Vision(
        id: 'v1',
        title: 'Deniz "evi"\nyeni',
        colorValue: 0xff00ff00,
        coverImage: cover,
        linkedHabitIds: const [],
        createdAt: DateTime(2026),
      );

  test('a vision picture survives deletion of the original', () async {
    final picked = pickedFromGallery();
    await VisionRepository.instance.initialize();
    await VisionRepository.instance.add(vision(picked.path));
    picked.deleteSync();
    final stored = VisionRepository.instance.visions.single.coverImage!;
    expect(stored, isNot(picked.path));
    expect(File(stored).readAsBytesSync(), [1, 2, 3]);
  });

  test('bundled covers are left alone', () async {
    expect(await MediaStore.instance.keep('assets/images/a.png'),
        'assets/images/a.png');
  });

  test('backup and restore on another phone, pictures included', () async {
    final server = _FakeDrive();
    var dropped = 0;
    String token = 'stale';
    DriveBackupService service() => DriveBackupService(
          headers: () async => {'Authorization': 'Bearer $token'},
          dropToken: () async {
            dropped++;
            token = 'good';
          },
          askPermission: () async => true,
          client: () => MockClient(server.handle),
        );

    SharedPreferences.setMockInitialValues({
      'detailed_mood_entries_v1': ['{"a":1}', '{"b":2}'],
      'budget_2026_03': 120.5,
      'premium_status': true,
      'user_token_balance': 99,
    });
    await VisionRepository.instance.initialize();
    await VisionRepository.instance.add(vision(pickedFromGallery().path));

    await service().backUp();
    expect(dropped, 1, reason: 'an expired token is refreshed once');
    expect(server.files.values.map((f) => f.name.split('_')[1]),
        ['media', 'backup']);
    await service().backUp();
    expect(server.files.values.where((f) => f.name.startsWith('mira_media')),
        hasLength(1),
        reason: 'a picture is uploaded only once');

    // New phone: empty storage, another app folder.
    final other = Directory('${root.path}/b/mira_media')
      ..createSync(recursive: true);
    MediaStore.instance.debugDirectory = other;
    SharedPreferences.setMockInitialValues({});

    final backups = await service().list();
    expect(backups, hasLength(2));
    expect(await service().restore(backups.first.id), 0);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('detailed_mood_entries_v1'),
        ['{"a":1}', '{"b":2}']);
    expect(prefs.getDouble('budget_2026_03'), 120.5);
    expect(prefs.containsKey('premium_status'), isFalse);
    expect(prefs.containsKey('user_token_balance'), isFalse);
    final restored = VisionRepository.instance.visions.single;
    expect(restored.title, 'Deniz "evi"\nyeni');
    expect(restored.coverImage, contains('/b/mira_media/'));
    expect(File(restored.coverImage!).readAsBytesSync(), [1, 2, 3]);
  });

  test('a background backup reports a missing permission, never asks', () async {
    final server = _FakeDrive()..status403 = 1;
    final service = DriveBackupService(
      headers: () async => {'Authorization': 'Bearer good'},
      dropToken: () async {},
      askPermission: () async => fail('must not open a consent window'),
      client: () => MockClient(server.handle),
    );
    await expectLater(
      service.backUp(),
      throwsA(isA<BackupException>().having(
          (e) => e.reason, 'reason', BackupFailure.needsPermission)),
    );
  });

  test('a backup cannot grant premium', () async {
    await BackupDataService.instance.restoreBackupData(
        jsonEncode({'data': {'premium_status': true, 'auth_is_guest': false}}));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys().intersection({'premium_status', 'auth_is_guest'}),
        isEmpty);
  });
}
