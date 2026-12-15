import 'package:flutter/material.dart';
import 'package:mira/l10n/app_localizations.dart';

import '../services/premium_manager.dart';
import '../services/growth_service.dart';
import '../core/language_manager.dart';
import 'subscription_screen.dart';
import '../design_system/components/primary_gradient_button.dart';
import '../design_system/components/gradient_background.dart';

/// Widgets to gate premium-only features.
/// Displays the child if the user is premium, otherwise shows an upsell dialog/UI.

class PremiumGate extends StatelessWidget {
  /// The widget to display if the user is premium.
  final Widget child;

  /// The widget to display if the user is NOT premium (optional upsell).
  /// If null, will show a default premium dialog.
  final Widget? nonPremiumFallback;

  /// Called when the user taps the premium CTA in the upsell.
  final VoidCallback? onPremiumTapped;

  const PremiumGate({
    super.key,
    required this.child,
    this.nonPremiumFallback,
    this.onPremiumTapped,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: PremiumManager.instance.premiumStatusStream,
      initialData: PremiumManager.instance.isPremium,
      builder: (context, snapshot) {
        final isPremium = snapshot.data ?? false;

        if (isPremium) {
          return child;
        }

        if (nonPremiumFallback != null) {
          return nonPremiumFallback!;
        }

        // Default upsell widget
        return _DefaultPremiumUpsell(onTapped: onPremiumTapped);
      },
    );
  }
}

class _DefaultPremiumUpsell extends StatelessWidget {
  final VoidCallback? onTapped;

  const _DefaultPremiumUpsell({this.onTapped});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GradientBackground(
      baseColor: scheme.primary,
      opacity: 0.15,
      borderRadius: BorderRadius.circular(12),
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: scheme.outlineVariant.withOpacity(0.5)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.workspace_premium, size: 32),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context).thisFeatureIsPremium,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            PrimaryGradientButton(
              onPressed: onTapped ??
                  () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const SubscriptionScreen()),
                      ),
              child: Text(AppLocalizations.of(context).becomePremium),
            ),
          ],
        ),
      ),
    );
  }
}

/// Helper function: show premium feature dialog.
/// Call this when a user tries to access a premium feature but isn't premium.
/// If onUpgradeTapped is not provided, navigates to SubscriptionScreen by default.
Future<void> showPremiumDialog(
  BuildContext context, {
  VoidCallback? onUpgradeTapped,
  String source = 'feature',
}) async {
  GrowthService.instance.log('paywall_prompt', {'source': source});
  await showDialog<void>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        title: Text(AppLocalizations.of(context).premiumFeature),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_leadFor(source) ??
                AppLocalizations.of(context).mustBePremiumToUse),
            const SizedBox(height: 12),
            Text(AppLocalizations.of(context).premiumBenefits),
            const SizedBox(height: 8),
            Bullet(AppLocalizations.of(context).featureAdvancedHabits),
            Bullet(AppLocalizations.of(context).featureVisionCreation),
            Bullet(AppLocalizations.of(context).featureAdvancedFinance),
            Bullet(AppLocalizations.of(context).featurePremiumThemes),
            Bullet(AppLocalizations.of(context).featureBackup),
            Bullet(AppLocalizations.of(context).featureAiBioClock),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context).freeTrial14Days,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(AppLocalizations.of(context).later),
          ),
          PrimaryGradientButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              if (onUpgradeTapped != null) {
                onUpgradeTapped();
              } else {
                Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => SubscriptionScreen(source: source)),
                );
              }
            },
            child: Text(AppLocalizations.of(context).becomePremiumShort),
          ),
        ],
      );
    },
  );
}

/// A first sentence about what the person just reached for.
String? _leadFor(String source) {
  final tr = LanguageManager.isTr;
  return switch (source) {
    'theme' => tr
        ? 'Bu tema ve manzarası Premium ile açılır.'
        : 'This theme and its landscape come with Premium.',
    'vision' => tr
        ? 'Daha fazla vizyon Premium ile gelir.'
        : 'More visions come with Premium.',
    'finance' => tr
        ? 'Aylık bütçe ve analiz Premium ile açılır.'
        : 'Monthly budget and analysis come with Premium.',
    'backup' => tr
        ? 'Verilerini yedeklemek Premium ile açılır.'
        : 'Backing up your data comes with Premium.',
    'timer' => tr
        ? 'Bu zamanlayıcı özelliği Premium ile açılır.'
        : 'This timer feature comes with Premium.',
    _ => null,
  };
}

class Bullet extends StatelessWidget {
  final String text;

  const Bullet(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Text('• ', style: TextStyle(fontSize: 16)),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

/// Helper: Check if user is premium before proceeding with an action.
/// Shows a premium dialog if not premium and returns false.
/// User can tap "Premium Ol" to navigate to SubscriptionScreen.
Future<bool> requirePremium(
  BuildContext context, {
  String source = 'feature',
}) async {
  if (PremiumManager.instance.isPremium) {
    return true;
  }

  // Show dialog - if user taps "Premium Ol", they'll be navigated to SubscriptionScreen
  await showPremiumDialog(context, source: source);
  return false;
}
