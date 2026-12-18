import 'package:firebase_analytics/firebase_analytics.dart';
import 'services/growth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'dart:async';
import 'dart:ui' as ui;
// removed dart:math; not needed for minimal XP toast
import 'package:share_plus/share_plus.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'design_system/theme/app_theme.dart';
import 'design_system/theme/theme_variations.dart';
import 'design_system/tokens/colors.dart';
import 'design_system/components/cotton_bottom_bar.dart';
import 'design_system/nature/nature.dart';
import 'design_system/components/xp_celebration_overlay.dart';
import 'core/language_manager.dart';

import 'features/habit/presentation/habit_screen.dart';
import 'features/timer/timer_screen.dart';
import 'features/finance/finance_screen.dart';
import 'features/future/presentation/future_screen.dart';
import 'features/dreams/dreams_screen.dart';
import 'features/profile/profile_screen.dart';

import 'features/profile/settings_screen.dart';
import 'features/social/presentation/social_hub_screen.dart';

// Removed Decision Egg feature
import 'features/gamification/gamification_repository.dart';
import 'features/notifications/data/notification_settings_repository.dart';
import 'features/notifications/services/notification_service.dart';
import 'features/notifications/services/fcm_service.dart';
import 'features/habit/domain/habit_repository.dart';
import 'features/quick_create/presentation/quick_create_sheet.dart';
// Removed unused imports related to text/image sticker creation relocated to Vision FAB
import 'core/settings/settings_repository.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'core/presentation/splash_screen.dart';
import 'features/onboarding/data/onboarding_repository.dart';
import 'core/privacy/privacy_service.dart';
import 'features/profile/auth_repository.dart';
import 'features/auth/sign_in_screen.dart';
import 'features/auth/test_choice_screen.dart';
// In-app purchase and premium management
import 'services/premium_manager.dart';
import 'services/iap_service.dart';
import 'features/backup/auto_backup_service.dart';
import 'services/home_widget_service.dart';
import 'package:provider/provider.dart';
import 'providers/premium_provider.dart';

import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'config/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Android 15 Edge-to-Edge enforcement
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize Mobile Ads SDK
  // No ads on iOS until Mira has an AdMob app there.
  if (defaultTargetPlatform != TargetPlatform.iOS) {
    unawaited(MobileAds.instance.initialize());
  }

  // In widget tests, Firebase may not be available; guard initialization.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    // ignore: avoid_print
    if (kDebugMode) {
      debugPrint('Firebase.initializeApp skipped in this context');
    }
  }
  unawaited(GrowthService.instance.countOpen());
  runApp(
    ChangeNotifierProvider(
      create: (_) => PremiumProvider()..loadPremiumStatus(),
      child: const MiraApp(),
    ),
  );
}

class MiraApp extends StatefulWidget {
  const MiraApp({super.key});
  @override
  State<MiraApp> createState() => _MiraAppState();
}

class _MiraAppState extends State<MiraApp> {
  ThemeMode _mode = ThemeMode.light;
  ThemeVariant _variant = AppTheme.defaultVariant;
  late LanguageManager _languageManager;

  @override
  void initState() {
    super.initState();
    _languageManager = LanguageManager();
    _languageManager.addListener(_onLanguageChanged);
    _initializeLanguageManager();
    _initializeThemePreferences();
    // Initialize global settings
    // ignore: discarded_futures
    SettingsRepository.instance.initialize();
    unawaited(_initializeNotifications());
    // Initialize subscription/premium system
    unawaited(_initializeSubscriptionSystem());
    // Privacy service (consent toggles)
    // ignore: discarded_futures
    PrivacyService.instance.initialize();

    // Initialize Home Widget Service
    // ignore: discarded_futures
    HomeWidgetService.instance.initialize();
  }

  static const _prefThemeMode = 'pref_theme_mode_v1';
  static const _prefThemeVariant = 'pref_theme_variant_v1';

  Future<void> _initializeThemePreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final modeIndex = prefs.getInt(_prefThemeMode);
      final variantIndex = prefs.getInt(_prefThemeVariant);
      if (modeIndex != null &&
          modeIndex >= 0 &&
          modeIndex < ThemeMode.values.length) {
        _mode = ThemeMode.values[modeIndex];
      }
      if (variantIndex != null &&
          variantIndex >= 0 &&
          variantIndex < ThemeVariant.values.length) {
        _variant = ThemeVariant.values[variantIndex];
      }
      if (mounted) setState(() {});
    } catch (_) {
      // ignore
    }
  }

  Future<void> _initializeLanguageManager() async {
    await _languageManager.initialize();
  }

  Future<void> _initializeNotifications() async {
    try {
      await NotificationSettingsRepository.instance.initialize();
      await NotificationService.instance.initialize();
      await NotificationService.instance.applySettings(
        NotificationSettingsRepository.instance,
      );
      await FcmService.instance.initialize();

      // Initialize habit reminders
      await _initializeHabitReminders();
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Error initializing notifications: $e');
      // ignore failures so they do not block app launch
    }
  }

  /// Initialize subscription/premium system.
  /// Loads premium status from storage and sets up purchase listeners.
  /// Also syncs Firebase Custom Claims (from admin-granted premium).
  Future<void> _initializeSubscriptionSystem() async {
    try {
      debugPrint('🔄 Initializing subscription system...');
      // Initialize premium manager (loads from SharedPreferences)
      await PremiumManager.instance.init();
      // Initialize IAP service (sets up Google Play billing)
      if (AppConstants.subscriptionsEnabled) {
        await IAPService.instance.init();
      }

      // Sync Firebase Custom Claims with PremiumManager
      // This checks if admin granted premium via setCustomUserClaims
      await _syncFirebasePremiumClaims();

      debugPrint('✅ Subscription system initialized');
    } catch (e) {
      debugPrint('❌ Error initializing subscription system: $e');
      // Continue app launch even if subscription init fails
    }
    // Backups are a premium feature, so start once premium status is known.
    await AutoBackupService.instance.initialize();
  }

  /// Sync Firebase Custom Claims with local PremiumManager, so premium granted or
  /// taken back by an admin takes effect. Store purchases are not affected.
  Future<void> _syncFirebasePremiumClaims() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      // Force refresh to get latest custom claims
      final tokenResult = await user?.getIdTokenResult(true);
      final granted = tokenResult?.claims?['premium'] == true;
      debugPrint('[Premium] Firebase claims check: premium=$granted');
      await PremiumManager.instance.syncAdminPremium(granted);
    } catch (e) {
      debugPrint('[Premium] Error syncing Firebase claims: $e');
    }
  }

  Future<void> _initializeHabitReminders() async {
    try {
      if (kDebugMode) debugPrint('🔍 Initializing habit reminders...');
      final repo = HabitRepository.instance;
      await repo.initialize();
      final habits = repo.habits;
      if (kDebugMode) debugPrint('   Found ${habits.length} habits');

      int reminderCount = 0;
      for (final habit in habits) {
        if (kDebugMode) debugPrint('   Checking habit: ${habit.title}');
        if (kDebugMode) {
          debugPrint('     - reminderEnabled: ${habit.reminderEnabled}');
        }
        if (kDebugMode) {
          debugPrint('     - reminderTime: ${habit.reminderTime}');
        }

        if (habit.reminderEnabled && habit.reminderTime != null) {
          reminderCount++;
          await NotificationService.instance.scheduleHabitReminder(habit);
        }
      }
      if (kDebugMode) {
        debugPrint('✅ Initialized $reminderCount habit reminders');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Error initializing habit reminders: $e');
      // ignore failures
    }
  }

  @override
  void dispose() {
    _languageManager.removeListener(_onLanguageChanged);
    super.dispose();
  }

  void _onLanguageChanged() {
    setState(() {});
  }

  Future<void> _persistTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_prefThemeMode, _mode.index);
      await prefs.setInt(_prefThemeVariant, _variant.index);
    } catch (_) {
      // ignore
    }
  }

  void _toggleTheme() {
    setState(() {
      _mode = _mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
    _persistTheme();
    // Update widgets with new theme
    HomeWidgetService.instance.updateThemeData(
      isDark: _mode == ThemeMode.dark,
      variant: _variant,
    );
  }

  void _changeThemeVariant(ThemeVariant variant) {
    setState(() => _variant = variant);
    _persistTheme();
    // Update widgets with new theme
    HomeWidgetService.instance.updateThemeData(
      isDark: _mode == ThemeMode.dark,
      variant: _variant,
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        navigatorKey: NotificationService.navigatorKey,
        navigatorObservers: [
          if (Firebase.apps.isNotEmpty)
            FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
        ],
        debugShowCheckedModeBanner: false,
        title: 'Mira',
        locale: _languageManager.currentLocale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: _languageManager.supportedLocales,
        theme: AppTheme.light(_variant),
        darkTheme: AppTheme.dark(_variant),
        themeMode: _mode,
        home: OnboardingCheckWrapper(
          onToggleTheme: _toggleTheme,
          themeMode: _mode,
          currentVariant: _variant,
          onVariantChanged: _changeThemeVariant,
          languageManager: _languageManager,
        ),
      );
}

/// Wrapper widget that checks onboarding status and shows appropriate screen
class OnboardingCheckWrapper extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final ThemeMode themeMode;
  final ThemeVariant currentVariant;
  final ValueChanged<ThemeVariant> onVariantChanged;
  final LanguageManager languageManager;

  const OnboardingCheckWrapper({
    super.key,
    required this.onToggleTheme,
    required this.themeMode,
    required this.currentVariant,
    required this.onVariantChanged,
    required this.languageManager,
  });

  @override
  State<OnboardingCheckWrapper> createState() => _OnboardingCheckWrapperState();
}

class _OnboardingCheckWrapperState extends State<OnboardingCheckWrapper> {
  bool _showSplash = true;
  bool? _isOnboardingCompleted;
  bool _authInitialized = false;
  bool _isSignedIn = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
    // Listen to auth changes to update UI after sign-in
    AuthRepository.instance.addListener(_onAuthChanged);
  }

  Future<void> _initializeApp() async {
    // Initialize auth (silent sign-in) and check onboarding status in parallel
    try {
      await AuthRepository.instance.initialize();
    } catch (_) {}
    final isCompleted = await OnboardingRepository().isOnboardingCompleted();
    if (!mounted) return;
    setState(() {
      _isOnboardingCompleted = isCompleted;
      _authInitialized = true;
      _isSignedIn = AuthRepository.instance.isSignedIn;
    });
  }

  void _onSplashComplete() {
    setState(() {
      _showSplash = false;
    });
  }

  void _onAuthChanged() {
    if (!mounted) return;
    setState(() {
      _isSignedIn = AuthRepository.instance.isSignedIn;
    });
  }

  @override
  void dispose() {
    AuthRepository.instance.removeListener(_onAuthChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Show splash screen first
    if (_showSplash) {
      return SplashScreen(onInitializationComplete: _onSplashComplete);
    }

    // If checks are still loading after splash, keep showing splash briefly
    if (_isOnboardingCompleted == null || !_authInitialized) {
      return SplashScreen(onInitializationComplete: _onSplashComplete);
    }

    // If onboarding is not completed, require Google sign-in first
    if (!_isOnboardingCompleted!) {
      if (!_isSignedIn) {
        return const SignInScreen();
      }
      // Show test choice screen with callbacks to update wrapper state
      return TestChoiceScreen(
        onSkip: () async {
          final isCompleted =
              await OnboardingRepository().isOnboardingCompleted();
          if (!mounted) return;
          setState(() => _isOnboardingCompleted = isCompleted);
        },
        onStart: () async {
          // when returning from onboarding, refresh flag
          // We attach a post-frame callback to check later
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            final isCompleted =
                await OnboardingRepository().isOnboardingCompleted();
            if (!mounted) return;
            setState(() => _isOnboardingCompleted = isCompleted);
          });
        },
      );
    }

    // Show main home page if completed
    return PrototypeHomePage(
      onToggleTheme: widget.onToggleTheme,
      themeMode: widget.themeMode,
      currentVariant: widget.currentVariant,
      onVariantChanged: widget.onVariantChanged,
      languageManager: widget.languageManager,
    );
  }
}

class PrototypeHomePage extends StatefulWidget {
  const PrototypeHomePage({
    super.key,
    required this.onToggleTheme,
    required this.themeMode,
    required this.currentVariant,
    required this.onVariantChanged,
    required this.languageManager,
  });
  final VoidCallback onToggleTheme;
  final ThemeMode themeMode;
  final ThemeVariant currentVariant;
  final ValueChanged<ThemeVariant> onVariantChanged;
  final LanguageManager languageManager;
  @override
  State<PrototypeHomePage> createState() => _PrototypeHomePageState();
}

class _PrototypeHomePageState extends State<PrototypeHomePage> {
  int _currentIndex = 0;
  late final PageController _pageController;
  final GlobalKey<HabitScreenState> _habitKey = GlobalKey<HabitScreenState>();
  final GlobalKey<FutureScreenState> _futureKey =
      GlobalKey<FutureScreenState>();
  int _futureSubIndex = 0;
  final GlobalKey<FinanceScreenState> _financeKey =
      GlobalKey<FinanceScreenState>();
  final ValueNotifier<bool> _visionFreeform = ValueNotifier(false);
  final ValueNotifier<bool> _visionRoundCorners = ValueNotifier(true);
  final ValueNotifier<bool> _visionShowText = ValueNotifier(true);
  final ValueNotifier<bool> _visionShowProgress = ValueNotifier(false);
  late final StreamSubscription<int> _xpSub;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _onNavTap(int i) {
    if (_currentIndex != i) {
      setState(() => _currentIndex = i);
    }
    _pageController.animateToPage(
      i,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onPageChanged(int i) {
    if (i == 0 && _currentIndex != 0) {
      _habitKey.currentState?.reanimate();
    }
    setState(() => _currentIndex = i);
  }

  /// A home screen widget was tapped: its page comes to the front.
  void _openWidgetPage() {
    final page = HomeWidgetService.instance.openRequest.value;
    if (page == null || !mounted) return;
    HomeWidgetService.instance.openRequest.value = null;
    Navigator.of(context).popUntil((route) => route.isFirst);
    _handleAssistantNavigation(page);
  }

  void _handleAssistantNavigation(String command) {
    if (command == 'mood') {
      _onNavTap(0);
      WidgetsBinding.instance.addPostFrameCallback(
          (_) => _habitKey.currentState?.openMoodScreen());
      return;
    }
    if (command == 'rhythm') command = 'habits';
    if (command == 'habits' || command == 'schedule' || command == 'weekly') {
      _onNavTap(0);
      if (command == 'weekly' || command == 'schedule') {
        _habitKey.currentState?.switchToWeekly();
      } else {
        _habitKey.currentState?.switchToToday();
      }
    } else if (command == 'timer') {
      _onNavTap(1);
    } else if (command == 'social' || command == 'rooms') {
      _onNavTap(2);
    } else if (command == 'vision' || command == 'dreams') {
      openDreams(context);
    } else if (command == 'finance' || command == 'future') {
      _onNavTap(3);
      if (command == 'finance') {
        _futureKey.currentState?.switchToTab(1);
      }
    } else if (command == 'profile') {
      _openProfile(context);
    } else if (command == 'settings') {
      _openSettings(context);
    }
  }

  void _openProfile(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ProfileScreen(onOpenSettings: () => _openSettings(context)),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          onToggleTheme: widget.onToggleTheme,
          themeMode: widget.themeMode,
          currentVariant: widget.currentVariant,
          onVariantChanged: widget.onVariantChanged,
          languageManager: widget.languageManager,
        ),
      ),
    );
  }

  Widget _buildPage(int index) {
    final l10n = AppLocalizations.of(context);
    return switch (index) {
      0 => _aboveBar(_habitPage(l10n)),
      1 => TimerScreen(variant: widget.currentVariant),
      2 => _aboveBar(_titled(
          Text(l10n.socialRoomsTitle),
          [
            IconButton(
              tooltip: l10n.roomFabLabel,
              icon: const Icon(Icons.group_add_outlined),
              onPressed: () => SocialHubScreen.showFabOptions(context),
            ),
          ],
          const SocialHubScreen(showAppBar: false),
        )),
      3 => _aboveBar(FutureScreen(
          key: _futureKey,
          variant: widget.currentVariant,
          initialSubTab: _futureSubIndex,
          onSubTabChanged: (i) => setState(() => _futureSubIndex = i),
          visionFreeformNotifier: _visionFreeform,
          visionRoundCornersNotifier: _visionRoundCorners,
          visionShowTextNotifier: _visionShowText,
          visionShowProgressNotifier: _visionShowProgress,
          visionBoardBoundaryKey: _visionBoardKey,
          financeKey: _financeKey,
        )),
      _ => const SizedBox.shrink(),
    };
  }

  Widget _buildBody() => PageView.builder(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        // Disable outer swipe so child screens (HabitScreen today/weekly, Finance tabs)
        // have full control over horizontal swipe gestures without navigating to Timer
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 4,
        itemBuilder: (context, index) => _buildPage(index),
      );

  /// A page with its title on its own background.
  Widget _titled(Widget title, List<Widget> actions, Widget body) => Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          titleSpacing: 20,
          title: title,
          actions: [...actions, const SizedBox(width: 8)],
        ),
        body: body,
      );

  Widget _habitPage(AppLocalizations l10n) {
    final isTr = l10n.localeName.startsWith('tr');
    final p = NaturePalette(context);
    PopupMenuItem<VoidCallback> item(
            IconData icon, String label, VoidCallback onTap) =>
        PopupMenuItem(
          value: onTap,
          height: 52,
          child: Row(
            children: [
              Icon(icon, size: 22, color: p.ink),
              const SizedBox(width: 14),
              Text(label,
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w500, color: p.ink)),
            ],
          ),
        );
    Widget titleBar(Color ink) => Padding(
          padding: const EdgeInsets.only(left: 20, right: 8),
          child: Row(children: [
            Expanded(
                child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Semantics(
                      button: true,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          HapticFeedback.lightImpact();
                          _habitKey.currentState?.showCalendar();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                    _habitKey.currentState
                                            ?.title(context, l10n) ??
                                        l10n.today,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: -.6,
                                        color: ink)),
                              ),
                              const SizedBox(width: 2),
                              Icon(Icons.keyboard_arrow_down_rounded,
                                  size: 24, color: ink.withValues(alpha: .7)),
                            ],
                          ),
                        ),
                      ),
                    ))),
            PopupMenuButton<VoidCallback>(
              tooltip: isTr ? 'Seçenekler' : 'Options',
              icon: Icon(Icons.more_horiz_rounded, size: 24, color: ink),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22)),
              color: p.card,
              surfaceTintColor: Colors.transparent,
              elevation: 3,
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                item(Icons.tune_rounded, isTr ? 'Filtrele' : l10n.filterTitle,
                    () => _habitKey.currentState?.showFilterSheet()),
                item(Icons.person_outline_rounded, isTr ? 'Profil' : 'Profile',
                    () => _openProfile(context)),
                item(Icons.settings_outlined, l10n.settings,
                    () => _openSettings(context)),
              ],
            ),
          ]),
        );
    return HabitScreen(
      key: _habitKey,
      variant: widget.currentVariant,
      titleBar: titleBar,
      onViewModeChanged: (_) => setState(() {}),
      onDateChanged: (_) => setState(() {}),
      onOpenGoals: () => openDreams(context),
    );
  }

  /// Keeps a page above the bar at the bottom. The timer's ground runs on
  /// behind it.
  Widget _aboveBar(Widget page) => Builder(
        builder: (context) => Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
          child: MediaQuery.removePadding(
              context: context, removeBottom: true, child: page),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    NotificationService.instance.updateLocalizations(l10n);
    return Scaffold(
      key: _scaffoldKey,
      // Every page brings its own title, so that its scene can reach the top.
      extendBody: true,
      body: _buildBody(),
      bottomNavigationBar: CottonBottomBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onNavTap,
        onActionPressed: () =>
            showQuickCreateSheet(context, variant: widget.currentVariant),
        destinations: [
          CottonDestination(
            icon: Icons.wb_sunny_outlined,
            selectedIcon: Icons.wb_sunny_rounded,
            label: l10n.today,
          ),
          CottonDestination(
            icon: Icons.timer_outlined,
            selectedIcon: Icons.timer_rounded,
            label: l10n.timerType,
          ),
          CottonDestination(
            icon: Icons.groups_outlined,
            selectedIcon: Icons.groups_rounded,
            label: l10n.social,
          ),
          CottonDestination(
            icon: Icons.account_balance_wallet_outlined,
            selectedIcon: Icons.account_balance_wallet_rounded,
            label: l10n.finance,
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
    HomeWidgetService.instance.openRequest.addListener(_openWidgetPage);
    // Mira was started by a tap on a widget.
    WidgetsBinding.instance.addPostFrameCallback((_) => _openWidgetPage());
    // Listen to XP gains and show a small animated toast
    GamificationRepository.instance.initialize();
    _xpSub = GamificationRepository.instance.xpGains.listen((gain) {
      if (!mounted) return;
      final color = Theme.of(context).colorScheme.primary;
      _showXpCelebration(gain, color);
    });
  }

  @override
  void dispose() {
    HomeWidgetService.instance.openRequest.removeListener(_openWidgetPage);
    _pageController.dispose();
    _xpSub.cancel();
    super.dispose();
  }

  void _showXpCelebration(int gain, Color color) {
    final overlay = Overlay.of(context);
    final media = MediaQuery.of(context);
    final double targetTop = media.padding.top + 16;
    final entry = OverlayEntry(
      builder: (ctx) => Positioned(
        top: targetTop,
        left: 0,
        right: 0,
        child: Align(
          alignment: Alignment.topCenter,
          child: IgnorePointer(
            child: XpCelebrationToast(
              amount: gain,
              primaryColor: color,
            ),
          ),
        ),
      ),
    );
    overlay.insert(entry);
    Future.delayed(const Duration(milliseconds: 2700), () {
      if (entry.mounted) entry.remove();
    });
  }

  void _showFreeformSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.ios_share_outlined),
              title: Text(AppLocalizations.of(context).shareBoard),
              onTap: () async {
                Navigator.pop(ctx);
                await _shareVisionBoard(context);
              },
            ),
            const Divider(height: 1),
            ValueListenableBuilder<bool>(
              valueListenable: _visionRoundCorners,
              builder: (_, val, __) => SwitchListTile(
                title: Text(AppLocalizations.of(context).roundCorners),
                value: val,
                onChanged: (v) => _visionRoundCorners.value = v,
              ),
            ),
            ValueListenableBuilder<bool>(
              valueListenable: _visionShowText,
              builder: (_, val, __) => SwitchListTile(
                title: Text(AppLocalizations.of(context).showText),
                value: val,
                onChanged: (v) => _visionShowText.value = v,
              ),
            ),
            ValueListenableBuilder<bool>(
              valueListenable: _visionShowProgress,
              builder: (_, val, __) => SwitchListTile(
                title: Text(AppLocalizations.of(context).showProgress),
                value: val,
                onChanged: (v) => _visionShowProgress.value = v,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  final GlobalKey _visionBoardKey = GlobalKey();

  Future<void> _shareVisionBoard(BuildContext context) async {
    try {
      // Find the boundary in the currently built VisionScreen
      final boundary = _visionBoardKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;
      // Render to image
      final ui.Image image = await boundary.toImage(pixelRatio: 4.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) return;
      final bytes = byteData.buffer.asUint8List();
      // Share directly from memory (no temp file needed)
      final xfile = XFile.fromData(
        bytes,
        name: 'vision_board.png',
        mimeType: 'image/png',
      );
      await SharePlus.instance.share(
        ShareParams(text: AppLocalizations.of(context).myBoard, files: [xfile]),
      );
    } catch (_) {
      // silent
    }
  }

  // Creation actions for text/image stickers are owned by Vision screen's FAB now.

  Color _getGradientColor(BuildContext context) {
    // Panel için mor renk
    return AppColors.accentPurple;
  }
}
