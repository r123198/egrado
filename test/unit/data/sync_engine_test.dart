import 'dart:async';

import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/graded_task_repository.dart';
import 'package:egrado/data/sync/sync_engine.dart';
import 'package:egrado/data/sync/sync_models.dart';
import 'package:egrado/data/sync/sync_store.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/graded_task.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_sync_remote.dart';
import '../../support/fixtures.dart';

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 30));

RemoteRow _row(
  String table,
  Map<String, Object?> key,
  Map<String, Object?>? data, {
  int at = 1,
}) => RemoteRow(
  table: table,
  key: key,
  data: data,
  updatedAt: DateTime.utc(2026, 12, 1, 0, 0, at),
);

const _class = {'id': 'c1', 'name': 'Grade 7 – Rizal', 'created_at': 0};

void main() {
  late AppDatabase db;
  late SyncStore store;
  late FakeRemote remote;
  final engines = <SyncEngine>[];

  setUp(() {
    db = memoryDatabase();
    store = SyncStore(db);
    remote = FakeRemote();
  });
  tearDown(() async {
    for (final e in engines) {
      e.dispose();
    }
    engines.clear();
    await db.close();
  });

  SyncEngine make({Duration waitAfter = const Duration(seconds: 5)}) {
    final engine = SyncEngine(
      store: store,
      remote: remote,
      localChanges: db.tableUpdates().map((_) {}),
      debounce: Duration.zero,
      waitAfter: waitAfter,
      retryAfter: const Duration(hours: 1),
    );
    engines.add(engine);
    return engine;
  }

  // Through drift, like the repositories, so listeners hear of it.
  Future<void> addClass() => db.customInsert(
    'INSERT INTO school_classes (id, name, created_at) '
    "VALUES ('c1', 'Grade 7 – Rizal', 0)",
    updates: {db.schoolClasses},
  );

  Future<void> addStudent(int number) => db.customStatement(
    'INSERT INTO students (class_id, number, name, access_code) '
    "VALUES ('c1', $number, 'Student $number', 'ABC')",
  );

  group('the outbox', () {
    test('records inserts, updates and deletes, cascades included', () async {
      await addClass();
      await addStudent(1);
      await addStudent(2);
      await db.customStatement(
        "UPDATE school_classes SET name = 'Renamed' WHERE id = 'c1'",
      );
      expect(await store.pendingCount(), 3);

      await db.customStatement("DELETE FROM school_classes WHERE id = 'c1'");
      final batch = await store.nextBatch();
      // Each row once, as it is now: all gone.
      expect(
        {for (final c in batch.changes) '${c.table} ${c.docId}': c.data},
        {
          'school_classes c1': null,
          'students c1%7C1': null,
          'students c1%7C2': null,
        },
      );
    });

    test('catches writes made through the repositories', () async {
      await addClass();
      await addStudent(1);
      final tasks = DriftGradedTaskRepository(db);
      final id = await tasks.createTask(
        classId: 'c1',
        title: 'Project',
        highestScore: 50,
        tag: const GradeTag(period: 1, categoryId: 'quizzes'),
      );
      await tasks.setMarks(id, {1: const ScoredMark(45)});
      final batch = await store.nextBatch();
      final score = batch.changes.singleWhere((c) => c.table == 'task_scores');
      expect(score.key, {'task_id': id, 'student_number': 1});
      expect(score.data?['score'], 45.0);
    });
  });

  group('uploading', () {
    test('sends each changed row and empties the outbox', () async {
      await addClass();
      final engine = make();
      await engine.pushNow();
      expect(remote.uploaded.single.table, 'school_classes');
      expect(remote.uploaded.single.data, {
        ..._class,
        'grading_policy': null,
        'subject_group': null,
        'custom_scheme': null,
        'open_periods': 1,
        'subject': null,
        'section': null,
        'grade_level': null,
      });
      expect(await store.pendingCount(), 0);
      expect(engine.status.value, const SyncStatus.upToDate());
    });

    test('uploads by itself soon after a change', () async {
      make().start();
      await addClass();
      await _settle();
      expect(remote.uploaded, hasLength(1));
    });

    test('offline: work stays queued, and goes up once back online', () async {
      final engine = make(waitAfter: const Duration(milliseconds: 10));
      remote.hold = Completer();
      await addClass();
      final push = engine.pushNow();
      await _settle();
      expect(engine.status.value, const SyncStatus.waiting(1));
      expect(await store.pendingCount(), 1);

      // A change made while offline joins the queue.
      await addStudent(1);
      remote.hold?.complete();
      await push;
      await engine.pushNow();
      expect(await store.pendingCount(), 0);
      expect(engine.status.value, const SyncStatus.upToDate());
    });

    test('a refused upload keeps the work for a later try', () async {
      final engine = make();
      remote.fail = true;
      await addClass();
      await engine.pushNow();
      expect(await store.pendingCount(), 1);
      expect(engine.status.value, isA<SyncFailed>());

      remote.fail = false;
      await engine.pushNow();
      expect(await store.pendingCount(), 0);
    });
  });

  group('downloading', () {
    test('applies rows from another device without queueing them', () async {
      make().start();
      await _settle();
      remote.send('school_classes', [
        _row('school_classes', {'id': 'c1'}, _class),
      ]);
      await _settle();
      final rows = await db.select(db.schoolClasses).get();
      expect(rows.single.name, 'Grade 7 – Rizal');
      expect(await store.pendingCount(), 0);
    });

    test('a student that arrives before their class waits for it', () async {
      make().start();
      await _settle();
      remote.send('students', [
        _row(
          'students',
          {'class_id': 'c1', 'number': 1},
          {
            'class_id': 'c1',
            'number': 1,
            'name': 'Dela Cruz, Juan',
            'access_code': 'K7P4QM',
          },
        ),
      ]);
      await _settle();
      remote.send('school_classes', [
        _row('school_classes', {'id': 'c1'}, _class),
      ]);
      await _settle();
      expect(
        (await db.select(db.students).get()).single.name,
        'Dela Cruz, Juan',
      );
    });

    test('a change not uploaded yet wins over the cloud', () async {
      await addClass();
      await db.customStatement(
        "UPDATE school_classes SET name = 'Mine' WHERE id = 'c1'",
      );
      final engine = make();
      remote.hold = Completer(); // offline, so it stays queued
      engine.start();
      await _settle();
      remote.send('school_classes', [
        _row('school_classes', {'id': 'c1'}, {..._class, 'name': 'Theirs'}),
      ]);
      await _settle();
      expect((await db.select(db.schoolClasses).get()).single.name, 'Mine');
      remote.hold?.complete();
    });

    test('a deletion elsewhere removes the row here', () async {
      await addClass();
      await addStudent(1);
      await store.markPushed(1 << 30);
      make().start();
      await _settle();
      remote.send('school_classes', [
        _row('school_classes', {'id': 'c1'}, null),
      ]);
      await _settle();
      expect(await db.select(db.schoolClasses).get(), isEmpty);
      expect(await db.select(db.students).get(), isEmpty);
      expect(await store.pendingCount(), 0);
    });

    test('columns from a newer app version are ignored', () async {
      make().start();
      await _settle();
      remote.send('school_classes', [
        _row('school_classes', {'id': 'c1'}, {..._class, 'colour': 'red'}),
      ]);
      await _settle();
      expect(await db.select(db.schoolClasses).get(), hasLength(1));
    });

    test('carries on from where the last download stopped', () async {
      make().start();
      await _settle();
      remote.send('school_classes', [
        _row('school_classes', {'id': 'c1'}, _class, at: 7),
      ]);
      await _settle();
      engines.removeLast().dispose();

      make().start();
      await _settle();
      expect(
        remote.since['school_classes'],
        DateTime.utc(2026, 12, 1, 0, 0, 7),
      );
      expect(remote.since['students'], isNull);
    });
  });

  group('catching up', () {
    Future<bool> isDone(Future<void> future) async {
      var done = false;
      unawaited(future.then((_) => done = true));
      await _settle();
      return done;
    }

    test('waits for the cloud, not the offline copy', () async {
      final engine = make()..start();
      await _settle();
      final caughtUp = engine.caughtUp(['school_classes', 'exams']);

      remote.send('school_classes', const [], isCurrent: false);
      expect(await isDone(caughtUp), isFalse);

      remote.send('school_classes', [
        _row('school_classes', {'id': 'c1'}, _class),
      ]);
      remote.send('exams', const []);
      expect(await isDone(caughtUp), isTrue);
      // The rows were saved before it said so.
      final classes = await db.select(db.schoolClasses).get();
      expect(classes.map((c) => c.id), ['c1']);
    });

    test('gives up waiting when the cloud cannot be reached', () async {
      final engine = make()..start();
      await _settle();
      final caughtUp = engine.caughtUp(['school_classes']);
      remote.failWatch('school_classes');
      expect(await isDone(caughtUp), isTrue);
    });

    test('stops anyone waiting when sync stops', () async {
      final engine = make()..start();
      await _settle();
      final caughtUp = engine.caughtUp(['school_classes']);
      engine.stop();
      expect(await isDone(caughtUp), isTrue);
    });
  });
}
