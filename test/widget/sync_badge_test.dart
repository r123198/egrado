import 'dart:async';

import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/sync/firestore_sync_remote.dart';
import 'package:egrado/data/sync/sync_engine.dart';
import 'package:egrado/data/sync/sync_models.dart';
import 'package:egrado/data/sync/sync_store.dart';
import 'package:egrado/ui/widgets/sync_badge.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../support/fake_sync_remote.dart';
import '../support/fixtures.dart';

void main() {
  group('the cloud badge says where the work is', () {
    test('in plain words for each state', () {
      expect(syncStatusText(const SyncStatus.upToDate()).title, 'Saved online');
      expect(
        syncStatusText(const SyncStatus.uploading(3)).title,
        'Saving 3 changes online…',
      );
      final waiting = syncStatusText(const SyncStatus.waiting(1));
      expect(waiting.title, 'Saved on this device');
      expect(waiting.message, contains('1 change'));
      expect(waiting.message, contains('when you’re back online'));
      expect(
        syncStatusText(const SyncFailed(2, 'permission-denied')).title,
        'Couldn’t save online',
      );
    });
  });

  testWidgets('offline: the badge explains the work is safe here', (
    tester,
  ) async {
    late AppDatabase db;
    late SyncEngine engine;
    final remote = FakeRemote()..hold = Completer();
    await tester.runAsync(() async {
      db = memoryDatabase();
      await db.customStatement(
        'INSERT INTO school_classes (id, name, created_at) '
        "VALUES ('c1', 'Grade 7 – Rizal', 0)",
      );
      engine = SyncEngine(
        store: SyncStore(db),
        remote: remote,
        localChanges: const Stream.empty(),
        waitAfter: const Duration(milliseconds: 10),
      );
      unawaited(engine.pushNow());
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    addTearDown(() async {
      engine.dispose();
      await db.close();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Provider<SyncEngine?>.value(
          value: engine,
          child: const Scaffold(body: Center(child: SyncBadge())),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Saved on this device'));
    await tester.pumpAndSettle();
    expect(find.textContaining('when you’re back online'), findsOneWidget);
  });

  testWidgets('without syncing, there is no badge', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Provider<SyncEngine?>.value(
          value: null,
          child: const Scaffold(body: SyncBadge()),
        ),
      ),
    );
    expect(find.byType(IconButton), findsNothing);
  });

  group('cloud documents', () {
    test('a confirmed row is read back', () {
      final row = remoteRowFrom('students', {
        'key': {'class_id': 'c1', 'number': 1},
        'data': {'class_id': 'c1', 'number': 1, 'name': 'Juan'},
        'deleted': false,
        'updatedAt': Timestamp.fromMicrosecondsSinceEpoch(7),
      });
      expect(row?.key, {'class_id': 'c1', 'number': 1});
      expect(row?.data?['name'], 'Juan');
      expect(row?.updatedAt.microsecondsSinceEpoch, 7);
    });

    test('a deletion marker has no data', () {
      final row = remoteRowFrom('students', {
        'key': {'class_id': 'c1', 'number': 1},
        'data': null,
        'deleted': true,
        'updatedAt': Timestamp.fromMicrosecondsSinceEpoch(7),
      });
      expect(row?.data, isNull);
    });

    test('a row the server has not confirmed yet is skipped', () {
      expect(
        remoteRowFrom('students', {
          'key': {'class_id': 'c1', 'number': 1},
          'data': const <String, Object?>{},
          'deleted': false,
          'updatedAt': null,
        }),
        isNull,
      );
    });
  });
}
