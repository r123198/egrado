import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/attendance_repository.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/graded_task_repository.dart';
import 'package:egrado/domain/attendance.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/domain/rubric.dart';
import 'package:egrado/grading/grading_policy.dart';
import 'package:egrado/grading/scheme_presets.dart';
import 'package:egrado/ui/score_sheet/score_sheet_view.dart';
import 'package:egrado/ui/score_sheet/score_sheet_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/seed.dart';

Future<void> _college(AppDatabase db) async {
  await seedSchool(db);
  await DriftClassRepository(db).setGrading(
    'c1',
    policyId: do015Sy2026.id,
    subjectGroupId: null,
    customScheme: defaultScheme,
  );
}

Future<void> _withProject(AppDatabase db) async {
  await _college(db);
  await DriftGradedTaskRepository(db).createTask(
    classId: 'c1',
    title: 'Project',
    highestScore: 50,
    tag: const GradeTag(period: 1, categoryId: 'quizzes'),
  );
}

/// The list is what a teacher sees first; the switch says so.
void _expectList() {
  expect(
    find.descendant(
      of: find.byType(SegmentedButton<SheetLayout>),
      matching: find.text('List'),
    ),
    findsOneWidget,
  );
}

Future<void> _tapTooltip(WidgetTester tester, String message) =>
    _tapOnScreen(tester, find.byTooltip(message));

Future<void> _tapOnScreen(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  testAppWidgets('activities and parts of the grade are picked from '
      'dropdowns', (tester) async {
    await pumpPage(
      tester,
      const ScoreSheetPage('c1'),
      seed: (db) async {
        await _withProject(db);
        await DriftGradedTaskRepository(db).createTask(
          classId: 'c1',
          title: 'Long exam',
          highestScore: 80,
          tag: const GradeTag(period: 1, categoryId: 'term_exam'),
        );
      },
    );
    // The newest activity first.
    expect(find.textContaining('Out of 80'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Project').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Out of 50'), findsOneWidget);

    // Only the exam part: one activity, so nothing left to pick.
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exam').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Out of 80'), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<int>), findsNothing);
  });

  testAppWidgets('list view: score one activity student by student', (
    tester,
  ) async {
    final db = await pumpPage(
      tester,
      const ScoreSheetPage('c1'),
      seed: _withProject,
    );
    _expectList();
    expect(find.textContaining('Out of 50'), findsOneWidget);
    expect(find.text('Dela Cruz, Juan'), findsOneWidget);

    // Too high is caught, not saved.
    await tester.enterText(find.byType(TextField).first, '80');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(find.text('The most is 50.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '45');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(find.text('The most is 50.'), findsNothing);

    await _tapTooltip(tester, 'Excused: Santos, María');
    await _tapTooltip(tester, 'Full marks: Reyes, Ana');

    final scores = await tester.runAsync(
      () => DriftGradedTaskRepository(db).watchScores('c1').first,
    );
    expect(
      {for (final s in scores!) s.studentNumber: s.mark},
      {
        1: const ScoredMark(45),
        2: const ExcusedMark(),
        3: const ScoredMark(50),
      },
    );

    // Back to the table, same scores.
    await _tapOnScreen(tester, find.text('Table'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Project: 45 of 50'), findsOneWidget);
  });

  testAppWidgets('list view fits a small phone with large text', (
    tester,
  ) async {
    await pumpPage(
      tester,
      const ScoreSheetPage('c1'),
      size: const Size(320, 640),
      textScale: 1.5,
      seed: _withProject,
    );
    _expectList();
    expect(find.textContaining('Out of 50'), findsOneWidget);
    // Layout overflow would have failed the test already.
  });

  testAppWidgets('list view: take attendance for one day', (tester) async {
    final db = await pumpPage(
      tester,
      const ScoreSheetPage('c1', initialMode: SheetMode.attendance),
      seed: (db) async {
        await _college(db);
        await DriftAttendanceRepository(db)
            .addSession(classId: 'c1', period: 1, date: DateTime(2026, 6, 18));
      },
    );
    _expectList();
    expect(find.text('3 to mark'), findsOneWidget);

    await _tapTooltip(tester, 'Late: Dela Cruz, Juan');
    await _tapOnScreen(tester, find.text('Mark the rest present'));
    expect(find.text('1 late'), findsOneWidget);

    final marks = await tester.runAsync(
      () => DriftAttendanceRepository(db).watchMarks('c1').first,
    );
    expect(
      {for (final m in marks!) m.studentNumber: m.status},
      {
        1: AttendanceStatus.late,
        2: AttendanceStatus.present,
        3: AttendanceStatus.present,
      },
    );
  });

  testAppWidgets('list view: rate attitude one student at a time', (
    tester,
  ) async {
    final db = await pumpPage(
      tester,
      const ScoreSheetPage('c1', initialMode: SheetMode.attitude),
      seed: _college,
    );
    await tester.tap(find.text('Start attitude rubric').last);
    await tester.pumpAndSettle();
    _expectList();
    expect(find.text('Dela Cruz, Juan'), findsOneWidget);

    final first = attitudeCriteria.first;
    await _tapTooltip(tester, '$first: 8');

    await _tapTooltip(tester, 'Next student');
    expect(find.text('Santos, María'), findsOneWidget);
    await _tapTooltip(tester, '$first: 10');

    final ratings = await tester.runAsync(
      () => DriftGradedTaskRepository(db).watchRatings('c1').first,
    );
    expect(
      {for (final r in ratings!) r.studentNumber: r.rating},
      {1: 8.0, 2: 10.0},
    );
  });
}
