import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:egrado/services/error_reporter.dart';
import 'package:egrado/services/purchase_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

/// RevenueCat's public app keys, given at build time
/// (`--dart-define-from-file=config/release.json`). They are meant to ship
/// inside the app; the secret key only lives on the server.
const _appleKey = String.fromEnvironment('REVENUECAT_APPLE_KEY');
const _googleKey = String.fromEnvironment('REVENUECAT_GOOGLE_KEY');

/// RevenueCat's Test Store: pretend purchases on any device, without App
/// Store or Play setup. Debug builds only. To try the real stores' sandboxes
/// in a debug build, pass `--dart-define=REVENUECAT_TEST_KEY=`.
const _testKey = String.fromEnvironment(
  'REVENUECAT_TEST_KEY',
  defaultValue: 'test_YidNuvrHUmYeaQwoEabJEktMtnN',
);

/// Where `functions/` is deployed (close to the Philippines).
const kFunctionsRegion = 'asia-southeast1';

/// The entitlement set up in RevenueCat for Pro; `functions/pro.js` reads
/// the same one.
const kProEntitlement = 'egrado_pro';

/// The key to start RevenueCat with, or null where Pro can't be bought.
/// RevenueCat closes a release build that uses a Test Store key, so one is
/// never returned for those.
String? revenueCatKey({
  required TargetPlatform platform,
  required bool isWeb,
  required bool isDebug,
  required String appleKey,
  required String googleKey,
  required String testKey,
}) {
  if (isWeb) return null;
  final storeKey = switch (platform) {
    TargetPlatform.iOS || TargetPlatform.macOS => appleKey,
    TargetPlatform.android => googleKey,
    _ => null,
  };
  if (storeKey == null) return null;
  final key = isDebug && testKey.isNotEmpty ? testKey : storeKey;
  if (key.isEmpty || (!isDebug && key.startsWith('test_'))) return null;
  return key;
}

/// "14 days" for a free trial; null for no offer, or one that isn't free.
String? freeTrialText(IntroductoryPrice? offer) {
  if (offer == null || offer.price > 0) return null;
  final count = offer.cycles * offer.periodNumberOfUnits;
  final (length, unit) = switch (offer.periodUnit) {
    PeriodUnit.day => (count, 'day'),
    PeriodUnit.week => (count * 7, 'day'),
    PeriodUnit.month => (count, 'month'),
    PeriodUnit.year => (count, 'year'),
    PeriodUnit.unknown => (0, ''),
  };
  if (length <= 0) return null;
  return '$length $unit${length == 1 ? '' : 's'}';
}

/// RevenueCat, signed in as the eGrado account [uid], so a purchase
/// belongs to the account and follows it to other devices.
class RevenueCatPurchases implements PurchaseService {
  @visibleForTesting
  RevenueCatPurchases(this.uid, {required this._key, required this._syncPro});

  /// The store for [uid], or [NoPurchases] where there is none. The same
  /// one is given back while [uid] stays signed in.
  static PurchaseService forUser(String uid) {
    final key = revenueCatKey(
      platform: defaultTargetPlatform,
      isWeb: kIsWeb,
      isDebug: kDebugMode,
      appleKey: _appleKey,
      googleKey: _googleKey,
      testKey: kDebugMode ? _testKey : '',
    );
    if (key == null) return const NoPurchases();
    final current = _current;
    if (current != null && current.uid == uid) return current;
    final service = RevenueCatPurchases(uid, key: key, syncPro: _callSyncPro);
    _current = service;
    unawaited(service._signInEarly());
    return service;
  }

  static RevenueCatPurchases? _current;

  final String uid;
  final String _key;
  final Future<void> Function() _syncPro;
  Future<void>? _signedIn;

  @override
  bool get isAvailable => true;

  /// Signs in at launch, so a purchase the last run couldn't finish is
  /// finished now. Without a connection, the next store action tries again.
  Future<void> _signInEarly() async {
    try {
      await _signIn();
    } on Exception catch (e) {
      debugPrint('RevenueCat sign-in failed: $e');
    }
  }

  /// Every store action waits for this and stops if it fails; otherwise a
  /// purchase could go to whoever was signed in before.
  Future<void> _signIn() async {
    final signingIn = _signedIn ??= _startAs(uid);
    try {
      await signingIn;
    } on Exception {
      if (identical(_signedIn, signingIn)) _signedIn = null;
      rethrow;
    }
  }

  Future<void> _startAs(String uid) async {
    if (await Purchases.isConfigured) {
      await Purchases.logIn(uid);
    } else {
      await Purchases.configure(PurchasesConfiguration(_key)..appUserID = uid);
    }
  }

  @override
  Future<List<ProOffer>> offers() async {
    try {
      await _signIn();
      final offering = (await Purchases.getOfferings()).current;
      final trials = await _freeTrials([
        ?offering?.annual?.storeProduct,
        ?offering?.monthly?.storeProduct,
      ]);
      return [
        for (final (package, period) in [
          (offering?.annual, ProPeriod.yearly),
          (offering?.monthly, ProPeriod.monthly),
          (offering?.lifetime, ProPeriod.lifetime),
        ])
          if (package != null)
            ProOffer(
              id: package.identifier,
              period: period,
              price: package.storeProduct.priceString,
              amount: package.storeProduct.price,
              freeTrial: trials[package.storeProduct.identifier],
            ),
      ];
    } on Exception catch (e) {
      debugPrint('RevenueCat offers failed: $e');
      return const [];
    }
  }

  /// The free trials this teacher can have, by product. Google Play only
  /// lists the ones they can; the App Store lists them all, so there
  /// RevenueCat is asked. When in doubt none is promised.
  Future<Map<String, String>> _freeTrials(List<StoreProduct> products) async {
    final trials = {
      for (final product in products)
        product.identifier: ?freeTrialText(product.introductoryPrice),
    };
    if (trials.isEmpty || defaultTargetPlatform == TargetPlatform.android) {
      return trials;
    }
    try {
      final eligible = await Purchases.checkTrialOrIntroductoryPriceEligibility(
        [...trials.keys],
      );
      return {
        for (final MapEntry(key: id, value: text) in trials.entries)
          if (eligible[id]?.status ==
              IntroEligibilityStatus.introEligibilityStatusEligible)
            id: text,
      };
    } on Exception catch (e) {
      debugPrint('RevenueCat trial check failed: $e');
      return const {};
    }
  }

  @override
  Future<PurchaseOutcome> buy(ProOffer offer) => _purchase(() async {
    // Bought on another phone, perhaps in the other store, and not on the
    // account yet: paying again would charge them twice.
    if (_hasPro(await Purchases.getCustomerInfo())) {
      await _askServer();
      return PurchaseOutcome.done;
    }
    final offering = (await Purchases.getOfferings()).current;
    final package = offering?.getPackage(offer.id);
    if (package == null) return PurchaseOutcome.failed;
    final result = await Purchases.purchase(PurchaseParams.package(package));
    return _afterPaying(result.customerInfo);
  });

  @override
  Future<PurchaseOutcome> restore() => _purchase(
    () async => _afterRestoring(await Purchases.restorePurchases()),
  );

  @override
  Future<bool> showCustomerCenter() async {
    try {
      await _signIn();
      await RevenueCatUI.presentCustomerCenter();
    } on Exception catch (e) {
      debugPrint('RevenueCat Customer Center failed: $e');
      return false;
    }
    // They may have had a refund or restored something.
    await _askServer();
    return true;
  }

  @override
  Future<Uri?> manageUrl() async {
    try {
      await _signIn();
      final url = (await Purchases.getCustomerInfo()).managementURL;
      return url == null ? null : Uri.tryParse(url);
    } on Exception catch (e) {
      debugPrint('RevenueCat customer info failed: $e');
      return null;
    }
  }

  Future<PurchaseOutcome> _purchase(
    Future<PurchaseOutcome> Function() run,
  ) async {
    try {
      await _signIn();
      return await run();
    } on PlatformException catch (e, s) {
      return _failure(e, s);
    } on MissingPluginException catch (e) {
      debugPrint('RevenueCat is missing here: $e');
      return PurchaseOutcome.failed;
    }
  }

  Future<PurchaseOutcome> _afterPaying(CustomerInfo info) async {
    if (_hasPro(info)) {
      await _askServer();
      return PurchaseOutcome.done;
    }
    // Paid, but the product isn't attached to the entitlement.
    ErrorReporter.report(
      StateError('Purchase without $kProEntitlement'),
      StackTrace.current,
      reason: 'Pro was paid for but not unlocked',
    );
    return PurchaseOutcome.pending;
  }

  Future<PurchaseOutcome> _afterRestoring(CustomerInfo info) async {
    if (!_hasPro(info)) return PurchaseOutcome.nothingFound;
    await _askServer();
    return PurchaseOutcome.done;
  }

  static bool _hasPro(CustomerInfo info) =>
      info.entitlements.active.containsKey(kProEntitlement);

  /// Asks the server to copy the store's Pro onto the account now, rather
  /// than waiting for RevenueCat's notice. The notice still comes, so a
  /// failure here only delays Pro.
  Future<void> _askServer() async {
    try {
      await _syncPro();
    } on Exception catch (e, s) {
      ErrorReporter.report(e, s, reason: 'syncPro failed');
    }
  }

  static Future<void> _callSyncPro() =>
      FirebaseFunctions.instanceFor(region: kFunctionsRegion)
          .httpsCallable('syncPro')
          .call<void>();

  static PurchaseOutcome _failure(PlatformException e, StackTrace stack) {
    final code = PurchasesErrorHelper.getErrorCode(e);
    switch (code) {
      case PurchasesErrorCode.purchaseCancelledError:
        return PurchaseOutcome.cancelled;
      case PurchasesErrorCode.paymentPendingError:
        return PurchaseOutcome.pending;
      case PurchasesErrorCode.networkError:
      case PurchasesErrorCode.offlineConnectionError:
        debugPrint('RevenueCat is offline: ${e.message}');
      default:
        ErrorReporter.report(e, stack, reason: 'Purchase failed ($code)');
    }
    return PurchaseOutcome.failed;
  }
}
