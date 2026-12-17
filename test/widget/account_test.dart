import 'package:egrado/data/accounts/account_repository.dart';
import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/domain/access_control.dart';
import 'package:egrado/domain/app_user.dart';
import 'package:egrado/ui/account/account_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../support/app_harness.dart';
import '../support/fake_accounts.dart';
import '../support/fake_auth.dart';
import '../support/fake_links.dart';
import '../support/seed.dart';

const _passwordTeacher = AppUser(
  uid: 'teacher-2',
  email: 'jose@school.ph',
  usesPassword: true,
);

void main() {
  late FakeAuthRepository auth;
  late FakeAccountRepository accounts;
  late FakeLinkShare sharer;

  Future<AppDatabase> pumpAccount(
    WidgetTester tester, {
    AppUser? user,
    bool hasPro = true,
  }) {
    auth = FakeAuthRepository(signedIn: user ?? teacher);
    final uid = (user ?? teacher).uid;
    accounts = FakeAccountRepository([AccountProfile.fallback(uid: uid)]);
    sharer = FakeLinkShare();
    return pumpPage(
      tester,
      Provider<AccountRepository>.value(
        value: accounts,
        child: const AccountPage(),
      ),
      auth: auth,
      links: FakeResultsLinks(),
      linkSharer: sharer,
      seed: seedSchool,
      hasPro: hasPro,
    );
  }

  Future<void> tapDelete(WidgetTester tester) async {
    await tester.scrollUntilVisible(find.text('Delete my account'), 200);
    await tester.ensureVisible(find.text('Delete my account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete my account'));
    await tester.pumpAndSettle();
  }

  Future<int> classCount(WidgetTester tester, AppDatabase db) async =>
      (await tester.runAsync(() => db.select(db.schoolClasses).get()))!.length;

  testAppWidgets('the Account page says which plan the teacher is on', (
    tester,
  ) async {
    await pumpAccount(tester, hasPro: false);
    expect(find.text('Free plan'), findsOneWidget);
    expect(find.textContaining('Up to 3 classes'), findsOneWidget);
  });

  testAppWidgets('a Pro teacher sees until when', (tester) async {
    await pumpAccount(tester);
    expect(find.text('eGrado Pro'), findsOneWidget);
    expect(find.textContaining('Until '), findsOneWidget);
  });

  testAppWidgets('deleting asks first and names what will be lost', (
    tester,
  ) async {
    final db = await pumpAccount(tester);
    await tapDelete(tester);

    expect(find.text('Delete your account?'), findsOneWidget);
    expect(find.textContaining('cannot be undone'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(accounts.deleted, isEmpty);
    expect(await classCount(tester, db), 1);
  });

  testAppWidgets('a Google teacher deletes everything after confirming', (
    tester,
  ) async {
    final db = await pumpAccount(tester);
    await tapDelete(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete my account'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(accounts.deleted, [teacher.uid]);
    expect(auth.deletedUids, [teacher.uid]);
    expect(await classCount(tester, db), 0);
  });

  testAppWidgets('a password teacher types the password first', (tester) async {
    await pumpAccount(tester, user: _passwordTeacher);
    await tapDelete(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete my account'));
    await tester.pumpAndSettle();

    expect(find.text('Type your password'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'wrong');
    await tester.tap(find.widgetWithText(FilledButton, 'Delete my account'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('That password is not correct.'), findsOneWidget);
    expect(accounts.deleted, isEmpty);
  });

  testAppWidgets('offline: says so and keeps the classes', (tester) async {
    final db = await pumpAccount(tester);
    accounts.offline = true;
    await tapDelete(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete my account'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.textContaining('could not be deleted'), findsOneWidget);
    expect(await classCount(tester, db), 1);
    expect(auth.currentUser, isNotNull);
  });

  testAppWidgets('feedback opens a message that says which app it is', (
    tester,
  ) async {
    await pumpAccount(tester);
    await tester.scrollUntilVisible(find.text('Send feedback'), 200);
    await tester.ensureVisible(find.text('Send feedback'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send feedback'));
    await tester.pumpAndSettle();

    expect(sharer.shared, startsWith('eGrado'));
    expect(sharer.shared, contains('What happened, or what would help?'));
  });
}
