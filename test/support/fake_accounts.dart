import 'dart:async';

import 'package:egrado/data/accounts/account_repository.dart';
import 'package:egrado/domain/access_control.dart';
import 'package:egrado/domain/app_user.dart';
import 'package:egrado/domain/plan.dart';

/// In-memory accounts with the same checks as the real repository.
class FakeAccountRepository implements AccountRepository {
  FakeAccountRepository([Iterable<AccountProfile> accounts = const []]) {
    for (final a in accounts) {
      _accounts[a.uid] = a;
    }
  }

  final _accounts = <String, AccountProfile>{};
  final _changes = StreamController<void>.broadcast();
  final signIns = <String>[];

  /// When set, [watchProfile] never emits (an unreachable server).
  bool silent = false;

  /// When set, [deleteOnlineData] fails as if offline.
  bool offline = false;

  /// Accounts whose online data was deleted.
  final deleted = <String>[];

  AccountProfile? operator [](String uid) => _accounts[uid];

  void put(AccountProfile account) {
    _accounts[account.uid] = account;
    _changes.add(null);
  }

  @override
  Stream<AccountProfile?> watchProfile(String uid) async* {
    if (silent) {
      await Completer<void>().future;
    }
    yield _accounts[uid];
    yield* _changes.stream.map((_) => _accounts[uid]);
  }

  @override
  Future<void> recordSignIn(AppUser user) async {
    signIns.add(user.uid);
    _accounts.putIfAbsent(
      user.uid,
      () => AccountProfile(
        uid: user.uid,
        email: user.email,
        displayName: user.displayName,
      ),
    );
    _changes.add(null);
  }

  @override
  Stream<List<AccountProfile>> watchAll() async* {
    yield _accounts.values.toList();
    yield* _changes.stream.map((_) => _accounts.values.toList());
  }

  @override
  Future<void> setRoles(
    AccountProfile actor,
    AccountProfile target,
    Set<Role> roles,
  ) async {
    checkAccessChange(actor: actor, target: target, roles: roles);
    put(target.copyWith(roles: roles));
  }

  @override
  Future<void> setDisabled(
    AccountProfile actor,
    AccountProfile target, {
    required bool disabled,
  }) async {
    checkAccessChange(actor: actor, target: target, disabled: disabled);
    put(target.copyWith(disabled: disabled));
  }

  @override
  Future<void> setPro(
    AccountProfile actor,
    AccountProfile target, {
    required DateTime? until,
  }) async {
    checkProChange(actor: actor, target: target, now: DateTime.now());
    put(
      target.withPro(
        until == null ? null : ProGrant(until: until, source: ProSource.admin),
      ),
    );
  }

  @override
  Future<void> deleteOnlineData(String uid) async {
    if (offline) throw const AccountDataException('unavailable');
    _accounts.remove(uid);
    deleted.add(uid);
    _changes.add(null);
  }
}
