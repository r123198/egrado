import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/attendance_repository.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/graded_task_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/domain/attendance.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/domain/rubric.dart';
import 'package:egrado/grading/grading_policy.dart';
import 'package:egrado/grading/scheme_presets.dart';
import 'package:egrado/ui/grades/grades_view.dart';
import 'package:egrado/ui/grades/scheme_editor_view.dart';
import 'package:egrado/ui/score_sheet/score_sheet_view.dart';
import 'package:egrado/ui/score_sheet/score_sheet_view_model.dart';
import 'package:egrado/ui/widgets/period_picker.dart';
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

Future<Map<int, TaskMark>> _marks(WidgetTester tester, AppDatabase db) async {
  final scores = await tester.runAsync(
    () => DriftGradedTaskRepository(db).watchScores('c1').first,
  );
  return {
    for (final s in scores ?? const <TaskScore>[]) s.studentNumber: s.mark,
  };
}

/// Opens the "Part of the grade" dropdown, checks [detail] is listed, and
/// closes it again.
Future<void> _expectPart(WidgetTester tester, String detail) async {
  await tester.tap(find.byType(DropdownButtonFormField<String>));
  await tester.pumpAndSettle();
  expect(find.textContaining(detail), findsWidgets);
  await tester.tap(find.text('All').last);
  await tester.pumpAndSettle();
}

/// The sheet opens as a list; these tests work in the table.
Future<void> _showAsTable(WidgetTester tester) async {
  await tester.tap(find.text('Table'));
  await tester.pumpAndSettle();
}

void main() {
  testAppWidgets('the Grades screen opens the score sheet', (tester) async {
    await pumpPage(tester, const GradesPage('c1'), seed: _college);
    await tester.tap(find.text('Score sheet'));
    await tester.pumpAndSettle();
    expect(find.text('Score sheet · Prelim'), findsOneWidget);
    expect(find.text('Nothing to score yet'), findsOneWidget);
  });

  testAppWidgets('add an activity and type scores down the column', (
    tester,
  ) async {
    final db = await pumpPage(
      tester,
      const ScoreSheetPage('c1'),
      seed: _college,
    );
    // The parts of the grade say what each is worth.
    await _expectPart(tester, '0 activities · 46.7% of grade');

    await tester.tap(find.text('Add activity').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oral recitation'));
    await tester.pump();
    expect(find.text('Oral recitation 1'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Total points'),
      '20',
    );
    final save = find.widgetWithText(FilledButton, 'Add activity');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    await _showAsTable(tester);

    expect(find.text('Oral recitation 1'), findsOneWidget);
    expect(find.text('3 blank'), findsOneWidget);

    // First student's cell.
    await tester.tap(find.bySemanticsLabel('Oral recitation 1: blank').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter saves'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '18');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    // A typo above the total is refused, not capped.
    await tester.enterText(find.byType(TextField), '180');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(find.text('The most is 20.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '90%');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    // Third student: excused by button.
    await tester.tap(find.text('Excused'));
    await tester.pumpAndSettle();

    expect(await _marks(tester, db), {
      1: const ScoredMark(18),
      2: const ScoredMark(18),
      3: const ExcusedMark(),
    });
    expect(find.text('Avg 90%'), findsOneWidget);
  });

  testAppWidgets('full marks for the blanks from the column menu', (
    tester,
  ) async {
    final db = await pumpPage(
      tester,
      const ScoreSheetPage('c1'),
      seed: (db) async {
        await _college(db);
        final tasks = DriftGradedTaskRepository(db);
        final id = await tasks.createTask(
          classId: 'c1',
          title: 'Project',
          highestScore: 50,
          tag: const GradeTag(period: 1, categoryId: 'quizzes'),
        );
        await tasks.setMarks(id, {2: const ScoredMark(30)});
      },
    );
    await _showAsTable(tester);
    await tester.tap(find.text('Project'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Give full marks to the blanks'));
    await tester.pumpAndSettle();
    expect(find.text('2 students marked full marks.'), findsOneWidget);
    expect(await _marks(tester, db), {
      1: const ScoredMark(50),
      2: const ScoredMark(30),
      3: const ScoredMark(50),
    });
  });

  testAppWidgets('the grade shows once every part has a score', (tester) async {
    await pumpPage(
      tester,
      const ScoreSheetPage('c1'),
      size: const Size(1280, 860),
      seed: (db) async {
        await _college(db);
        final tasks = DriftGradedTaskRepository(db);
        for (final (cat, score, outOf) in [
          ('quizzes', 8.0, 10.0),
          ('assignments', 10.0, 10.0),
          ('term_exam', 40.0, 50.0),
        ]) {
          final id = await tasks.createTask(
            classId: 'c1',
            title: cat,
            highestScore: outOf,
            tag: GradeTag(period: 1, categoryId: cat),
          );
          await tasks.setMarks(id, {1: ScoredMark(score)});
        }
      },
    );
    await _showAsTable(tester);
    // CS 86, exam 80 → 84 → 2.25.
    expect(find.bySemanticsLabel('Grade 2.25, 84'), findsOneWidget);
    expect(find.textContaining('aren’t final'), findsNothing);
  });

  testAppWidgets('fits a small phone with large text', (tester) async {
    await pumpPage(
      tester,
      const ScoreSheetPage('c1'),
      size: const Size(320, 640),
      textScale: 1.5,
      seed: (db) async {
        await _college(db);
        final tasks = DriftGradedTaskRepository(db);
        for (var i = 1; i <= 8; i++) {
          final id = await tasks.createTask(
            classId: 'c1',
            title: 'Contraceptive Simulation Activity $i',
            highestScore: 50,
            tag: const GradeTag(period: 1, categoryId: 'quizzes'),
          );
          await tasks.setMarks(id, {1: const ScoredMark(49.5)});
        }
      },
    );
    await _showAsTable(tester);
    final cells = find.bySemanticsLabel(
      'Contraceptive Simulation Activity 1: blank',
    );
    // Bring the second student's row on screen, then tap their cell.
    await tester.scrollUntilVisible(
      find.text('Santos, María'),
      120,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(cells.first);
    await tester.pumpAndSettle();
    expect(find.text('Next'), findsOneWidget);
    // Layout overflow would have failed the test already.
  });

  testAppWidgets('take attendance: tap the late ones, then the rest', (
    tester,
  ) async {
    final db = await pumpPage(
      tester,
      const ScoreSheetPage('c1', initialMode: SheetMode.attendance),
      seed: _college,
    );
    expect(find.text('No class days yet'), findsOneWidget);

    await tester.tap(find.text('Add class day').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await _showAsTable(tester);
    expect(find.text('Day 1'), findsOneWidget);
    expect(find.text('3 to mark'), findsOneWidget);

    // One tap: present. Another: late.
    await tester.tap(find.bySemanticsLabel('Not marked').first);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Present').first);
    await tester.pumpAndSettle();
    expect(find.text('50%'), findsOneWidget);

    await tester.tap(find.text('Day 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark the rest present'));
    await tester.pumpAndSettle();
    expect(find.text('1 late'), findsOneWidget);
    expect(find.text('100%'), findsNWidgets(2));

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

  testAppWidgets('rate attitude criterion by criterion', (tester) async {
    final db = await pumpPage(
      tester,
      const ScoreSheetPage('c1', initialMode: SheetMode.attitude),
      seed: _college,
    );
    await tester.tap(find.text('Start attitude rubric').last);
    await tester.pumpAndSettle();
    await _showAsTable(tester);
    expect(find.text(attitudeCriteria.first), findsOneWidget);
    expect(find.text('Auto'), findsOneWidget);

    await tester.tap(
      find.bySemanticsLabel('${attitudeCriteria.first}: blank').first,
    );
    await tester.pumpAndSettle();
    // A rating can't be excused.
    expect(find.text('Excused'), findsNothing);
    await tester.enterText(find.byType(TextField), 'x');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(find.text('Type a rating, or leave it blank.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '8');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '9.5');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();

    final ratings = await tester.runAsync(
      () => DriftGradedTaskRepository(db).watchRatings('c1').first,
    );
    expect(
      {for (final r in ratings!) r.studentNumber: r.rating},
      {1: 8.0, 2: 9.5},
    );

    // The attitude score shows up on the Scores tab, read-only.
    await tester.tap(find.text('Scores'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Attitude: 8 of 10'), findsOneWidget);
  });

  testAppWidgets('the next term waits until this one has every part '
      'scored', (tester) async {
    await pumpPage(tester, const ScoreSheetPage('c1'), seed: _college);
    // In the app bar, apart from the term on screen, and locked.
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Add Midterm'),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    await tester.tap(find.text('Add Midterm'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Midterm opens once Prelim is done'), findsOne);
    expect(find.text('Score sheet · Prelim'), findsOneWidget);
  });

  testAppWidgets('terms stack up as the teacher adds them', (tester) async {
    await pumpPage(
      tester,
      const ScoreSheetPage('c1'),
      seed: (db) async {
        await _college(db);
        final tasks = DriftGradedTaskRepository(db);
        for (final part in ['quizzes', 'assignments', 'term_exam']) {
          final id = await tasks.createTask(
            classId: 'c1',
            title: part,
            highestScore: 10,
            tag: GradeTag(period: 1, categoryId: part),
          );
          await tasks.setMarks(id, {1: const ScoredMark(8)});
        }
      },
    );
    final termPicker = find.descendant(
      of: find.byType(PeriodPicker),
      matching: find.byType(DropdownButton<int>),
    );
    // One term: no switcher, just a way to start the next.
    expect(termPicker, findsNothing);
    expect(find.byIcon(Icons.lock_outline), findsNothing);

    await tester.tap(find.text('Add Midterm'));
    await tester.pumpAndSettle();
    expect(find.text('Score sheet · Midterm'), findsOneWidget);

    // Two terms: a dropdown to move between them.
    await tester.tap(termPicker);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prelim').last);
    await tester.pumpAndSettle();
    expect(find.text('Score sheet · Prelim'), findsOneWidget);
    // Midterm has nothing yet, so Finals waits.
    expect(find.text('Add Finals'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
  });

  testAppWidgets('the note about missing parts can be closed for good', (
    tester,
  ) async {
    final db = await pumpPage(
      tester,
      const ScoreSheetPage('c1'),
      seed: _college,
    );
    expect(find.textContaining("Grades aren’t final"), findsOneWidget);
    await tester.tap(find.byTooltip('Close this note'));
    await tester.pumpAndSettle();
    expect(find.textContaining("Grades aren’t final"), findsNothing);
    final closed = await tester.runAsync(
      () => DriftWorkspaceRepository(db).watchClosedNotices().first,
    );
    expect(closed, hasLength(1));
  });

  testAppWidgets('the teacher changes what each category is worth', (
    tester,
  ) async {
    await pumpPage(tester, const ScoreSheetPage('c1'), seed: _college);
    await _expectPart(tester, '0 activities · 46.7% of grade');
    await tester.tap(find.text('Edit weights'));
    await tester.pumpAndSettle();
    final exam = find.byKey(const ValueKey('weight-term_exam'));
    await tester.scrollUntilVisible(
      exam,
      200,
      scrollable: find
          .descendant(
            of: find.byType(SchemeEditorPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.enterText(exam, '2');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    // Class standing and exam now half each: quizzes 70% of 50%.
    await _expectPart(tester, '0 activities · 35% of grade');
  });

  testAppWidgets('DepEd weights can be changed, but not the categories', (
    tester,
  ) async {
    final db = await pumpPage(
      tester,
      const ScoreSheetPage('c1'),
      seed: (db) async {
        await seedSchool(db);
        await DriftClassRepository(db).setGrading(
          'c1',
          policyId: do015Sy2026.id,
          subjectGroupId: do015Sy2026.subjects.first.id,
        );
      },
    );
    await tester.tap(find.text('Edit weights'));
    await tester.pumpAndSettle();
    expect(find.text('Add a category'), findsNothing);
    expect(find.byTooltip('Remove Written Work'), findsNothing);
    await tester.enterText(
      find.byKey(const ValueKey('weight-${DepEdCategory.writtenWork}')),
      '25',
    );
    await tester.enterText(
      find.byKey(const ValueKey('weight-${DepEdCategory.performanceTask}')),
      '45',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    await _expectPart(tester, '25% of grade');

    final saved = await tester.runAsync(
      () => DriftClassRepository(db).watchClass('c1').first,
    );
    expect(saved?.scheme.isDepEd, isTrue);
    expect(saved?.scheme.categories.first.weight, 25);
  });

  testAppWidgets('the list is the first view, and the switch says so', (
    tester,
  ) async {
    await pumpPage(tester, const ScoreSheetPage('c1'), seed: _college);
    // Empty: one way to add an activity, not two.
    expect(find.text('Add activity'), findsOneWidget);
    // Nothing to show yet, so no view to pick.
    expect(find.text('Table'), findsNothing);
  });

  testAppWidgets('the view switch is labelled and shows the current view', (
    tester,
  ) async {
    await pumpPage(
      tester,
      const ScoreSheetPage('c1'),
      seed: (db) async {
        await _college(db);
        await DriftGradedTaskRepository(db).createTask(
          classId: 'c1',
          title: 'Project',
          highestScore: 50,
          tag: const GradeTag(period: 1, categoryId: 'quizzes'),
        );
      },
    );
    final list = find.widgetWithText(SegmentedButton<SheetLayout>, 'List');
    expect(list, findsOneWidget);
    expect(find.text('Table'), findsOneWidget);
    // List view: a box to type each student's score.
    expect(
      find.bySemanticsLabel(RegExp('^Project score for Dela Cruz, Juan')),
      findsOneWidget,
    );

    await tester.tap(find.text('Table'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Project: blank'), findsWidgets);
  });
}
