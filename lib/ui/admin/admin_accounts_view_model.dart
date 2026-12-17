import 'package:egrado/data/accounts/account_repository.dart';
import 'package:egrado/domain/access_control.dart';
import 'package:egrado/ui/core/view_model.dart';

/// Which accounts the admin list shows.
enum AccountFilter {
  all('All'),
  teachers('Teachers'),
  admins('Admins'),
  turnedOff('Turned off');

  const AccountFilter(this.label);

  final String label;

  bool matches(AccountProfile account) => switch (this) {
    AccountFilter.all => true,
    AccountFilter.teachers => account.roles.contains(Role.teacher),
    AccountFilter.admins => account.roles.contains(Role.admin),
    AccountFilter.turnedOff => account.disabled,
  };
}

/// The admin's list of accounts: search, filter, change roles, turn
/// accounts off and on.
class AdminAccountsViewModel extends ViewModel {
  AdminAccountsViewModel(this._accounts, this.actor) {
    listen(_accounts.watchAll(), (accounts) {
      _all = accounts;
      notifyListeners();
    });
  }

  final AccountRepository _accounts;

  /// The admin using the screen.
  final AccountProfile actor;

  List<AccountProfile>? _all;
  String _query = '';
  AccountFilter _filter = AccountFilter.all;
  final _busy = <String>{};

  bool get isLoading => _all == null && !loadFailed;
  String get query => _query;
  AccountFilter get filter => _filter;

  /// Total accounts, before search and filter.
  int get totalCount => _all?.length ?? 0;

  /// Accounts matching the search (name or email) and filter.
  List<AccountProfile> get visible {
    final words = _query.toLowerCase().split(RegExp(r'\s+'))
      ..removeWhere((w) => w.isEmpty);
    return [
      for (final account in _all ?? const <AccountProfile>[])
        if (_filter.matches(account) &&
            words.every(
              (w) =>
                  account.label.toLowerCase().contains(w) ||
                  (account.email?.toLowerCase().contains(w) ?? false),
            ))
          account,
    ];
  }

  /// The latest copy of [uid], for a sheet that stays open while it
  /// changes.
  AccountProfile? find(String uid) {
    for (final account in _all ?? const <AccountProfile>[]) {
      if (account.uid == uid) return account;
    }
    return null;
  }

  bool isSelf(AccountProfile account) => account.uid == actor.uid;
  bool isBusy(AccountProfile account) => _busy.contains(account.uid);

  void search(String query) {
    _query = query;
    notifyListeners();
  }

  void showOnly(AccountFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  /// Gives or takes away [role]. Returns a message when refused.
  Future<String?> setRole(AccountProfile target, Role role, bool granted) {
    final roles = {...target.roles};
    granted ? roles.add(role) : roles.remove(role);
    return _change(target, () => _accounts.setRoles(actor, target, roles));
  }

  /// Returns a message when refused.
  Future<String?> setDisabled(AccountProfile target, {required bool off}) =>
      _change(
        target,
        () => _accounts.setDisabled(actor, target, disabled: off),
      );

  /// Whether the admin using the screen may give and take away Pro.
  bool get canManagePlans => actor.can(Permission.managePlans);

  /// Gives Pro until the end of [lastDay], or takes away admin-given Pro
  /// when null. Returns a message when refused.
  Future<String?> setPro(AccountProfile target, {required DateTime? lastDay}) =>
      _change(
        target,
        () => _accounts.setPro(
          actor,
          target,
          until: switch (lastDay) {
            final d? => DateTime(d.year, d.month, d.day, 23, 59, 59),
            null => null,
          },
        ),
      );

  Future<String?> _change(
    AccountProfile target,
    Future<void> Function() change,
  ) async {
    if (!_busy.add(target.uid)) return null;
    notifyListeners();
    try {
      await change();
      return null;
    } on AccessChangeRefused catch (e) {
      return e.message;
    } on Exception {
      return 'The change could not be saved. Please try again.';
    } finally {
      _busy.remove(target.uid);
      notifyListeners();
    }
  }
}
