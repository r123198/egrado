import 'package:egrado/services/purchase_service.dart';

/// A store that answers at once with what the test set.
class FakePurchases implements PurchaseService {
  FakePurchases({
    this.isAvailable = true,
    this.available = const [
      ProOffer(id: r'$rc_annual', isYearly: true, price: '₱499.00'),
      ProOffer(id: r'$rc_monthly', isYearly: false, price: '₱79.00'),
    ],
    this.outcome = PurchaseOutcome.done,
  });

  @override
  final bool isAvailable;
  List<ProOffer> available;
  PurchaseOutcome outcome;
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
  Future<Uri?> manageUrl() async => null;
}
