import 'dart:convert';

import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/attendance_repository.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/data/repositories/graded_task_repository.dart';
import 'package:egrado/data/repositories/result_repository.dart';
import 'package:egrado/dev/scan_sheets.dart';
import 'package:egrado/domain/attendance.dart';
import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/exam_result.dart';
import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/domain/rubric.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/grading/scheme_presets.dart';

/// Made-up students and roughly what each scores, in percent: from top
/// marks to failing, so every grade shows up somewhere.
const _students = [
  ('Abad, Andrea', 99),
  ('Bello, Marco', 96),
  ('Castro, Nina', 92),
  ('Diaz, Paolo', 89),
  ('Espino, Carla', 86),
  ('Flores, Miguel', 83),
  ('Gomez, Trisha', 80),
  ('Herrera, Leo', 77),
  ('Ignacio, Faye', 75),
  ('Jimenez, Rico', 72),
  ('Lopez, Bea', 65),
  ('Navarro, Sam', 55),
];

const _choices = 4;

/// Throwaway classes for trying every grading feature by hand. What was
/// added is remembered in a setting, so [remove] deletes exactly that and
/// nothing the teacher made.
class TestData {
  TestData(this._db)
    : _classes = DriftClassRepository(_db),
      _exams = DriftExamRepository(_db),
      _results = DriftResultRepository(_db),
      _tasks = DriftGradedTaskRepository(_db),
      _attendance = DriftAttendanceRepository(_db);

  static const settingKey = 'dev_test_classes';

  final AppDatabase _db;
  final ClassRepository _classes;
  final ExamRepository _exams;
  final ResultRepository _results;
  final GradedTaskRepository _tasks;
  final AttendanceRepository _attendance;

  /// Adds the test classes, all or nothing. False when already added.
  Future<bool> add() => _db.transaction(() async {
    if (await _savedIds() != null) return false;
    await _saveIds([
      await _finishedClass(),
      await _classInProgress(),
      await _classToScan(),
    ]);
    return true;
  });

  /// Adds the [ScanClass] with nothing scanned yet. False when it is
  /// already there.
  Future<bool> addScanClass() => _db.transaction(() async {
    final all = await _classes.watchOverviews().first;
    if (all.any((c) => c.name == ScanClass.name)) return false;
    await _saveIds([...?await _savedIds(), await _scanClass()]);
    return true;
  });

  Future<void> _saveIds(List<String> ids) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(key: settingKey, value: jsonEncode(ids)),
      );

  /// Deletes the test classes with everything in them. False when there
  /// were none.
  Future<bool> remove() => _db.transaction(() async {
    final ids = await _savedIds();
    if (ids == null) return false;
    for (final id in ids) {
      await _classes.deleteClass(id);
    }
    await (_db.delete(
      _db.settings,
    )..where((s) => s.key.equals(settingKey))).go();
    return true;
  });

  Future<List<String>?> _savedIds() async {
    final row = await (_db.select(
      _db.settings,
    )..where((s) => s.key.equals(settingKey))).getSingleOrNull();
    return row == null
        ? null
        : (jsonDecode(row.value) as List<Object?>).cast<String>();
  }

  /// All three terms done: final grades, passed and failed.
  Future<String> _finishedClass() async {
    final id = await _class('TEST 101', 'Block A (all terms done)', 12);
    for (var term = 1; term <= 3; term++) {
      await _quiz(id, 'Quiz 1', 20, term, 'quizzes', students: 12);
      await _task(id, 'Group activity', 50, term, 'quizzes', students: 12);
      await _attitude(id, term, 12);
      await _task(
        id,
        'Reflection paper',
        15,
        term,
        'assignments',
        students: 12,
      );
      // The last student is excused from one assignment.
      await _task(
        id,
        'Research work',
        100,
        term,
        'assignments',
        students: 12,
        excused: {12},
      );
      // In Finals one student never took the exam, which counts as 0.
      await _quiz(
        id,
        'Term exam',
        50,
        term,
        'term_exam',
        students: 12,
        absent: term == 3 ? {8} : const {},
      );
      await _classDays(id, term, 12);
    }
    await _classes.setOpenPeriods(id, 3);
    return id;
  }

  /// Prelim done; the Midterm exam is listed but not scored, so Midterm
  /// isn't final yet.
  Future<String> _classInProgress() async {
    final id = await _class('TEST 102', 'Block B (Midterm ongoing)', 8);
    await _quiz(id, 'Quiz 1', 20, 1, 'quizzes', students: 8);
    await _task(id, 'Seatwork', 25, 1, 'quizzes', students: 8);
    await _task(id, 'Homework', 20, 1, 'assignments', students: 8);
    await _task(id, 'Prelim exam', 100, 1, 'term_exam', students: 8);
    await _task(id, 'Seatwork', 25, 2, 'quizzes', students: 8);
    await _task(id, 'Homework', 20, 2, 'assignments', students: 8);
    await _task(id, 'Midterm exam', 100, 2, 'term_exam', students: 0);
    await _classes.setOpenPeriods(id, 2);
    return id;
  }

  /// Nothing scored: a test ready to print and scan, one still without an
  /// answer key, and one that doesn't count.
  Future<String> _classToScan() async {
    final id = await _class('TEST 103', 'Block C (ready to scan)', 5);
    await _quiz(id, 'Quiz 1 - ready to scan', 20, 1, 'quizzes', students: 0);
    await _exams.createExam(
      classId: id,
      title: 'Quiz 2 - no answer key',
      questionCount: 10,
      choiceCount: _choices,
      gradeTag: const GradeTag(period: 1, categoryId: 'quizzes'),
    );
    await _exams.createExam(
      classId: id,
      title: 'Practice - not counted',
      questionCount: 10,
      choiceCount: _choices,
    );
    return id;
  }

  /// Two tests with keys and pictures to scan. The assignment is already
  /// scored, so scanning every picture finishes the Prelim grade.
  Future<String> _scanClass() async {
    final id = await _classes.createClass(
      const ClassIdentity(
        subject: ScanClass.subject,
        section: ScanClass.section,
      ),
      customScheme: defaultScheme,
    );
    await _classes.addStudents(id, [
      for (final (i, name) in ScanClass.students.indexed)
        Student(number: i + 1, name: name),
    ]);
    await _classes.setContacts(id, {
      for (var n = 1; n <= ScanClass.students.length; n++)
        n: (studentId: ScanClass.studentId(n), email: null),
    });
    for (final test in ScanClass.tests) {
      final examId = await _exams.createExam(
        classId: id,
        title: test.title,
        questionCount: test.key.length,
        choiceCount: ScanTest.choices,
        gradeTag: GradeTag(period: 1, categoryId: test.categoryId),
      );
      final exam = await _exams.watchExam(examId).first;
      if (exam == null) throw StateError('The test was not saved.');
      await _exams.updateExam(exam.copyWith(answerKey: test.answerKey));
    }
    await _task(
      id,
      'Assignment 1',
      20,
      1,
      'assignments',
      students: ScanClass.students.length,
    );
    await _classDays(id, 1, ScanClass.students.length);
    return id;
  }

  Future<String> _class(String subject, String section, int count) async {
    final id = await _classes.createClass(
      ClassIdentity(subject: subject, section: section),
      customScheme: defaultScheme,
    );
    await _classes.addStudents(id, [
      for (var n = 1; n <= count; n++)
        Student(number: n, name: _students[n - 1].$1),
    ]);
    return id;
  }

  /// A student's score out of [total]: their usual percent, a little up
  /// or down with [seed].
  static int _score(int number, int total, int seed) {
    final swing = (number * 7 + seed * 5) % 5 - 2;
    final percent = (_students[number - 1].$2 + swing).clamp(0, 100);
    return (percent * total / 100).round();
  }

  /// A scanned test with a finished key and a paper per student.
  Future<void> _quiz(
    String classId,
    String title,
    int questions,
    int term,
    String category, {
    required int students,
    Set<int> absent = const {},
  }) async {
    final tag = GradeTag(period: term, categoryId: category);
    final id = await _exams.createExam(
      classId: classId,
      title: title,
      questionCount: questions,
      choiceCount: _choices,
      gradeTag: tag,
    );
    final key = [for (var q = 0; q < questions; q++) (q * 3 + term) % _choices];
    final exam = await _exams.watchExam(id).first;
    if (exam == null) throw StateError('The test was not saved.');
    await _exams.updateExam(exam.copyWith(answerKey: key));
    for (var n = 1; n <= students; n++) {
      if (absent.contains(n)) continue;
      final wrong = questions - _score(n, questions, term);
      await _results.saveResult(
        ExamResult(
          examId: id,
          studentNumber: n,
          answers: [
            // Wrong answers start at a different question per student.
            for (var q = 0; q < questions; q++)
              (q + n * 3) % questions < wrong
                  ? (key[q] + 1) % _choices
                  : key[q],
          ],
          scannedAt: DateTime.now(),
        ),
      );
    }
  }

  Future<void> _task(
    String classId,
    String title,
    int total,
    int term,
    String category, {
    required int students,
    Set<int> excused = const {},
  }) async {
    final id = await _tasks.createTask(
      classId: classId,
      title: title,
      highestScore: total.toDouble(),
      tag: GradeTag(period: term, categoryId: category),
    );
    if (students == 0) return;
    await _tasks.setMarks(id, {
      for (var n = 1; n <= students; n++)
        n: excused.contains(n)
            ? const ExcusedMark()
            : ScoredMark(_score(n, total, term + total).toDouble()),
    });
  }

  /// The attitude rubric; attendance is left for the class days to fill.
  Future<void> _attitude(String classId, int term, int students) async {
    final id = await _tasks.createTask(
      classId: classId,
      title: 'Attitude',
      highestScore: 10,
      tag: GradeTag(period: term, categoryId: 'quizzes'),
      criteria: attitudeCriteria,
    );
    final fromAttendance = attendanceCriterion(attitudeCriteria);
    await _tasks.setRatings(id, {
      for (var n = 1; n <= students; n++)
        for (var c = 0; c < attitudeCriteria.length; c++)
          if (c != fromAttendance) (n, c): _score(n, 10, c).toDouble(),
    });
  }

  Future<void> _classDays(String classId, int term, int students) async {
    for (var day = 0; day < 4; day++) {
      final id = await _attendance.addSession(
        classId: classId,
        period: term,
        date: DateTime(2026, 7 + term, 3 + day * 7),
      );
      await _attendance.setMarks(id, {
        for (var n = 1; n <= students; n++)
          n: switch ((n + day) % 11) {
            0 => AttendanceStatus.absent,
            1 || 2 => AttendanceStatus.late,
            _ => AttendanceStatus.present,
          },
      });
    }
  }
}
