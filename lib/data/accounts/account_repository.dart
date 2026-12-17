import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egrado/data/sync/sync_tables.dart';
import 'package:egrado/domain/access_control.dart';
import 'package:egrado/domain/app_user.dart';
import 'package:egrado/domain/plan.dart';
import 'package:flutter/foundation.dart';

/// Accounts, their roles and whether they are turned on. Stored online so
/// an admin can manage them from anywhere.
abstract interface class AccountRepository {
  /// The account's profile, or null while it has never been saved.
  /// Updates live, including when an admin changes it.
  Stream<AccountProfile?> watchProfile(String uid);

  /// Called on every sign-in: creates the profile (as a teacher) the first
  /// time, and keeps email, name and last-active date current. Works
  /// offline; the write is sent once there is a connection.
  Future<void> recordSignIn(AppUser user);

  /// Every account, newest first. Admins only.
  Stream<List<AccountProfile>> watchAll();

  /// Admins only; [actor] is the admin making the change.
  /// Throws [AccessChangeRefused].
  Future<void> setRoles(
    AccountProfile actor,
    AccountProfile target,
    Set<Role> roles,
  );

  /// Admins only. Throws [AccessChangeRefused].
  Future<void> setDisabled(
    AccountProfile actor,
    AccountProfile target, {
    required bool disabled,
  });

  /// Admins only: gives [target] Pro until [until], or takes away
  /// admin-given Pro when [until] is null. Paid Pro can't be changed here.
  /// Throws [AccessChangeRefused].
  Future<void> setPro(
    AccountProfile actor,
    AccountProfile target, {
    required DateTime? until,
  });

  /// Deletes everything kept online for [uid]: the synced classes,
  /// students, tests and scores, then the profile. Needs a connection.
  /// Throws [AccountDataException].
  Future<void> deleteOnlineData(String uid);
}

/// Online account data could not be deleted, usually for lack of a
/// connection. Some of it may already be gone.
class AccountDataException implements Exception {
  const AccountDataException(this.reason);

  final String reason;

  @override
  String toString() => 'AccountDataException: $reason';
}

/// Field names in `users/{uid}`; `firestore.rules` uses the same ones.
abstract final class AccountFields {
  static const email = 'email';
  static const displayName = 'displayName';
  static const roles = 'roles';
  static const disabled = 'disabled';
  static const createdAt = 'createdAt';
  static const lastActiveAt = 'lastActiveAt';
  static const proUntil = 'proUntil';
  static const proSource = 'proSource';
  static const updatedBy = 'updatedBy';
  static const updatedAt = 'updatedAt';
}

/// Reads a `users/{uid}` document. Missing or odd fields fall back to a
/// plain teacher account rather than failing.
@visibleForTesting
AccountProfile accountFromMap(String uid, Map<String, Object?> data) {
  final roles = data[AccountFields.roles];
  return AccountProfile(
    uid: uid,
    email: data[AccountFields.email] as String?,
    displayName: data[AccountFields.displayName] as String?,
    roles: roles is List ? Role.parse(roles) : kDefaultRoles,
    disabled: data[AccountFields.disabled] == true,
    createdAt: _date(data[AccountFields.createdAt]),
    lastActiveAt: _date(data[AccountFields.lastActiveAt]),
    pro: _pro(data),
  );
}

/// Null unless both the date and a known source are saved.
ProGrant? _pro(Map<String, Object?> data) {
  final until = _date(data[AccountFields.proUntil]);
  final source = ProSource.parse(data[AccountFields.proSource]);
  if (until == null || source == null) return null;
  return ProGrant(until: until, source: source);
}

DateTime? _date(Object? value) => switch (value) {
  Timestamp() => value.toDate(),
  DateTime() => value,
  _ => null,
};

/// Role names in a fixed order, so saved lists compare equal in the rules.
@visibleForTesting
List<String> roleNames(Set<Role> roles) => [
  for (final role in Role.values)
    if (roles.contains(role)) role.name,
];

class FirestoreAccountRepository implements AccountRepository {
  FirestoreAccountRepository([FirebaseFirestore? firestore])
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, Object?>> get _users =>
      _firestore.collection('users');

  @override
  Stream<AccountProfile?> watchProfile(String uid) => _users
      .doc(uid)
      .snapshots()
      .map((doc) => doc.exists ? accountFromMap(uid, doc.data() ?? {}) : null);

  @override
  Future<void> recordSignIn(AppUser user) async {
    final doc = _users.doc(user.uid);
    final details = {
      AccountFields.email: user.email,
      AccountFields.displayName: user.displayName,
      AccountFields.lastActiveAt: FieldValue.serverTimestamp(),
    };
    final existing = await _readPreferringServer(doc);
    if (existing != null && existing.exists) {
      await doc.update(details);
      return;
    }
    await doc.set({
      ...details,
      AccountFields.roles: roleNames(kDefaultRoles),
      AccountFields.disabled: false,
      AccountFields.createdAt: FieldValue.serverTimestamp(),
    });
  }

  /// The server's copy when online, else the cached one, else null (never
  /// seen offline). A null leads to creating the profile, which the rules
  /// refuse if it already exists online, so roles are never reset.
  static Future<DocumentSnapshot<Map<String, Object?>>?> _readPreferringServer(
    DocumentReference<Map<String, Object?>> doc,
  ) async {
    try {
      return await doc.get();
    } on FirebaseException {
      try {
        return await doc.get(const GetOptions(source: Source.cache));
      } on FirebaseException {
        return null;
      }
    }
  }

  @override
  Stream<List<AccountProfile>> watchAll() => _users
      .orderBy(AccountFields.createdAt, descending: true)
      .snapshots()
      .map(
        (query) => [
          for (final doc in query.docs) accountFromMap(doc.id, doc.data()),
        ],
      );

  @override
  Future<void> setRoles(
    AccountProfile actor,
    AccountProfile target,
    Set<Role> roles,
  ) {
    checkAccessChange(actor: actor, target: target, roles: roles);
    return _adminUpdate(actor, target, {AccountFields.roles: roleNames(roles)});
  }

  @override
  Future<void> setDisabled(
    AccountProfile actor,
    AccountProfile target, {
    required bool disabled,
  }) {
    checkAccessChange(actor: actor, target: target, disabled: disabled);
    return _adminUpdate(actor, target, {AccountFields.disabled: disabled});
  }

  @override
  Future<void> setPro(
    AccountProfile actor,
    AccountProfile target, {
    required DateTime? until,
  }) {
    checkProChange(actor: actor, target: target, now: DateTime.now());
    return _adminUpdate(actor, target, {
      AccountFields.proUntil: until == null ? null : Timestamp.fromDate(until),
      AccountFields.proSource: until == null ? null : ProSource.admin.name,
    });
  }

  Future<void> _adminUpdate(
    AccountProfile actor,
    AccountProfile target,
    Map<String, Object?> change,
  ) async {
    try {
      await _users.doc(target.uid).update({
        ...change,
        AccountFields.updatedBy: actor.uid,
        AccountFields.updatedAt: FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      debugPrint('Account change failed: ${e.code} ${e.message}');
      throw AccessChangeRefused(switch (e.code) {
        'permission-denied' =>
          'The server refused this change. Check that your account is '
              'still an admin.',
        'unavailable' => 'No internet connection. Please try again online.',
        _ => 'The change could not be saved. Please try again.',
      });
    }
  }

  /// Under Firestore's limit of 500 writes at once.
  static const _batchSize = 400;
  static const _timeout = Duration(seconds: 30);

  @override
  Future<void> deleteOnlineData(String uid) async {
    try {
      for (final table in syncTables.reversed) {
        await _deleteAll(_users.doc(uid).collection(table.name));
      }
      // Last: the rules check the profile to allow the deletes above.
      await _users.doc(uid).delete().timeout(_timeout);
    } on FirebaseException catch (e) {
      throw AccountDataException(e.code);
    } on TimeoutException {
      throw const AccountDataException('timeout');
    }
  }

  /// Asked of the server, so being offline fails at once instead of
  /// queueing deletes that would run later.
  Future<void> _deleteAll(
    CollectionReference<Map<String, Object?>> rows,
  ) async {
    while (true) {
      final page = await rows
          .limit(_batchSize)
          .get(const GetOptions(source: Source.server))
          .timeout(_timeout);
      if (page.docs.isEmpty) return;
      final batch = _firestore.batch();
      for (final doc in page.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit().timeout(_timeout);
    }
  }
}
