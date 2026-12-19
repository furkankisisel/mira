import 'dart:io' show SocketException;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'account_deletion_api.dart';
import 'profile_repository.dart';
import '../../core/language_manager.dart';
import '../../services/premium_manager.dart';

class AuthRepository extends ChangeNotifier {
  AuthRepository._();
  static final AuthRepository instance = AuthRepository._();

  static const _prefGuestKey = 'auth_is_guest';

  static const String _webClientId =
      '593291053883-6do8ebqpuckulj7pgntk9cnmlbpod4fb.apps.googleusercontent.com';

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId: _webClientId,
    scopes: <String>[
      'email',
      'profile',
      'https://www.googleapis.com/auth/drive.appdata',
    ],
  );

  GoogleSignInAccount? _account;
  bool _isGuest = false;
  String? _lastError;
  FirebaseAuth? get _firebaseAuth {
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      // Firebase not initialized in this context (e.g., widget tests)
      return null;
    }
  }

  GoogleSignInAccount? get account => _account;
  String? get lastError => _lastError;

  /// The signed-in user, when they came in with Apple.
  User? get _appleUser {
    final user = _firebaseAuth?.currentUser;
    final apple =
        user?.providerData.any((p) => p.providerId == 'apple.com') ?? false;
    return apple ? user : null;
  }

  /// Signed in with Google or Apple; a guest has no account.
  bool get hasAccount => _account != null || _appleUser != null;
  String? get email => _account?.email ?? _appleUser?.email;

  bool get isSignedIn => hasAccount || _isGuest;

  Future<void> initialize() async {
    try {
      // Restore guest state
      final prefs = await SharedPreferences.getInstance();
      _isGuest = prefs.getBool(_prefGuestKey) ?? false;

      // Firebase brings a saved user back a moment after it starts.
      try {
        await _firebaseAuth
            ?.authStateChanges()
            .first
            .timeout(const Duration(seconds: 3));
      } catch (_) {}

      // Try silent Google Sign-In
      _account = await _googleSignIn.signInSilently();
      notifyListeners();
    } catch (_) {
      // ignore
    }
  }

  /// Headers for calling Google APIs, or null when nobody is signed in.
  /// Throws a [SocketException] when the token cannot be fetched offline.
  Future<Map<String, String>?> getAuthHeaders() async {
    final acc = _account ?? await _googleSignIn.signInSilently();
    if (acc == null) return null;
    _account = acc;
    try {
      return await acc.authHeaders;
    } on PlatformException catch (e) {
      debugPrint('Error getting auth headers: ${e.code}');
      if (e.code == GoogleSignIn.kNetworkError) {
        throw const SocketException('Google sign-in is offline');
      }
      return null;
    }
  }

  Future<GoogleSignInAccount?> signIn() async {
    try {
      _account = await _googleSignIn.signIn();
      if (_account == null) return null;

      // Ensure guest mode is off if we sign in with Google
      if (_isGuest) {
        _isGuest = false;
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_prefGuestKey);
      }

      // Exchange Google tokens for Firebase credential
      final googleAuth = await _account!.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // If an anonymous Firebase user exists, try linking; otherwise sign in
      // Someone who came in with Apple uses Google only for Drive backups;
      // their Firebase user, and with it their rooms, stays.
      final fbAuth = _firebaseAuth;
      if (_appleUser != null) {
        notifyListeners();
        return _account;
      }
      if (fbAuth != null) {
        try {
          final current = fbAuth.currentUser;
          if (current != null && current.isAnonymous) {
            await current.linkWithCredential(credential);
          } else {
            await fbAuth.signInWithCredential(credential);
          }
        } on FirebaseAuthException catch (e) {
          // If the credential is already in use, fall back to a direct sign-in
          if (e.code == 'credential-already-in-use' ||
              e.code == 'account-exists-with-different-credential') {
            await fbAuth.signInWithCredential(credential);
          } else {
            rethrow;
          }
        }
      }

      // If sign-in succeeded, persist profile info locally for display
      try {
        final repo = ProfileRepository.instance;
        final acc = _account!;
        final display =
            (acc.displayName != null && acc.displayName!.trim().isNotEmpty)
                ? acc.displayName!
                : acc.email;
        await repo.setName(display);
        await repo.setAvatarUrl(acc.photoUrl);
      } catch (_) {
        // ignore storage errors
      }

      notifyListeners();
      return _account;
    } on PlatformException catch (e) {
      debugPrint('Google Sign-In PlatformException: ${e.code} - ${e.message}');
      // Map common Google Play Services errors to clearer messages.
      final raw = '${e.code}: ${e.message ?? ''}'.toLowerCase();
      if (e.code == 'sign_in_failed' && (e.message?.contains('10:') ?? false)) {
        _lastError = !LanguageManager.isTr
            ? 'Google sign-in is not configured correctly (ApiException 10).\n'
                'The SHA-1 fingerprint is probably missing from Firebase or wrong.\n'
                'Add your Android debug/release SHA-1 under Firebase Project Settings > your Android app and download google-services.json again.'
            : 'Google giriş yapılandırma hatası (ApiException 10).\n'
                'Büyük olasılıkla SHA-1 parmak izi Firebase\'e ekli değil veya yanlış.\n'
                'Lütfen Android debug/release SHA-1\'ınızı Firebase Project Settings > Android uygulamanıza ekleyin ve google-services.json dosyasını yeniden indirin.';
      } else {
        _lastError = LanguageManager.isTr
            ? 'Google giriş hatası: $raw'
            : 'Google sign-in error: $raw';
      }
      notifyListeners();
      return null;
    } catch (e, st) {
      debugPrint('Google Sign-In unexpected error: $e\n$st');
      _lastError = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Sign in with Apple, on iPhone and iPad. False when it did not happen;
  /// [lastError] stays null when the user just closed the sheet.
  Future<bool> signInWithApple() async {
    _lastError = null;
    final fbAuth = _firebaseAuth;
    if (fbAuth == null) return false;
    final provider = AppleAuthProvider()
      ..addScope('email')
      ..addScope('name');
    try {
      final current = fbAuth.currentUser;
      if (current != null && current.isAnonymous) {
        try {
          await current.linkWithProvider(provider);
        } on FirebaseAuthException catch (e) {
          // This Apple account already has a Mira user: go to that one.
          final credential = e.credential;
          if (e.code != 'credential-already-in-use' || credential == null) {
            rethrow;
          }
          await fbAuth.signInWithCredential(credential);
        }
      } else {
        await fbAuth.signInWithProvider(provider);
      }
      _isGuest = false;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefGuestKey);
      try {
        final name = fbAuth.currentUser?.displayName?.trim() ?? '';
        if (name.isNotEmpty) await ProfileRepository.instance.setName(name);
      } catch (_) {}
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('Apple sign-in: ${e.code} - ${e.message}');
      if (!_isCanceled(e)) {
        _lastError = LanguageManager.isTr
            ? 'Apple ile giriş yapılamadı (${e.code}).'
            : 'Could not sign in with Apple (${e.code}).';
      }
    } catch (e) {
      debugPrint('Apple sign-in: $e');
      _lastError = e.toString();
    }
    notifyListeners();
    return false;
  }

  static bool _isCanceled(FirebaseAuthException e) =>
      e.code == 'canceled' || e.code == 'web-context-canceled';

  /// Apple asks that deleting an account also takes back its Apple token,
  /// which needs one more confirmation from the user.
  Future<void> _revokeApple() async {
    final user = _appleUser;
    if (user == null || defaultTargetPlatform != TargetPlatform.iOS) return;
    try {
      final result = await user.reauthenticateWithProvider(AppleAuthProvider());
      final code = result.additionalUserInfo?.authorizationCode;
      if (code != null) {
        await _firebaseAuth!.revokeTokenWithAuthorizationCode(code);
      }
    } on FirebaseAuthException catch (e) {
      if (_isCanceled(e)) rethrow;
      debugPrint('Apple token not revoked: ${e.code}');
    }
  }

  Future<void> signInAnonymously() async {
    try {
      _isGuest = true;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefGuestKey, true);

      // Also sign in to Firebase anonymously for backend features if needed
      final fbAuth = _firebaseAuth;
      if (fbAuth != null) {
        try {
          await fbAuth.signInAnonymously();
        } catch (_) {
          // Ignore firebase errors for guest mode if strictly local
        }
      }

      // Set default profile
      try {
        final repo = ProfileRepository.instance;
        await repo.setName(LanguageManager.isTr ? 'Misafir' : 'Guest');
        await repo.setAvatarUrl(null);
      } catch (_) {}

      notifyListeners();
    } catch (e) {
      _lastError = e.toString();
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    try {
      // Clear guest state
      if (_isGuest) {
        _isGuest = false;
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_prefGuestKey);
      }

      // Sign out from Firebase and revoke Google session
      final fbAuth = _firebaseAuth;
      if (fbAuth != null) {
        await fbAuth.signOut();
      }
      if (_account != null) await _googleSignIn.disconnect();

      // Clear premium status on logout
      try {
        if (PremiumManager.instance.isPremium) {
          await PremiumManager.instance.setPremium(false);
          debugPrint('[Auth] Cleared premium status on logout');
        }
      } catch (_) {}
    } catch (_) {}
    _account = null;
    _lastError = null;
    notifyListeners();
  }

  /// Deletes the signed-in user's account on the server, then signs out.
  /// Throws when the server did not delete the account.
  Future<void> deleteAccount() async {
    await _revokeApple();
    final idToken = await _firebaseAuth?.currentUser?.getIdToken();
    if (idToken == null) throw StateError('Not signed in');
    await requestAccountDeletion(idToken);
    await signOut();
  }

  /// Asks the user for access to the app's private Drive folder.
  Future<bool> requestDriveAppDataScope() async {
    try {
      return await _googleSignIn.requestScopes([
        'https://www.googleapis.com/auth/drive.appdata',
      ]);
    } catch (e) {
      debugPrint('Error requesting Drive scope: $e');
      return false;
    }
  }

  /// Clears the token cache to force a fresh token on next request
  Future<void> clearTokenCache() async {
    try {
      await _account?.clearAuthCache();
    } catch (e) {
      debugPrint('Error clearing token cache: $e');
    }
  }
}
