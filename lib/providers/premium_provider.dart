import 'dart:async';

import 'package:flutter/material.dart';
import '../services/premium_manager.dart';
import '../services/premium_service.dart';

class PremiumProvider extends ChangeNotifier {
  PremiumProvider() {
    _storeSub = PremiumManager.instance.premiumStatusStream
        .listen((_) => notifyListeners());
  }

  late final StreamSubscription<bool> _storeSub;
  final PremiumService _service = PremiumService();

  bool _isPremium = false;
  bool _loading = false;

  /// Premium granted by an admin (Firebase claim) or bought in the store.
  bool get isPremium => _isPremium || PremiumManager.instance.isPremium;
  bool get isLoading => _loading;

  /// App açıldığında çağrılır
  Future<void> loadPremiumStatus() async {
    _loading = true;
    notifyListeners();

    try {
      _isPremium = await _service.checkIsPremium();
    } catch (_) {
      _isPremium = false;
    }

    _loading = false;
    notifyListeners();
  }

  /// Firebase'ten premium verildiğinde manuel refresh
  Future<void> refreshPremium() async {
    _isPremium = await _service.checkIsPremium(forceRefresh: true);
    notifyListeners();
  }

  @override
  void dispose() {
    _storeSub.cancel();
    super.dispose();
  }

  /// Logout olunca
  void reset() {
    _isPremium = false;
    _loading = false;
    notifyListeners();
  }
}
