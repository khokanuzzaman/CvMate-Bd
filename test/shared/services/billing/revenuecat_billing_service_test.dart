import 'package:careermatebd/shared/services/billing/billing_models.dart';
import 'package:careermatebd/shared/services/billing/revenuecat_billing_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const MethodChannel _channel = MethodChannel('purchases_flutter');

/// RevenueCat's CustomerInfo JSON, with or without the active Pro
/// entitlement.
Map<String, Object?> _customerInfo({required bool pro}) {
  final entitlements = <String, Object?>{
    if (pro)
      BillingConstants.proEntitlementId: {
        'identifier': BillingConstants.proEntitlementId,
        'isActive': true,
        'willRenew': false,
        'latestPurchaseDate': '2026-12-08T00:00:00Z',
        'originalPurchaseDate': '2026-12-08T00:00:00Z',
        'productIdentifier': 'rc_promo_pro_monthly',
        'isSandbox': true,
      },
  };
  return {
    'entitlements': {'all': entitlements, 'active': entitlements},
    'allPurchaseDates': <String, Object?>{},
    'activeSubscriptions': <Object?>[],
    'allPurchasedProductIdentifiers': <Object?>[],
    'nonSubscriptionTransactions': <Object?>[],
    'firstSeen': '2026-12-01T00:00:00Z',
    'originalAppUserId': 'u1',
    'allExpirationDates': <String, Object?>{},
    'requestDate': '2026-12-08T00:00:00Z',
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null),
  );

  test(
    'restore decides on fresh CustomerInfo, not the stale cache the '
    'restore returned (Pro granted in RevenueCat, no store receipt)',
    () async {
      // No receipt on the device: restorePurchases() answers with RevenueCat's
      // cached CustomerInfo from before the grant; only a fetch after the
      // cache is invalidated sees it.
      final calls = <String>[];
      var cacheValid = true;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, (call) async {
            calls.add(call.method);
            switch (call.method) {
              case 'restorePurchases':
                return _customerInfo(pro: false);
              case 'invalidateCustomerInfoCache':
                cacheValid = false;
                return null;
              case 'getCustomerInfo':
                return _customerInfo(pro: !cacheValid);
              default:
                return null;
            }
          });

      final outcome = await RevenueCatBillingService(
        apiKey: 'test_key',
      ).restore(uid: 'u1');

      expect(outcome.status, PurchaseStatus.completed);
      expect(outcome.hasPro, isTrue);
      expect(
        calls.indexOf('invalidateCustomerInfoCache'),
        lessThan(calls.indexOf('getCustomerInfo')),
      );
    },
  );
}
