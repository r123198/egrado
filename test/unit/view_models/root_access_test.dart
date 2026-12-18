import 'package:egrado/domain/access_control.dart';
import 'package:egrado/domain/plan.dart';
import 'package:egrado/ui/root/root_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_accounts.dart';
import '../../support/fake_auth.dart';

void main() {
  Future<RootViewModel> start(
    FakeAccountRepository accounts, {
    Duration wait = const Duration(seconds: 4),
    bool onWeb = false,
    DateTime Function()? clock,
  }) async {
    final viewModel = RootViewModel(
      FakeAuthRepository(signedIn: teacher),
      accounts,
      profileWait: wait,
      onWeb: onWeb,
      clock: clock,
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

  group('in the browser', () {
    final now = DateTime(2026, 12, 18);
    DateTime clock() => now;
    ProGrant proUntil(DateTime until) =>
        ProGrant(until: until, source: ProSource.store);

    test('a free teacher is sent to the phone app', () async {
      final viewModel = await start(
        FakeAccountRepository(),
        onWeb: true,
        clock: clock,
      );
      expect(viewModel.state, isA<RootWebNeedsPro>());
    });

    test('a teacher with Pro gets the web app', () async {
      final accounts = FakeAccountRepository([
        AccountProfile(
          uid: teacher.uid,
          pro: proUntil(now.add(const Duration(days: 30))),
        ),
      ]);
      final viewModel = await start(accounts, onWeb: true, clock: clock);
      expect(viewModel.state, isA<RootSignedIn>());
    });

    test('a teacher whose Pro ended is sent to the phone app', () async {
      final accounts = FakeAccountRepository([
        AccountProfile(
          uid: teacher.uid,
          pro: proUntil(now.subtract(const Duration(days: 1))),
        ),
      ]);
      final viewModel = await start(accounts, onWeb: true, clock: clock);
      expect(viewModel.state, isA<RootWebNeedsPro>());
    });

    test('an admin without Pro keeps the web app', () async {
      final accounts = FakeAccountRepository([
        AccountProfile(uid: teacher.uid, roles: {Role.teacher, Role.admin}),
      ]);
      final viewModel = await start(accounts, onWeb: true, clock: clock);
      expect(viewModel.state, isA<RootSignedIn>());
    });

    test('buying Pro opens the web app without signing in again', () async {
      final accounts = FakeAccountRepository();
      final viewModel = await start(accounts, onWeb: true, clock: clock);
      expect(viewModel.state, isA<RootWebNeedsPro>());

      accounts.put(
        AccountProfile(
          uid: teacher.uid,
          pro: proUntil(now.add(const Duration(days: 365))),
        ),
      );
      await pumpEventQueue();
      expect(viewModel.state, isA<RootSignedIn>());
    });

    test('a turned-off account still sees the turned-off screen', () async {
      final accounts = FakeAccountRepository([
        AccountProfile(uid: teacher.uid, disabled: true),
      ]);
      final viewModel = await start(accounts, onWeb: true, clock: clock);
      expect(viewModel.state, isA<RootAccountDisabled>());
    });
  });

  test('a free teacher on a phone gets the app', () async {
    final viewModel = await start(FakeAccountRepository());
    expect(viewModel.state, isA<RootSignedIn>());
  });
}
