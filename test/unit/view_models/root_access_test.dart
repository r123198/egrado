import 'package:egrado/domain/access_control.dart';
import 'package:egrado/ui/root/root_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_accounts.dart';
import '../../support/fake_auth.dart';

void main() {
  Future<RootViewModel> start(
    FakeAccountRepository accounts, {
    Duration wait = const Duration(seconds: 4),
  }) async {
    final viewModel = RootViewModel(
      FakeAuthRepository(signedIn: teacher),
      FakeOnboardingRepository(complete: true),
      accounts,
      profileWait: wait,
    );
    addTearDown(viewModel.dispose);
    await pumpEventQueue();
    return viewModel;
  }

  test('a first sign-in records the account as a teacher', () async {
    final accounts = FakeAccountRepository();
    final viewModel = await start(accounts);

    expect(accounts.signIns, [teacher.uid]);
    final state = viewModel.state;
    expect(state, isA<RootSignedIn>());
    expect((state as RootSignedIn).profile.roles, {Role.teacher});
  });

  test('a saved admin role reaches the app', () async {
    final accounts = FakeAccountRepository([
      AccountProfile(uid: teacher.uid, roles: {Role.teacher, Role.admin}),
    ]);
    final viewModel = await start(accounts);

    final state = viewModel.state as RootSignedIn;
    expect(state.profile.can(Permission.manageAccounts), isTrue);
  });

  test('a turned-off account sees only the turned-off screen', () async {
    final accounts = FakeAccountRepository([
      AccountProfile(uid: teacher.uid, disabled: true),
    ]);
    final viewModel = await start(accounts);
    expect(viewModel.state, isA<RootAccountDisabled>());
  });

  test('turning an account off takes effect while signed in', () async {
    final accounts = FakeAccountRepository();
    final viewModel = await start(accounts);
    expect(viewModel.state, isA<RootSignedIn>());

    accounts.put(AccountProfile(uid: teacher.uid, disabled: true));
    await pumpEventQueue();
    expect(viewModel.state, isA<RootAccountDisabled>());
  });

  test('with no answer from the server, goes on as a teacher', () async {
    final accounts = FakeAccountRepository()..silent = true;
    final viewModel = await start(
      accounts,
      wait: const Duration(milliseconds: 10),
    );
    expect(viewModel.state, isA<RootLoading>());

    await Future<void>.delayed(const Duration(milliseconds: 30));
    final state = viewModel.state as RootSignedIn;
    expect(state.profile.can(Permission.useTeacherTools), isTrue);
    expect(state.profile.can(Permission.manageAccounts), isFalse);
  });
}
