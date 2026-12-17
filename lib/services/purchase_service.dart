import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// RevenueCat's public app keys, given at build time
/// (`--dart-define-from-file=config/release.json`). They are meant to ship
/// inside the app; the secret key only lives on the server.
const _appleKey = String.fromEnvironment('REVENUECAT_APPLE_KEY');
const _googleKey = String.fromEnvironment('REVENUECAT_GOOGLE_KEY');

/// Where `functions/` is deployed (close to the Philippines).
const kFunctionsRegion = 'asia-southeast1';

/// One way to buy Pro, as the store sells it.
@immutable
class ProOffer {
  const ProOffer({
    required this.id,
    required this.isYearly,
    required this.price,
  });

  /// The store package's identifier.
  final String id;
  final bool isYearly;

  /// The store's own price text, in the teacher's currency ("₱499.00").
  final String price;

  String get label => isYearly ? 'Yearly' : 'Monthly';
  String get per => isYearly ? 'a year' : 'a month';
}

/// How a purchase or restore went.
enum PurchaseOutcome {
  /// Paid or restored; Pro arrives on the account shortly.
  done,

  /// The teacher closed the store's sheet.
  cancelled,

  /// Nothing to restore.
  nothingFound,

  /// The store or the connection failed.
  failed,
}

/// Buying Pro in the App Store or Google Play. Pro itself always comes
/// from the account in Firestore, written by the server, so this only
/// starts purchases and asks the server to look again.
abstract interface class PurchaseService {
  /// False in the browser and in builds without store keys.
  bool get isAvailable;

  /// The ways to buy Pro, yearly first. Empty when the store can't be
  /// reached or nothing is set up for sale.
  Future<List<ProOffer>> offers();

  Future<PurchaseOutcome> buy(ProOffer offer);

  /// Brings back Pro bought earlier with the same store account.
  Future<PurchaseOutcome> restore();

  /// The store's page for cancelling or changing the subscription.
  Future<Uri?> manageUrl();
}

/// No store: the browser, tests and builds without keys.
class NoPurchases implements PurchaseService {
  const NoPurchases();

  @override
  bool get isAvailable => false;

  @override
  Future<List<ProOffer>> offers() async => const [];

  @override
  Future<PurchaseOutcome> buy(ProOffer offer) async => PurchaseOutcome.failed;

  @override
  Future<PurchaseOutcome> restore() async => PurchaseOutcome.failed;

  @override
  Future<Uri?> manageUrl() async => null;
}

/// RevenueCat, signed in as the eGrado account [uid], so a purchase
/// belongs to the account and follows it to other devices.
class RevenueCatPurchases implements PurchaseService {
  RevenueCatPurchases._(this.uid, this._functions);

  /// The store for [uid], or [NoPurchases] where there is none.
  static PurchaseService forUser(String uid) {
    final key = _platformKey();
    if (key == null) return const NoPurchases();
    final service = RevenueCatPurchases._(
      uid,
      FirebaseFunctions.instanceFor(region: kFunctionsRegion),
    );
    unawaited(service._signIn(key));
    return service;
  }

  static String? _platformKey() {
    if (kIsWeb) return null;
    final key = switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS => _appleKey,
      TargetPlatform.android => _googleKey,
      _ => '',
    };
    return key.isEmpty ? null : key;
  }

  /// The entitlement set up in RevenueCat for Pro.
  static const entitlement = 'pro';

  final String uid;
  final FirebaseFunctions _functions;
  Future<void>? _ready;

  @override
  bool get isAvailable => true;

  Future<void> _signIn(String key) => _ready ??= () async {
    try {
      if (await Purchases.isConfigured) {
        await Purchases.logIn(uid);
      } else {
        await Purchases.configure(PurchasesConfiguration(key)..appUserID = uid);
      }
    } on PlatformException catch (e) {
      debugPrint('RevenueCat sign-in failed: ${e.code} ${e.message}');
    }
  }();

  @override
  Future<List<ProOffer>> offers() async {
    try {
      await _ready;
      final offering = (await Purchases.getOfferings()).current;
      if (offering == null) return const [];
      final yearly = offering.annual;
      final monthly = offering.monthly;
      return [
        if (yearly != null) _offer(yearly, isYearly: true),
        if (monthly != null) _offer(monthly, isYearly: false),
      ];
    } on PlatformException catch (e) {
      debugPrint('RevenueCat offers failed: ${e.code} ${e.message}');
      return const [];
    }
  }

  static ProOffer _offer(Package p, {required bool isYearly}) => ProOffer(
    id: p.identifier,
    isYearly: isYearly,
    price: p.storeProduct.priceString,
  );

  @override
  Future<PurchaseOutcome> buy(ProOffer offer) async {
    try {
      await _ready;
      final offering = (await Purchases.getOfferings()).current;
      final package = offering?.getPackage(offer.id);
      if (package == null) return PurchaseOutcome.failed;
      final result = await Purchases.purchase(PurchaseParams.package(package));
      await _askServer();
      return _hasPro(result.customerInfo)
          ? PurchaseOutcome.done
          : PurchaseOutcome.failed;
    } on PlatformException catch (e) {
      return _failure(e);
    }
  }

  @override
  Future<PurchaseOutcome> restore() async {
    try {
      await _ready;
      final info = await Purchases.restorePurchases();
      if (!_hasPro(info)) return PurchaseOutcome.nothingFound;
      await _askServer();
      return PurchaseOutcome.done;
    } on PlatformException catch (e) {
      return _failure(e);
    }
  }

  @override
  Future<Uri?> manageUrl() async {
    try {
      await _ready;
      final url = (await Purchases.getCustomerInfo()).managementURL;
      return url == null ? null : Uri.tryParse(url);
    } on PlatformException catch (e) {
      debugPrint('RevenueCat customer info failed: ${e.code}');
      return null;
    }
  }

  static bool _hasPro(CustomerInfo info) =>
      info.entitlements.active.containsKey(entitlement);

  /// Asks the server to copy the store's Pro onto the account now, rather
  /// than waiting for RevenueCat's notice. The notice still comes, so a
  /// failure here only delays Pro.
  Future<void> _askServer() async {
    try {
      await _functions.httpsCallable('syncPro').call<void>();
    } on FirebaseFunctionsException catch (e) {
      debugPrint('syncPro failed: ${e.code} ${e.message}');
    }
  }

  static PurchaseOutcome _failure(PlatformException e) {
    final code = PurchasesErrorHelper.getErrorCode(e);
    if (code == PurchasesErrorCode.purchaseCancelledError) {
      return PurchaseOutcome.cancelled;
    }
    debugPrint('RevenueCat purchase failed: $code ${e.message}');
    return PurchaseOutcome.failed;
  }
}
