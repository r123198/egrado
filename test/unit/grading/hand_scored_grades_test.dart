import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/grade_book.dart';
import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/grading/scheme_presets.dart';
import 'package:egrado/grading/term_grade.dart';
import 'package:flutter_test/flutter_test.dart';

GradedTask _task(String id, String category, double outOf, {int period = 1}) =>
    GradedTask(
      id: id,
      classId: 'c1',
      title: id,
      highestScore: outOf,
      tag: GradeTag(period: period, categoryId: category),
      createdAt: DateTime(2026),
    );

TaskScore _score(String task, int student, TaskMark mark) =>
    TaskScore(taskId: task, studentNumber: student, mark: mark);

TermGrade _grade(
  List<GradedTask> tasks,
  List<TaskScore> scores, {
  int student = 1,
}) => computePeriodGrades(
  scheme: defaultScheme,
  period: 1,
  studentNumbers: [student],
  activitiesByPeriod: taskActivities(defaultScheme, tasks, scores),
).single;

void main() {
  final tasks = [
    _task('quiz', 'quizzes', 25),
    _task('attitude', 'quizzes', 10),
    _task('assignment', 'assignments', 100),
    _task('exam', 'term_exam', 100),
  ];

  test('hand-scored tasks alone give a college grade', () {
    final g = _grade(tasks, [
      _score('quiz', 1, const ScoredMark(20)), // 80%
      _score('attitude', 1, const ScoredMark(9.9)), // 99%
      _score('assignment', 1, const ScoredMark(95)),
      _score('exam', 1, const ScoredMark(68)),
    ]);
    // Q&A = avg(80, 99) = 89.5; CS = 89.5×0.7 + 95×0.3 = 91.15;
    // grade = 91.15×⅔ + 68×⅓ = 83.4333…
    expect(g.components['class_standing']!.percentage, closeTo(91.15, 1e-9));
    expect(g.initialGrade, closeTo(83.43333, 1e-4));
    expect(g.grade, 83);
    expect(defaultScheme.scale.mark(g.grade!), '2.50');
  });

  test('an excused task is left out instead of counting as 0', () {
    final scores = [
      _score('quiz', 1, const ScoredMark(20)),
      _score('attitude', 1, const ExcusedMark()),
      _score('assignment', 1, const ScoredMark(95)),
      _score('exam', 1, const ScoredMark(68)),
    ];
    final g = _grade(tasks, scores);
    expect(g.components['class_standing']!.percentage, closeTo(84.5, 1e-9));
    expect(g.missedActivities, 0);
  });

  test('work nobody has a score for yet is not counted as 0', () {
    final g = _grade(tasks, [
      _score('quiz', 1, const ScoredMark(20)),
      _score('attitude', 1, const ScoredMark(10)),
      _score('assignment', 1, const ScoredMark(95)),
    ]);
    // The exam is on the sheet but not given yet.
    expect(g.grade, isNull);
    expect(g.missingComponents.single.id, 'term_exam');
    expect(g.missedActivities, 0);
  });

  test('a blank counts as 0 and is reported as missed', () {
    final g = _grade(tasks, [
      // Someone else has a score, so the activity was given.
      _score('attitude', 2, const ScoredMark(9)),
      _score('quiz', 1, const ScoredMark(20)),
      _score('assignment', 1, const ScoredMark(95)),
      _score('exam', 1, const ScoredMark(68)),
    ]);
    // Q&A = avg(80, 0) = 40.
    expect(g.components['class_standing']!.percentage, closeTo(56.5, 1e-9));
    expect(g.missedActivities, 1);
  });

  test('excused from every exam leaves the grade open, not 0', () {
    final g = _grade(tasks, [
      _score('quiz', 1, const ScoredMark(20)),
      _score('attitude', 1, const ScoredMark(10)),
      _score('assignment', 1, const ScoredMark(95)),
      _score('exam', 1, const ExcusedMark()),
    ]);
    expect(g.grade, isNull);
    expect(g.components.containsKey('term_exam'), isFalse);
  });

  test('a task under a category the rules lack is left out', () {
    final byPeriod = taskActivities(defaultScheme, [
      _task('ww', 'writtenWork', 10),
    ], const []);
    expect(byPeriod, isEmpty);
  });

  test('scanned tests and tasks are merged per period', () {
    final merged = allGradedActivities(
      defaultScheme,
      exams: const [],
      results: const [],
      tasks: [...tasks, _task('later', 'quizzes', 10, period: 2)],
      taskScores: const [],
    );
    expect(merged[1], hasLength(4));
    expect(merged[2], hasLength(1));
  });
}
