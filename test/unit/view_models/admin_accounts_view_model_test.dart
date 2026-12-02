import 'package:egrado/domain/access_control.dart';
import 'package:egrado/ui/admin/admin_accounts_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_accounts.dart';

void main() {
  final admin = AccountProfile(
    uid: 'admin',
    email: 'engpa@email.com',
    displayName: 'Eng Pa',
    roles: {Role.teacher, Role.admin},
  );
  final juana = AccountProfile(
    uid: 't1',
    email: 'juana@school.ph',
    displayName: 'Juana Reyes',
  );
  final pedro = AccountProfile(
    uid: 't2',
    email: 'pedro@school.ph',
    displayName: 'Pedro Lim',
    disabled: true,
  );

  late FakeAccountRepository accounts;
  late AdminAccountsViewModel viewModel;

  setUp(() async {
    accounts = FakeAccountRepository([admin, juana, pedro]);
    viewModel = AdminAccountsViewModel(accounts, admin);
    addTearDown(viewModel.dispose);
    await pumpEventQueue();
  });

  List<String> shown() => [for (final a in viewModel.visible) a.uid];

  test('lists every account', () {
    expect(viewModel.isLoading, isFalse);
    expect(shown(), unorderedEquals(['admin', 't1', 't2']));
  });

  test('searches names and emails, any word order', () {
    viewModel.search('reyes JUANA');
    expect(shown(), ['t1']);
    viewModel.search('school.ph');
    expect(shown(), unorderedEquals(['t1', 't2']));
  });

  test('filters by role and by turned off', () {
    viewModel.showOnly(AccountFilter.admins);
    expect(shown(), ['admin']);
    viewModel.showOnly(AccountFilter.turnedOff);
    expect(shown(), ['t2']);
  });

  test('makes a teacher an admin', () async {
    expect(await viewModel.setRole(juana, Role.admin, true), isNull);
    await pumpEventQueue();
    expect(viewModel.find('t1')?.roles, {Role.teacher, Role.admin});
  });

  test('turns an account back on', () async {
    expect(await viewModel.setDisabled(pedro, off: false), isNull);
    await pumpEventQueue();
    expect(viewModel.find('t2')?.disabled, isFalse);
  });

  test('refuses changes to the admin’s own account, with a reason', () async {
    final problem = await viewModel.setRole(admin, Role.admin, false);
    expect(problem, contains('own'));
    expect(accounts['admin']?.roles, contains(Role.admin));
  });

  test('refuses removing the last role', () async {
    final problem = await viewModel.setRole(juana, Role.teacher, false);
    expect(problem, contains('at least one role'));
  });
}
