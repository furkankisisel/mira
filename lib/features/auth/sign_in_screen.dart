import 'package:flutter/material.dart';
import '../../core/language_manager.dart';
import '../profile/auth_repository.dart';
import 'apple_sign_in_button.dart';
import 'package:mira/l10n/app_localizations.dart';

/// First-run sign-in screen that requires Google account login
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _loading = false;
  String? _error;

  Future<void> _handleSignIn() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final acc = await AuthRepository.instance.signIn();
    if (!mounted) return;
    if (acc == null) {
      setState(() {
        _error = AuthRepository.instance.lastError ??
            AppLocalizations.of(context).signInFailed;
        _loading = false;
      });
      return;
    }
    // On success, navigator will be rebuilt by main wrapper due to auth listener
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(
                Icons.account_circle,
                size: 80,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                offersAppleSignIn
                    ? (LanguageManager.isTr ? 'Giriş yap' : 'Sign in')
                    : AppLocalizations.of(context).signInWithGoogleTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                offersAppleSignIn
                    ? (LanguageManager.isTr
                        ? 'Odalar için giriş yap ya da misafir olarak devam et.'
                        : 'Sign in to use rooms, or continue as a guest.')
                    : AppLocalizations.of(context).signInWithGoogleDesc,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                    textAlign: TextAlign.center,
                  ),
                ),
              if (offersAppleSignIn) ...[
                const AppleSignInButton(),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _loading ? null : _handleSignIn,
                  icon: const Icon(Icons.login),
                  label: Text(
                    AppLocalizations.of(context).signInWithGoogleButton,
                  ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: _loading
                      ? null
                      : () {
                          AuthRepository.instance.signInAnonymously();
                        },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    AppLocalizations.of(context).continueAsGuest,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
