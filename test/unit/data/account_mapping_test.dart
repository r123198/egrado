import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egrado/data/accounts/account_repository.dart';
import 'package:egrado/domain/access_control.dart';
import 'package:egrado/domain/plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads a saved account', () {
    final seen = DateTime.utc(2026, 11, 28, 8);
    final account = accountFromMap('u1', {
      'email': 'engpa@email.com',
      'displayName': 'Eng Pa',
      'roles': ['teacher', 'admin'],
      'disabled': true,
      'lastActiveAt': Timestamp.fromDate(seen),
    });
    expect(account.uid, 'u1');
    expect(account.email, 'engpa@email.com');
    expect(account.roles, {Role.teacher, Role.admin});
    expect(account.disabled, isTrue);
    expect(account.lastActiveAt?.isAtSameMomentAs(seen), isTrue);
  });

  test('a document with missing or odd fields reads as a plain teacher', () {
    final account = accountFromMap('u2', {'roles': 'admin', 'disabled': 'yes'});
    expect(account.roles, kDefaultRoles);
    expect(account.disabled, isFalse);
    expect(account.createdAt, isNull);
  });

  test('roles are saved in one fixed order', () {
    expect(roleNames({Role.admin, Role.teacher}), ['teacher', 'admin']);
    expect(roleNames(kDefaultRoles), ['teacher']);
  });

  test('reads Pro only with both its end and a known source', () {
    final end = DateTime.utc(2027, 7, 31, 15);
    final pro = accountFromMap('u3', {
      'proUntil': Timestamp.fromDate(end),
      'proSource': 'store',
    }).pro;
    expect(pro?.source, ProSource.store);
    expect(pro?.until.isAtSameMomentAs(end), isTrue);

    expect(accountFromMap('u4', {}).pro, isNull);
    expect(
      accountFromMap('u5', {'proUntil': Timestamp.fromDate(end)}).pro,
      isNull,
    );
    expect(
      accountFromMap('u6', {
        'proUntil': Timestamp.fromDate(end),
        'proSource': 'gift',
      }).pro,
      isNull,
    );
  });
}
