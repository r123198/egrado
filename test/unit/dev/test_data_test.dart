import 'package:drift/drift.dart' show Table, TableInfo;
import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/attendance_repository.dart';
import 'package:egrado/data/repositories/class_record_repository.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/data/repositories/graded_task_repository.dart';
import 'package:egrado/dev/scan_sheets.dart';
import 'package:egrado/dev/test_data.dart';
import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/domain/exam_result.dart';
import 'package:egrado/ui/grades/grades_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

void main() {
  late AppDatabase db;
  late TestData data;

  setUp(() {
    db = memoryDatabase();
    addTearDown(db.close);
    data = TestData(db);
  });

  Future<GradesViewModel> grades(String name) async {
    final all = await DriftClassRepository(db).watchOverviews().first;
    final vm = GradesViewModel(
      classId: all.firstWhere((c) => c.name.startsWith(name)).id,
      classes: DriftClassRepository(db),
      exams: DriftExamRepository(db),
      records: DriftClassRecordRepository(db),
      tasks: DriftGradedTaskRepository(db),
      attendance: DriftAttendanceRepository(db),
    );
    addTearDown(vm.dispose);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return vm;
  }

  test('adds three classes once', () async {
    expect(await data.add(), isTrue);
    expect(await data.add(), isFalse);
    final all = await DriftClassRepository(db).watchOverviews().first;
    expect(all, hasLength(3));
  });

  test('the finished class has passing and failing final grades', () async {
    await data.add();
    final vm = await grades('TEST 101');
    final finals = [for (final g in vm.summary) g.finalGrade];
    expect(finals, hasLength(12));
    expect(finals, isNot(contains(null)));
    final passed = finals.where((g) => vm.scheme.scale.passes(g ?? 0));
    expect(passed.length, inInclusiveRange(6, 10));
  });

  test('the ongoing class has Prelim grades but no Midterm yet', () async {
    await data.add();
    final vm = await grades('TEST 102');
    for (final g in vm.summary) {
      expect(g.periods.first, isNotNull);
      expect(g.periods[1], isNull);
    }
  });

  test('removing leaves nothing but the teacher’s own class', () async {
    final classes = DriftClassRepository(db);
    final own = await classes.createClass(
      const ClassIdentity(subject: 'Mine', section: 'A'),
    );
    await data.add();
    // A renamed test class still goes.
    final renamed = (await classes.watchOverviews().first).firstWhere(
      (c) => c.name.startsWith('TEST 101'),
    );
    await classes.updateIdentity(
      renamed.id,
      const ClassIdentity(subject: 'Renamed', section: 'B'),
    );
    expect(await data.remove(), isTrue);
    expect((await classes.watchOverviews().first).map((c) => c.id), [own]);
    for (final table in <TableInfo<Table, Object?>>[
      db.exams,
      db.examResults,
      db.gradedTasks,
      db.taskScores,
      db.rubricRatings,
      db.attendanceSessions,
      db.attendanceMarks,
      db.students,
      db.settings,
    ]) {
      expect(await db.select(table).get(), isEmpty);
    }
    expect(await data.remove(), isFalse);
  });

  test('the scan class is ready to scan, and goes with the rest', () async {
    expect(await data.addScanClass(), isTrue);
    expect(await data.addScanClass(), isFalse);
    final classes = DriftClassRepository(db);
    final added = (await classes.watchOverviews().first).single;
    expect(added.name, ScanClass.name);
    final exams = await DriftExamRepository(db).watchOverviews(added.id).first;
    expect(exams, hasLength(2));
    expect(exams.every((o) => o.exam.hasCompleteKey), isTrue);
    expect(await db.select(db.examResults).get(), isEmpty);

    await data.add();
    expect(await data.remove(), isTrue);
    expect(await classes.watchOverviews().first, isEmpty);
  });

  test('scan papers get the scores they are meant to', () {
    for (final test in ScanClass.tests) {
      for (var i = 0; i < ScanClass.students.length; i++) {
        expect(
          scoreAnswers(test.exam(), test.answersOf(i)),
          test.key.length - test.wrong[i],
        );
      }
    }
  });
}
