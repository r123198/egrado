import 'package:egrado/domain/graded_task.dart';
import 'package:meta/meta.dart';

/// The class record's attitude criteria, each rated out of 10, in words
/// short enough for a column header.
const attitudeCriteria = [
  'Shows respect',
  'Attends on time',
  'Comes prepared',
  'Takes part actively',
  'Takes feedback well',
  'Finishes tasks on time',
  'Honesty and academic integrity',
  'Proper conduct',
  'Works well in groups',
  'Initiative to learn',
];

/// The criterion about coming to class, which the attendance can fill;
/// null when the rubric has none.
int? attendanceCriterion(List<String> criteria) {
  final at = criteria.indexWhere((c) => c.toLowerCase().contains('attend'));
  return at < 0 ? null : at;
}

/// One student's rating on one criterion of a rubric task.
@immutable
class RubricRating {
  const RubricRating({
    required this.taskId,
    required this.studentNumber,
    required this.criterion,
    required this.rating,
  });

  final String taskId;
  final int studentNumber;

  /// Index into the task's criteria.
  final int criterion;
  final double rating;
}

/// The ratings on [taskId]: student number → criterion → rating.
Map<int, Map<int, double>> ratingsByStudent(
  Iterable<RubricRating> ratings,
  String taskId,
) {
  final grouped = <int, Map<int, double>>{};
  for (final r in ratings) {
    if (r.taskId != taskId) continue;
    (grouped[r.studentNumber] ??= {})[r.criterion] = r.rating;
  }
  return grouped;
}

/// [scores] with every rubric task's score worked out from its ratings:
/// the average of the rated criteria. An unrated attendance criterion
/// takes the student's attendance that period (95% → 9.5 of 10). A
/// student marked excused stays excused.
List<TaskScore> withRubricScores({
  required List<GradedTask> tasks,
  required List<TaskScore> scores,
  required List<RubricRating> ratings,
  Map<int, Map<int, double>> attendanceByPeriod = const {},
}) {
  final rubrics = {
    for (final t in tasks)
      if (t.isRubric) t.id: t,
  };
  final result = <TaskScore>[
    for (final s in scores)
      if (!rubrics.containsKey(s.taskId) || s.mark is ExcusedMark) s,
  ];
  final excused = {
    for (final s in scores)
      if (s.mark is ExcusedMark) (s.taskId, s.studentNumber),
  };
  for (final task in rubrics.values) {
    final rated = rubricRatings(
      task,
      ratingsByStudent(ratings, task.id),
      attendanceByPeriod[task.tag.period] ?? const {},
    );
    for (final MapEntry(key: number, value: byCriterion) in rated.entries) {
      if (excused.contains((task.id, number)) || byCriterion.isEmpty) continue;
      final average =
          byCriterion.values.reduce((a, b) => a + b) / byCriterion.length;
      result.add(
        TaskScore(
          taskId: task.id,
          studentNumber: number,
          mark: ScoredMark(_round(average)),
        ),
      );
    }
  }
  return List.unmodifiable(result);
}

/// Each student's ratings on [task], with the attendance criterion filled
/// from [attendance] (percent) where the teacher left it blank.
Map<int, Map<int, double>> rubricRatings(
  GradedTask task,
  Map<int, Map<int, double>> ratings,
  Map<int, double> attendance,
) {
  final criterion = attendanceCriterion(task.criteria ?? const []);
  final students = {...ratings.keys, if (criterion != null) ...attendance.keys};
  return {
    for (final n in students)
      n: {
        if (criterion != null)
          if (attendance[n] case final percent?)
            criterion: _round(percent * task.highestScore / 100),
        ...?ratings[n],
      },
  };
}

/// Keeps scores tidy (9.499999 → 9.5) without changing their value.
double _round(double value) => (value * 10000).roundToDouble() / 10000;
