import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/data/sync/sync_models.dart';
import 'package:egrado/domain/access_control.dart';
import 'package:egrado/ui/root/root_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_accounts.dart';
import '../support/fake_auth.dart';
import '../support/fake_sync_remote.dart';
import '../support/fixtures.dart';
import '../support/seed.dart';

Future<void> _pumpApp(
  WidgetTester tester, {
  required FakeAuthRepository auth,
  FakeAccountRepository? accounts,
  bool guided = true,
  Future<void> Function(AppDatabase db)? seed,
  Size size = const Size(400, 860),
  double textScale = 1,
  SyncRemote? remote,
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final db = memoryDatabase();
  await tester.runAsync(() async {
    if (guided) await DriftWorkspaceRepository(db).setGuideDone();
    await seed?.call(db);
  });
  await tester.pumpWidget(
    EgradoApp(
      auth: auth,
      accounts: accounts ?? FakeAccountRepository(),
      openDatabase: (_) => db,
      openSync: (_) => remote,
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

void main() {
  testAppWidgets('a new teacher is guided to a class, a step at a time', (
    tester,
  ) async {
    await _pumpApp(tester, auth: FakeAuthRepository(), guided: false);
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to eGrado'), findsOneWidget);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    expect(find.text('Step 1 of 4'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Mathematics');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Step 2 of 4'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Rizal');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Going back keeps what was typed, and doesn't make a second class.
    expect(find.text('Step 3 of 4'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Mabini');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Cruz, Ana\nReyes, Ben');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add 2 students'));
    await tester.pumpAndSettle();

    expect(find.text('Step 4 of 4'), findsOneWidget);
    await tester.ensureVisible(find.text('Upload Excel file'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Upload Excel file'));
    await tester.pumpAndSettle();
    expect(find.text('Feature coming soon'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Your class is ready'), findsOneWidget);
    await tester.tap(find.text('Go to my classes'));
    await tester.pumpAndSettle();
    expect(find.text('Mathematics · Mabini'), findsOneWidget);
    expect(find.text('Mathematics · Rizal'), findsNothing);
    expect(find.textContaining('2 students'), findsOneWidget);
  });

  testAppWidgets('a new teacher can explore on their own instead', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      auth: FakeAuthRepository(signedIn: teacher),
      guided: false,
    );
    await tester.tap(find.text('Explore on my own'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testAppWidgets('the guide can be left part-way and opened again', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      auth: FakeAuthRepository(signedIn: teacher),
      guided: false,
    );
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set up later'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Setup guide'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to eGrado'), findsOneWidget);
    await tester.tap(find.text('Explore on my own'));
    await tester.pumpAndSettle();
    expect(find.text('Maria Clara Santos'), findsOneWidget);
  });

  testAppWidgets('a teacher with classes is not shown the guide', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      auth: FakeAuthRepository(signedIn: teacher),
      guided: false,
      seed: seedSchool,
    );
    expect(find.text('Welcome to eGrado'), findsNothing);
    expect(find.text('Science Quiz'), findsOneWidget);
  });

  group('signing in on a new phone', () {
    const gateTables = ['settings', 'school_classes', 'exams'];

    Future<void> download(
      WidgetTester tester,
      FakeRemote remote, {
      List<RemoteRow> classes = const [],
    }) async {
      await tester.runAsync(() async {
        for (final table in gateTables) {
          remote.send(table, table == 'school_classes' ? classes : const []);
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
    }

    testAppWidgets('a returning teacher waits for classes, then sees them', (
      tester,
    ) async {
      final remote = FakeRemote();
      await _pumpApp(
        tester,
        auth: FakeAuthRepository(signedIn: teacher),
        guided: false,
        remote: remote,
        settle: false,
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Getting your classes and tests…'), findsOneWidget);
      expect(find.text('Welcome to eGrado'), findsNothing);

      await download(
        tester,
        remote,
        classes: [
          RemoteRow(
            table: 'school_classes',
            key: const {'id': 'c1'},
            data: const {
              'id': 'c1',
              'name': 'Science – Rizal',
              'created_at': 0,
            },
            updatedAt: DateTime.utc(2026, 12),
          ),
        ],
      );
      expect(find.text('Welcome to eGrado'), findsNothing);
      expect(find.text('Getting your classes and tests…'), findsNothing);
    });

    testAppWidgets('a new teacher gets the guide once nothing came', (
      tester,
    ) async {
      final remote = FakeRemote();
      await _pumpApp(
        tester,
        auth: FakeAuthRepository(signedIn: teacher),
        guided: false,
        remote: remote,
        settle: false,
      );
      await download(tester, remote);
      expect(find.text('Welcome to eGrado'), findsOneWidget);
    });
  });

  testAppWidgets('Account holds the grading system upload, coming soon', (
    tester,
  ) async {
    await _pumpApp(tester, auth: FakeAuthRepository(signedIn: teacher));
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.textContaining('I teach'), findsNothing);
    await tester.tap(find.text('Grading system'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Upload Excel file'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Upload Excel file'));
    await tester.pumpAndSettle();
    expect(find.text('Feature coming soon'), findsOneWidget);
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
    await tester.ensureVisible(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome'), findsOneWidget);
  });

  group('large text on a small phone', () {
    testAppWidgets('guide, sign-in and tabs have no overflow at 1.6×', (
      tester,
    ) async {
      const small = Size(360, 740);
      await _pumpApp(
        tester,
        auth: FakeAuthRepository(),
        guided: false,
        size: small,
        textScale: 1.6,
      );
      await tester.tap(find.text('Continue with Google'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'welcome');
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      for (final word in ['Mathematics', 'Grade 7 – Sampaguita']) {
        expect(tester.takeException(), isNull, reason: word);
        await tester.enterText(find.byType(TextField), word);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull, reason: 'students');
      await tester.tap(find.text('Skip this step'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'grading');
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'done');
      await tester.tap(find.text('Go to my classes'));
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
