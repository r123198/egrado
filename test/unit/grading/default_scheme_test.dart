import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/export/grades_csv.dart';
import 'package:egrado/grading/grade_summary.dart';
import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/grading/scheme_presets.dart';
import 'package:egrado/grading/term_grade.dart';
import 'package:flutter_test/flutter_test.dart';

GradedActivity _activity(String category, num outOf, Map<int, num> scores) =>
    GradedActivity(categoryId: category, highestScore: outOf, scores: scores);

/// A term where student 1 gets [percent] on everything.
List<GradedActivity> _term(num percent) => [
  for (final id in ['quizzes', 'assignments', 'term_exam'])
    _activity(id, 100, {1: percent}),
];

List<StudentGrades> _summary(
  Map<int, List<GradedActivity>> byPeriod, {
  GradingScheme? scheme,
}) => summarizeGrades(
  scheme: scheme ?? defaultScheme,
  studentNumbers: const [1],
  activitiesByPeriod: byPeriod,
);

void main() {
  group('default rules', () {
    test('an attitude score of 10/10 counts as 100%, not 1%', () {
      final grade = computePeriodGrades(
        scheme: defaultScheme,
        period: 1,
        studentNumbers: const [1],
        activitiesByPeriod: {
          1: [
            _activity('quizzes', 10, {1: 10}), // attitude
            _activity('quizzes', 50, {1: 40}), // 80%
            _activity('assignments', 15, {1: 15}),
            _activity('term_exam', 100, {1: 60}),
          ],
        },
      ).single;
      // Q&A = avg(100, 80) = 90; CS = 63 + 30 = 93; 62 + 20 = 82.
      expect(grade.initialGrade, closeTo(82, 1e-9));
    });

    test('rounds half up before the point grade, as the teacher did', () {
      final scale = defaultScheme.scale;
      expect(scale.mark(scale.grade(74.52)), '3.00');
      expect(scale.mark(scale.grade(74.49)), '5.00');
      expect(scale.mark(scale.grade(83.96)), '2.25');
    });

    test('93 is 1.50 and 90 is 1.75, as in the printed range table', () {
      expect(defaultScheme.scale.mark(93), '1.50');
      expect(defaultScheme.scale.mark(90), '1.75');
    });
  });

  group('grades summary', () {
    test('each term carries a third of the one before', () {
      final s = _summary({1: _term(90), 2: _term(75), 3: _term(84)}).single;
      // 90; 30 + 50 = 80; 26.67 + 56 = 82.67.
      expect(s.periods, [90, 80, 83]);
      expect(s.finalGrade, 83);
    });

    test('is not final until every term is complete', () {
      final s = _summary({
        1: _term(90),
        2: _term(75),
        // The final exam is listed but nobody has a score.
        3: [..._term(84).take(2), _activity('term_exam', 100, const {})],
      }).single;
      expect(s.periods, [90, 80, null]);
      expect(s.finalGrade, isNull);
    });

    test('averages the periods when they stand alone', () {
      final s = _summary({
        1: _term(90),
        2: _term(80),
        3: _term(70),
      }, scheme: defaultScheme.copyWith(previousWeight: 0)).single;
      expect(s.finalGrade, 80);
    });

    test('exports each term, its equivalent and the remarks', () {
      final csv = buildGradesCsv(
        schoolClass: SchoolClass(
          id: 'c',
          name: 'Class',
          identity: const ClassIdentity(subject: 'S', section: 'B'),
          students: const [Student(number: 1, name: 'Cruz, Ana')],
        ),
        scheme: defaultScheme,
        grades: _summary({1: _term(90), 2: _term(75), 3: _term(84)}),
      );
      expect(
        csv.split('\r\n').last,
        '1,"Cruz, Ana",90,1.75,80,2.75,83,2.50,83,2.50,Passed',
      );
    });
  });
}
