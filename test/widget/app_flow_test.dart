import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/domain/access_control.dart';
import 'package:egrado/ui/root/root_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_accounts.dart';
import '../support/fake_auth.dart';
import '../support/fixtures.dart';
import '../support/seed.dart';

Future<void> _pumpApp(
  WidgetTester tester, {
  required FakeAuthRepository auth,
  FakeAccountRepository? accounts,
  bool toured = true,
  Future<void> Function(AppDatabase db)? seed,
  Size size = const Size(400, 860),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final db = memoryDatabase();
  if (seed != null) await tester.runAsync(() => seed(db));
  await tester.pumpWidget(
    EgradoApp(
      auth: auth,
      onboarding: FakeOnboardingRepository(complete: toured),
      accounts: accounts ?? FakeAccountRepository(),
      openDatabase: (_) => db,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testAppWidgets('first launch: tour, then sign in, then the Tests tab', (
    tester,
  ) async {
    await _pumpApp(tester, auth: FakeAuthRepository(), toured: false);
    expect(find.text('Check papers in seconds'), findsOneWidget);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    expect(find.text('3. Your grades, ready'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Email'), 'a@b.ph');
    await tester.enterText(
      find.widgetWithText(TextField, 'Password'),
      'secret1',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('My tests'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testAppWidgets('skip goes straight to sign-in', (tester) async {
    await _pumpApp(tester, auth: FakeAuthRepository(), toured: false);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testAppWidgets('bottom tabs switch, and the tab bar stays inside a class', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      auth: FakeAuthRepository(signedIn: teacher),
      seed: seedSchool,
    );
    expect(find.text('Science Quiz'), findsOneWidget);
    expect(find.textContaining('Grade 7 – Rizal'), findsOneWidget);

    await tester.tap(find.text('Classes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Grade 7 – Rizal'));
    await tester.pumpAndSettle();
    expect(find.text('3 in this class'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.text('Maria Clara Santos'), findsOneWidget);
  });

  testAppWidgets('switching to college closes the deleted class everywhere', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      auth: FakeAuthRepository(signedIn: teacher),
      seed: seedSchool,
    );
    // A class left open in the Classes tab.
    await tester.tap(find.text('Classes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Grade 7 – Rizal'));
    await tester.pumpAndSettle();
    expect(find.text('3 in this class'), findsOneWidget);

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I teach: DepEd · Kinder to Grade 12'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('College'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete all and switch'));
    await tester.pumpAndSettle();

    // Back on an empty Classes list, not a screen for a deleted class.
    expect(find.text('No classes yet'), findsOneWidget);
    expect(find.text('3 in this class'), findsNothing);
    await tester.tap(find.text('Tests'));
    await tester.pumpAndSettle();
    expect(find.text('Science Quiz'), findsNothing);

    // The next class is college, with no question asked.
    await tester.tap(find.text('Classes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add a class'));
    await tester.pumpAndSettle();
    expect(find.text('Where do you teach?'), findsNothing);
    expect(find.textContaining('NCM 107'), findsOneWidget);
  });

  testAppWidgets(
    'a test opens with its Key · Scan · Print bar; the rest is under ⋮',
    (tester) async {
      await _pumpApp(
        tester,
        auth: FakeAuthRepository(signedIn: teacher),
        seed: (db) => seedSchool(db, key: [0, null, 2, 3, 0]),
      );
      await tester.tap(find.text('Science Quiz'));
      await tester.pumpAndSettle();

      for (final label in ['Key', 'Scan', 'Print']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.byType(NavigationBar), findsNothing);

      await tester.tap(find.byTooltip('More'));
      await tester.pumpAndSettle();
      for (final label in ['Export scores', 'Test settings', 'Delete test']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      await tester.tapAt(const Offset(10, 10)); // close the menu
      await tester.pumpAndSettle();

      // Scan before the key is finished leads the teacher to the key.
      await tester.tap(find.text('Scan'));
      await tester.pumpAndSettle();
      expect(find.text('Save answer key'), findsOneWidget);
    },
  );

  testAppWidgets('a tablet or browser gets a side rail instead of tabs', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      auth: FakeAuthRepository(signedIn: teacher),
      seed: seedSchool,
      size: const Size(1280, 800),
    );
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Classes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Grade 7 – Rizal'));
    await tester.pumpAndSettle();
    expect(find.text('3 in this class'), findsOneWidget);
    expect(find.byType(NavigationRail), findsOneWidget);

    // The main action stays beside the content, not at the window's edge.
    final fab = tester.getRect(find.byType(FloatingActionButton));
    expect(fab.right, lessThan(1280 - 200));
  });

  testAppWidgets('signing out returns to the sign-in screen', (tester) async {
    await _pumpApp(tester, auth: FakeAuthRepository(signedIn: teacher));
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome'), findsOneWidget);
  });

  group('large text on a small phone', () {
    testAppWidgets('tour, sign-in and tabs have no overflow at 1.6×', (
      tester,
    ) async {
      const small = Size(360, 740);
      await _pumpApp(
        tester,
        auth: FakeAuthRepository(),
        toured: false,
        size: small,
        textScale: 1.6,
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Continue with Google'));
      await tester.pumpAndSettle();
      for (final tab in ['Classes', 'Account', 'Tests']) {
        await tester.tap(find.text(tab).last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: tab);
      }
    });
  });

  group('roles', () {
    testAppWidgets('an admin manages other accounts from the Account tab', (
      tester,
    ) async {
      final accounts = FakeAccountRepository([
        AccountProfile(
          uid: teacher.uid,
          email: teacher.email,
          displayName: teacher.displayName,
          roles: {Role.teacher, Role.admin},
        ),
        AccountProfile(uid: 'other', displayName: 'Juana Reyes'),
      ]);
      await _pumpApp(
        tester,
        auth: FakeAuthRepository(signedIn: teacher),
        accounts: accounts,
      );
      await tester.tap(find.text('Account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Accounts and roles'));
      await tester.pumpAndSettle();

      expect(find.text('Maria Clara Santos (you)'), findsOneWidget);
      await tester.tap(find.text('Juana Reyes'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(SwitchListTile, 'Admin'));
      await tester.pumpAndSettle();

      expect(accounts['other']?.roles, {Role.teacher, Role.admin});
    });

    testAppWidgets('a teacher sees no admin tools', (tester) async {
      await _pumpApp(tester, auth: FakeAuthRepository(signedIn: teacher));
      await tester.tap(find.text('Account'));
      await tester.pumpAndSettle();
      expect(find.text('Accounts and roles'), findsNothing);
    });

    testAppWidgets('a turned-off account can only sign out', (tester) async {
      final auth = FakeAuthRepository(signedIn: teacher);
      await _pumpApp(
        tester,
        auth: auth,
        accounts: FakeAccountRepository([
          AccountProfile(uid: teacher.uid, disabled: true),
        ]),
      );
      expect(find.text('This account is turned off'), findsOneWidget);
      expect(find.text('Tests'), findsNothing);

      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      expect(auth.currentUser, isNull);
    });
  });
}
