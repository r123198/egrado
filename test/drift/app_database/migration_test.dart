// Checks that a teacher's saved data survives an app update.
//
// The schemas in drift_schemas/ are snapshots of every version that left
// this repo. When you raise `schemaVersion`, run
//   fvm dart run drift_dev make-migrations
// to add the new snapshot, then run these tests.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:egrado/data/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';
import 'generated/schema_v10.dart' as v10;
import 'generated/schema_v9.dart' as v9;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  final latest = GeneratedHelper.versions.last;

  test('the newest snapshot is the version the app opens', () async {
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory()));
    addTearDown(db.close);
    expect(db.schemaVersion, latest);
  });

  for (final from in GeneratedHelper.versions.where((v) => v != latest)) {
    test('upgrading from version $from gives the current tables', () async {
      final schema = await verifier.schemaAt(from);
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      // Extra tables (the sync outbox, made with plain SQL) are allowed.
      await verifier.migrateAndValidate(db, latest);
    });
  }

  test('a class and its students keep everything when upgrading from '
      'version 9', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 9,
      newVersion: latest,
      createOld: v9.DatabaseAtV9.new,
      createNew: v10.DatabaseAtV10.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, old) {
        batch.insert(
          old.schoolClasses,
          const v9.SchoolClassesData(
            id: 'c1',
            name: 'Math 7 – Rizal',
            createdAt: 1700000000,
            openPeriods: 2,
            subject: 'Math',
            section: 'Rizal',
            gradeLevel: '7',
          ),
        );
        batch.insert(
          old.students,
          const v9.StudentsData(
            classId: 'c1',
            number: 1,
            name: 'Dela Cruz, Juan',
            accessCode: 'K7Q2',
          ),
        );
      },
      validateItems: (db) async {
        final classes = await db.select(db.schoolClasses).get();
        expect(classes.single.name, 'Math 7 – Rizal');
        expect(classes.single.subject, 'Math');
        expect(classes.single.openPeriods, 2);
        final students = await db.select(db.students).get();
        expect(students.single.name, 'Dela Cruz, Juan');
        expect(students.single.accessCode, 'K7Q2');
        expect(students.single.studentId, isNull);
      },
    );
  });
}
