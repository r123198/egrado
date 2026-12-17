import 'dart:convert';
import 'dart:io';

import 'package:egrado/domain/attendance.dart';
import 'package:egrado/domain/class_results.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/domain/results_link.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/domain/student_report.dart';
import 'package:egrado/grading/scheme_presets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

final _class = SchoolClass(
  id: 'c1',
  name: 'Class',
  customScheme: defaultScheme,
  openPeriods: 2,
  students: testClass.students,
);

/// Prelim: student 1 has 84 everywhere; student 2 missed the first
/// activity; student 3 has nothing. Two class days.
ClassResults _results({Exam? exam}) {
  final tasks = [
    for (final leaf in defaultScheme.leaves)
      GradedTask(
        id: 't-${leaf.id}',
        classId: 'c1',
        title: '${leaf.label} 1',
        highestScore: 100,
        tag: GradeTag(period: 1, categoryId: leaf.id),
        createdAt: DateTime(2026, 9),
      ),
  ];
  return ClassResults(
    schoolClass: _class,
    exams: [exam ?? testExam()],
    papers: [
      testResult(1, const [0, 1, 2, 3, 0]),
      testResult(2, const [0, 2, null, 3, 0]),
    ],
    tasks: tasks,
    savedScores: [
      for (final (i, t) in tasks.indexed) ...[
        TaskScore(taskId: t.id, studentNumber: 1, mark: const ScoredMark(84)),
        if (i > 0)
          TaskScore(taskId: t.id, studentNumber: 2, mark: const ScoredMark(60)),
      ],
    ],
    ratings: const [],
    sessions: [
      for (var d = 2; d >= 1; d--)
        AttendanceSession(
          id: 's$d',
          classId: 'c1',
          period: 1,
          date: DateTime(2026, 9, d),
          createdAt: DateTime(2026, 9, d),
        ),
    ],
    marks: const [
      AttendanceMark(
        sessionId: 's1',
        studentNumber: 1,
        status: AttendanceStatus.present,
      ),
      AttendanceMark(
        sessionId: 's2',
        studentNumber: 1,
        status: AttendanceStatus.late,
      ),
    ],
  );
}

Map<String, Object?> _report(
  LinkScope scope,
  int number, {
  bool showsAnswers = false,
  Exam? exam,
}) {
  final student = _class.students.firstWhere((s) => s.number == number);
  final report = StudentReports(
    _results(exam: exam),
    scope,
    showsAnswers: showsAnswers,
  ).reportFor(student);
  // As the page receives it.
  return jsonDecode(jsonEncode(report)) as Map<String, Object?>;
}

Map<String, Object?> _term(int period, int number) =>
    ((_report(TermScope(period), number)['terms'] as List<Object?>).single)
        as Map<String, Object?>;

void main() {
  test('one term shows the grade, its parts and attendance', () {
    final term = _term(1, 1);
    expect(term['name'], 'Prelim');
    expect((term['grade'] as Map)['number'], 84);
    expect((term['grade'] as Map)['mark'], '2.25');
    expect((term['grade'] as Map)['passed'], isTrue);
    final parts = [for (final p in term['parts'] as List) p as Map];
    expect(parts.map((p) => p['percent']), everyElement(84));
    final share = parts.fold<num>(0, (sum, p) => sum + (p['share'] as num));
    expect(share, closeTo(100, 0.2));
    expect(term['attendance'], {
      'percent': 75,
      'present': 1,
      'late': 1,
      'absent': 0,
      'excused': 0,
      'days': [
        {'date': '2026-09-01', 'status': 'present'},
        {'date': '2026-09-02', 'status': 'late'},
      ],
    });
  });

  test('a missed activity is shown as missing and counts as 0', () {
    final first = (_term(1, 2)['parts'] as List).first as Map;
    expect(first['percent'], 0);
    expect(((first['items'] as List).single as Map)['status'], 'missing');
    expect(_term(1, 2)['attendance'], isNull);
  });

  test('a term without scores has no grade, and says why', () {
    final term = _term(2, 1);
    expect(term['grade'], isNull);
    expect(term['note'], startsWith('Not final yet'));
  });

  test('the whole semester has every opened term and the final grade', () {
    final report = _report(const SemesterScope(), 1);
    expect(report['terms'], hasLength(2));
    expect(report.containsKey('final'), isTrue);
    expect(report['final'], isNull);
  });

  test('a test shows every question, hiding answers unless asked', () {
    final test = _report(const TestScope('e1'), 2)['test'] as Map;
    expect((test['score'], test['total']), (3, 5));
    final hidden = test['questions'] as List;
    expect(hidden[0], {'right': true, 'answer': 'A'});
    expect(hidden[1], {'right': false, 'answer': 'C'});
    expect(hidden[2], {'right': false, 'answer': null});

    final open = _report(const TestScope('e1'), 2, showsAnswers: true);
    final questions = (open['test'] as Map)['questions'] as List;
    expect(questions[1], {'right': false, 'answer': 'C', 'key': 'B'});
    expect(questions[0], {'right': true, 'answer': 'A'});
  });

  test("a term lists each test's questions under it, too", () {
    final quiz = testExam();
    final counted = Exam(
      id: quiz.id,
      classId: quiz.classId,
      title: quiz.title,
      questionCount: quiz.questionCount,
      choiceCount: quiz.choiceCount,
      answerKey: quiz.answerKey,
      createdAt: quiz.createdAt,
      gradeTag: GradeTag(period: 1, categoryId: defaultScheme.leaves.first.id),
    );
    final report = _report(const TermScope(1), 2, exam: counted);
    final term = (report['terms'] as List).single as Map;
    final items = [
      for (final p in term['parts'] as List)
        for (final i in (p as Map)['items'] as List) i as Map,
    ];
    final scanned = items.firstWhere((i) => i['title'] == 'Science Quiz');
    final questions = scanned['questions'] as List;
    expect(questions, hasLength(5));
    expect(questions[1], {'right': false, 'answer': 'C'});
    // Hand-scored activities have no questions.
    expect(items.where((i) => i.containsKey('questions')), hasLength(1));
  });

  test('a student without a paper gets no score', () {
    final test = _report(const TestScope('e1'), 3)['test'] as Map;
    expect(test['status'], 'missing');
    expect(test.containsKey('questions'), isFalse);
  });

  test("a report never holds a classmate's name", () {
    for (final scope in const [SemesterScope(), TestScope('e1')]) {
      final text = jsonEncode(_report(scope, 1));
      expect(text, contains('Dela Cruz'));
      expect(text, isNot(contains('Santos')));
      expect(text, isNot(contains('Reyes')));
      expect(text, isNot(contains('K7P4QM')));
    }
  });

  test('a deleted test or a term past the last has no title', () {
    final results = _results();
    expect(StudentReports(results, const TestScope('gone')).title, isNull);
    expect(StudentReports(results, const TermScope(9)).title, isNull);
    expect(StudentReports(results, const TermScope(1)).title, 'Prelim');
    expect(StudentReports(results, const TestScope('e1')).title, isNotNull);
  });

  // The results page is tested on these: test/web/page.test.mjs.
  test('the sample reports for the page are up to date', () {
    final samples = const JsonEncoder.withIndent('  ').convert({
      'semester': _report(const SemesterScope(), 1),
      'missed': _report(const TermScope(1), 2),
      'test': _report(const TestScope('e1'), 2, showsAnswers: true),
    });
    final file = File('test/web/sample_reports.json');
    if (Platform.environment['UPDATE_SAMPLES'] == '1') {
      file.writeAsStringSync('$samples\n');
    }
    expect(file.readAsStringSync().trim(), samples);
  });
}
