import 'package:egrado/data/accounts/account_deletion.dart';
import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/data/sync/sync_store.dart';
import 'package:egrado/domain/access_control.dart';
import 'package:egrado/domain/app_user.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_accounts.dart';
import '../../support/fake_auth.dart';
import '../../support/fake_links.dart';
import '../../support/fixtures.dart';
import '../../support/seed.dart';

const _passwordTeacher = AppUser(
  uid: 'teacher-2',
  email: 'jose@school.ph',
  usesPassword: true,
);

void main() {
  late AppDatabase db;
  late FakeAuthRepository auth;
  late FakeAccountRepository accounts;
  late FakeResultsLinks links;
  late int syncStops;

  AccountDeletion deletion() => AccountDeletion(
    auth: auth,
    accounts: accounts,
    links: links,
    workspace: DriftWorkspaceRepository(db),
    stopSync: () => syncStops++,
  );

  Future<int> classCount() async =>
      (await db.select(db.schoolClasses).get()).length;

  Future<int> waitingUploads() => SyncStore(db).pendingCount();

  setUp(() async {
    db = memoryDatabase();
    await seedSchool(db);
    auth = FakeAuthRepository(signedIn: teacher);
    accounts = FakeAccountRepository([
      AccountProfile.fallback(uid: teacher.uid, email: teacher.email),
    ]);
    links = FakeResultsLinks();
    syncStops = 0;
  });

  tearDown(() => db.close());

  test('deletes online data, this device\'s data, and the sign-in', () async {
    final deleted = await deletion().run();

    expect(deleted, isTrue);
    expect(syncStops, 1);
    expect(accounts.deleted, [teacher.uid]);
    expect(await classCount(), 0);
    expect(await waitingUploads(), 0, reason: 'nothing left to re-upload');
    expect(auth.deletedUids, [teacher.uid]);
    expect(auth.currentUser, isNull);
  });

  test('closing the Google window deletes nothing', () async {
    auth.googleCancels = true;

    final deleted = await deletion().run();

    expect(deleted, isFalse);
    expect(syncStops, 0);
    expect(accounts.deleted, isEmpty);
    expect(await classCount(), 1);
    expect(auth.currentUser, isNotNull);
  });

  test('a wrong password deletes nothing and says so', () async {
    auth = FakeAuthRepository(signedIn: _passwordTeacher);

    await expectLater(
      deletion().run(password: 'wrong'),
      throwsA(
        isA<AccountDeletionFailure>().having(
          (f) => f.message,
          'message',
          contains('password'),
        ),
      ),
    );
    expect(accounts.deleted, isEmpty);
    expect(await classCount(), 1);
  });

  test('the right password goes ahead', () async {
    auth = FakeAuthRepository(signedIn: _passwordTeacher);

    expect(await deletion().run(password: 'secret1'), isTrue);
    expect(auth.deletedUids, [_passwordTeacher.uid]);
  });

  test(
    'offline: keeps the classes here and queues them to upload again',
    () async {
      await SyncStore(db).markPushed(1 << 30); // all uploaded earlier
      accounts.offline = true;

      await expectLater(
        deletion().run(),
        throwsA(isA<AccountDeletionFailure>()),
      );

      expect(await classCount(), 1);
      expect(await waitingUploads(), greaterThan(0));
      expect(auth.currentUser, isNotNull);
      expect(auth.deletedUids, isEmpty);
    },
  );

  test('results links are stopped too', () async {
    links.reports['link-1'] = {'k': 'report'};

    await deletion().run();

    expect(links.reports, isEmpty);
  });

  test('signed out: refuses plainly', () async {
    auth = FakeAuthRepository();

    await expectLater(deletion().run(), throwsA(isA<AccountDeletionFailure>()));
  });
}
