import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:egrado/data/database/tables.dart';
import 'package:egrado/data/sync/sync_tables.dart';
import 'package:egrado/domain/access_code.dart';

part 'app_database.g.dart';

/// The app's SQLite database. Everything a teacher enters or scans is saved
/// here first, so the app works offline; every change is also queued (see
/// `lib/data/sync/`) and uploaded to the cloud when there is a connection.
@DriftDatabase(
  tables: [
    SchoolClasses,
    Students,
    Exams,
    ExamResults,
    RecordNames,
    RecordPlacements,
    Settings,
    GradedTasks,
    TaskScores,
    RubricRatings,
    AttendanceSessions,
    AttendanceMarks,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open('egrado'));

  /// Each signed-in teacher gets their own database file, so two teachers
  /// sharing a tablet never see each other's classes.
  AppDatabase.forUser(String uid)
    : super(_open('egrado_${_safeFileName(uid)}'));

  /// On web, drift needs the sqlite3 WebAssembly module and its worker,
  /// both served from the `web/` folder (versions must match pubspec.lock).
  static QueryExecutor _open(String name) => driftDatabase(
    name: name,
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );

  static String _safeFileName(String uid) =>
      uid.replaceAll(RegExp('[^A-Za-z0-9_-]'), '_');

  @override
  int get schemaVersion => 10;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _setUpSync();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // Grading: DepEd policy per class, what each test counts toward,
        // and what was written into the teacher's E-Class Record.
        await m.addColumn(schoolClasses, schoolClasses.gradingPolicy);
        await m.addColumn(schoolClasses, schoolClasses.subjectGroup);
        await m.addColumn(exams, exams.gradingPeriod);
        await m.addColumn(exams, exams.gradeCategory);
        await m.createTable(recordNames);
        await m.createTable(recordPlacements);
      } else if (from < 3) {
        // Version 2 saved a DepEd component plus an exam part; a test now
        // counts under one category id of the class's grading scheme.
        await m.alterTable(
          TableMigration(
            exams,
            newColumns: [exams.gradeCategory],
            columnTransformer: {
              exams.gradeCategory: const CustomExpression<String>(
                "CASE WHEN grade_component = 'exam' "
                "THEN COALESCE(exam_part, 'exam') ELSE grade_component END",
              ),
            },
          ),
        );
      }
      if (from < 3) {
        // Grading schemes: a class can carry its own rules (college).
        await m.addColumn(schoolClasses, schoolClasses.customScheme);
        // Whether the teacher's workspace is set up for DepEd or college.
        await m.createTable(settings);
      }
      if (from < 4) {
        // Access codes for the results page, one per existing student.
        await m.addColumn(students, students.accessCode);
        // Added here too (version 10): handing out codes reads whole rows.
        await m.addColumn(students, students.studentId);
        await m.addColumn(students, students.email);
        await _giveAccessCodes();
      }
      if (from < 5) {
        // Scores the teacher types in: performance tasks, rubrics, orals.
        await m.createTable(gradedTasks);
        await m.createTable(taskScores);
      }
      if (from < 6) {
        // Attitude rubrics and the attendance sheet.
        if (from >= 5) await m.addColumn(gradedTasks, gradedTasks.criteria);
        await m.createTable(rubricRatings);
        await m.createTable(attendanceSessions);
        await m.createTable(attendanceMarks);
      }
      if (from < 7) {
        // Cloud sync: track every change, and upload what is already here.
        await _setUpSync();
        for (final sql in syncQueueEverything()) {
          await customStatement(sql);
        }
      }
      if (from < 8) {
        // Terms are added one at a time instead of all shown at once.
        await m.addColumn(schoolClasses, schoolClasses.openPeriods);
      }
      if (from < 9) {
        // A class is a subject taught to a section (DepEd) or block
        // (college), not just a name.
        await m.addColumn(schoolClasses, schoolClasses.subject);
        await m.addColumn(schoolClasses, schoolClasses.section);
        await m.addColumn(schoolClasses, schoolClasses.gradeLevel);
      }
      if (from >= 4 && from < 10) {
        // Student IDs and emails, for sharing results.
        await m.addColumn(students, students.studentId);
        await m.addColumn(students, students.email);
      }
    },
    // Deleting a class must also delete its students, tests and scores.
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Future<void> _setUpSync() async {
    for (final sql in syncSetupStatements()) {
      await customStatement(sql);
    }
  }

  Future<void> _giveAccessCodes() async {
    final codes = AccessCodeGenerator();
    final taken = <String, Set<String>>{};
    for (final row in await select(students).get()) {
      final inClass = taken[row.classId] ??= {};
      final code = codes.next(taken: inClass);
      inClass.add(code);
      await (update(students)..where(
            (s) => s.classId.equals(row.classId) & s.number.equals(row.number),
          ))
          .write(StudentsCompanion(accessCode: Value(code)));
    }
  }
}
