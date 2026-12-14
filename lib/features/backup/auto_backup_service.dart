import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/premium_manager.dart';
import '../profile/auth_repository.dart';
import 'backup_data_service.dart';
import 'drive_backup_service.dart';

/// Backs up to the user's Drive once a day while the app is in use.
///
/// It checks again whenever the app is opened, brought back to the front or
/// the user signs in, so one failed attempt is never the end of it.
class AutoBackupService extends ChangeNotifier with WidgetsBindingObserver {
  AutoBackupService._();
  static final AutoBackupService instance = AutoBackupService._();

  static const _prefEnabled = 'auto_backup_enabled';
  static const _prefLastSuccess = 'last_auto_backup_time';
  static const _interval = Duration(hours: 24);
  static const _retryAfter = Duration(minutes: 15);

  bool _started = false;
  Future<void>? _running;
  bool get isRunning => _running != null;

  DateTime? _lastAttempt;

  bool _enabled = true;
  bool get enabled => _enabled;

  DateTime? _lastSuccess;
  DateTime? get lastSuccess => _lastSuccess;

  BackupFailure? _lastFailure;
  BackupFailure? get lastFailure => _lastFailure;

  Future<void> initialize() async {
    await _load();
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    AuthRepository.instance.addListener(_check);
    PremiumManager.instance.premiumStatusStream.listen((_) => _check());
    _check();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _enabled = prefs.getBool(_prefEnabled) ?? true;
    _lastSuccess = DateTime.tryParse(prefs.getString(_prefLastSuccess) ?? '');
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  void _check() => unawaited(runIfDue());

  Future<void> runIfDue() async {
    if (isRunning || !_enabled) return;
    if (!PremiumManager.instance.isPremium) return;
    if (AuthRepository.instance.account == null) return;
    final now = DateTime.now();
    final last = _lastSuccess;
    if (last != null && now.difference(last).abs() < _interval) return;
    final tried = _lastAttempt;
    if (tried != null && now.difference(tried) < _retryAfter) return;
    if (!await BackupDataService.instance.hasUserContent()) return;
    if (isRunning) return;
    try {
      await _run(interactive: false);
    } catch (_) {
      // Shown on the backup page through [lastFailure]; tried again later.
    }
  }

  /// The "back up now" button. Throws a [BackupException] when it fails.
  Future<void> backUpNow() async {
    try {
      await _running;
    } catch (_) {
      // That was the automatic attempt; this one may ask for permission.
    }
    await _run(interactive: true);
  }

  Future<void> _run({required bool interactive}) {
    final run = _backUp(interactive);
    _running = run;
    notifyListeners();
    return run.whenComplete(() {
      _running = null;
      notifyListeners();
    });
  }

  Future<void> _backUp(bool interactive) async {
    _lastAttempt = DateTime.now();
    try {
      await DriveBackupService.instance.backUp(interactive: interactive);
      _lastSuccess = DateTime.now();
      _lastFailure = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefLastSuccess, _lastSuccess!.toIso8601String());
    } catch (e) {
      debugPrint('[AutoBackup] $e');
      _lastFailure = e is BackupException ? e.reason : BackupFailure.unknown;
      rethrow;
    }
  }

  Future<void> setEnabled(bool value) async {
    _enabled = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefEnabled, value);
    if (value) {
      _lastAttempt = null;
      await runIfDue();
    }
  }
}
