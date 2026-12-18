import 'package:flutter_test/flutter_test.dart';
import 'package:mira/config/constants.dart';
import 'package:mira/services/iap_service.dart';
import 'package:mira/services/premium_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // The rules of the subscription, as when it is on sale.
  setUpAll(() => AppConstants.subscriptionsEnabled = true);
  tearDownAll(() => AppConstants.subscriptionsEnabled = false);

  final premium = PremiumManager.instance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await premium.init();
  });

  test('bought premium survives a restart without an admin claim', () async {
    await premium.setPremium(
      true,
      expiryDate: DateTime.now().add(const Duration(days: 30)),
      fromStore: true,
    );
    await premium.init();
    await premium.syncAdminPremium(false);
    expect(premium.isPremium, isTrue);
  });

  test('admin premium follows the claim', () async {
    await premium.syncAdminPremium(true);
    expect(premium.isPremium, isTrue);
    await premium.init();
    await premium.syncAdminPremium(false);
    expect(premium.isPremium, isFalse);
  });

  test('bought premium still ends on its expiry date and at sign-out',
      () async {
    await premium.setPremium(
      true,
      expiryDate: DateTime.now().subtract(const Duration(days: 1)),
      fromStore: true,
    );
    expect(premium.isPremium, isFalse);

    await premium.setPremium(
      true,
      expiryDate: DateTime.now().add(const Duration(days: 30)),
      fromStore: true,
    );
    await premium.setPremium(false);
    expect(premium.isPremium, isFalse);
  });

  test('expiry covers the period that contains now', () {
    final bought = DateTime(2026, 1, 1);
    DateTime? expiry(String id, DateTime now) => subscriptionExpiry(
          productId: id,
          transactionDate: '${bought.millisecondsSinceEpoch}',
          now: now,
        );
    const month = AppConstants.monthlyProductId;

    expect(expiry(month, bought), bought.add(const Duration(days: 44)));
    // Opening the app later in the same period does not extend it.
    expect(expiry(month, DateTime(2026, 2, 1)),
        bought.add(const Duration(days: 44)));
    // Still active after the first period: it was renewed.
    expect(expiry(month, DateTime(2026, 2, 20)),
        bought.add(const Duration(days: 74)));
    expect(expiry(AppConstants.yearlyProductId, bought),
        bought.add(const Duration(days: 379)));
    expect(expiry('other', bought), isNull);
  });
}
