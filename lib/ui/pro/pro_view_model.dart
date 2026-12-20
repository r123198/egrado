import 'package:egrado/services/purchase_service.dart';
import 'package:egrado/ui/core/view_model.dart';

/// What the Pro screen is doing.
enum ProStep {
  /// Asking the store for prices.
  loading,

  /// Showing the ways to buy.
  choosing,

  /// The store's sheet is open, or a restore is running.
  paying,

  /// Paid; waiting for Pro to reach the account.
  finishing,
}

/// Buying or restoring Pro.
class ProViewModel extends ViewModel {
  ProViewModel(this._store) {
    if (_store.isAvailable) {
      reload();
    } else {
      _step = ProStep.choosing;
    }
  }

  final PurchaseService _store;

  ProStep _step = ProStep.loading;
  List<ProOffer> _offers = const [];
  ProOffer? _selected;

  ProStep get step => _step;

  /// False in the browser and builds without a store: buy on the phone.
  bool get canBuy => _store.isAvailable;

  /// Yearly first. Empty when the store couldn't be reached.
  List<ProOffer> get offers => _offers;

  /// The plan the buy button buys: the first one until another is picked.
  /// Null only when there are no [offers].
  ProOffer? get selected => _selected;

  void select(ProOffer offer) {
    _selected = offer;
    notifyListeners();
  }

  Future<void> reload() async {
    _step = ProStep.loading;
    notifyListeners();
    _offers = await _store.offers();
    _selected = _offers.firstOrNull;
    _step = ProStep.choosing;
    notifyListeners();
  }

  /// Buys [selected] and returns how it went; on [PurchaseOutcome.done] the screen waits for
  /// Pro to arrive.
  Future<PurchaseOutcome> buy() => _whilePaying(() async {
    final offer = _selected;
    return offer == null ? PurchaseOutcome.failed : _store.buy(offer);
  });

  Future<PurchaseOutcome> restore() => _whilePaying(_store.restore);

  Future<bool> showCustomerCenter() => _store.showCustomerCenter();

  Future<Uri?> manageUrl() => _store.manageUrl();

  Future<PurchaseOutcome> _whilePaying(
    Future<PurchaseOutcome> Function() run,
  ) async {
    if (_step == ProStep.paying || _step == ProStep.finishing) {
      return PurchaseOutcome.cancelled;
    }
    _step = ProStep.paying;
    notifyListeners();
    final outcome = await run();
    _step = outcome == PurchaseOutcome.done
        ? ProStep.finishing
        : ProStep.choosing;
    notifyListeners();
    return outcome;
  }
}
