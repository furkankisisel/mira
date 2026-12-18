import 'package:flutter_test/flutter_test.dart';
import 'package:mira/services/growth_service.dart';
import 'package:mira/services/premium_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mira/config/constants.dart';

void main() {
  // The rules of the subscription, as when it is on sale.
  setUpAll(() => AppConstants.subscriptionsEnabled = true);
  tearDownAll(() => AppConstants.subscriptionsEnabled = false);

  final now = DateTime(2026, 12, 15);

  bool ask({
    int days = 10,
    int opens = 10,
    DateTime? lastAsked,
    int times = 0,
  }) =>
      shouldAskForReview(
        now: now,
        firstOpen: now.subtract(Duration(days: days)),
        opens: opens,
        lastAsked: lastAsked,
        timesAsked: times,
      );

  test('asks people who have used Mira for a while', () {
    expect(ask(), isTrue);
  });

  test('waits for three days and five opens', () {
    expect(ask(days: 2), isFalse);
    expect(ask(opens: 4), isFalse);
  });

  test('asks at most three times, three months apart', () {
    expect(ask(lastAsked: now.subtract(const Duration(days: 30))), isFalse);
    expect(ask(lastAsked: now.subtract(const Duration(days: 91))), isTrue);
    expect(ask(times: 3), isFalse);
  });

  group('bonus premium days', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await PremiumManager.instance.init();
    });

    test('are given once per reason and capped at a month', () async {
      final premium = PremiumManager.instance;
      expect(premium.isPremium, isFalse);
      expect(await premium.grantBonusDays('a', days: 3), isTrue);
      expect(await premium.grantBonusDays('a', days: 3), isFalse);
      expect(premium.isPremium, isTrue);
      for (var i = 0; i < 20; i++) {
        await premium.grantBonusDays('b$i', days: 3);
      }
      final left = premium.bonusUntil!.difference(DateTime.now()).inDays;
      expect(left, inInclusiveRange(29, 30));
    });

    test('set aside reasons give nothing', () async {
      final premium = PremiumManager.instance;
      await premium.markBonusGiven(['old']);
      expect(await premium.grantBonusDays('old', days: 3), isFalse);
    });
  });
}
