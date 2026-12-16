import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:app_settings/app_settings.dart' as sys;
import 'package:flutter_timezone/flutter_timezone.dart';

import '../data/notification_settings_repository.dart';
import '../data/notification_sound.dart';
import 'dart:math' as math;

import '../../../design_system/nature/biome.dart';
import '../../../design_system/nature/nature.dart';
import '../../../design_system/nature/nature_form.dart';
import '../../../design_system/nature/nature_page.dart';
import '../../../design_system/nature/nature_sheet.dart';
import '../../../design_system/theme/theme_variations.dart';
import '../../rhythm/presentation/widgets/sky_painter.dart';
import '../../../services/premium_manager.dart';
import '../../../ui/premium_gate.dart';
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
  late bool _windows;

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
    _windows = _repo.windowReminders && PremiumManager.instance.isPremium;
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

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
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
      backgroundColor: NaturePalette(context).background,
      isScrollControlled: true,
      builder: (_) => NotificationSoundSheet(
        title: title,
        selected: _repo.soundOf(kind),
        onSelected: (sound) => _repo.setSoundOf(kind, sound),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _toggleVibration(bool value) async {
    await _repo.setVibration(value);
    setState(() => _vibration = value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = NaturePalette(context);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final on = _masterEnabled;
    final tone = _ChimeScene.tone(context);
    return Scaffold(
      backgroundColor: p.background,
      body: ScenePage(
        sky: tone.top,
        darkSky: tone.isDark,
        sceneHeight: 300,
        children: [
          _ChimeScene(
            ringing: on,
            title: l10n.notificationSettings,
            detail: on
                ? (isTr
                    ? 'Mira seni yalnızca gerektiğinde, nazikçe dürter.'
                    : 'Mira nudges you gently, only when it matters.')
                : (isTr
                    ? 'Şu an sessiz. Hiçbir bildirim gelmez.'
                    : 'Quiet for now. No notifications come.'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!_initializing && !_permissionGranted) ...[
                  const SizedBox(height: 12),
                  _PermissionNote(
                    onOpen: () => sys.AppSettings.openAppSettings(
                        type: sys.AppSettingsType.notification),
                  ),
                ],
                const SizedBox(height: 12),
                _SwitchRow(
                  title: l10n.enableNotifications,
                  detail: l10n.notificationsMasterSubtitle,
                  value: on,
                  onChanged: _toggleMaster,
                  large: true,
                ),
                FormSection(
                  title: l10n.notificationTypes,
                  child: Column(
                    children: [
                      _SwitchRow(
                        title: l10n.habitReminders,
                        detail: l10n.habitRemindersSubtitle,
                        value: _habitReminders && on,
                        onChanged: on ? _toggleHabitReminders : null,
                      ),
                      _SwitchRow(
                        title: isTr
                            ? 'Zaman dilimi başlarken'
                            : 'When a time window begins',
                        detail: PremiumManager.instance.isPremium
                            ? (isTr
                                ? 'Odak, enerji, hafif ve dinginlik zamanın başlayınca o dilimdeki alışkanlıkları hatırlatır'
                                : 'When your focus, energy, light or reflection time begins, names the habits that belong to it')
                            : (isTr
                                ? 'Premium ile: dilimin başlayınca o dilimin alışkanlıklarını hatırlatır'
                                : 'With Premium: names the habits of each time window as it begins'),
                        value: _windows && _habitReminders && on,
                        onChanged: on && _habitReminders
                            ? (v) async {
                                if (v &&
                                    !await requirePremium(context,
                                        source: 'rhythm')) {
                                  return;
                                }
                                await _repo.setWindowReminders(v);
                                setState(() => _windows = v);
                              }
                            : null,
                      ),
                      _SwitchRow(
                        title: isTr ? 'Zamanlayıcı ve odak' : 'Timer and focus',
                        detail: isTr
                            ? 'Süreölçer, geri sayım ve pomodoro canlı bildirimleri'
                            : 'Live stopwatch, countdown and Pomodoro notifications',
                        value: _timerEnabled && on,
                        onChanged: on ? _toggleTimerEnabled : null,
                      ),
                      _SwitchRow(
                        title: isTr ? 'Odalar' : 'Rooms',
                        detail: isTr
                            ? 'Odalardaki notlar, dürtmeler ve üyelerin ilerlemesi'
                            : 'Notes, nudges and member progress in your rooms',
                        value: _socialAlerts && on,
                        onChanged: on ? _toggleSocialAlerts : null,
                      ),
                    ],
                  ),
                ),
                FormSection(
                  title: l10n.notificationBehavior,
                  child: Column(
                    children: [
                      _SwitchRow(
                        title: l10n.sound,
                        detail: l10n.soundSubtitle,
                        value: _sound && on,
                        onChanged: on ? _toggleSound : null,
                      ),
                      if (_sound && on)
                        FactList(facts: [
                          for (final (kind, title) in [
                            (
                              NotificationKind.habit,
                              isTr ? 'Alışkanlık sesi' : 'Habit sound'
                            ),
                            (
                              NotificationKind.timer,
                              isTr ? 'Süre bitti sesi' : 'Timer finished sound'
                            ),
                            (
                              NotificationKind.social,
                              isTr ? 'Oda sesi' : 'Room sound'
                            ),
                          ])
                            (
                              title,
                              _repo.soundOf(kind).label(isTr),
                              () => _pickSound(kind, title),
                            ),
                        ]),
                      const SizedBox(height: 8),
                      _SwitchRow(
                        title: l10n.vibration,
                        detail: l10n.vibrationSubtitle,
                        value: _vibration && on,
                        onChanged: on ? _toggleVibration : null,
                      ),
                    ],
                  ),
                ),
                FormSection(
                  title: isTr ? 'Bildirim gelmiyor mu?' : 'Not getting them?',
                  detail: l10n.notificationTroubleshooting,
                  child: FactList(facts: [
                    (
                      l10n.notificationPermission,
                      _initializing
                          ? '…'
                          : _permissionGranted
                              ? l10n.granted
                              : l10n.notGranted,
                      () => sys.AppSettings.openAppSettings(
                          type: sys.AppSettingsType.notification),
                    ),
                    (
                      l10n.openBatteryOptimization,
                      isTr ? 'Mira kısıtlanmasın' : 'Keep Mira unrestricted',
                      () => sys.AppSettings.openAppSettings(
                          type: sys.AppSettingsType.batteryOptimization),
                    ),
                    (
                      l10n.timezone,
                      _timezoneLocalized ?? _timezoneId ?? '—',
                      null,
                    ),
                  ]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.detail,
    required this.value,
    required this.onChanged,
    this.large = false,
  });
  final String title;
  final String detail;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final off = onChanged == null;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: off ? null : () => onChanged!(!value),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: large ? 14 : 10),
        child: Row(
          children: [
            Expanded(
              child: Opacity(
                opacity: off ? .5 : 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style:
                            large ? FormText.heading(p) : FormText.option(p)),
                    const SizedBox(height: 2),
                    Text(detail, style: FormText.detail(p)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            NatureSwitch(value: value, label: title, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

class _PermissionNote extends StatelessWidget {
  const _PermissionNote({required this.onOpen});
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
      decoration: BoxDecoration(
        color: p.clay.withValues(alpha: .16),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              isTr
                  ? 'Telefonun Mira’nın bildirim göndermesine izin vermiyor.'
                  : 'Your phone does not let Mira send notifications.',
              style: FormText.option(p),
            ),
          ),
          TextButton(
            onPressed: onOpen,
            child: Text(isTr ? 'İzin ver' : 'Allow'),
          ),
        ],
      ),
    );
  }
}

/// Wind chimes on a branch, ringing softly while notifications are on and
/// still when they are off.
class _ChimeScene extends StatelessWidget {
  const _ChimeScene({
    required this.ringing,
    required this.title,
    required this.detail,
  });
  final bool ringing;
  final String title;
  final String detail;

  static SkyTone tone(BuildContext context) =>
      Biome.at(context).tone(NaturePalette(context).dark ? 19.4 : 16.5);

  @override
  Widget build(BuildContext context) {
    final sky = tone(context);
    return ClipPath(
      clipper: const ShoreClipper(),
      child: SizedBox(
        height: MediaQuery.paddingOf(context).top + 320,
        child: NatureClock(
          running: ringing,
          period: const Duration(seconds: 6),
          builder: (context, time) => CustomPaint(
            painter: _ChimePainter(
              tone: sky,
              place: Biome.at(context),
              time: time,
              ringing: ringing,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SceneBar(ink: sky.ink, title: const SizedBox.shrink()),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 150, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                              fontSize: 30,
                              height: 1.1,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -.8,
                              color: sky.ink)),
                      const SizedBox(height: 8),
                      Text(detail,
                          style: TextStyle(
                              fontSize: 15,
                              height: 1.35,
                              color: sky.ink.withValues(alpha: .8))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChimePainter extends CustomPainter {
  _ChimePainter({
    required this.tone,
    required this.place,
    required this.time,
    required this.ringing,
  }) : super(repaint: time);
  final SkyTone tone;
  final Biome place;
  final Animation<double> time;
  final bool ringing;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tone.top, tone.bottom],
        ).createShader(rect),
    );
    final far = Path()..moveTo(0, h);
    for (var x = 0.0; x <= w; x += 6) {
      far.lineTo(x, place.farLine(x / w, h * .82, h * .04, .7));
    }
    far
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(far, Paint()..color = tone.hillBack);

    // The branch from the right edge.
    final wood = Color.lerp(tone.hillFront, const Color(0xFF3A2A1E), .6)!;
    final top = h * .2;
    canvas.drawLine(
        Offset(w * .62, top + 6),
        Offset(w + 4, top - 8),
        Paint()
          ..color = wood
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round);
    final t = time.value * 2 * math.pi;
    final hang = Offset(w * .8, top);
    final swing = ringing ? math.sin(t) * .09 : 0.0;
    canvas.save();
    canvas.translate(hang.dx, hang.dy);
    canvas.rotate(swing);
    final string = Paint()
      ..color = tone.ink.withValues(alpha: .45)
      ..strokeWidth = 1;
    canvas.drawLine(Offset.zero, const Offset(0, 26), string);
    // The little roof the tubes hang from.
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: const Offset(0, 28), width: 56, height: 6),
            const Radius.circular(3)),
        Paint()..color = wood);
    final metal = Color.lerp(tone.ink, const Color(0xFFE8C77A), .5)!;
    const tubes = [(-22.0, 58.0), (-8.0, 80.0), (7.0, 70.0), (21.0, 50.0)];
    for (final (i, (x, len)) in tubes.indexed) {
      final own = ringing ? math.sin(t * 1.3 + i) * .06 : 0.0;
      canvas.save();
      canvas.translate(x, 31);
      canvas.rotate(own);
      canvas.drawLine(Offset.zero, const Offset(0, 10), string);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(-3, 10, 6, len), const Radius.circular(3)),
          Paint()..color = metal);
      canvas.restore();
    }
    canvas.drawLine(const Offset(0, 31), const Offset(0, 112), string);
    canvas.drawCircle(const Offset(0, 116), 5, Paint()..color = wood);
    canvas.restore();

    // Soft rings of sound while it rings.
    if (ringing) {
      for (var k = 0; k < 2; k++) {
        final r = (time.value + k / 2) % 1;
        canvas.drawCircle(
            hang + const Offset(0, 80),
            30 + r * 70,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.2
              ..color = tone.ink.withValues(alpha: (1 - r) * .25));
      }
    }
    final near = Path()..moveTo(0, h);
    for (var x = 0.0; x <= w; x += 6) {
      near.lineTo(x, h * .92 + math.sin(x / w * 2.6 + 1) * h * .02);
    }
    near
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(near, Paint()..color = tone.hillFront);
  }

  @override
  bool shouldRepaint(_ChimePainter old) =>
      old.tone != tone || old.ringing != ringing;
}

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
    final p = NaturePalette(context);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: FormText.heading(p)),
            const SizedBox(height: 4),
            Text(
                isTr
                    ? 'Dokununca bir kez çalar.'
                    : 'Each one plays once when you tap it.',
                style: FormText.detail(p)),
            const SizedBox(height: 12),
            for (final sound in NotificationSound.values)
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _pick(sound),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 54),
                  child: Row(
                    children: [
                      Expanded(
                          child: Text(sound.label(isTr),
                              style: FormText.option(p))),
                      ChoiceRing(selected: sound == _selected, color: p.accent),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
