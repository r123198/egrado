import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/graded_task.dart';
import 'package:meta/meta.dart';

/// One column of the score sheet: a scanned test (read-only here) or a
/// task the teacher scores by hand.
@immutable
sealed class SheetColumn {
  const SheetColumn({required this.categoryId});

  /// The scheme leaf it counts under, under the class's current rules.
  final String categoryId;

  String get id;
  String get title;
  num get highestScore;
  DateTime get createdAt;

  /// Whether it counts toward the grade yet (a scanned test needs a
  /// finished answer key).
  bool get isCounted;

  /// The student's score, or null when they have none (blank or excused).
  num? scoreOf(int studentNumber);

  bool isExcused(int studentNumber);

  /// Students with nothing entered (counted as 0).
  int blankCount(Iterable<int> studentNumbers) =>
      studentNumbers.where((n) => scoreOf(n) == null && !isExcused(n)).length;

  /// Class average as a percentage of the highest score, over students
  /// who have a score; null when nobody does.
  double? averagePercent(Iterable<int> studentNumbers) {
    var sum = 0.0;
    var count = 0;
    for (final n in studentNumbers) {
      final score = scoreOf(n);
      if (score == null || highestScore <= 0) continue;
      sum += score * 100 / highestScore;
      count++;
    }
    return count == 0 ? null : sum / count;
  }
}

final class ScannedColumn extends SheetColumn {
  ScannedColumn({
    required this.exam,
    required super.categoryId,
    required Map<int, int> scores,
  }) : scores = Map.unmodifiable(scores);

  final Exam exam;

  /// Score per student with a scanned paper.
  final Map<int, int> scores;

  @override
  String get id => exam.id;
  @override
  String get title => exam.title;
  @override
  num get highestScore => exam.questionCount;
  @override
  DateTime get createdAt => exam.createdAt;
  @override
  bool get isCounted => exam.hasCompleteKey;
  @override
  num? scoreOf(int studentNumber) => scores[studentNumber];
  @override
  bool isExcused(int studentNumber) => false;
}

final class TaskColumn extends SheetColumn {
  TaskColumn({
    required this.task,
    required super.categoryId,
    required Map<int, TaskMark> marks,
  }) : marks = Map.unmodifiable(marks);

  final GradedTask task;

  /// Mark per student who has one.
  final Map<int, TaskMark> marks;

  @override
  String get id => task.id;
  @override
  String get title => task.title;
  @override
  num get highestScore => task.highestScore;
  @override
  DateTime get createdAt => task.createdAt;
  @override
  bool get isCounted => true;
  @override
  num? scoreOf(int studentNumber) => switch (marks[studentNumber]) {
    ScoredMark(:final score) => score,
    _ => null,
  };
  @override
  bool isExcused(int studentNumber) => marks[studentNumber] is ExcusedMark;
}

/// A rubric's total (attitude): worked out from the ratings, so it is
/// read-only here and rated criterion by criterion on the Attitude tab.
final class RubricColumn extends SheetColumn {
  RubricColumn({
    required this.task,
    required super.categoryId,
    required Map<int, TaskMark> marks,
  }) : marks = Map.unmodifiable(marks);

  final GradedTask task;
  final Map<int, TaskMark> marks;

  @override
  String get id => task.id;
  @override
  String get title => task.title;
  @override
  num get highestScore => task.highestScore;
  @override
  DateTime get createdAt => task.createdAt;
  @override
  bool get isCounted => true;
  @override
  num? scoreOf(int studentNumber) => switch (marks[studentNumber]) {
    ScoredMark(:final score) => score,
    _ => null,
  };
  @override
  bool isExcused(int studentNumber) => marks[studentNumber] is ExcusedMark;
}

/// The column id of criterion [index] of rubric [taskId].
String criterionColumnId(String taskId, int index) => '$taskId#$index';

/// The rubric task and criterion behind a criterion column id; null for
/// any other column.
(String, int)? parseCriterionColumnId(String columnId) {
  final at = columnId.lastIndexOf('#');
  if (at <= 0) return null;
  final index = int.tryParse(columnId.substring(at + 1));
  return index == null ? null : (columnId.substring(0, at), index);
}
