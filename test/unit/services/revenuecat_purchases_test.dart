import 'package:egrado/services/purchase_service.dart';
import 'package:egrado/services/revenuecat_purchases.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// RevenueCat's native side, answering with what the test set.
class _Native {
  _Native() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final name in ['purchases_flutter', 'purchases_ui_flutter']) {
      final channel = MethodChannel(name);
      messenger.setMockMethodCallHandler(channel, _answer);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    }
  }

  final calls = <MethodCall>[];
  bool configured = false;
  bool hasPro = true;

  /// Whether paying unlocks the entitlement.
  bool unlocks = true;
  IntroEligibilityStatus eligibility =
      IntroEligibilityStatus.introEligibilityStatusEligible;

  /// Thrown by the method with the same name.
  final errors = <String, PlatformException>{};

  List<String> get names => [for (final c in calls) c.method];

  Future<Object?> _answer(MethodCall call) async {
    calls.add(call);
    final error = errors[call.method];
    if (error != null) throw error;
    return switch (call.method) {
      'isConfigured' => configured,
      'setupPurchases' => () {
        configured = true;
        return null;
      }(),
      'logIn' => {'customerInfo': _info, 'created': false},
      'getCustomerInfo' || 'restorePurchases' => _info,
      'getOfferings' => {
        'all': {'default': _offering},
        'current': _offering,
      },
      'checkTrialOrIntroductoryPriceEligibility' => {
        'yearly': {'status': eligibility.index, 'description': ''},
      },
      'purchasePackage' => () {
        hasPro = unlocks;
        return {
          'customerInfo': _info,
          'productIdentifier': 'yearly',
          'transaction': {
            'transactionIdentifier': '1',
            'productIdentifier': 'yearly',
            'purchaseDate': '2026-12-18T00:00:00Z',
          },
        };
      }(),
      _ => null,
    };
  }

  static const _context = {'offeringIdentifier': 'default'};

  static Map<String, Object?> _package(
    String id,
    String type,
    String product,
    double price, {
    Map<String, Object?>? trial,
  }) => {
    'identifier': id,
    'packageType': type,
    'presentedOfferingContext': _context,
    'product': {
      'identifier': product,
      'description': '',
      'title': product,
      'price': price,
      'priceString': '₱${price.toStringAsFixed(2)}',
      'currencyCode': 'PHP',
      'productCategory': 'SUBSCRIPTION',
      'introPrice': trial,
    },
  };

  static final _annual = _package(
    r'$rc_annual',
    'ANNUAL',
    'yearly',
    499,
    trial: {
      'price': 0,
      'priceString': '₱0.00',
      'period': 'P2W',
      'cycles': 1,
      'periodUnit': 'WEEK',
      'periodNumberOfUnits': 2,
    },
  );
  static final _monthly = _package(r'$rc_monthly', 'MONTHLY', 'monthly', 79);

  static final _offering = {
    'identifier': 'default',
    'serverDescription': '',
    'metadata': <String, Object>{},
    'availablePackages': [_annual, _monthly],
    'annual': _annual,
    'monthly': _monthly,
  };

  Map<String, Object?> get _info {
    final pro = {
      'identifier': kProEntitlement,
      'isActive': true,
      'willRenew': true,
      'latestPurchaseDate': '2026-12-18T00:00:00Z',
      'originalPurchaseDate': '2026-12-18T00:00:00Z',
      'productIdentifier': 'yearly',
      'isSandbox': true,
      'ownershipType': 'PURCHASED',
      'store': 'TEST_STORE',
      'periodType': 'NORMAL',
      'verification': 'NOT_REQUESTED',
    };
    final entitlements = {if (hasPro) kProEntitlement: pro};
    return {
      'entitlements': {
        'all': entitlements,
        'active': entitlements,
        'verification': 'NOT_REQUESTED',
      },
      'allPurchaseDates': <String, String?>{},
      'activeSubscriptions': <String>[],
      'allPurchasedProductIdentifiers': <String>[],
      'nonSubscriptionTransactions': <Object>[],
      'firstSeen': '2026-12-18T00:00:00Z',
      'originalAppUserId': 't1',
      'allExpirationDates': <String, String?>{},
      'requestDate': '2026-12-18T00:00:00Z',
    };
  }
}

PlatformException _error(PurchasesErrorCode code) =>
    PlatformException(code: '${code.index}', message: code.name);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Native native;
  late int syncs;
  late RevenueCatPurchases store;

  setUp(() {
    native = _Native();
    syncs = 0;
    store = RevenueCatPurchases('t1', key: 'key', syncPro: () async => syncs++);
  });

  Future<ProOffer> yearly() async => (await store.offers()).first;

  group('the plans', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('are yearly then monthly, at the store prices', () async {
      final offers = await store.offers();
      expect(
        [for (final o in offers) o.period],
        [ProPeriod.yearly, ProPeriod.monthly],
      );
      expect(offers.first.priceText, '₱499.00 a year');
      expect(yearlySavingPercent(offers), 47);
    });

    test('show the free trial Google Play lists', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final offers = await store.offers();
      expect(offers.first.freeTrial, '14 days');
      expect(offers.last.freeTrial, isNull);
    });

    test(
      'on iPhone, show the trial only to teachers who can have it',
      () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        for (final (status, trial) in [
          (IntroEligibilityStatus.introEligibilityStatusEligible, '14 days'),
          (IntroEligibilityStatus.introEligibilityStatusIneligible, null),
          (IntroEligibilityStatus.introEligibilityStatusUnknown, null),
        ]) {
          native.eligibility = status;
          expect((await yearly()).freeTrial, trial, reason: status.name);
        }
      },
    );

    test('still show when the trial check fails', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      native.errors['checkTrialOrIntroductoryPriceEligibility'] = _error(
        PurchasesErrorCode.networkError,
      );
      final offers = await store.offers();
      expect(offers, hasLength(2));
      expect(offers.first.freeTrial, isNull);
    });
  });

  test('a free trial reads as a length; a discount is not one', () {
    IntroductoryPrice offer(PeriodUnit unit, int count, {double price = 0}) =>
        IntroductoryPrice(price, '', '', 1, unit, count);
    expect(freeTrialText(offer(PeriodUnit.week, 2)), '14 days');
    expect(freeTrialText(offer(PeriodUnit.day, 1)), '1 day');
    expect(freeTrialText(offer(PeriodUnit.month, 1)), '1 month');
    expect(freeTrialText(offer(PeriodUnit.month, 1, price: 49)), isNull);
    expect(freeTrialText(offer(PeriodUnit.unknown, 1)), isNull);
    expect(freeTrialText(null), isNull);
  });

  group('buying', () {
    test('pays for the plan, then has the server copy it', () async {
      native.hasPro = false;
      final offer = await yearly();
      expect(await store.buy(offer), PurchaseOutcome.done);
      expect(native.names, contains('purchasePackage'));
      expect(syncs, 1);
    });

    test('never charges again when the store already has Pro', () async {
      final offer = await yearly();
      expect(await store.buy(offer), PurchaseOutcome.done);
      expect(native.names, isNot(contains('purchasePackage')));
      expect(syncs, 1);
    });

    test('paid without the entitlement never says it failed', () async {
      native
        ..hasPro = false
        ..unlocks = false;
      expect(await store.buy(await yearly()), PurchaseOutcome.pending);
    });
  });

  test('a restore that found no Pro is not a success', () async {
    native.hasPro = false;
    expect(await store.restore(), PurchaseOutcome.nothingFound);
  });

  group('signing in', () {
    test('switches RevenueCat to this account when it is running', () async {
      native.configured = true;
      await store.restore();
      expect(native.names, containsAllInOrder(['logIn', 'restorePurchases']));
      expect(native.names, isNot(contains('setupPurchases')));
    });

    test(
      'failing stops the purchase, and the next try signs in again',
      () async {
        native
          ..configured = true
          ..errors['logIn'] = _error(PurchasesErrorCode.networkError);
        expect(await store.restore(), PurchaseOutcome.failed);
        expect(native.names, isNot(contains('restorePurchases')));

        native.errors.clear();
        expect(await store.restore(), PurchaseOutcome.done);
      },
    );
  });

  test('store errors become outcomes', () async {
    for (final (code, outcome) in [
      (PurchasesErrorCode.purchaseCancelledError, PurchaseOutcome.cancelled),
      (PurchasesErrorCode.paymentPendingError, PurchaseOutcome.pending),
      (PurchasesErrorCode.networkError, PurchaseOutcome.failed),
      (PurchasesErrorCode.storeProblemError, PurchaseOutcome.failed),
    ]) {
      native.errors['restorePurchases'] = _error(code);
      expect(await store.restore(), outcome, reason: code.name);
    }
  });

  test('a server that cannot be reached only delays Pro', () async {
    store = RevenueCatPurchases(
      't1',
      key: 'key',
      syncPro: () => throw Exception('offline'),
    );
    expect(await store.restore(), PurchaseOutcome.done);
  });

  test(
    'Customer Center syncs after it closes, or says it cannot open',
    () async {
      expect(await store.showCustomerCenter(), isTrue);
      expect(syncs, 1);
      native.errors['presentCustomerCenter'] = _error(
        PurchasesErrorCode.configurationError,
      );
      expect(await store.showCustomerCenter(), isFalse);
      expect(syncs, 1);
    },
  );

  group('the key', () {
    String? key({
      TargetPlatform platform = TargetPlatform.android,
      bool isWeb = false,
      bool isDebug = false,
      String google = 'goog_1',
      String test = 'test_1',
    }) => revenueCatKey(
      platform: platform,
      isWeb: isWeb,
      isDebug: isDebug,
      appleKey: 'appl_1',
      googleKey: google,
      testKey: test,
    );

    test('is the Test Store in debug builds, unless it is turned off', () {
      expect(key(isDebug: true), 'test_1');
      expect(key(isDebug: true, test: ''), 'goog_1');
    });

    test('is the platform store in release builds', () {
      expect(key(), 'goog_1');
      expect(key(platform: TargetPlatform.iOS), 'appl_1');
    });

    test('is never a Test Store key in release builds', () {
      expect(key(google: 'test_1'), isNull);
      expect(key(google: ''), isNull);
    });

    test('is missing where there is no store', () {
      expect(key(isWeb: true, isDebug: true), isNull);
      expect(key(platform: TargetPlatform.linux, isDebug: true), isNull);
    });
  });
}
