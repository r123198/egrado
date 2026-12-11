import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/graded_task_repository.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/grading/grading_policy.dart';
import 'package:egrado/grading/scheme_presets.dart';
import 'package:egrado/ui/grades/grade_summary_view.dart';
import 'package:egrado/ui/grades/grades_view.dart';
import 'package:egrado/ui/score_sheet/score_sheet_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/seed.dart';

/// Student 1 scores 84% all year, student 2 scores 60%; student 3 has no
/// scores at all.
Future<void> _seed(AppDatabase db) async {
  await seedSchool(db);
  await DriftClassRepository(db).setGrading(
    'c1',
    policyId: do015Sy2026.id,
    subjectGroupId: null,
    customScheme: defaultScheme,
  );
  final tasks = DriftGradedTaskRepository(db);
  for (var period = 1; period <= 3; period++) {
    for (final leaf in defaultScheme.leaves) {
      final id = await tasks.createTask(
        classId: 'c1',
        title: '${leaf.label} $period',
        highestScore: 100,
        tag: GradeTag(period: period, categoryId: leaf.id),
      );
      await tasks.setMarks(id, {
        1: const ScoredMark(84),
        2: const ScoredMark(60),
      });
    }
  }
}

void main() {
  testAppWidgets('Grades leads to the whole class summary', (tester) async {
    await pumpPage(tester, const GradesPage('c1'), seed: _seed);
    await tester.tap(find.text('Grades summary'));
    await tester.pumpAndSettle();
    expect(find.byType(GradeSummaryPage), findsOneWidget);
    expect(find.text('1 passed · 2 failed'), findsOneWidget);
    // Three terms and the final grade.
    expect(find.text('2.25 (84)'), findsNWidgets(4));
    expect(find.text('Passed'), findsOneWidget);
    expect(find.text('Export for Excel'), findsOneWidget);
  });

  testAppWidgets('the summary says what is not final', (tester) async {
    await pumpPage(
      tester,
      const GradeSummaryPage('c1'),
      seed: (db) async {
        await seedSchool(db);
        await DriftClassRepository(db).setGrading(
          'c1',
          policyId: do015Sy2026.id,
          subjectGroupId: null,
          customScheme: defaultScheme,
        );
      },
    );
    expect(find.text('3 not final yet'), findsOneWidget);
  });

  testAppWidgets('the summary fits a small phone at large text', (
    tester,
  ) async {
    await pumpPage(
      tester,
      const GradeSummaryPage('c1'),
      seed: _seed,
      size: const Size(360, 740),
      textScale: 1.6,
    );
    expect(tester.takeException(), isNull);
  });

  testAppWidgets('a class on other rules can switch to the default', (
    tester,
  ) async {
    await pumpPage(tester, const GradesPage('c1'), seed: seedSchool);
    await tester.tap(find.text('Set the grading rules'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Use the default rules'));
    await tester.tap(find.text('Use the default rules'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Prelim, Midterm, Finals'), findsOneWidget);
  });

  testAppWidgets('bonus points are added from the column menu', (tester) async {
    await pumpPage(
      tester,
      const ScoreSheetPage('c1'),
      seed: _seed,
      size: const Size(360, 740),
      textScale: 1.6,
    );
    await tester.ensureVisible(find.text('Table'));
    await tester.tap(find.text('Table'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quizzes & Activities 1'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add bonus points'));
    await tester.tap(find.text('Add bonus points'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('bonus-points')), '5');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();
    expect(find.text('2 scores went up.'), findsOneWidget);
  });
}
