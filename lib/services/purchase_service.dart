import 'package:flutter/foundation.dart';

/// How long one payment for Pro lasts.
enum ProPeriod {
  yearly('Yearly', 'a year'),
  monthly('Monthly', 'a month'),

  /// Paid once; never ends and never renews.
  lifetime('Lifetime', 'once');

  const ProPeriod(this.label, this.per);

  final String label;

  /// Follows the price: "₱499.00 a year".
  final String per;
}

/// One way to buy Pro, as the store sells it.
@immutable
class ProOffer {
  const ProOffer({
    required this.id,
    required this.period,
    required this.price,
    required this.amount,
    this.freeTrial,
  });

  /// The store package's identifier.
  final String id;
  final ProPeriod period;

  /// The store's own price text, in the teacher's currency ("₱499.00").
  final String price;

  /// [price] as a number, only for comparing plans.
  final double amount;

  /// How long it is free at first ("14 days"), or null when this teacher
  /// gets no free trial.
  final String? freeTrial;

  /// "₱499.00 a year".
  String get priceText => '$price ${period.per}';
}

/// How much cheaper yearly is than twelve months of monthly, in whole
/// percent rounded down. Null unless both are sold and yearly is cheaper.
int? yearlySavingPercent(List<ProOffer> offers) {
  double? amountOf(ProPeriod period) =>
      offers.where((o) => o.period == period).firstOrNull?.amount;
  final yearly = amountOf(ProPeriod.yearly);
  final monthly = amountOf(ProPeriod.monthly);
  if (yearly == null || monthly == null || monthly <= 0) return null;
  final percent = ((1 - yearly / (monthly * 12)) * 100).floor();
  return percent > 0 ? percent : null;
}

/// How a purchase or restore went.
enum PurchaseOutcome {
  /// Paid or restored; Pro arrives on the account shortly.
  done,

  /// The teacher closed the store's sheet.
  cancelled,

  /// The store hasn't confirmed the payment yet (cash payments, a parent's
  /// approval). Pro arrives by itself once it does.
  pending,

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

  /// Buys [offer]. When the store already has Pro for this account, nothing
  /// is charged and it only brings that Pro to the account.
  Future<PurchaseOutcome> buy(ProOffer offer);

  /// Brings back Pro bought earlier with the same store account.
  Future<PurchaseOutcome> restore();

  /// Opens RevenueCat's Customer Center (cancel, refund, restore) and
  /// returns once it closes. False when it can't be shown.
  Future<bool> showCustomerCenter();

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
  Future<bool> showCustomerCenter() async => false;

  @override
  Future<Uri?> manageUrl() async => null;
}
