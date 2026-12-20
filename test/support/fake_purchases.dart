import 'package:egrado/services/purchase_service.dart';

/// A store that answers at once with what the test set.
class FakePurchases implements PurchaseService {
  FakePurchases({
    this.isAvailable = true,
    this.available = const [
      ProOffer(
        id: r'$rc_annual',
        period: ProPeriod.yearly,
        price: '₱499.00',
        amount: 499,
        freeTrial: '14 days',
      ),
      ProOffer(
        id: r'$rc_monthly',
        period: ProPeriod.monthly,
        price: '₱79.00',
        amount: 79,
      ),
    ],
    this.outcome = PurchaseOutcome.done,
    this.hasCustomerCenter = true,
  });

  @override
  final bool isAvailable;
  List<ProOffer> available;
  PurchaseOutcome outcome;
  bool hasCustomerCenter;
  int customerCenters = 0;
  int manageUrls = 0;
  final bought = <String>[];
  int restores = 0;

  @override
  Future<List<ProOffer>> offers() async => available;

  @override
  Future<PurchaseOutcome> buy(ProOffer offer) async {
    bought.add(offer.id);
    return outcome;
  }

  @override
  Future<PurchaseOutcome> restore() async {
    restores++;
    return outcome;
  }

  @override
  Future<bool> showCustomerCenter() async {
    customerCenters++;
    return hasCustomerCenter;
  }

  @override
  Future<Uri?> manageUrl() async {
    manageUrls++;
    return null;
  }
}
