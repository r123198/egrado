import 'package:egrado/domain/access_control.dart';
import 'package:egrado/domain/plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final admin = AccountProfile(uid: 'a', roles: {Role.admin, Role.teacher});
  final teacher = AccountProfile(uid: 't');

  group('permissions', () {
    test('a new account is a teacher who can use the teacher tools', () {
      expect(teacher.roles, {Role.teacher});
      expect(teacher.can(Permission.useTeacherTools), isTrue);
      expect(teacher.can(Permission.manageAccounts), isFalse);
    });

    test('an admin gets every admin permission', () {
      for (final p in [
        Permission.manageAccounts,
        Permission.manageRoles,
        Permission.viewUsage,
        Permission.manageResultLinks,
        Permission.managePlans,
      ]) {
        expect(admin.can(p), isTrue, reason: p.name);
      }
    });

    test('an admin without the teacher role cannot use teacher tools', () {
      final adminOnly = AccountProfile(uid: 'x', roles: {Role.admin});
      expect(adminOnly.can(Permission.useTeacherTools), isFalse);
    });

    test('a turned-off account can do nothing, whatever its roles', () {
      expect(admin.copyWith(disabled: true).permissions, isEmpty);
    });

    test('unknown role names from a newer app are skipped', () {
      expect(Role.parse(['teacher', 'auditor', 42, null]), {Role.teacher});
    });
  });

  group('checkAccessChange', () {
    test('an admin may change another account', () {
      checkAccessChange(actor: admin, target: teacher, roles: {Role.admin});
      checkAccessChange(actor: admin, target: teacher, disabled: true);
    });

    test('nobody may change their own roles or turn themselves off', () {
      expect(
        () => checkAccessChange(actor: admin, target: admin, roles: {}),
        throwsA(isA<AccessChangeRefused>()),
      );
      expect(
        () => checkAccessChange(actor: admin, target: admin, disabled: true),
        throwsA(isA<AccessChangeRefused>()),
      );
    });

    test('a teacher may not change anyone', () {
      final other = AccountProfile(uid: 'o');
      expect(
        () => checkAccessChange(
          actor: teacher,
          target: other,
          roles: {Role.admin},
        ),
        throwsA(isA<AccessChangeRefused>()),
      );
      expect(
        () => checkAccessChange(actor: teacher, target: other, disabled: true),
        throwsA(isA<AccessChangeRefused>()),
      );
    });

    test('a turned-off admin may not change anyone', () {
      expect(
        () => checkAccessChange(
          actor: admin.copyWith(disabled: true),
          target: teacher,
          disabled: true,
        ),
        throwsA(isA<AccessChangeRefused>()),
      );
    });

    test('an account must keep at least one role', () {
      expect(
        () => checkAccessChange(actor: admin, target: teacher, roles: {}),
        throwsA(isA<AccessChangeRefused>()),
      );
    });
  });

  group('Pro', () {
    final now = DateTime.utc(2026, 12, 17);
    ProGrant grant(ProSource source, {int days = 30}) => ProGrant(
      until: now.add(Duration(days: days)),
      source: source,
    );

    test('a new account is free', () {
      expect(teacher.pro, isNull);
      expect(teacher.hasProAt(now), isFalse);
    });

    test('Pro counts only until it ends', () {
      final pro = teacher.withPro(grant(ProSource.admin));
      expect(pro.hasProAt(now), isTrue);
      expect(pro.hasProAt(now.add(const Duration(days: 31))), isFalse);
      expect(pro.withPro(null).hasProAt(now), isFalse);
    });

    test('changing roles keeps Pro', () {
      final pro = teacher.withPro(grant(ProSource.store));
      expect(pro.copyWith(roles: {Role.teacher}).pro, pro.pro);
    });

    test('an admin may give another account Pro', () {
      checkProChange(actor: admin, target: teacher, now: now);
      checkProChange(
        actor: admin,
        target: teacher.withPro(grant(ProSource.store, days: -1)),
        now: now,
      );
    });

    test('teachers, self-grants and paid Pro are refused', () {
      final other = AccountProfile(uid: 'o');
      for (final (actor, target) in [
        (teacher, other),
        (admin, admin),
        (admin, teacher.withPro(grant(ProSource.store))),
        (admin, teacher.withPro(grant(ProSource.web))),
      ]) {
        expect(
          () => checkProChange(actor: actor, target: target, now: now),
          throwsA(isA<AccessChangeRefused>()),
          reason: '${actor.uid} -> ${target.uid}',
        );
      }
    });
  });
}
