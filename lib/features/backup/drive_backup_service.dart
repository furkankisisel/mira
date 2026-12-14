import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;

import '../../core/media/media_store.dart';
import '../profile/auth_repository.dart';
import 'backup_data_service.dart';

enum BackupFailure {
  signedOut,
  needsPermission,
  offline,
  storageFull,
  driveDisabled,
  notFound,
  unknown,
}

class BackupException implements Exception {
  const BackupException(this.reason, [this.detail]);
  final BackupFailure reason;
  final Object? detail;

  @override
  String toString() => 'BackupException(${reason.name}, $detail)';
}

class DriveBackup {
  const DriveBackup({required this.id, required this.createdAt, this.bytes});
  final String id;
  final DateTime createdAt;
  final int? bytes;
}

/// The one way Mira reads and writes backups, used by both the backup page and
/// the automatic backup.
///
/// Files live in the app's private folder on the user's own Drive. That is the
/// permission the user already gives at sign-in, so a background backup never
/// has to open a consent window.
class DriveBackupService {
  DriveBackupService({
    Future<Map<String, String>?> Function()? headers,
    Future<void> Function()? dropToken,
    Future<bool> Function()? askPermission,
    http.Client Function()? client,
  })  : _headers = headers ?? AuthRepository.instance.getAuthHeaders,
        _dropToken = dropToken ?? AuthRepository.instance.clearTokenCache,
        _askPermission =
            askPermission ?? AuthRepository.instance.requestDriveAppDataScope,
        _client = client ?? http.Client.new;

  static final DriveBackupService instance = DriveBackupService();

  final Future<Map<String, String>?> Function() _headers;
  final Future<void> Function() _dropToken;
  final Future<bool> Function() _askPermission;
  final http.Client Function() _client;

  static const _space = 'appDataFolder';
  static const _backupPrefix = 'mira_backup';
  static const _mediaPrefix = 'mira_media_';
  static const _keptBackups = 10;

  /// Uploads a new backup. With [interactive] the user may be asked for the
  /// Drive permission; without it a missing permission is reported instead.
  Future<void> backUp({bool interactive = false}) async {
    final json = await BackupDataService.instance.collectBackupData();
    await _withDrive(interactive, (api) async {
      // Pictures first, so a backup never mentions one that is not there.
      await _uploadMissingMedia(api, MediaStore.namesIn(json));
      final stamp = DateTime.now().toUtc().toIso8601String().split('.').first;
      await _create(
        api,
        '${_backupPrefix}_${stamp.replaceAll(':', '-')}.json',
        utf8.encode(json),
        'application/json',
      );
      await _removeOldBackups(api);
    });
  }

  Future<List<DriveBackup>> list({bool interactive = false}) => _withDrive(
        interactive,
        (api) async => [
          for (final f in await _find(api, _backupPrefix))
            if (f.id != null)
              DriveBackup(
                id: f.id!,
                createdAt: (f.modifiedTime ?? DateTime(1970)).toLocal(),
                bytes: int.tryParse(f.size ?? ''),
              ),
        ],
      );

  /// Restores the backup [id]. Returns how many pictures could not be brought
  /// back; everything else is either fully restored or this throws.
  Future<int> restore(String id) => _withDrive(true, (api) async {
        final json = utf8.decode(await _download(api, id));
        var missing = 0;
        final wanted = <String>[];
        for (final name in MediaStore.namesIn(json)) {
          if (!(await MediaStore.instance.fileFor(name)).existsSync()) {
            wanted.add(name);
          }
        }
        if (wanted.isNotEmpty) {
          final remote = {
            for (final f in await _find(api, _mediaPrefix)) f.name: f.id,
          };
          for (final name in wanted) {
            final fileId = remote['$_mediaPrefix$name'];
            if (fileId == null) {
              missing++;
              continue;
            }
            final file = await MediaStore.instance.fileFor(name);
            await file.writeAsBytes(await _download(api, fileId));
          }
        }
        await BackupDataService.instance.restoreBackupData(json);
        return missing;
      });

  Future<void> _uploadMissingMedia(
    drive.DriveApi api,
    Set<String> names,
  ) async {
    if (names.isEmpty) return;
    final uploaded = {for (final f in await _find(api, _mediaPrefix)) f.name};
    for (final name in names) {
      if (uploaded.contains('$_mediaPrefix$name')) continue;
      final file = await MediaStore.instance.fileFor(name);
      if (!file.existsSync()) continue;
      await _create(
        api,
        '$_mediaPrefix$name',
        await file.readAsBytes(),
        'application/octet-stream',
      );
    }
  }

  // ponytail: pictures of deleted visions stay on Drive because an older backup
  // may still need them. Prune them here if storage ever becomes a complaint.
  Future<void> _removeOldBackups(drive.DriveApi api) async {
    try {
      final backups = await _find(api, _backupPrefix);
      for (final old in backups.skip(_keptBackups)) {
        await api.files.delete(old.id!);
      }
    } catch (e) {
      // The new backup is already safe; tidying up can wait for the next run.
      debugPrint('[Backup] Could not remove old backups: $e');
    }
  }

  /// Files whose name starts with [prefix], newest first.
  Future<List<drive.File>> _find(drive.DriveApi api, String prefix) async {
    final files = <drive.File>[];
    String? page;
    do {
      final res = await api.files.list(
        q: "name contains '$prefix' and trashed = false",
        spaces: _space,
        $fields: 'nextPageToken,files(id,name,modifiedTime,size)',
        orderBy: 'modifiedTime desc',
        pageSize: 200,
        pageToken: page,
      );
      files.addAll(res.files ?? const []);
      page = res.nextPageToken;
    } while (page != null);
    return files.where((f) => f.name?.startsWith(prefix) ?? false).toList();
  }

  Future<void> _create(
    drive.DriveApi api,
    String name,
    List<int> bytes,
    String type,
  ) =>
      api.files.create(
        drive.File()
          ..name = name
          ..parents = [_space]
          ..mimeType = type,
        uploadMedia: drive.Media(Stream.value(bytes), bytes.length,
            contentType: type),
      );

  Future<List<int>> _download(drive.DriveApi api, String id) async {
    final media = await api.files.get(
      id,
      downloadOptions: drive.DownloadOptions.fullMedia,
    ) as drive.Media;
    final out = BytesBuilder(copy: false);
    await media.stream.forEach(out.add);
    return out.takeBytes();
  }

  Future<T> _withDrive<T>(
    bool interactive,
    Future<T> Function(drive.DriveApi api) run,
  ) async {
    try {
      return await _attempt(run);
    } on drive.DetailedApiRequestError catch (e) {
      final failure = _failureFor(e);
      final retry = switch (failure) {
        // An expired token is the everyday case after a day in the background.
        BackupFailure.signedOut => true,
        BackupFailure.needsPermission => interactive && await _askPermission(),
        _ => false,
      };
      if (!retry) throw BackupException(failure, e);
      await _dropToken();
      try {
        return await _attempt(run);
      } on drive.DetailedApiRequestError catch (e) {
        throw BackupException(_failureFor(e), e);
      }
    }
  }

  Future<T> _attempt<T>(Future<T> Function(drive.DriveApi api) run) async {
    http.Client? client;
    try {
      final headers = await _headers();
      if (headers == null) {
        throw const BackupException(BackupFailure.signedOut);
      }
      client = _SignedClient(_client(), headers);
      return await run(drive.DriveApi(client));
    } on SocketException catch (e) {
      throw BackupException(BackupFailure.offline, e);
    } on http.ClientException catch (e) {
      throw BackupException(BackupFailure.offline, e);
    } on TimeoutException catch (e) {
      throw BackupException(BackupFailure.offline, e);
    } finally {
      client?.close();
    }
  }

  static BackupFailure _failureFor(drive.DetailedApiRequestError e) {
    final reasons = {for (final d in e.errors) d.reason};
    final text = '${e.message} $reasons'.toLowerCase();
    if (e.status == 401) return BackupFailure.signedOut;
    if (e.status == 404) return BackupFailure.notFound;
    if (e.status == 403) {
      if (text.contains('accessnotconfigured') ||
          text.contains('service_disabled') ||
          text.contains('has not been used')) {
        return BackupFailure.driveDisabled;
      }
      if (text.contains('storagequota')) return BackupFailure.storageFull;
      if (text.contains('ratelimit')) return BackupFailure.unknown;
      return BackupFailure.needsPermission;
    }
    return BackupFailure.unknown;
  }
}

class _SignedClient extends http.BaseClient {
  _SignedClient(this._inner, this._headers);
  final http.Client _inner;
  final Map<String, String> _headers;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _inner.send(request).timeout(const Duration(minutes: 2));
  }

  @override
  void close() => _inner.close();
}
