import 'package:egrado/domain/plan.dart';
import 'package:meta/meta.dart';

/// What an account is allowed to do. Screens and actions check a
/// permission, never a role, so a role can gain or lose abilities in one
/// place ([Role.permissions]) without hunting through the app.
///
/// `firestore.rules` enforces the same mapping on the server; keep the two
/// in step when this changes.
enum Permission {
  /// Classes, tests, scanning and grades.
  useTeacherTools,

  /// See every account, turn accounts off and on.
  manageAccounts,

  /// Give and take away roles.
  manageRoles,

  /// Counts of teachers, classes, tests and scanned papers.
  viewUsage,

  /// See and stop any student results link.
  manageResultLinks,

  /// Give and take away Pro (testers, school licenses).
  managePlans,
}

/// A named set of permissions given to an account. An account can hold
/// several roles; it may do whatever any of them allows.
enum Role {
  teacher('Teacher', 'Classes, tests, scanning and grades', {
    Permission.useTeacherTools,
  }),
  admin('Admin', 'Accounts, roles, Pro, usage and results links', {
    Permission.manageAccounts,
    Permission.manageRoles,
    Permission.viewUsage,
    Permission.manageResultLinks,
    Permission.managePlans,
  });

  const Role(this.label, this.description, this.permissions);

  final String label;
  final String description;
  final Set<Permission> permissions;

  /// Roles saved by a newer app version are skipped, not fatal.
  static Set<Role> parse(Iterable<Object?> names) => {
    for (final name in names) ?Role.values.asNameMap()[name],
  };
}

/// The roles every new account starts with.
const Set<Role> kDefaultRoles = {Role.teacher};

/// An account as the admin and the access checks see it.
@immutable
class AccountProfile {
  AccountProfile({
    required this.uid,
    this.email,
    this.displayName,
    Set<Role> roles = kDefaultRoles,
    this.disabled = false,
    this.createdAt,
    this.lastActiveAt,
    this.pro,
  }) : roles = Set.unmodifiable(roles);

  /// What a signed-in account is treated as before its profile has been
  /// read (first sign-in while offline): a teacher, so classroom work is
  /// never blocked by a missing connection.
  factory AccountProfile.fallback({
    required String uid,
    String? email,
    String? displayName,
  }) => AccountProfile(uid: uid, email: email, displayName: displayName);

  final String uid;
  final String? email;
  final String? displayName;
  final Set<Role> roles;

  /// Turned off by an admin: the account can sign in but do nothing.
  final bool disabled;
  final DateTime? createdAt;
  final DateTime? lastActiveAt;

  /// The account's Pro, possibly expired; null on a free account.
  final ProGrant? pro;

  /// Whether Pro features are open at [now].
  bool hasProAt(DateTime now) => pro?.isActiveAt(now) ?? false;

  /// Everything this account's roles allow; nothing while turned off.
  Set<Permission> get permissions =>
      disabled ? const {} : {for (final role in roles) ...role.permissions};

  bool can(Permission permission) => permissions.contains(permission);

  /// Whether the browser app opens for this account at [now]. eGrado is a
  /// phone app; the browser is part of Pro. Admins keep it for the admin
  /// screens.
  bool mayUseWebAt(DateTime now) =>
      hasProAt(now) || can(Permission.manageAccounts);

  /// The name to show in lists.
  String get label {
    final name = displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    return email ?? uid;
  }

  AccountProfile copyWith({Set<Role>? roles, bool? disabled}) => AccountProfile(
    uid: uid,
    email: email,
    displayName: displayName,
    roles: roles ?? this.roles,
    disabled: disabled ?? this.disabled,
    createdAt: createdAt,
    lastActiveAt: lastActiveAt,
    pro: pro,
  );

  /// The same account with [pro] in place of its current one (null: free).
  AccountProfile withPro(ProGrant? pro) => AccountProfile(
    uid: uid,
    email: email,
    displayName: displayName,
    roles: roles,
    disabled: disabled,
    createdAt: createdAt,
    lastActiveAt: lastActiveAt,
    pro: pro,
  );
}

/// Why an admin change was refused, phrased for the admin.
class AccessChangeRefused implements Exception {
  const AccessChangeRefused(this.message);

  final String message;

  @override
  String toString() => 'AccessChangeRefused: $message';
}

/// Checks an admin's change to [target] before it is sent. The server
/// rules check the same things; this only gives a clear reason sooner.
/// Throws [AccessChangeRefused].
void checkAccessChange({
  required AccountProfile actor,
  required AccountProfile target,
  Set<Role>? roles,
  bool? disabled,
}) {
  if (roles != null && !actor.can(Permission.manageRoles)) {
    throw const AccessChangeRefused('You are not allowed to change roles.');
  }
  if (disabled != null && !actor.can(Permission.manageAccounts)) {
    throw const AccessChangeRefused(
      'You are not allowed to turn accounts off or on.',
    );
  }
  if (actor.uid == target.uid) {
    // Otherwise the last admin could lock everyone out of these controls.
    throw const AccessChangeRefused(
      'You cannot change your own roles or turn off your own account. '
      'Ask another admin.',
    );
  }
  if (roles != null && roles.isEmpty) {
    throw const AccessChangeRefused(
      'An account needs at least one role. Turn it off instead.',
    );
  }
}

/// Checks an admin's change to [target]'s Pro before it is sent; the
/// server rules check the same. Throws [AccessChangeRefused].
void checkProChange({
  required AccountProfile actor,
  required AccountProfile target,
  required DateTime now,
}) {
  if (!actor.can(Permission.managePlans)) {
    throw const AccessChangeRefused('You are not allowed to give Pro.');
  }
  if (actor.uid == target.uid) {
    throw const AccessChangeRefused(
      'You cannot change your own Pro. Ask another admin.',
    );
  }
  final pro = target.pro;
  if (pro != null && pro.isPaid && pro.isActiveAt(now)) {
    throw const AccessChangeRefused(
      'This teacher pays for Pro, so it can only change through their '
      'subscription.',
    );
  }
}
