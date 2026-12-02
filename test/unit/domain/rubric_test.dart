import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/domain/rubric.dart';
import 'package:flutter_test/flutter_test.dart';

GradedTask _rubric({int period = 1}) => GradedTask(
  id: 'att',
  classId: 'c1',
  title: 'Attitude',
  highestScore: 10,
  tag: GradeTag(period: period, categoryId: 'quizzes'),
  createdAt: DateTime(2026),
  criteria: const ['Respect', 'Attendance and punctuality', 'Initiative'],
);

final _quiz = GradedTask(
  id: 'quiz',
  classId: 'c1',
  title: 'Quiz 1',
  highestScore: 25,
  tag: const GradeTag(period: 1, categoryId: 'quizzes'),
  createdAt: DateTime(2026),
);

RubricRating _rate(int student, int criterion, double rating) => RubricRating(
  taskId: 'att',
  studentNumber: student,
  criterion: criterion,
  rating: rating,
);

TaskMark? _markOf(List<TaskScore> scores, String task, int student) => scores
    .where((s) => s.taskId == task && s.studentNumber == student)
    .firstOrNull
    ?.mark;

void main() {
  test('the default attitude rubric has the ten criteria', () {
    expect(attitudeCriteria, hasLength(10));
    expect(attendanceCriterion(attitudeCriteria), 1);
  });

  test('a task with criteria is a rubric', () {
    expect(_rubric().isRubric, isTrue);
    expect(_quiz.isRubric, isFalse);
  });

  test('the score is the average of the rated criteria', () {
    final scores = withRubricScores(
      tasks: [_rubric(), _quiz],
      scores: const [
        TaskScore(taskId: 'quiz', studentNumber: 1, mark: ScoredMark(20)),
      ],
      ratings: [_rate(1, 0, 10), _rate(1, 1, 9), _rate(1, 2, 8)],
    );
    expect(_markOf(scores, 'att', 1), const ScoredMark(9));
    expect(_markOf(scores, 'quiz', 1), const ScoredMark(20));
  });

  test('unrated criteria are left out, like AVERAGE in Excel', () {
    final scores = withRubricScores(
      tasks: [_rubric()],
      scores: const [],
      ratings: [_rate(1, 0, 10), _rate(1, 2, 9)],
    );
    expect(_markOf(scores, 'att', 1), const ScoredMark(9.5));
    expect(_markOf(scores, 'att', 2), isNull);
  });

  test('an unrated attendance criterion comes from the attendance', () {
    final scores = withRubricScores(
      tasks: [_rubric()],
      scores: const [],
      ratings: [_rate(1, 0, 10), _rate(1, 2, 10), _rate(2, 1, 7)],
      attendanceByPeriod: const {
        1: {1: 85, 2: 100, 3: 90},
      },
    );
    // (10 + 8.5 + 10) / 3
    expect(_markOf(scores, 'att', 1), const ScoredMark(9.5));
    // The teacher's own rating wins over the attendance.
    expect(_markOf(scores, 'att', 2), const ScoredMark(7));
    // Attendance alone is enough for a score.
    expect(_markOf(scores, 'att', 3), const ScoredMark(9));
  });

  test('attendance from another period is not used', () {
    final scores = withRubricScores(
      tasks: [_rubric(period: 2)],
      scores: const [],
      ratings: const [],
      attendanceByPeriod: const {
        1: {1: 100},
      },
    );
    expect(scores, isEmpty);
  });

  test('an excused student stays excused', () {
    final scores = withRubricScores(
      tasks: [_rubric()],
      scores: const [
        TaskScore(taskId: 'att', studentNumber: 1, mark: ExcusedMark()),
      ],
      ratings: [_rate(1, 0, 10)],
    );
    expect(_markOf(scores, 'att', 1), const ExcusedMark());
  });

  test('ratingsByStudent groups each student’s ratings by criterion', () {
    final grouped = ratingsByStudent([_rate(1, 0, 10), _rate(1, 2, 8)], 'att');
    expect(grouped, {
      1: {0: 10.0, 2: 8.0},
    });
  });
}
