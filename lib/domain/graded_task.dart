import 'package:egrado/domain/exam.dart';
import 'package:meta/meta.dart';

/// Work the teacher scores by hand instead of scanning: a performance
/// task, an oral recitation, a project, an attitude rubric, a quiz given
/// on paper without an answer sheet.
@immutable
class GradedTask {
  const GradedTask({
    required this.id,
    required this.classId,
    required this.title,
    required this.highestScore,
    required this.tag,
    required this.createdAt,
    this.criteria,
  }) : assert(highestScore > 0);

  final String id;
  final String classId;
  final String title;

  /// The Highest Possible Score ("25 items", "out of 10").
  final double highestScore;

  /// The term and category it counts toward.
  final GradeTag tag;
  final DateTime createdAt;

  /// For a rubric (attitude): what each student is rated on, each out of
  /// [highestScore]. Their score is the average of the ratings. Null for
  /// work scored directly.
  final List<String>? criteria;

  bool get isRubric => criteria != null;

  GradedTask copyWith({
    String? title,
    double? highestScore,
    GradeTag? tag,
    List<String>? criteria,
  }) => GradedTask(
    id: id,
    classId: classId,
    title: title ?? this.title,
    highestScore: highestScore ?? this.highestScore,
    tag: tag ?? this.tag,
    createdAt: createdAt,
    criteria: criteria ?? this.criteria,
  );
}

/// One student's mark on a [GradedTask]: a score, or excused (left out of
/// their grade, e.g. a valid absence). No mark at all counts as 0.
@immutable
sealed class TaskMark {
  const TaskMark();
}

final class ScoredMark extends TaskMark {
  const ScoredMark(this.score) : assert(score >= 0);

  final double score;

  @override
  bool operator ==(Object other) => other is ScoredMark && other.score == score;

  @override
  int get hashCode => score.hashCode;

  @override
  String toString() => 'ScoredMark($score)';
}

final class ExcusedMark extends TaskMark {
  const ExcusedMark();

  @override
  bool operator ==(Object other) => other is ExcusedMark;

  @override
  int get hashCode => 0;

  @override
  String toString() => 'ExcusedMark()';
}

/// A saved mark: which task, which student.
@immutable
class TaskScore {
  const TaskScore({
    required this.taskId,
    required this.studentNumber,
    required this.mark,
  });

  final String taskId;
  final int studentNumber;
  final TaskMark mark;
}

/// "25", "9.5", "9.25": a score without trailing zeros.
String formatScore(num value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  final fixed = value.toStringAsFixed(2);
  return fixed.replaceFirst(RegExp(r'0+$'), '');
}
