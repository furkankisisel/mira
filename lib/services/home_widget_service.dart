import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../core/language_manager.dart';
import '../features/dreams/dream_album.dart';
import '../features/dreams/dream_model.dart';
import '../features/dreams/dream_repository.dart';
import '../features/dreams/dream_widget_data.dart';
import '../features/dreams/dreams_screen.dart';
import '../features/habit/domain/habit_model.dart';
import '../features/notifications/services/notification_service.dart';
import '../features/habit/domain/habit_repository.dart';
import '../features/mood/presentation/mood_tone.dart';
import '../features/mood/data/detailed_mood_repository.dart';
import '../features/mood/data/mood_models.dart';
import '../features/finance/data/transaction_model.dart';
import '../features/finance/data/transaction_repository.dart';
import '../features/rhythm/domain/live_rhythm_model.dart';
import '../features/rhythm/domain/live_rhythm_repository.dart';
import '../features/profile/profile_repository.dart';
import '../features/social/data/room_service.dart';
import '../features/social/domain/room_member_model.dart';
import '../features/social/presentation/widgets/room_today.dart';
import '../design_system/theme/theme_variations.dart';
import 'habit_widget_data.dart';
import 'room_race_data.dart';

/// Service for managing home screen widgets data
/// Communicates with native iOS (WidgetKit) and Android (Glance) widgets
class HomeWidgetService {
  HomeWidgetService._();
  static final HomeWidgetService instance = HomeWidgetService._();

  // App Group identifier for iOS, the same as in PendingTicks.swift and the
  // entitlements of both targets
  static const String _iOSAppGroupId = 'group.com.koralabs.mira.widgets';

  /// Reads what was ticked on the widgets (PendingTicks in Kotlin and Swift).
  static const _channel = MethodChannel('com.koralabs.mira/home_widgets');

  // Where the app keeps the chosen theme (main.dart)
  static const String _themeModeKey = 'pref_theme_mode_v1';
  static const String _themeVariantKey = 'pref_theme_variant_v1';

  // ============ WIDGET DATA KEYS ============

  // Theme data keys
  static const String keyThemeIsDark = 'theme_is_dark';
  static const String keyThemePrimaryColor = 'theme_primary_color';
  static const String keyThemeLightBg = 'theme_light_bg';
  static const String keyThemeLightSurface = 'theme_light_surface';
  static const String keyThemeDarkBg = 'theme_dark_bg';
  static const String keyThemeDarkSurface = 'theme_dark_surface';

  // Live Rhythm widget keys
  static const String keyRhythmWindow = 'rhythm_window';
  static const String keyRhythmEmoji = 'rhythm_emoji';
  static const String keyRhythmWindowName = 'rhythm_window_name';
  static const String keyRhythmNextTransition = 'rhythm_next_transition';
  static const String keyRhythmSchedule = 'widget_rhythm_schedule';
  static const String keyFocusHabitName = 'focus_habit_name';
  static const String keyFocusHabitEmoji = 'focus_habit_emoji';
  static const String keyFocusHabitProgress = 'focus_habit_progress';
  static const String keyFocusHabitTarget = 'focus_habit_target';
  static const String keyFocusHabitAiMessage = 'focus_habit_ai_message';

  // Finance widget keys
  static const String keyFinanceIncome = 'finance_income';
  static const String keyFinanceExpense = 'finance_expense';
  static const String keyFinanceBalance = 'finance_balance';
  static const String keyFinanceCurrency = 'finance_currency';
  static const String keyFinanceDate = 'finance_date';

  // Mood widget keys
  static const String keyMoodValue = 'mood_value';
  static const String keyMoodEmoji = 'mood_emoji';
  static const String keyMoodLabel = 'mood_label';
  static const String keyMoodNote = 'mood_note';
  static const String keyMoodHasEntry = 'mood_has_entry';
  static const String keyMoodDate = 'mood_date';

  /// The colour the day's mood was picked in, as #RRGGBB: the widget winds
  /// its ball of yarn from it.
  static const String keyMoodColor = 'mood_color';

  // 'tr' or 'en'. Android reads the app's own setting, iOS cannot.
  static const String keyWidgetLanguage = 'widget_language';

  // Habits with their state, read by the habit widgets
  static const String keyWidgetHabits = 'widget_habits';
  static const String keyWidgetRoomHabits = 'widget_room_habits';
  static const String keyWidgetRace = 'widget_race';

  // Streak widget keys
  static const String keyHabitStreaks = 'habit_streaks'; // JSON array
  static const String keySingleHabitId = 'single_habit_id';
  static const String keySingleHabitName = 'single_habit_name';
  static const String keySingleHabitEmoji = 'single_habit_emoji';
  static const String keySingleHabitStreak = 'single_habit_streak';

  // ============ INITIALIZATION ============

  /// Initialize the home widget service
  Future<void> initialize() async {
    try {
      // Set up iOS App Group
      await HomeWidget.setAppGroupId(_iOSAppGroupId);

      // Register for widget click callbacks
      HomeWidget.widgetClicked.listen(_onWidgetClicked);
      unawaited(HomeWidget.initiallyLaunchedFromHomeWidget()
          .then(_onWidgetClicked, onError: (_) {}));

      debugPrint('[HomeWidget] Service initialized');
      // Ticks first: they belong in the data the widgets are filled with
      await applyPendingTicks();
      // Force update all widgets to ensure data is populated
      await updateAllWidgets();

      DetailedMoodRepository.changes.addListener(updateMoodWidget);
      _lifecycle ??= AppLifecycleListener(onResume: _onResume);
      RoomService.instance.addListener(_onRoomsChanged);
      DreamRepository.instance.addListener(_onDreamsChanged);
      DreamAlbum.instance.addListener(_onDreamsChanged);
    } catch (e) {
      debugPrint('[HomeWidget] Error initializing: $e');
    }
  }

  AppLifecycleListener? _lifecycle;
  Timer? _roomsTimer;

  Future<void> _onResume() async {
    await applyPendingTicks();
    await updateMoodWidget();
    await updateFinanceWidget();
    await updateStreakWidgets();
  }

  /// Room habits load in many small steps; wait until they settle.
  void _onRoomsChanged() {
    _roomsTimer?.cancel();
    _roomsTimer = Timer(const Duration(seconds: 1), () {
      _updateRoomHabits();
      _updateRace();
    });
  }

  static bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;
  static bool get _hasWidgets =>
      _isIOS || defaultTargetPlatform == TargetPlatform.android;

  Future<void>? _applying;

  /// Moves what was ticked on the widgets into the app's own data.
  ///
  /// The widgets keep showing a tick from their own list until it is confirmed
  /// here, so nothing written in between can hide it.
  Future<void> applyPendingTicks() =>
      _applying ??= _applyPendingTicks().whenComplete(() => _applying = null);

  Future<void> _applyPendingTicks() async {
    if (!_hasWidgets) return;
    try {
      final pending =
          await _channel.invokeMapMethod<String, int>('getPendingTicks');
      if (pending == null || pending.isEmpty) return;
      final habits = <({String habitId, DateTime date, bool done})>[];
      final moods = <DateTime, MoodLevel>{};
      pending.forEach((key, value) {
        // 'habit|2026-12-13|<id>' or 'mood|2026-12-13'
        final parts = key.split('|');
        final date = DateTime.tryParse(parts.length > 1 ? parts[1] : '');
        if (date == null) return;
        if (parts[0] == 'habit' && parts.length > 2) {
          habits.add((
            habitId: parts.sublist(2).join('|'),
            date: date,
            done: value == 1,
          ));
        } else if (parts[0] == 'mood') {
          moods[date] = MoodLevel
              .values[(value - 1).clamp(0, MoodLevel.values.length - 1)];
        }
      });
      if (habits.isNotEmpty) {
        await HabitRepository.instance.applyWidgetTicks(habits);
        await updateStreakWidgets();
      }
      for (final mood in moods.entries) {
        await _saveMood(mood.key, mood.value);
      }
      if (moods.isNotEmpty) await updateMoodWidget();
      await _channel.invokeMethod('confirmTicks', pending);
    } on MissingPluginException {
      // No activity behind this engine (tests, background work)
    } catch (e) {
      debugPrint('[HomeWidget] Error applying widget ticks: $e');
    }
  }

  /// Same rules as the mood card on the today page: one entry a day, the note
  /// stays, the emotions belong to the old mood.
  Future<void> _saveMood(DateTime date, MoodLevel mood) async {
    final repo = DetailedMoodRepository();
    final old = (await repo.getMoodEntriesForDate(date)).firstOrNull;
    if (old?.mood == mood) return;
    final now = DateTime.now();
    await repo.saveForDay(
      MoodEntry(
        id: old?.id ?? const Uuid().v4(),
        timestamp: DateUtils.isSameDay(date, now)
            ? now
            : DateTime(date.year, date.month, date.day, 12),
        mood: mood,
        subEmotions: const [],
        reason: old?.reason ?? ReasonCategory.other,
        journalText: old?.journalText ?? '',
        // The five colours of the widget are the stops of the strip.
        tone: MoodTone.of(mood),
      ),
    );
  }

  void _onWidgetClicked(Uri? uri) {
    if (uri == null) return;
    debugPrint('[HomeWidget] Widget clicked: $uri');
    if (uri.host == 'dreams') {
      unawaited(_openDreams(uri));
    } else if (pages.contains(uri.host)) {
      // The same page twice in a row must still be opened.
      openRequest.value = null;
      openRequest.value = uri.host;
    }
  }

  /// The pages a tap on a widget opens; the home page opens them and sets
  /// [openRequest] back to null.
  static const pages = {'mood', 'habits', 'finance', 'rooms', 'rhythm'};

  /// The page a widget asked for and that is not open yet.
  final ValueNotifier<String?> openRequest = ValueNotifier(null);

  /// Opens the sky or the garden, once the app has a page to open it on.
  /// The widget of the sky and the garden opens it to pick what it shows.
  Future<void> _openDreams(Uri uri) async {
    final query = uri.queryParameters;
    final space = query['space'] == DreamSpace.garden.name
        ? DreamSpace.garden
        : DreamSpace.sky;
    final pick = query.containsKey('widget') || query.containsKey('pick')
        ? DreamWidgetPick(int.tryParse(query['widget'] ?? ''))
        : null;
    for (var i = 0; i < 20; i++) {
      final context = NotificationService.navigatorKey.currentContext;
      if (context != null && context.mounted) {
        await openDreams(context, space: space, pick: pick);
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
  }

  // ============ SKY AND GARDEN ============

  Timer? _dreamsTimer;

  void _onDreamsChanged() {
    _dreamsTimer?.cancel();
    _dreamsTimer = Timer(const Duration(seconds: 1), updateDreamsWidget);
  }

  /// The boards with a finished picture, for the widget of the sky and the
  /// garden: it shows the picture picked for it, or else the newest board.
  Future<void> updateDreamsWidget() async {
    if (!_hasWidgets) return;
    try {
      final repo = DreamRepository.instance;
      final album = DreamAlbum.instance;
      await repo.load();
      await album.load();
      final boards = DreamWidgetData.boards(
          repo.of(DreamSpace.sky), repo.of(DreamSpace.garden), album.entries);
      await _saveData(DreamWidgetData.key, DreamWidgetData.encode(boards));
      final newest = boards.firstOrNull;
      if (newest == null) {
        await _saveData(DreamWidgetData.newestKey, '');
      } else {
        final path = await _dreamFile(newest['path']!, 'newest', newest['id']!);
        await _saveData(
            DreamWidgetData.newestKey, jsonEncode({...newest, 'path': path}));
      }
      await _refreshDreamPicks(album.entries);
      await _updateWidget('DreamsWidget');
    } catch (e) {
      debugPrint('[HomeWidget] Dreams widget error: $e');
    }
  }

  /// Puts [entry] on a widget of the sky and the garden: on [widgetId] on
  /// Android, on all of them on iOS.
  Future<void> pickDreamForWidget(int? widgetId, AlbumEntry entry) async {
    if (!_hasWidgets) return;
    try {
      final path = await _dreamFile(entry.path, 'pick', entry.id);
      await _saveData(DreamWidgetData.pickKey(widgetId),
          jsonEncode(DreamWidgetData.pick(entry, path)));
      await _updateWidget('DreamsWidget');
    } catch (e) {
      debugPrint('[HomeWidget] Dream pick error: $e');
    }
  }

  /// A board saved again gets a new picture and a deleted one none: the
  /// picks follow the album.
  Future<void> _refreshDreamPicks(List<AlbumEntry> album) async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys()) {
      if (!key.startsWith(DreamWidgetData.pickKey(null))) continue;
      Object? pick;
      try {
        pick = jsonDecode(prefs.getString(key) ?? '');
      } catch (_) {}
      final entry = DreamWidgetData.current(pick, album);
      if (entry == null) {
        await prefs.remove(key);
        await HomeWidget.saveWidgetData<String>(key, null);
        continue;
      }
      final path = await _dreamFile(entry.path, 'pick', entry.id);
      final value = jsonEncode(DreamWidgetData.pick(entry, path));
      if (value != prefs.getString(key)) await _saveData(key, value);
    }
  }

  /// Where the widget can read the picture at [path]. An iOS widget reads
  /// only the App Group's folder, so there it gets a copy, one per [role].
  Future<String> _dreamFile(String path, String role, String id) async {
    if (!_isIOS) return path;
    final root = await _channel.invokeMethod<String>('getSharedFolder');
    if (root == null) return path;
    final dir = Directory('$root/widget_dreams');
    await dir.create(recursive: true);
    final name = '${role}_${id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '')}.png';
    final copy = File('${dir.path}/$name');
    if (!copy.existsSync()) await File(path).copy(copy.path);
    await for (final f in dir.list()) {
      final other = f.uri.pathSegments.last;
      if (other.startsWith('${role}_') && other != name) await f.delete();
    }
    return copy.path;
  }

  /// After a pick, back to the home screen where the widget is (Android;
  /// iOS lets no app leave by itself).
  Future<void> leaveToHomeScreen() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod('moveToBack');
    } catch (e) {
      debugPrint('[HomeWidget] Could not leave: $e');
    }
  }

  /// Helper to save data to both SharedPreferences (for Android/Flutter) and HomeWidget (for iOS)
  /// Note: For Android native widget compatibility, we store numeric values as strings
  /// because Flutter's shared_preferences encodes doubles in a way incompatible with native getFloat()
  Future<void> _saveData(String key, dynamic value) async {
    try {
      // 1. Save to SharedPreferences (standard Flutter storage, used by Android Native)
      final prefs = await SharedPreferences.getInstance();

      // Convert all types to String for Android native compatibility
      String stringValue;
      if (value is String) {
        stringValue = value;
      } else if (value is bool) {
        stringValue = value.toString();
      } else if (value is int) {
        stringValue = value.toString();
      } else if (value is double) {
        stringValue = value.toString();
      } else {
        stringValue = value.toString();
      }

      await prefs.setString(key, stringValue);

      // 2. Save to HomeWidget (for iOS App Groups)
      await HomeWidget.saveWidgetData(key, value);
    } catch (e) {
      debugPrint('[HomeWidget] Error saving data for key $key: $e');
    }
  }

  // ============ THEME DATA ============

  /// Update theme data for all widgets. What is not given is read from the
  /// app's saved settings.
  Future<void> updateThemeData({bool? isDark, ThemeVariant? variant}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final storedVariant = prefs.getInt(_themeVariantKey) ?? 0;
      variant ??=
          storedVariant >= 0 && storedVariant < ThemeVariant.values.length
              ? ThemeVariant.values[storedVariant]
              : ThemeVariant.cotton;
      isDark ??= prefs.getInt(_themeModeKey) == ThemeMode.dark.index;

      final config = variant.config;

      // Store theme colors as hex strings for native side
      await _saveData(keyThemeIsDark, isDark);
      await _saveData(
        keyThemePrimaryColor,
        _colorToHex(config.primary),
      );
      await _saveData(
        keyThemeLightBg,
        _colorToHex(config.lightBackground),
      );
      await _saveData(
        keyThemeLightSurface,
        _colorToHex(config.lightSurface),
      );
      await _saveData(
        keyThemeDarkBg,
        _colorToHex(config.darkBackground),
      );
      await _saveData(
        keyThemeDarkSurface,
        _colorToHex(config.darkSurface),
      );

      for (final name in _widgets) {
        await _updateWidget(name);
      }

      debugPrint('[HomeWidget] Theme data updated: ${variant.name}');
    } catch (e) {
      debugPrint('[HomeWidget] Error updating theme: $e');
    }
  }

  String _colorToHex(dynamic color) {
    // Handle Color object - extract RGB values
    if (color is int) {
      return '#${color.toRadixString(16).padLeft(8, '0').substring(2)}';
    }
    // Assume it's a Color object
    try {
      final r = ((color.r ?? color.red) * 255).round();
      final g = ((color.g ?? color.green) * 255).round();
      final b = ((color.b ?? color.blue) * 255).round();
      return '#${r.toRadixString(16).padLeft(2, '0')}${g.toRadixString(16).padLeft(2, '0')}${b.toRadixString(16).padLeft(2, '0')}';
    } catch (e) {
      return '#5B6B4F'; // Default seed color
    }
  }

  // ============ LIVE RHYTHM WIDGET ============

  /// Update Live Rhythm widget data
  Future<void> updateRhythmWidget() async {
    try {
      final repo = LiveRhythmRepository.instance;
      await repo.initialize();

      final profile = repo.profile;
      final currentWindow = profile?.getCurrentWindow();
      final nextTransition = profile?.getNextTransition();

      // Get focus habit
      final habitRepo = HabitRepository.instance;
      await habitRepo.initialize();
      final focusHabit = habitRepo.habits.cast<Habit?>().firstWhere(
            (h) => h?.isFocus == true,
            orElse: () => null,
          );

      // Save rhythm data
      await _saveData(
        keyRhythmWindow,
        currentWindow?.name ?? 'reflection',
      );
      await _saveData(
        keyRhythmEmoji,
        _getWindowEmoji(currentWindow),
      );
      await _saveData(
        keyRhythmWindowName,
        _getWindowName(currentWindow),
      );
      await _saveData(
        keyRhythmNextTransition,
        nextTransition?.toIso8601String() ?? '',
      );

      // The widget works out the current window itself, so it stays
      // right while the app is closed. Same order as getCurrentWindow().
      await _saveData(
        keyRhythmSchedule,
        profile == null
            ? ''
            : jsonEncode([
                for (final (window, range) in [
                  (RhythmWindow.focus, profile.focusWindow),
                  (RhythmWindow.energy, profile.energyWindow),
                  (RhythmWindow.light, profile.lightWindow),
                  (RhythmWindow.reflection, profile.reflectionWindow),
                ])
                  {
                    'window': window.name,
                    'start': range.startHour * 60 + range.startMinute,
                    'end': range.endHour * 60 + range.endMinute,
                  },
              ]),
      );

      // Save focus habit data
      if (focusHabit != null) {
        await _saveData(keyFocusHabitName, focusHabit.title);
        await _saveData(
          keyFocusHabitEmoji,
          focusHabit.emoji ?? '📌',
        );
        await _saveData(
          keyFocusHabitProgress,
          focusHabit.currentStreak,
        );
        await _saveData(
          keyFocusHabitTarget,
          focusHabit.targetCount,
        );
        await _saveData(
          keyFocusHabitAiMessage,
          focusHabit.focusMessage ?? '',
        );
      } else {
        await _saveData(keyFocusHabitName, '');
        await _saveData(keyFocusHabitEmoji, '');
        await _saveData(keyFocusHabitProgress, 0);
        await _saveData(keyFocusHabitTarget, 1);
        await _saveData(keyFocusHabitAiMessage, '');
      }

      await _updateWidget('LiveRhythmWidget');

      debugPrint('[HomeWidget] Rhythm widget updated');
    } catch (e) {
      debugPrint('[HomeWidget] Error updating rhythm widget: $e');
    }
  }

  String _getWindowEmoji(RhythmWindow? window) {
    return switch (window) {
      RhythmWindow.focus => '🧠',
      RhythmWindow.energy => '⚡',
      RhythmWindow.light => '🌤️',
      RhythmWindow.reflection => '🌙',
      null => '🌙',
    };
  }

  String _getWindowName(RhythmWindow? window) {
    final isTr = LanguageManager.isTr;
    return switch (window) {
      RhythmWindow.focus => isTr ? 'Odak Zamanı' : 'Focus Time',
      RhythmWindow.energy => isTr ? 'Enerji Zamanı' : 'Energy Time',
      RhythmWindow.light => isTr ? 'Hafif Zaman' : 'Light Time',
      RhythmWindow.reflection => isTr ? 'Yansıma Zamanı' : 'Reflection Time',
      null => isTr ? 'Yansıma Zamanı' : 'Reflection Time',
    };
  }

  // ============ FINANCE WIDGET ============

  /// Update Finance widget data
  Future<void> updateFinanceWidget() async {
    try {
      final repo = TransactionRepository();
      await repo.initialize();

      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final todayEnd = todayStart.add(const Duration(days: 1));

      final transactions = repo.forMonth(now);

      // Filter for today's transactions
      double income = 0;
      double expense = 0;

      for (final tx in transactions) {
        if (tx.date.isAfter(todayStart.subtract(const Duration(seconds: 1))) &&
            tx.date.isBefore(todayEnd)) {
          if (tx.type == TransactionType.income) {
            income += tx.amount;
          } else {
            expense += tx.amount;
          }
        }
      }

      await _saveData(keyFinanceIncome, income);
      await _saveData(keyFinanceExpense, expense);
      await _saveData(keyFinanceBalance, income - expense);
      await _saveData(keyFinanceDate, habitWidgetDayKey(now));
      await _saveData(keyFinanceCurrency, await _currencySymbol());

      await _updateWidget('FinanceWidget');

      debugPrint('[HomeWidget] Finance widget updated: +$income -$expense');
    } catch (e) {
      debugPrint('[HomeWidget] Error updating finance widget: $e');
    }
  }

  /// The symbol the finance page shows: it follows the app language.
  Future<String> _currencySymbol() async =>
      NumberFormat.simpleCurrency(locale: (await _appLanguage()).code)
          .currencySymbol;

  /// Read from the settings: LanguageManager may not have loaded them yet.
  Future<SupportedLanguage> _appLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return SupportedLanguage.fromCode(
      (prefs.getBool('is_system_language') ?? true)
          ? PlatformDispatcher.instance.locale.languageCode
          : prefs.getString('selected_language') ?? '',
    );
  }

  /// The widgets have Turkish and English texts only.
  Future<void> _saveLanguage() async => _saveData(
        keyWidgetLanguage,
        await _appLanguage() == SupportedLanguage.turkish ? 'tr' : 'en',
      );

  // ============ MOOD WIDGET ============

  /// Update Mood widget data
  Future<void> updateMoodWidget() async {
    try {
      final today = DateTime.now();
      // Newest first
      final entry =
          (await DetailedMoodRepository().getMoodEntriesForDate(today))
              .firstOrNull;
      await _saveData(keyMoodDate, habitWidgetDayKey(today));

      if (entry != null) {
        await _saveData(keyMoodHasEntry, true);
        await _saveData(keyMoodValue, entry.mood.index + 1);
        await _saveData(keyMoodEmoji, _getMoodEmoji(entry.mood));
        await _saveData(keyMoodLabel, _getMoodLabel(entry.mood));
        await _saveData(keyMoodNote, entry.journalText);
        await _saveData(keyMoodColor, _colorToHex(MoodTone.color(entry.value)));
      } else {
        await _saveData(keyMoodHasEntry, false);
        await _saveData(keyMoodValue, 0);
        await _saveData(keyMoodEmoji, '❓');
        await _saveData(keyMoodLabel,
            LanguageManager.isTr ? 'Henüz kayıt yok' : 'No entry yet');
        await _saveData(keyMoodNote, '');
        await _saveData(keyMoodColor, '');
      }

      await _updateWidget('MoodWidget');

      debugPrint('[HomeWidget] Mood widget updated');
    } catch (e) {
      debugPrint('[HomeWidget] Error updating mood widget: $e');
    }
  }

  String _getMoodEmoji(MoodLevel mood) {
    return switch (mood) {
      MoodLevel.terrible => '😢',
      MoodLevel.bad => '😞',
      MoodLevel.neutral => '😐',
      MoodLevel.good => '😊',
      MoodLevel.excellent => '🤩',
    };
  }

  String _getMoodLabel(MoodLevel mood) {
    final isTr = LanguageManager.isTr;
    return switch (mood) {
      MoodLevel.terrible => isTr ? 'Berbat' : 'Terrible',
      MoodLevel.bad => isTr ? 'Kötü' : 'Bad',
      MoodLevel.neutral => isTr ? 'Normal' : 'Neutral',
      MoodLevel.good => isTr ? 'İyi' : 'Good',
      MoodLevel.excellent => isTr ? 'Mükemmel' : 'Excellent',
    };
  }

  // ============ HABIT LIST ============

  static String _habitList(
    Iterable<Habit> habits,
    int Function(Habit habit, DateTime yesterday) streakBefore,
  ) {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    return jsonEncode({
      'date': habitWidgetDayKey(now),
      'habits': [
        for (final habit in habits)
          habitWidgetItem(
            habit,
            now,
            streakBefore: streakBefore(habit, yesterday),
          ),
      ],
    });
  }

  /// Room habits live on the server. The widgets show them, ticking them
  /// happens in the app.
  Future<void> _updateRoomHabits() async {
    try {
      await _saveData(
        keyWidgetRoomHabits,
        _habitList(
          RoomService.instance.roomHabits,
          (habit, _) => habit.isCompleted && habit.roomStreak > 0
              ? habit.roomStreak - 1
              : habit.roomStreak,
        ),
      );
      await _updateWidget('TodayHabitsWidget');
    } catch (e) {
      debugPrint('[HomeWidget] Error updating room habits: $e');
    }
  }

  // ============ FRIENDS RACE WIDGET ============

  final _roomMembers = <String, List<RoomMember>>{};
  final _memberSubs = <String, StreamSubscription<List<RoomMember>>>{};

  /// Who stands where in the rooms, as far as the app knows: the widget itself
  /// cannot reach the server.
  Future<void> _updateRace() async {
    if (!_hasWidgets) return;
    try {
      final service = RoomService.instance;
      final rooms = service.myRooms;
      final ids = {for (final room in rooms) room.id};
      for (final gone in _memberSubs.keys.toSet().difference(ids)) {
        _memberSubs.remove(gone)?.cancel();
        _roomMembers.remove(gone);
      }
      for (final id in ids) {
        _memberSubs[id] ??= service.streamMembers(id).listen((members) {
          _roomMembers[id] = members;
          _onRoomsChanged();
        }, onError: (_) {});
      }
      // Half a list would make the widget jump; the next change comes back here.
      if (rooms.any((room) =>
          _roomMembers[room.id] == null ||
          service.habitsInMemory(room.id) == null)) {
        return;
      }

      final now = DateTime.now();
      final myUid = FirebaseAuth.instance.currentUser?.uid;
      final avatars = await _avatarFiles(myUid);
      // Rooms with company first: alone there is no race.
      final sorted = [
        ...rooms.where((room) => _roomMembers[room.id]!.length > 1),
        ...rooms.where((room) => _roomMembers[room.id]!.length <= 1),
      ];
      await _saveData(
        keyWidgetRace,
        jsonEncode({
          'date': habitWidgetDayKey(now),
          'rooms': [
            for (final room in sorted)
              roomRaceItem(
                room,
                RoomToday.from(
                  members: _roomMembers[room.id]!,
                  habits: service.habitsInMemory(room.id)!,
                  progress: {
                    for (final habit in service.habitsInMemory(room.id)!)
                      habit.id:
                          service.getHabitProgressInMemory(room.id, habit.id),
                  },
                  date: now,
                ),
                myUid,
                now,
                avatars: avatars,
              ),
          ],
        }),
      );
      await _updateWidget('FriendsRaceWidget');
    } catch (e) {
      debugPrint('[HomeWidget] Error updating race widget: $e');
    }
  }

  /// Profile pictures as small files the widget can read, by member.
  Future<Map<String, String>> _avatarFiles(String? myUid) async {
    final files = <String, String>{};
    // An iOS widget can only read files in the App Group's folder.
    final root = _isIOS
        ? await _channel.invokeMethod<String>('getSharedFolder')
        : (await getApplicationSupportDirectory()).path;
    if (root == null) return files;
    final dir = Directory('$root/widget_avatars');
    await dir.create(recursive: true);
    final members = {
      for (final list in _roomMembers.values)
        for (final member in list) member.uid: member,
    };
    for (final member in members.values) {
      final own = ProfileRepository.instance.avatarPath ?? '';
      final useOwn = member.uid == myUid && own.isNotEmpty;
      if (useOwn && !_isIOS) {
        files[member.uid] = own;
        continue;
      }
      final source = useOwn ? own : member.avatarUrl ?? '';
      if (source.isEmpty) continue;
      final file = File(
          '${dir.path}/${const Uuid().v5(Namespace.url.value, source)}.png');
      if (!await file.exists()) {
        final bytes = await _smallPicture(
            useOwn ? FileImage(File(own)) : NetworkImage(source));
        if (bytes == null) continue;
        await file.writeAsBytes(bytes, flush: true);
      }
      files[member.uid] = file.path;
    }
    // Pictures of people who left or changed theirs
    await for (final old in dir.list()) {
      if (!files.containsValue(old.path)) await old.delete();
    }
    return files;
  }

  Future<Uint8List?> _smallPicture(ImageProvider picture) async {
    final done = Completer<Uint8List?>();
    final stream =
        ResizeImage(picture, width: 96).resolve(ImageConfiguration.empty);
    final listener = ImageStreamListener((info, _) async {
      final data = await info.image.toByteData(format: ImageByteFormat.png);
      info.dispose();
      if (!done.isCompleted) done.complete(data?.buffer.asUint8List());
    }, onError: (_, __) {
      if (!done.isCompleted) done.complete(null);
    });
    stream.addListener(listener);
    final bytes = await done.future
        .timeout(const Duration(seconds: 10), onTimeout: () => null);
    stream.removeListener(listener);
    return bytes;
  }

  // ============ STREAK WIDGETS ============

  /// Update all streak widgets data
  Future<void> updateStreakWidgets() async {
    try {
      final repo = HabitRepository.instance;
      await repo.initialize();

      await _saveData(
        keyWidgetHabits,
        _habitList(
          repo.habits,
          (habit, yesterday) =>
              repo.consecutiveStreakFor(habit, upTo: yesterday),
        ),
      );

      // Build streak data for all habits
      final streakList = <Map<String, dynamic>>[];
      for (final habit in repo.habits) {
        final streak = repo.consecutiveStreakFor(habit);
        if (streak > 0) {
          streakList.add({
            'id': habit.id,
            'name': habit.title,
            'emoji': habit.emoji ?? '📌',
            'streak': streak,
          });
        }
      }

      // Sort by streak descending
      streakList
          .sort((a, b) => (b['streak'] as int).compareTo(a['streak'] as int));

      await _saveData(keyHabitStreaks, jsonEncode(streakList));

      // Update single habit widget if configured
      final prefs = await SharedPreferences.getInstance();
      final singleHabitId = prefs.getString('widget_single_habit_id');

      if (singleHabitId != null) {
        final habit = repo.findById(singleHabitId);
        if (habit != null) {
          final streak = repo.consecutiveStreakFor(habit);
          await _saveData(keySingleHabitId, habit.id);
          await _saveData(keySingleHabitName, habit.title);
          await _saveData(keySingleHabitEmoji, habit.emoji ?? '📌');
          await _saveData(keySingleHabitStreak, streak);
        }
      }

      await _updateWidget('TodayHabitsWidget');
      await _updateWidget('SingleStreakWidget');
      await _updateWidget('AllStreaksWidget');

      debugPrint(
          '[HomeWidget] Streak widgets updated: ${streakList.length} habits');
    } catch (e) {
      debugPrint('[HomeWidget] Error updating streak widgets: $e');
    }
  }

  /// Set the habit to display in single streak widget
  Future<void> setSingleStreakHabit(String habitId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('widget_single_habit_id', habitId);
    await updateStreakWidgets();
  }

  // ============ UPDATE ALL WIDGETS ============

  /// Update all widgets with latest data
  Future<void> updateAllWidgets({bool? isDark}) async {
    await _saveLanguage();
    await updateThemeData(isDark: isDark);
    await updateRhythmWidget();
    await updateFinanceWidget();
    await updateMoodWidget();
    await updateStreakWidgets();
    await updateDreamsWidget();
    debugPrint('[HomeWidget] All widgets updated');
  }

  /// Redraw the widgets after the app language changed; some of their texts are
  /// saved by this service in the language of the last update.
  Future<void> updateLanguage() async {
    await _saveLanguage();
    await updateRhythmWidget();
    await updateFinanceWidget();
    await updateMoodWidget();
    await updateStreakWidgets();
    await _updateWidget('FriendsRaceWidget');
    await _updateWidget('DreamsWidget');
  }

  // ============ PLATFORM-SPECIFIC UPDATES ============

  /// The kinds of the iOS widgets; the Android receivers carry the same names.
  static const _widgets = [
    'TodayHabitsWidget',
    'FriendsRaceWidget',
    'LiveRhythmWidget',
    'FinanceWidget',
    'MoodWidget',
    'SingleStreakWidget',
    'AllStreaksWidget',
    'DreamsWidget',
  ];

  Future<void> _updateWidget(String name) async {
    try {
      await HomeWidget.updateWidget(
        iOSName: name,
        qualifiedAndroidName: 'com.koralabs.mira.widgets.${name}Receiver',
      );
    } catch (e) {
      debugPrint('[HomeWidget] Widget update error: $e');
    }
  }
}
