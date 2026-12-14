import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:app_settings/app_settings.dart' as sys;
import 'package:flutter_timezone/flutter_timezone.dart';

import '../data/notification_settings_repository.dart';
import '../data/notification_sound.dart';
import '../../../design_system/theme/theme_variations.dart';
import '../../../l10n/app_localizations.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key, this.variant});

  final ThemeVariant? variant;

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool _permissionGranted = false;
  bool _initializing = true;
  String? _timezoneId;
  String? _timezoneLocalized;

  final _repo = NotificationSettingsRepository.instance;
  late bool _masterEnabled;
  late bool _habitReminders;
  late bool _socialAlerts;
  late bool _timerEnabled;
  late bool _sound;
  late bool _vibration;

  final _plugin = FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _load();
  }

  void _loadSettings() {
    _masterEnabled = _repo.enabled;
    _habitReminders = _repo.habitReminders;
    _socialAlerts = _repo.socialAlerts;
    _timerEnabled = _repo.timerEnabled;
    _sound = _repo.sound;
    _vibration = _repo.vibration;
  }

  Future<void> _load() async {
    try {
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      final id = tzInfo.identifier;
      final localized = tzInfo.localizedName;
      setState(() {
        _timezoneId = id;
        _timezoneLocalized = localized != null
            ? '${localized.name} (${localized.locale})'
            : null;
      });
    } catch (_) {
      setState(() => _timezoneId = 'unknown');
    }

    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final granted =
        await androidImpl?.requestNotificationsPermission() ?? false;

    setState(() {
      _permissionGranted = granted;
      _initializing = false;
    });
  }

  Future<void> _toggleMaster(bool value) async {
    await _repo.setEnabled(value);
    setState(() => _masterEnabled = value);
  }

  Future<void> _toggleHabitReminders(bool value) async {
    await _repo.setHabitReminders(value);
    setState(() => _habitReminders = value);
  }

  Future<void> _toggleSocialAlerts(bool value) async {
    await _repo.setSocialAlerts(value);
    setState(() => _socialAlerts = value);
  }

  Future<void> _toggleTimerEnabled(bool value) async {
    await _repo.setTimerEnabled(value);
    setState(() => _timerEnabled = value);
  }

  Future<void> _toggleSound(bool value) async {
    await _repo.setSound(value);
    setState(() => _sound = value);
  }

  Future<void> _pickSound(NotificationKind kind, String title) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => NotificationSoundSheet(
        title: title,
        selected: _repo.soundOf(kind),
        onSelected: (sound) => _repo.setSoundOf(kind, sound),
      ),
    );
    if (mounted) setState(() {});
  }

  List<Widget> _soundRows(bool isTr) => [
        for (final (kind, icon, title) in [
          (
            NotificationKind.habit,
            Icons.alarm,
            isTr ? 'Alışkanlık sesi' : 'Habit sound',
          ),
          (
            NotificationKind.timer,
            Icons.timer_outlined,
            isTr ? 'Süre bitti sesi' : 'Timer finished sound',
          ),
          (
            NotificationKind.social,
            Icons.groups_rounded,
            isTr ? 'Oda sesi' : 'Room sound',
          ),
        ]) ...[
          const Divider(height: 1),
          ListTile(
            enabled: _masterEnabled && _sound,
            leading: Icon(icon),
            title: Text(title),
            subtitle: Text(_repo.soundOf(kind).label(isTr)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _pickSound(kind, title),
          ),
        ],
      ];

  Future<void> _toggleVibration(bool value) async {
    await _repo.setVibration(value);
    setState(() => _vibration = value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    final content = Scaffold(
      appBar: AppBar(title: Text(l10n.notificationSettings)),
      body: _initializing
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Master Switch
                Card(
                  child: SwitchListTile(
                    secondary: Icon(
                      _masterEnabled
                          ? Icons.notifications_active
                          : Icons.notifications_off,
                      color: _masterEnabled ? theme.colorScheme.primary : null,
                    ),
                    title: Text(
                      l10n.enableNotifications,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(l10n.notificationsMasterSubtitle),
                    value: _masterEnabled,
                    onChanged: _toggleMaster,
                  ),
                ),

                const SizedBox(height: 24),

                // Notification Types
                Text(
                  l10n.notificationTypes,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        secondary: const Icon(Icons.alarm),
                        title: Text(l10n.habitReminders),
                        subtitle: Text(l10n.habitRemindersSubtitle),
                        value: _habitReminders && _masterEnabled,
                        onChanged: _masterEnabled
                            ? _toggleHabitReminders
                            : null,
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        secondary: const Icon(Icons.timer_outlined),
                        title: Text(Localizations.localeOf(context).languageCode == 'tr'
                            ? 'Zamanlayıcı ve Odaklanma'
                            : 'Timer and Focus'),
                        subtitle: Text(
                          Localizations.localeOf(context).languageCode == 'tr'
                              ? 'Süreölçer, geri sayım ve pomodoro canlı durum bildirimleri'
                              : 'Live stopwatch, countdown and Pomodoro notifications',
                        ),
                        value: _timerEnabled && _masterEnabled,
                        onChanged: _masterEnabled ? _toggleTimerEnabled : null,
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        secondary: const Icon(Icons.groups_rounded),
                        title: Text(Localizations.localeOf(context).languageCode == 'tr'
                            ? 'Sosyal Oda Etkileşimleri'
                            : 'Social Room Activity'),
                        subtitle: Text(
                          Localizations.localeOf(context).languageCode == 'tr'
                              ? 'Odalardaki notlar, dürtmeler ve üye ilerleme bildirimleri'
                              : 'Notes, nudges and member progress in your rooms',
                        ),
                        value: _socialAlerts && _masterEnabled,
                        onChanged: _masterEnabled ? _toggleSocialAlerts : null,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Notification Behavior
                Text(
                  l10n.notificationBehavior,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        secondary: Icon(
                          _sound ? Icons.volume_up : Icons.volume_off,
                        ),
                        title: Text(l10n.sound),
                        subtitle: Text(l10n.soundSubtitle),
                        value: _sound && _masterEnabled,
                        onChanged: _masterEnabled ? _toggleSound : null,
                      ),
                      ..._soundRows(
                          Localizations.localeOf(context).languageCode == 'tr'),
                      const Divider(height: 1),
                      SwitchListTile(
                        secondary: Icon(
                          _vibration ? Icons.vibration : Icons.phone_android,
                        ),
                        title: Text(l10n.vibration),
                        subtitle: Text(l10n.vibrationSubtitle),
                        value: _vibration && _masterEnabled,
                        onChanged: _masterEnabled ? _toggleVibration : null,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // System Info
                Text(
                  l10n.systemInfo,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.public),
                        title: Text(l10n.timezone),
                        subtitle: Text(
                          _timezoneLocalized ?? _timezoneId ?? '—',
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          _permissionGranted
                              ? Icons.check_circle
                              : Icons.error_outline,
                          color: _permissionGranted
                              ? theme.colorScheme.primary
                              : theme.colorScheme.error,
                        ),
                        title: Text(l10n.notificationPermission),
                        subtitle: Text(
                          _permissionGranted ? l10n.granted : l10n.notGranted,
                        ),
                        trailing: TextButton.icon(
                          onPressed: () {
                            // Open OS notification settings page for this app
                            sys.AppSettings.openAppSettings(
                              type: sys.AppSettingsType.notification,
                            );
                          },
                          icon: const Icon(Icons.open_in_new),
                          label: Text(l10n.open),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Important Notice
                Card(
                  color: theme.colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.warning_amber,
                              color: theme.colorScheme.error,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n.importantNotice,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: theme.colorScheme.error,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.notificationTroubleshooting,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => sys.AppSettings.openAppSettings(
                                type: sys.AppSettingsType.notification,
                              ),
                              icon: const Icon(Icons.notifications_active),
                              label: Text(l10n.openNotificationSettings),
                            ),
                            OutlinedButton.icon(
                              onPressed: () =>
                                  sys.AppSettings.openAppSettings(),
                              icon: const Icon(Icons.settings),
                              label: Text(l10n.openSystemSettings),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => sys.AppSettings.openAppSettings(
                                type: sys.AppSettingsType.batteryOptimization,
                              ),
                              icon: const Icon(Icons.battery_saver),
                              label: Text(l10n.openBatteryOptimization),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );

    // If world variant is requested, mirror ProfileScreen's behavior and
    // apply the golden/world variation theme for a consistent look.

    return content;
  }
}

/// Lists the sounds; tapping one plays it and selects it.
class NotificationSoundSheet extends StatefulWidget {
  const NotificationSoundSheet({
    super.key,
    required this.title,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final NotificationSound selected;
  final ValueChanged<NotificationSound> onSelected;

  @override
  State<NotificationSoundSheet> createState() => _NotificationSoundSheetState();
}

class _NotificationSoundSheetState extends State<NotificationSoundSheet> {
  static const _preview = MethodChannel('com.koralabs.mira/sound_preview');

  late NotificationSound _selected = widget.selected;

  Future<void> _invoke(String method, [String? file]) async {
    try {
      await _preview.invokeMethod<void>(method, file);
    } catch (_) {
      // The choice still counts when it cannot be played.
    }
  }

  void _pick(NotificationSound sound) {
    setState(() => _selected = sound);
    _invoke('play', sound.file);
    widget.onSelected(sound);
  }

  @override
  void dispose() {
    _invoke('stop');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                widget.title,
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            for (final sound in NotificationSound.values)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                selected: sound == _selected,
                title: Text(sound.label(isTr)),
                trailing: sound == _selected
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => _pick(sound),
              ),
          ],
        ),
      ),
    );
  }
}
