import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/language_manager.dart';
import '../../../l10n/app_localizations.dart';
import '../../habit/domain/habit_model.dart';
import '../../habit/domain/habit_repository.dart';
import '../../rhythm/domain/live_rhythm_model.dart';
import '../../rhythm/domain/live_rhythm_repository.dart';
import '../../../services/premium_manager.dart';
import '../../social/data/room_repository.dart';
import '../../social/presentation/room_detail_screen.dart';
import '../data/notification_settings_repository.dart';
import '../data/notification_sound.dart';
import '../../rhythm/presentation/rhythm_week_screen.dart';
import '../../dreams/dream_model.dart';
import '../../dreams/dream_repository.dart';
import '../../dreams/dreams_screen.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  NotificationSettingsRepository? _settingsRepo;
  AppLocalizations? _l10n;

  void updateLocalizations(AppLocalizations l10n) {
    _l10n = l10n;
  }

  static const String _timerChannelId = 'mira_timer_channel_v2';
  static const String _timerChannelName = 'Timer Notifications';
  static const String _timerChannelDescription =
      'Live timer notifications with controls';
  static const int _timerNotificationId = 9999;

  static const int _timerCompletedNotificationId = 9998;

  static const String _notificationIcon = 'ic_stat_mira';
  static const String _largeIcon = 'ic_notification_large_v2';
  static const Color _notificationColor = Color(0xFF2E7D32);

  Future<void> initialize() async {
    await _configureLocalTimeZone();

    const androidSettings =
        AndroidInitializationSettings('@drawable/ic_stat_mira');
    const iosSettings = DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // The other channels depend on the chosen sounds, see _syncChannels.
    const androidChannel = AndroidNotificationChannel(
      _timerChannelId,
      _timerChannelName,
      description: _timerChannelDescription,
      importance: Importance.high,
      playSound: false,
      enableVibration: false,
      showBadge: false,
    );

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(androidChannel);

    // Request notification permissions
    final notificationPermission =
        await androidPlugin?.requestNotificationsPermission();
    print('🔔 Notification permission: $notificationPermission');

    // Do not request exact alarm permission; we use inexact scheduling to avoid this requirement on Android 12+

    _initialized = true;
    print('✅ NotificationService initialized successfully');
  }

  Future<void> _configureLocalTimeZone() async {
    // Initialize timezone database and set the device's local timezone.
    tz.initializeTimeZones();
    try {
      final timeZone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZone.identifier));
      final localized = timeZone.localizedName;
      final displayName = localized != null
          ? '${localized.name} (${localized.locale})'
          : timeZone.identifier;
      print('🕒 Local timezone set to $displayName');
    } catch (e) {
      print(
        '⚠️ Failed to set local timezone from device. Using UTC fallback. Error: $e',
      );
      try {
        tz.setLocalLocation(tz.getLocation('UTC'));
      } catch (_) {}
    }
  }

  void _onNotificationTap(NotificationResponse response) {
    // Handle notification action taps
    print('🔔 Notification response received:');
    print('   actionId: ${response.actionId}');
    print('   payload: ${response.payload}');
    print('   notificationResponseType: ${response.notificationResponseType}');

    // Check action ID first (for button taps)
    if (response.actionId != null && response.actionId!.isNotEmpty) {
      print('   ✅ Calling action handler with: ${response.actionId}');
      _onTimerAction?.call(response.actionId!);
    } else {
      print('   ⚠️ No actionId found');
    }

    // Room navigation on tap
    final payload = response.payload;
    if (payload == 'rhythm_week') {
      navigatorKey.currentState?.push(
          MaterialPageRoute(builder: (_) => const RhythmWeekScreen()));
    }
    if (payload == 'dreams_compare') {
      final context = navigatorKey.currentContext;
      if (context != null) openDreams(context, space: DreamSpace.garden);
    }
    if (payload != null && payload.startsWith('room:')) {
      final roomId = payload.substring('room:'.length);
      _handleRoomNavigation(roomId);
    }
  }

  Future<void> _handleRoomNavigation(String roomId) async {
    final nav = navigatorKey.currentState;
    if (nav == null) return;
    try {
      final room = await RoomRepository.instance.getRoom(roomId);
      if (room != null && nav.mounted) {
        nav.push(
          MaterialPageRoute(
            builder: (_) => RoomDetailScreen(room: room),
          ),
        );
      }
    } catch (e) {
      print('⚠️ Failed to open room from notification: $e');
    }
  }

  // Callback for timer actions
  void Function(String action)? _onTimerAction;

  void setTimerActionHandler(void Function(String action)? handler) {
    _onTimerAction = handler;
  }

  // Cache for deduplication of timer notifications
  String? _lastTitle;
  String? _lastBody;
  bool? _lastIsRunning;
  int? _lastWhen;

  Future<void> showTimerNotification({
    required String title,
    required String body,
    required bool isRunning,
    int? when, // Timestamp for chronometer
    bool usesChronometer = false,
    bool chronometerCountDown = false,
  }) async {
    if (!_initialized) return;
    if (!_shouldShowTimerNotification()) return;

    // Optimization check (skip if identical update, mostly for pause/resume text changes)
    if (_lastTitle == title &&
        _lastBody == body &&
        _lastIsRunning == isRunning &&
        _lastWhen == when) {
      return;
    }

    _lastTitle = title;
    _lastBody = body;
    _lastIsRunning = isRunning;
    _lastWhen = when;

    final androidDetails = AndroidNotificationDetails(
      _timerChannelId,
      _timerChannelName,
      channelDescription: _timerChannelDescription,
      importance: Importance.max, // Max importance for best visibility
      priority: Priority.max, // Max priority
      icon: _notificationIcon,
      color: _notificationColor,

      ongoing: true,
      autoCancel: false,
      playSound: false,
      enableVibration: false,
      onlyAlertOnce: true,

      // Native Chronometer Settings
      usesChronometer: usesChronometer,
      chronometerCountDown: chronometerCountDown,
      when: when, // Milliseconds since epoch
      // The chronometer is the useful time indicator; a separate timestamp is noise.
      showWhen: true,
      subText: LanguageManager.isTr
          ? 'Mira  •  Odak sayacı'
          : 'Mira  •  Focus timer',
      // Use BigTextStyle for better text visibility instead of MediaStyle
      styleInformation: BigTextStyleInformation(
        body,
        contentTitle: title,
        htmlFormatBigText: false,
        htmlFormatContent: false,
        htmlFormatContentTitle: false,
        htmlFormatTitle: false,
        htmlFormatSummaryText: false,
      ),

      largeIcon: const DrawableResourceAndroidBitmap(_largeIcon),
      actions: <AndroidNotificationAction>[
        if (isRunning)
          AndroidNotificationAction(
            'pause',
            _l10n?.timerPause ?? (LanguageManager.isTr ? 'Duraklat' : 'Pause'),
            // Let Flutter receive the action reliably, including when the app
            // is backgrounded. The old background-only callback was dropped by
            // Android and left the timer visibly running.
            showsUserInterface: true,
            cancelNotification: false,
          )
        else
          AndroidNotificationAction(
            'resume',
            _l10n?.timerResume ??
                (LanguageManager.isTr ? 'Devam et' : 'Resume'),
            showsUserInterface: true,
            cancelNotification: false,
          ),
        AndroidNotificationAction(
          'stop',
          _l10n?.timerStop ?? (LanguageManager.isTr ? 'Bitir' : 'Finish'),
          showsUserInterface: true,
          cancelNotification: false,
        ),
      ],
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: false,
      presentSound: false,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _plugin.show(
        _timerNotificationId,
        title,
        body,
        details,
        payload: 'timer',
      );
    } catch (e) {
      debugPrint('⚠️ Error displaying timer notification: $e');
      try {
        final fallbackDetails = NotificationDetails(
          android: AndroidNotificationDetails(
            _timerChannelId,
            _timerChannelName,
            channelDescription: _timerChannelDescription,
            importance: Importance.max,
            priority: Priority.max,
            icon: _notificationIcon,
            color: _notificationColor,
            ongoing: true,
            autoCancel: false,
            playSound: false,
            enableVibration: false,
            showWhen: true,
            usesChronometer: usesChronometer,
            chronometerCountDown: chronometerCountDown,
            when: when,
            subText: LanguageManager.isTr
                ? 'Mira • Odak Sayacı'
                : 'Mira • Focus Timer',
          ),
          iOS: iosDetails,
        );
        await _plugin.show(
          _timerNotificationId,
          title,
          body,
          fallbackDetails,
          payload: 'timer',
        );
      } catch (e2) {
        debugPrint('❌ Fatal timer notification error: $e2');
      }
    }
  }

  /// High-priority alert notification when a countdown or pomodoro session finishes.
  Future<void> showTimerCompletedNotification({
    required String title,
    required String body,
  }) async {
    if (!_initialized) return;

    // Cancel ongoing timer chronometer notification
    await cancelTimerNotification();

    final androidDetails = AndroidNotificationDetails(
      _channelId(NotificationKind.timer),
      _channelName(NotificationKind.timer),
      channelDescription: _channelDescription(NotificationKind.timer),
      importance: Importance.max,
      priority: Priority.max,
      icon: _notificationIcon,
      color: _notificationColor,
      playSound: _shouldPlaySound(),
      sound: _androidSound(NotificationKind.timer),
      enableVibration: _shouldVibrate(),
      vibrationPattern: _shouldVibrate()
          ? Int64List.fromList([0, 500, 250, 500, 250, 500])
          : null,
      autoCancel: true,
      ongoing: false,
      largeIcon: const DrawableResourceAndroidBitmap(_largeIcon),
      subText: LanguageManager.isTr
          ? 'Mira • Sayaç tamamlandı'
          : 'Mira • Timer finished',
      styleInformation: BigTextStyleInformation(
        body,
        contentTitle: title,
      ),
    );

    final iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: _shouldPlaySound(),
      sound: _iosSound(NotificationKind.timer),
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _plugin.show(
        _timerCompletedNotificationId,
        title,
        body,
        details,
        payload: 'timer_completed',
      );
    } catch (e) {
      debugPrint('⚠️ Error displaying timer completed notification: $e');
      try {
        final fallbackDetails = NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId(NotificationKind.timer),
            _channelName(NotificationKind.timer),
            channelDescription: _channelDescription(NotificationKind.timer),
            importance: Importance.max,
            priority: Priority.max,
            icon: _notificationIcon,
            color: _notificationColor,
            playSound: _shouldPlaySound(),
            sound: _androidSound(NotificationKind.timer),
            enableVibration: _shouldVibrate(),
            autoCancel: true,
            ongoing: false,
            subText: LanguageManager.isTr
                ? 'Mira • Sayaç Tamamlandı'
                : 'Mira • Timer Finished',
          ),
          iOS: iosDetails,
        );
        await _plugin.show(
          _timerCompletedNotificationId,
          title,
          body,
          fallbackDetails,
          payload: 'timer_completed',
        );
      } catch (e2) {
        debugPrint('❌ Fatal timer completed notification error: $e2');
      }
    }
  }

  Future<void> cancelTimerNotification() async {
    if (!_initialized) return;
    _lastTitle = null;
    _lastBody = null;
    _lastIsRunning = null;
    _lastWhen = null;
    await _plugin.cancel(_timerNotificationId);
  }

  static String _channelName(NotificationKind kind) => switch (kind) {
        NotificationKind.habit => LanguageManager.isTr
            ? 'Alışkanlık hatırlatıcıları'
            : 'Habit reminders',
        NotificationKind.timer =>
          LanguageManager.isTr ? 'Süre bitti uyarısı' : 'Timer finished',
        NotificationKind.social => LanguageManager.isTr
            ? 'Oda ve Sosyal Bildirimler'
            : 'Room and Social Notifications',
      };

  static String _channelDescription(NotificationKind kind) => switch (kind) {
        NotificationKind.habit => LanguageManager.isTr
            ? 'Alışkanlıkların için günlük hatırlatmalar'
            : 'Daily reminders for your habits',
        NotificationKind.timer => LanguageManager.isTr
            ? 'Geri sayım veya pomodoro bitince gelen uyarı'
            : 'Alerts when a countdown or Pomodoro session ends',
        NotificationKind.social => LanguageManager.isTr
            ? 'Odalardaki notlar, dürtmeler ve sosyal etkileşim bildirimleri'
            : 'Notes, nudges and other activity in your rooms',
      };

  NotificationSettingsRepository get _settings =>
      _settingsRepo ?? NotificationSettingsRepository.instance;

  String _channelId(NotificationKind kind) => _settings.channelIdOf(kind);

  AndroidNotificationSound? _androidSound(NotificationKind kind) {
    final file = _settings.soundOf(kind).file;
    return file == null ? null : RawResourceAndroidNotificationSound(file);
  }

  String? _iosSound(NotificationKind kind) {
    final file = _settings.soundOf(kind).file;
    return file == null ? null : '$file.wav';
  }

  Future<void> _channelWork = Future.value();

  /// Keeps one channel per kind, with the chosen sound and vibration.
  Future<void> _syncChannels() => _channelWork = _channelWork.then((_) async {
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        if (android == null) return;
        try {
          final wanted = {
            for (final kind in NotificationKind.values) _channelId(kind),
          };
          for (final kind in NotificationKind.values) {
            await android.createNotificationChannel(AndroidNotificationChannel(
              _channelId(kind),
              _channelName(kind),
              description: _channelDescription(kind),
              importance: kind == NotificationKind.timer
                  ? Importance.max
                  : Importance.high,
              playSound: _shouldPlaySound(),
              sound: _androidSound(kind),
              enableVibration: _shouldVibrate(),
            ));
          }
          for (final old in await android.getNotificationChannels() ??
              const <AndroidNotificationChannel>[]) {
            final ours = NotificationKind.values.any((kind) =>
                old.id == kind.oldChannelId ||
                old.id.startsWith(kind.channelPrefix));
            if (ours && !wanted.contains(old.id)) {
              await android.deleteNotificationChannel(old.id);
            }
          }
        } catch (e) {
          debugPrint('⚠️ Could not update notification channels: $e');
        }
      });

  /// Called after the sounds change, so pushes can follow.
  VoidCallback? onSoundsChanged;

  Future<void> applySettings(NotificationSettingsRepository repo) async {
    if (!_initialized) return;
    _settingsRepo = repo;

    // Register callback for settings changes
    repo.setOnSettingsChangedCallback(() {
      print('⚙️ Notification settings changed, reapplying...');
      _onSettingsChanged();
    });

    print('✅ Notification settings applied');
    print('   Master enabled: ${repo.enabled}');
    print('   Habit reminders: ${repo.habitReminders}');
    print('   Social alerts: ${repo.socialAlerts}');
    print('   Sound: ${repo.sound}');
    print('   Vibration: ${repo.vibration}');

    _onSettingsChanged();
  }

  Future<void> _onSettingsChanged() async {
    await _syncChannels();
    onSoundsChanged?.call();
    if (_shouldShowHabitReminder()) {
      rescheduleAllHabitReminders();
    } else {
      cancelAllHabitReminders();
    }
  }

  /// Cancels all habit reminders and reschedules active ones according to latest settings.
  Future<void> rescheduleAllHabitReminders() async {
    if (!_initialized) return;
    try {
      await cancelAllHabitReminders();
      if (!_shouldShowHabitReminder()) return;

      final habits = HabitRepository.instance.habits;
      int count = 0;
      for (final h in habits) {
        if (h.reminderEnabled && h.reminderTime != null) {
          await scheduleHabitReminder(h);
          count++;
        }
      }
      print('🔄 Rescheduled $count habit reminders');
      await scheduleWindowReminders();
      await scheduleDreamReminder();
    } catch (e) {
      print('⚠️ Failed to reschedule habit reminders: $e');
    }
  }

  static const int _windowIdBase = 880100;

  static const _weekId = 880200;
  Timer? _windowDebounce;
  bool _watchingHabits = false;

  /// Follows the habits, so the window notes always name the right ones.
  void _watchHabits() {
    if (_watchingHabits) return;
    _watchingHabits = true;
    void later() {
      _windowDebounce?.cancel();
      _windowDebounce =
          Timer(const Duration(seconds: 2), scheduleWindowReminders);
    }

    HabitRepository.instance.addListener(later);
    PremiumManager.instance.premiumStatusStream.listen((_) => later());
  }

  /// The habits that wait for [window]: given to it, not over yet, and
  /// without a reminder of their own.
  static List<Habit> habitsForWindow(
      Iterable<Habit> habits, RhythmWindow window, DateTime today) {
    final day = DateTime(today.year, today.month, today.day);
    return [
      for (final h in habits)
        if (h.rhythmWindow == window &&
            !(h.reminderEnabled && h.reminderTime != null) &&
            !_ended(h, day))
          h,
    ];
  }

  static bool _ended(Habit h, DateTime day) {
    final end = DateTime.tryParse(h.endDate ?? '');
    return end != null && DateTime(end.year, end.month, end.day).isBefore(day);
  }

  /// The words of the note for [window].
  static (String, String) windowNote(
      RhythmWindow window, List<Habit> habits, bool tr) {
    final (emoji, nameTr, nameEn) = switch (window) {
      RhythmWindow.focus => ('🧠', 'Odak zamanın', 'Your focus time'),
      RhythmWindow.energy => ('⚡', 'Enerji zamanın', 'Your energy time'),
      RhythmWindow.light => ('🌤️', 'Hafif zamanın', 'Your light time'),
      RhythmWindow.reflection => (
          '🌙',
          'Dinginlik zamanın',
          'Your reflection time'
        ),
    };
    final names = [
      for (final h in habits.take(3))
        '${(h.emoji ?? '').isEmpty ? '' : '${h.emoji} '}${h.title}'
    ].join(', ');
    final more = habits.length > 3 ? habits.length - 3 : 0;
    final title = tr ? '$emoji $nameTr başladı' : '$emoji $nameEn has begun';
    final body = tr
        ? 'Şimdi tam sırası: $names${more > 0 ? ' ve $more tane daha' : ''}.'
        : 'Just the moment for $names${more > 0 ? ' and $more more' : ''}.';
    return (title, body);
  }

  /// One note a day as each time window begins, naming the habits that
  /// belong to it. Only for Premium, where the windows are kept.
  Future<void> scheduleWindowReminders() async {
    if (!_initialized) return;
    _watchHabits();
    for (final window in RhythmWindow.values) {
      await _plugin.cancel(_windowIdBase + window.index);
    }
    await _plugin.cancel(_weekId);
    if (!_shouldShowHabitReminder() ||
        !(_settingsRepo?.windowReminders ?? true) ||
        !PremiumManager.instance.isPremium) {
      return;
    }
    final now = tz.TZDateTime.now(tz.local);
    final tr = LanguageManager.isTr;
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId(NotificationKind.habit),
        _channelName(NotificationKind.habit),
        channelDescription: _channelDescription(NotificationKind.habit),
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        icon: _notificationIcon,
        color: _notificationColor,
        playSound: _shouldPlaySound(),
        sound: _androidSound(NotificationKind.habit),
        enableVibration: _shouldVibrate(),
        subText: tr ? 'Mira • Canlı Ritim' : 'Mira • Live Rhythm',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentSound: _shouldPlaySound(),
        sound: _iosSound(NotificationKind.habit),
      ),
    );
    for (final window in RhythmWindow.values) {
      final habits =
          habitsForWindow(HabitRepository.instance.habits, window, now);
      if (habits.isEmpty) continue;
      final range = LiveRhythmRepository.instance.rangeOf(window);
      var at = tz.TZDateTime(tz.local, now.year, now.month, now.day,
          range.startHour, range.startMinute);
      if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
      final (title, body) = windowNote(window, habits, tr);
      try {
        await _plugin.zonedSchedule(
          _windowIdBase + window.index,
          title,
          body,
          at,
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
          payload: 'window:${window.name}',
        );
      } catch (e) {
        debugPrint('⚠️ Could not schedule the ${window.name} note: $e');
      }
    }
    // Sunday evening: the week's rhythm is ready.
    var sunday = tz.TZDateTime(tz.local, now.year, now.month, now.day, 19);
    while (sunday.weekday != DateTime.sunday || !sunday.isAfter(now)) {
      sunday = sunday.add(const Duration(days: 1));
    }
    try {
      await _plugin.zonedSchedule(
        _weekId,
        tr ? '🌗 Haftanın ritmi hazır' : '🌗 Your week’s rhythm is ready',
        tr
            ? 'En verimli saatlerine ve ritminin nasıl kaydığına bir bak.'
            : 'See your best hours and how your rhythm moved.',
        sunday,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: 'rhythm_week',
      );
    } catch (e) {
      debugPrint('⚠️ Could not schedule the weekly rhythm note: $e');
    }
  }

  static const _dreamId = 880300;

  /// When the next end-of-span note comes: the last day of the month at
  /// seven in the evening, or on 28 December for the whole year.
  static (DateTime, bool) nextDreamNote(DateTime now) {
    for (var add = 0; add < 3; add++) {
      final month = DateTime(now.year, now.month + add);
      final year = month.month == 12;
      final day = year ? 28 : DateTime(month.year, month.month + 1, 0).day;
      final at = DateTime(month.year, month.month, day, 19);
      if (at.isAfter(now)) return (at, year);
    }
    return (DateTime(now.year, now.month + 1, 28, 19), false);
  }

  /// At the end of each month, and of the year, a note to put what came
  /// true next to the dream. Only once there is a dream in the sky.
  Future<void> scheduleDreamReminder() async {
    if (!_initialized) return;
    await _plugin.cancel(_dreamId);
    if (!_shouldShowNotification()) return;
    await DreamRepository.instance.load();
    if (DreamRepository.instance.of(DreamSpace.sky).isEmpty) return;
    final tr = LanguageManager.isTr;
    final (at, year) = nextDreamNote(DateTime.now());
    final sky = DreamNames.of(DreamSpace.sky, tr);
    final garden = DreamNames.of(DreamSpace.garden, tr);
    final title = year
        ? (tr ? '✨ ${at.year} bitiyor' : '✨ ${at.year} is ending')
        : (tr ? '🪁 Ay bitiyor' : '🪁 The month is ending');
    final body = year
        ? (tr
            ? 'Bu yıl gerçek olanları $garden’ye ek, $sky ile yan yana paylaş.'
            : 'Plant what came true this year in your $garden and share it next to your $sky.')
        : (tr
            ? 'Bu ay neler gerçek oldu? $garden’ye ek, hayalinle karşılaştır.'
            : 'What came true this month? Plant it in your $garden and compare.');
    try {
      await _plugin.zonedSchedule(
        _dreamId,
        title,
        body,
        tz.TZDateTime.from(at, tz.local),
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId(NotificationKind.habit),
            _channelName(NotificationKind.habit),
            channelDescription: _channelDescription(NotificationKind.habit),
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            icon: _notificationIcon,
            color: _notificationColor,
            playSound: _shouldPlaySound(),
            sound: _androidSound(NotificationKind.habit),
            enableVibration: _shouldVibrate(),
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentSound: _shouldPlaySound(),
            sound: _iosSound(NotificationKind.habit),
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'dreams_compare',
      );
    } catch (e) {
      debugPrint('⚠️ Could not schedule the dream note: $e');
    }
  }

  bool _shouldShowNotification() {
    return _settingsRepo?.enabled ?? true;
  }

  bool _shouldShowHabitReminder() {
    return (_settingsRepo?.enabled ?? true) &&
        (_settingsRepo?.habitReminders ?? true);
  }

  bool _shouldShowSocialAlert() {
    return (_settingsRepo?.enabled ?? true) &&
        (_settingsRepo?.socialAlerts ?? true);
  }

  bool _shouldShowTimerNotification() {
    return (_settingsRepo?.enabled ?? true) &&
        (_settingsRepo?.timerEnabled ?? true);
  }

  Future<bool> requestPermission() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final androidGranted =
        await androidPlugin?.requestNotificationsPermission() ?? false;
    final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    final iosGranted = await iosPlugin?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        false;
    return androidGranted || iosGranted;
  }

  Future<bool> areNotificationsEnabled() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await androidPlugin?.areNotificationsEnabled() ?? true;
  }

  bool _shouldPlaySound() {
    return _settings.sound;
  }

  bool _shouldVibrate() {
    return _settings.vibration;
  }

  // Habit Reminder Notifications
  Future<void> scheduleHabitReminder(Habit habit) async {
    if (!_initialized || !habit.reminderEnabled || habit.reminderTime == null) {
      print(
        '⚠️ Cannot schedule reminder: initialized=$_initialized, enabled=${habit.reminderEnabled}, time=${habit.reminderTime}',
      );
      return;
    }

    // Check if habit reminders are enabled in settings
    if (!_shouldShowHabitReminder()) {
      print('⚠️ Habit reminders disabled in settings, skipping schedule');
      return;
    }

    final time = habit.reminderTime!;
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    // If the time has already passed today, schedule for tomorrow in local TZ
    if (!scheduledDate.isAfter(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    print('📅 Scheduling reminder for ${habit.title}:');
    print('   Time: ${time.hour}:${time.minute}');
    print('   Scheduled for: $scheduledDate');
    print('   Scheduled for (UTC): ${scheduledDate.toUtc()}');
    print('   Current time: $now');
    print('   Current time (UTC): ${now.toUtc()}');
    print('   TZ Local Location: ${tz.local.name}');
    print('   Time until notification: ${scheduledDate.difference(now)}');

    // Use habit ID hash as notification ID to ensure uniqueness
    final notificationId = habit.id.hashCode.abs() % 2147483647;
    print('   Notification ID: $notificationId');

    // Apply sound and vibration settings
    final playSound = _shouldPlaySound();
    final vibrate = _shouldVibrate();
    print('   Sound: $playSound, Vibration: $vibrate');

    final androidDetails = AndroidNotificationDetails(
      _channelId(NotificationKind.habit),
      _channelName(NotificationKind.habit),
      channelDescription: _channelDescription(NotificationKind.habit),
      importance: Importance.high,
      priority: Priority.high,
      icon: _notificationIcon,
      color: _notificationColor,
      playSound: playSound,
      sound: _androidSound(NotificationKind.habit),
      enableVibration: vibrate,
      largeIcon: const DrawableResourceAndroidBitmap(_largeIcon),
      // Makes the notification understandable even in its collapsed state.
      subText: LanguageManager.isTr
          ? 'Mira • Alışkanlık hatırlatıcısı'
          : 'Mira • Habit reminder',
    );

    final iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: playSound,
      sound: _iosSound(NotificationKind.habit),
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final emoji = habit.emoji ?? '✅';
    final title = LanguageManager.isTr
        ? 'Alışkanlık zamanı: $emoji ${habit.title}'
        : 'Habit time: $emoji ${habit.title}';
    final body = _l10n?.habitReminderBody ??
        (LanguageManager.isTr
            ? 'Bugünkü alışkanlığını tamamlamak için küçük bir adım at. 🔥'
            : 'Take a small step to complete today\'s habit. 🔥');

    try {
      await _plugin.zonedSchedule(
        notificationId,
        title,
        body,
        scheduledDate,
        details,
        // Use inexact scheduling to avoid exact alarm permission on Android 12+
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        // Try daily repeat at this time
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'habit:${habit.id}',
      );
      print('✅ Reminder scheduled successfully!');
    } on PlatformException catch (e) {
      // Some OEMs/OS versions still enforce exact alarms for repeating schedules
      // Fall back to scheduling a one-off inexact alarm for the next occurrence
      if (e.code == 'exact_alarms_not_permitted') {
        print(
          '⚠️ exact_alarms_not_permitted; falling back to one-shot inexact schedule',
        );
        try {
          await _plugin.zonedSchedule(
            notificationId,
            title,
            body,
            scheduledDate,
            details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            // No repeat component -> one-shot
            payload: 'habit:${habit.id}',
          );
          print(
            '✅ One-shot reminder scheduled (fallback). Will not auto-repeat.',
          );
        } catch (e2) {
          print('❌ Fallback scheduling failed: $e2');
        }
      } else {
        print('❌ Error scheduling reminder: $e');
      }
    } catch (e) {
      print('❌ Error scheduling reminder: $e');
    }
  }

  Future<void> cancelHabitReminder(Habit habit) async {
    if (!_initialized) return;
    final notificationId = habit.id.hashCode.abs() % 2147483647;
    await _plugin.cancel(notificationId);
  }

  Future<void> cancelAllHabitReminders() async {
    if (!_initialized) return;
    // This will cancel all scheduled notifications
    await _plugin.cancelAll();
  }

  /// High-priority alert notification for room interactions (notes, nudges).
  Future<void> showSocialNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    String? subText,
  }) async {
    if (!_initialized) return;
    if (!_shouldShowSocialAlert()) return;

    final playSound = _shouldPlaySound();
    final vibrate = _shouldVibrate();

    final androidDetails = AndroidNotificationDetails(
      _channelId(NotificationKind.social),
      _channelName(NotificationKind.social),
      channelDescription: _channelDescription(NotificationKind.social),
      importance: Importance.max,
      priority: Priority.max,
      icon: _notificationIcon,
      color: _notificationColor,
      playSound: playSound,
      sound: _androidSound(NotificationKind.social),
      enableVibration: vibrate,
      subText: subText ??
          (LanguageManager.isTr ? 'Mira • Sosyal Oda' : 'Mira • Social Room'),
      largeIcon: const DrawableResourceAndroidBitmap(_largeIcon),
      styleInformation: BigTextStyleInformation(
        body,
        contentTitle: title,
      ),
    );

    final iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: playSound,
      sound: _iosSound(NotificationKind.social),
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _plugin.show(
        id,
        title,
        body,
        details,
        payload: payload,
      );
    } catch (e) {
      debugPrint('⚠️ Error showing social notification: $e');
      try {
        final fallbackDetails = NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId(NotificationKind.social),
            _channelName(NotificationKind.social),
            channelDescription: _channelDescription(NotificationKind.social),
            importance: Importance.max,
            priority: Priority.max,
            icon: _notificationIcon,
            color: _notificationColor,
            playSound: playSound,
            sound: _androidSound(NotificationKind.social),
            enableVibration: vibrate,
            subText: subText ??
                (LanguageManager.isTr
                    ? 'Mira • Sosyal Oda'
                    : 'Mira • Social Room'),
          ),
          iOS: iosDetails,
        );
        await _plugin.show(id, title, body, fallbackDetails, payload: payload);
      } catch (e2) {
        debugPrint('❌ Fatal social notification error: $e2');
      }
    }
  }
}
