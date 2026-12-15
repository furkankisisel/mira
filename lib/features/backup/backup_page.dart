import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mira/l10n/app_localizations.dart';

import '../../ui/premium_gate.dart';
import '../profile/auth_repository.dart';
import 'auto_backup_service.dart';
import 'drive_backup_service.dart';

class BackupPage extends StatefulWidget {
  const BackupPage({super.key});

  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  final _auto = AutoBackupService.instance;
  bool _loading = false;
  bool _restoring = false;
  List<DriveBackup> _backups = const [];
  BackupFailure? _failure;

  bool get _isTr => Localizations.localeOf(context).languageCode == 'tr';
  String _t(String tr, String en) => _isTr ? tr : en;

  @override
  void initState() {
    super.initState();
    _auto.addListener(_onAutoBackup);
    AuthRepository.instance.addListener(_onAuth);
    if (AuthRepository.instance.account != null) _refresh();
  }

  @override
  void dispose() {
    _auto.removeListener(_onAutoBackup);
    AuthRepository.instance.removeListener(_onAuth);
    super.dispose();
  }

  bool _wasRunning = false;
  void _onAutoBackup() {
    if (!mounted) return;
    final finished = _wasRunning && !_auto.isRunning;
    _wasRunning = _auto.isRunning;
    setState(() {});
    if (finished && _auto.lastFailure == null) _refresh();
  }

  void _onAuth() {
    if (mounted) setState(() {});
  }

  Future<void> _refresh() async {
    if (_loading) return;
    setState(() => _loading = true);
    BackupFailure? failure;
    List<DriveBackup>? backups;
    try {
      backups = await DriveBackupService.instance.list();
    } on BackupException catch (e) {
      failure = e.reason;
    } catch (_) {
      failure = BackupFailure.unknown;
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      _failure = failure;
      if (backups != null) _backups = backups;
    });
  }

  Future<bool> _ensureSignedIn() async {
    if (AuthRepository.instance.account != null) return true;
    final account = await AuthRepository.instance.signIn();
    if (account != null) return true;
    if (mounted) _say(_message(BackupFailure.signedOut));
    return false;
  }

  Future<void> _connect() async {
    if (await _ensureSignedIn()) await _refresh();
  }

  Future<void> _backUp() async {
    if (!await requirePremium(context, source: 'backup')) return;
    if (!await _ensureSignedIn()) return;
    try {
      await _auto.backUpNow();
      if (mounted) {
        setState(() => _failure = null);
        _say(_t('Yedeğin Drive\'a kaydedildi.', 'Backup saved to your Drive.'));
      }
    } on BackupException catch (e) {
      if (mounted) _say(_message(e.reason));
    } catch (_) {
      if (mounted) _say(_message(BackupFailure.unknown));
    }
  }

  Future<void> _toggleAuto(bool value) async {
    if (value && !await requirePremium(context, source: 'backup')) return;
    if (value && !await _ensureSignedIn()) return;
    await _auto.setEnabled(value);
  }

  Future<void> _restore(DriveBackup backup) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_t('Bu yedeğe dönülsün mü?', 'Restore this backup?')),
        content: Text(_t(
          '${_date(backup.createdAt)} tarihli yedek, bu telefondaki güncel verilerin yerine geçecek.',
          'The backup from ${_date(backup.createdAt)} will replace the current data on this phone.',
        )),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.restore),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _restoring = true);
    String message;
    try {
      final missing = await DriveBackupService.instance.restore(backup.id);
      message = missing == 0
          ? _t('Verilerin geri yüklendi.', 'Your data has been restored.')
          : _t(
              'Verilerin geri yüklendi, ancak $missing görsel yedekte bulunamadı.',
              'Your data has been restored, but $missing pictures were not in the backup.',
            );
    } on BackupException catch (e) {
      message = _message(e.reason);
    } catch (_) {
      message = l10n.restoreFailed;
    }
    if (!mounted) return;
    setState(() => _restoring = false);
    _say(message);
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );

  String _date(DateTime d) => DateFormat.yMMMd(
        Localizations.localeOf(context).toString(),
      ).add_Hm().format(d);

  String _message(BackupFailure reason) => switch (reason) {
        BackupFailure.signedOut => _t(
            'Yedek için Google hesabınla giriş yapman gerekiyor.',
            'Sign in with Google to use backups.',
          ),
        BackupFailure.needsPermission => _t(
            'Drive izni verilmedi. "Şimdi yedekle" ile izni tekrar verebilirsin.',
            'Drive access was not granted. Tap "Back up now" to allow it.',
          ),
        BackupFailure.offline => _t(
            'İnternet bağlantısı yok. Bağlanınca tekrar denenecek.',
            'No internet connection. It will be tried again once you are online.',
          ),
        BackupFailure.storageFull => _t(
            'Drive depolama alanın dolu.',
            'Your Drive storage is full.',
          ),
        BackupFailure.driveDisabled => _t(
            'Drive bağlantısı şu anda kullanılamıyor. Bu bizden kaynaklı bir sorun.',
            'The Drive connection is unavailable right now. This one is on us.',
          ),
        BackupFailure.notFound => _t(
            'Bu yedek artık Drive\'da değil.',
            'This backup is no longer on your Drive.',
          ),
        BackupFailure.unknown => _t(
            'Bir sorun oluştu. Lütfen biraz sonra tekrar dene.',
            'Something went wrong. Please try again in a moment.',
          ),
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final account = AuthRepository.instance.account;
    final running = _auto.isRunning;
    final busy = running || _restoring;
    final failure = _auto.lastFailure ?? _failure;
    final last = _auto.lastSuccess;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.backupRestore)),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            _Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    last == null
                        ? _t('Henüz yedek alınmadı', 'No backup yet')
                        : _t('Son yedek', 'Last backup'),
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    last == null
                        ? _t('Verilerin yalnızca bu telefonda',
                            'Your data is only on this phone')
                        : _date(last),
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  if (account != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      account.email,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                  if (failure != null && !busy) ...[
                    const SizedBox(height: 12),
                    Text(
                      _message(failure),
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: cs.error),
                    ),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: busy ? null : _backUp,
                      icon: busy
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.cloud_upload_outlined, size: 20),
                      label: Text(
                        running
                            ? _t('Yedekleniyor', 'Backing up')
                            : _restoring
                                ? _t('Geri yükleniyor', 'Restoring')
                                : l10n.backupNow,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _Panel(
              padding: EdgeInsets.zero,
              child: SwitchListTile(
                contentPadding: const EdgeInsets.fromLTRB(18, 6, 12, 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                value: _auto.enabled && account != null,
                onChanged: _toggleAuto,
                title: Text(
                  l10n.autoBackupTitle,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(_t(
                  'Uygulamayı kullandığın her gün, vizyon görsellerinle birlikte.',
                  'Every day you use the app, including your vision pictures.',
                )),
              ),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _t('Drive\'daki yedeklerin', 'Backups on your Drive'),
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                if (account != null)
                  IconButton(
                    onPressed: _loading || busy ? null : _refresh,
                    icon: const Icon(Icons.refresh_rounded, size: 22),
                    tooltip: l10n.refreshList,
                  ),
              ],
            ),
            const SizedBox(height: 6),
            if (account == null)
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton(
                  onPressed: _connect,
                  child: Text(
                      _t('Google hesabını bağla', 'Connect Google account')),
                ),
              )
            else if (_loading && _backups.isEmpty)
              const Padding(
                padding: EdgeInsets.all(28),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_backups.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  l10n.noBackups,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: cs.onSurfaceVariant),
                ),
              )
            else
              for (final b in _backups)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    _date(b.createdAt),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: b.bytes == null
                      ? null
                      : Text('${(b.bytes! / 1024).ceil()} KB'),
                  trailing: TextButton(
                    onPressed: busy ? null : () => _restore(b),
                    child: Text(l10n.restore),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.padding = const EdgeInsets.all(20)});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: cs.onSurface.withValues(alpha: 0.06)),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
