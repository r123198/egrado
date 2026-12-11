import 'package:egrado/domain/school_class.dart';
import 'package:egrado/export/csv.dart';
import 'package:egrado/grading/grade_summary.dart';
import 'package:egrado/grading/grading_scheme.dart';

/// The grades summary as a spreadsheet: each period's grade and its
/// equivalent, then the final grade. A grade that isn't complete is blank.
String buildGradesCsv({
  required SchoolClass schoolClass,
  required GradingScheme scheme,
  required List<StudentGrades> grades,
}) {
  List<String> pair(int? grade) =>
      grade == null ? ['', ''] : ['$grade', scheme.scale.mark(grade)];

  return buildCsv([
    [
      'No.',
      'Name',
      for (final name in scheme.periodNames) ...[name, '$name equivalent'],
      'Final grade',
      'Final equivalent',
      'Remarks',
    ],
    for (final g in grades)
      [
        '${g.studentNumber}',
        schoolClass.studentByNumber(g.studentNumber)?.name ?? '',
        for (final p in g.periods) ...pair(p),
        ...pair(g.finalGrade),
        switch (g.finalGrade) {
          final grade? => scheme.scale.passes(grade) ? 'Passed' : 'Failed',
          null => 'Not complete',
        },
      ],
  ]);
}
