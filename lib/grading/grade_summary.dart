import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/grading/term_grade.dart';
import 'package:meta/meta.dart';

/// One student's grade in every period, and the final grade.
@immutable
class StudentGrades {
  StudentGrades({
    required this.studentNumber,
    required List<int?> periods,
    required this.finalGrade,
  }) : periods = List.unmodifiable(periods);

  final int studentNumber;

  /// One per grading period; null where the grade isn't complete.
  final List<int?> periods;

  /// Null until every period it needs is complete.
  final int? finalGrade;
}

/// The class's grades summary. The final grade is the last period's when
/// each period builds on the one before, and the average otherwise.
List<StudentGrades> summarizeGrades({
  required GradingScheme scheme,
  required Iterable<int> studentNumbers,
  required Map<int, List<GradedActivity>> activitiesByPeriod,
}) {
  final numbers = studentNumbers.toList();
  final byPeriod = [
    for (var p = 1; p <= scheme.periodCount; p++)
      computePeriodGrades(
        scheme: scheme,
        period: p,
        studentNumbers: numbers,
        activitiesByPeriod: activitiesByPeriod,
      ),
  ];
  return List.unmodifiable([
    for (var i = 0; i < numbers.length; i++)
      _summary(scheme, numbers[i], [for (final p in byPeriod) p[i].grade]),
  ]);
}

StudentGrades _summary(GradingScheme scheme, int number, List<int?> periods) =>
    StudentGrades(
      studentNumber: number,
      periods: periods,
      finalGrade: scheme.carriesPrevious ? periods.last : finalGrade(periods),
    );
