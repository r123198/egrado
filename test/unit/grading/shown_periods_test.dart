import 'package:egrado/grading/scheme_presets.dart';
import 'package:egrado/grading/shown_periods.dart';
import 'package:egrado/grading/term_grade.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('which terms to show', () {
    test('a new class shows only the first', () {
      expect(shownPeriodCount(periodCount: 3, opened: 1), 1);
    });

    test('terms the teacher added', () {
      expect(shownPeriodCount(periodCount: 3, opened: 2), 2);
    });

    test('any term that already has work in it, and the ones before', () {
      expect(shownPeriodCount(periodCount: 4, opened: 1, used: [3]), 3);
    });

    test('the term on screen', () {
      expect(shownPeriodCount(periodCount: 3, opened: 1, selected: 2), 2);
    });

    test('never more than the rules have, never fewer than one', () {
      expect(shownPeriodCount(periodCount: 3, opened: 9, used: [7]), 3);
      expect(shownPeriodCount(periodCount: 3, opened: 0), 1);
    });
  });

  group('when the next term may start', () {
    GradedActivity scored(String categoryId) => GradedActivity(
      categoryId: categoryId,
      highestScore: 10,
      scores: {1: 8},
    );

    List<String> missing(Map<int, List<GradedActivity>> activities) => [
      for (final c in unfinishedParts(
        scheme: defaultScheme,
        period: 1,
        activitiesByPeriod: activities,
      ))
        c.label,
    ];

    test('a term with nothing in it is not done', () {
      expect(missing(const {}), ['Class Standing', 'Exam']);
    });

    test('a term still missing a part of the grade is not done', () {
      expect(
        missing({
          1: [scored('quizzes')],
        }),
        ['Assignments', 'Exam'],
      );
    });

    test('an activity nobody has a score in does not count yet', () {
      expect(
        missing({
          1: [
            scored('quizzes'),
            scored('assignments'),
            GradedActivity(
              categoryId: 'term_exam',
              highestScore: 50,
              scores: const {},
            ),
          ],
        }),
        ['Exam'],
      );
    });

    test('a term with every part scored is done', () {
      expect(
        missing({
          1: [scored('quizzes'), scored('assignments'), scored('term_exam')],
        }),
        isEmpty,
      );
    });
  });
}
