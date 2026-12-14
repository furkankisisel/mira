import 'dart:async';
import 'dart:io' as io;
import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../../design_system/theme/theme_variations.dart';
import '../../services/premium_manager.dart';
import '../../design_system/nature/landscape.dart';
import '../../design_system/nature/nature.dart';
import '../../design_system/nature/nature_form.dart';
import '../../design_system/nature/nature_sheet.dart';
import '../rhythm/presentation/widgets/sky_painter.dart';
import '../../design_system/components/language_selector.dart';
import '../../core/language_manager.dart';
import '../../core/settings/settings_repository.dart';
import '../../services/home_widget_service.dart';
import '../notifications/presentation/notification_settings_screen.dart';
import 'privacy_security_screen.dart';
import 'auth_repository.dart';
import 'profile_screen.dart';
import 'profile_repository.dart';
import '../gamification/gamification_repository.dart';
import '../onboarding/presentation/onboarding_screen.dart';
import '../rhythm/presentation/rhythm_onboarding_screen.dart';
import '../../features/backup/backup_page.dart';
import '../../ui/manage_subscription_screen.dart';
import 'package:provider/provider.dart';
import '../../providers/premium_provider.dart';
import '../../ui/premium_gate.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.onToggleTheme,
    required this.themeMode,
    required this.currentVariant,
    required this.onVariantChanged,
    required this.languageManager,
  });

  final VoidCallback? onToggleTheme;
  final ThemeMode? themeMode;
  final ThemeVariant? currentVariant;
  final ValueChanged<ThemeVariant>? onVariantChanged;
  final LanguageManager? languageManager;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    AuthRepository.instance.initialize();
    AuthRepository.instance.addListener(_onAuthChange);
    ProfileRepository.instance.initialize();
    ProfileRepository.instance.addListener(_onAuthChange);
    GamificationRepository.instance.initialize();
    GamificationRepository.instance.addListener(_onAuthChange);
  }

  @override
  void dispose() {
    AuthRepository.instance.removeListener(_onAuthChange);
    ProfileRepository.instance.removeListener(_onAuthChange);
    GamificationRepository.instance.removeListener(_onAuthChange);
    super.dispose();
  }

  void _onAuthChange() {
    if (mounted) setState(() {});
  }

  LanguageManager get _languageManager =>
      widget.languageManager ?? LanguageManager();

  void _showThemeVariantSheet(BuildContext context) {
    final premium = PremiumManager.instance.isPremium;
    showNatureSheet<void>(
      context,
      title: AppLocalizations.of(context).themeSelection,
      builder: (context, _) => ChoiceList<ThemeVariant>(
        color: NaturePalette(context).leaf,
        selected: widget.currentVariant ?? ThemeVariant.cotton,
        onSelected: (variant) async {
          if (variant.isPremium && !premium && !await requirePremium(context)) {
            return;
          }
          if (!context.mounted) return;
          widget.onVariantChanged?.call(variant);
          Navigator.pop(context);
        },
        choices: [
          for (final variant in ThemeVariations.variants)
            FormChoice(
              variant,
              variant.getDisplayName(context),
              detail: variant.isPremium && !premium ? 'Premium' : null,
              leading: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: variant.config.primary,
                ),
                child: variant.isPremium && !premium
                    ? const Icon(Icons.lock_outline_rounded,
                        size: 17, color: Colors.white)
                    : null,
              ),
            ),
        ],
      ),
    );
  }

  void _showLanguageSelector(BuildContext context) {
    showLanguageSelector(
      context: context,
      currentLanguage: _languageManager.currentLanguage,
      onLanguageChanged: (language) async {
        await _languageManager.changeLanguage(language);
        unawaited(HomeWidgetService.instance.updateLanguage());
        if (mounted) {
          setState(() {});
        }
      },
    );
  }

  Future<void> _handleSignOut(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirm = await confirmNature(
      context,
      title: l10n.signOut,
      detail: l10n.signOutConfirmation,
      action: l10n.signOut,
    );

    if (confirm && context.mounted) {
      context.read<PremiumProvider>().reset();
      await AuthRepository.instance.signOut();
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
          (route) => false,
        );
      }
    }
  }

  Future<void> _handleDeleteAccount(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final email = AuthRepository.instance.account?.email ?? '';
    final confirm = await confirmNature(
      context,
      title: l10n.confirmDeleteAccount,
      detail: '${l10n.deleteAccountWarning}\n\n$email',
      action: l10n.delete,
    );
    if (!confirm || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context, rootNavigator: true);
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const PopScope(
          canPop: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
    );
    try {
      await AuthRepository.instance.deleteAccount();
    } catch (e) {
      debugPrint('Account deletion failed: $e');
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.deleteAccountFailed)));
      return;
    }
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.deleteAccountRequestSuccess)),
    );
    if (!context.mounted) return;
    context.read<PremiumProvider>().reset();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      (route) => false,
    );
  }

  Future<void> _signIn() async {
    final account = await AuthRepository.instance.signIn();
    final error = AuthRepository.instance.lastError;
    if (account != null || error == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error), duration: const Duration(seconds: 5)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isTr = l10n.localeName.startsWith('tr');
    final p = NaturePalette(context);
    final signedIn = AuthRepository.instance.account != null;
    void open(Widget screen) => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));

    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        shape: const Border(),
        centerTitle: false,
        titleSpacing: 4,
        title: Text(l10n.settings,
            style: FormText.heading(p).copyWith(fontSize: 20)),
      ),
      body: ListView(
        padding: EdgeInsets.only(
            bottom: 40 + MediaQuery.viewPaddingOf(context).bottom),
        children: [
          const _ProfileGarden(),
          _SettingsSection(
            title: l10n.appearance,
            children: [
              _SettingsRow(
                icon: Icons.dark_mode_outlined,
                title: l10n.darkTheme,
                value: widget.themeMode == ThemeMode.dark,
                onChanged: widget.onToggleTheme == null
                    ? null
                    : (_) => widget.onToggleTheme!(),
              ),
              if (widget.currentVariant != null &&
                  widget.onVariantChanged != null)
                _SettingsRow(
                  icon: Icons.palette_outlined,
                  title: l10n.colorTheme,
                  detail: widget.currentVariant!.getDisplayName(context),
                  onTap: () => _showThemeVariantSheet(context),
                ),
              _SettingsRow(
                icon: Icons.language_rounded,
                title: l10n.language,
                detail: _languageManager.currentLanguage.displayName,
                onTap: () => _showLanguageSelector(context),
              ),
              AnimatedBuilder(
                animation: SettingsRepository.instance,
                builder: (context, _) => _SettingsRow(
                  icon: Icons.local_fire_department_outlined,
                  title: l10n.streakIndicator,
                  detail: l10n.streakIndicatorDesc,
                  value: SettingsRepository.instance.showStreakIndicators,
                  onChanged:
                      SettingsRepository.instance.setShowStreakIndicators,
                ),
              ),
            ],
          ),
          _SettingsSection(
            title: l10n.general,
            children: [
              _SettingsRow(
                icon: Icons.notifications_none_rounded,
                title: l10n.notificationSettings,
                onTap: () => open(
                    NotificationSettingsScreen(variant: widget.currentVariant)),
              ),
              _SettingsRow(
                icon: Icons.cloud_upload_outlined,
                title: l10n.backupRestore,
                onTap: () => open(const BackupPage()),
              ),
              _SettingsRow(
                icon: Icons.workspace_premium_outlined,
                title: l10n.manageSubscription,
                onTap: () => open(const ManageSubscriptionScreen()),
              ),
              _SettingsRow(
                icon: Icons.shield_outlined,
                title: l10n.privacySecurity,
                onTap: () => open(const PrivacySecurityScreen()),
              ),
            ],
          ),
          _SettingsSection(
            title: isTr ? 'Kendini tanı' : l10n.testsSection,
            children: [
              _SettingsRow(
                icon: Icons.psychology_outlined,
                title: l10n.retakePersonalityTest,
                detail: l10n.retakePersonalityTestDesc,
                onTap: () => open(const OnboardingScreen(isRetake: true)),
              ),
              _SettingsRow(
                icon: Icons.wb_twilight_rounded,
                title: l10n.retakeRhythmTest,
                detail: l10n.retakeRhythmTestDesc,
                onTap: () async {
                  if (!await requirePremium(context) || !mounted) return;
                  open(const RhythmOnboardingScreen());
                },
              ),
            ],
          ),
          _SettingsSection(
            title: l10n.account,
            children: [
              if (!signedIn)
                _SettingsRow(
                  icon: Icons.login_rounded,
                  title: l10n.signInToSaveData,
                  detail: l10n.guestAccount,
                  onTap: _signIn,
                )
              else ...[
                _SettingsRow(
                  icon: Icons.logout_rounded,
                  title: l10n.signOut,
                  onTap: () => _handleSignOut(context),
                ),
                _SettingsRow(
                  icon: Icons.delete_outline_rounded,
                  title: l10n.deleteMyAccount,
                  detail: l10n.deleteAccountSubtitle,
                  color: p.text(p.clay),
                  onTap: () => _handleDeleteAccount(context),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Who is here, under the sky of this hour. The tree grows with the points of
/// the level.
class _ProfileGarden extends StatelessWidget {
  const _ProfileGarden();

  @override
  Widget build(BuildContext context) {
    final profile = ProfileRepository.instance;
    final game = GamificationRepository.instance;
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final p = NaturePalette(context);
    final now = DateTime.now();
    final hour = p.dark ? 22.5 : (now.hour + now.minute / 60).clamp(7.5, 18.0);
    final ink = SkyTone.at(hour).ink;
    final path = profile.avatarPath ?? '', url = profile.avatarUrl ?? '';
    final ImageProvider? avatar = path.isNotEmpty
        ? FileImage(io.File(path))
        : url.isNotEmpty
            ? NetworkImage(url) as ImageProvider
            : null;
    final name = profile.name.trim().isNotEmpty
        ? profile.name.trim()
        : (isTr ? 'Gezgin' : 'User');
    final grown =
        .25 + .75 * (game.xpIntoLevel / game.xpPerLevel).clamp(0.0, 1.0);

    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              appBar: AppBar(title: Text(isTr ? 'Profil' : 'Profile')),
              body: const ProfileScreen(),
            ),
          ),
        ),
        child: ClipPath(
          clipper: const ShoreClipper(),
          child: RepaintBoundary(
            child: NatureClock(
              builder: (context, wind) => CustomPaint(
                painter: _GardenPainter(hour, grown, wind),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 212),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 22, 24, 104),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 34,
                          backgroundColor: p.card,
                          backgroundImage: avatar,
                          child: avatar == null
                              ? Icon(Icons.person_rounded,
                                  size: 34, color: p.text(p.leaf))
                              : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 26,
                                    height: 1.2,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -.7,
                                    color: ink,
                                  ),
                                ),
                                Text(
                                  isTr
                                      ? 'Seviye ${game.level}, ${game.xpIntoLevel} / ${game.xpPerLevel} XP'
                                      : 'Level ${game.level}, ${game.xpIntoLevel} / ${game.xpPerLevel} XP',
                                  style: TextStyle(
                                    fontSize: 16,
                                    height: 1.35,
                                    color: ink.withValues(alpha: .84),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GardenPainter extends CustomPainter {
  _GardenPainter(this.hour, this.grown, this.wind) : super(repaint: wind);
  final double hour;
  final double grown;
  final Animation<double> wind;

  @override
  void paint(Canvas canvas, Size size) => paintLandscape(
        canvas,
        Offset.zero & size,
        hour: hour,
        sun: .9,
        grown: grown,
        wind: wind.value,
        treeAt: .74,
        treeSize: 1.1,
        horizonAt: .74,
      );

  @override
  bool shouldRepaint(_GardenPainter old) =>
      old.hour != hour || old.grown != grown;
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 10),
          child: Text(title, style: FormText.heading(p)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Material(
            color: p.card,
            borderRadius: BorderRadius.circular(22),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (i, row) in children.indexed) ...[
                  if (i > 0)
                    Divider(
                        height: 1,
                        thickness: 1,
                        indent: 58,
                        endIndent: 18,
                        color: p.line),
                  row,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Opens something with [onTap], or turns something on with [onChanged].
class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    this.detail,
    this.onTap,
    this.value,
    this.onChanged,
    this.color,
  });
  final IconData icon;
  final String title;
  final String? detail;
  final VoidCallback? onTap;
  final bool? value;
  final ValueChanged<bool>? onChanged;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return InkWell(
      onTap: value == null
          ? onTap
          : onChanged == null
              ? null
              : () => onChanged!(!value!),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 62),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
          child: Row(
            children: [
              Icon(icon, size: 24, color: color ?? p.text(p.leaf)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: FormText.option(p).copyWith(color: color)),
                    if (detail != null)
                      Text(detail!, style: FormText.detail(p)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (value != null)
                NatureSwitch(value: value!, onChanged: onChanged, label: title)
              else
                Icon(Icons.chevron_right_rounded, size: 24, color: p.muted),
            ],
          ),
        ),
      ),
    );
  }
}
