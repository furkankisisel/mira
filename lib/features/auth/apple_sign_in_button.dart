import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/language_manager.dart';
import '../profile/auth_repository.dart';

/// Whether this device offers Sign in with Apple.
bool get offersAppleSignIn => defaultTargetPlatform == TargetPlatform.iOS;

/// Signs in with Apple and says so when it could not.
Future<void> signInWithApple(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final signedIn = await AuthRepository.instance.signInWithApple();
  final error = AuthRepository.instance.lastError;
  if (!signedIn && error != null) {
    messenger.showSnackBar(SnackBar(content: Text(error)));
  }
}

/// Apple's black (or, at night, white) sign-in button; nothing elsewhere.
class AppleSignInButton extends StatelessWidget {
  const AppleSignInButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (!offersAppleSignIn) return const SizedBox.shrink();
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: () => signInWithApple(context),
        icon: const Icon(Icons.apple, size: 24),
        label: Text(LanguageManager.isTr
            ? 'Apple ile giriş yap'
            : 'Sign in with Apple'),
        style: FilledButton.styleFrom(
          backgroundColor: dark ? Colors.white : Colors.black,
          foregroundColor: dark ? Colors.black : Colors.white,
          minimumSize: const Size(0, 52),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
