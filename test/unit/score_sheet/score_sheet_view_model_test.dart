import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/attendance_repository.dart';
import 'package:egrado/data/repositories/class_record_repository.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/data/repositories/graded_task_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/domain/attendance.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/domain/rubric.dart';
import 'package:egrado/grading/grading_policy.dart';
import 'package:egrado/grading/scheme_presets.dart';
import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/ui/score_sheet/score_cells.dart';
import 'package:egrado/ui/score_sheet/score_sheet_view_model.dart';
import 'package:egrado/ui/score_sheet/sheet_column.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';
import '../../support/seed.dart';

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

/// Fails every save, to check marks are put back.
class _FailingTasks implements GradedTaskRepository {
  _FailingTasks(this._real);

  final GradedTaskRepository _real;

  @override
  Stream<List<GradedTask>> watchTasks(String classId) =>
      _real.watchTasks(classId);
  @override
  Stream<List<TaskScore>> watchScores(String classId) =>
      _real.watchScores(classId);
  @override
  Future<String> createTask({
    required String classId,
    required String title,
    required double highestScore,
    required GradeTag tag,
    List<String>? criteria,
  }) => throw Exception('disk full');
  @override
  Future<void> updateTask(GradedTask task) => throw Exception('disk full');
  @override
  Future<void> deleteTask(String taskId) => throw Exception('disk full');
  @override
  Future<void> setMarks(String taskId, Map<int, TaskMark?> marks) =>
      throw Exception('disk full');
  @override
  Stream<List<RubricRating>> watchRatings(String classId) =>
      _real.watchRatings(classId);
  @override
  Future<void> setRatings(String taskId, Map<(int, int), double?> ratings) =>
      throw Exception('disk full');
}

void main() {
  late AppDatabase db;
  late DriftGradedTaskRepository tasks;
  final viewModels = <ScoreSheetViewModel>[];

  setUp(() async {
    db = memoryDatabase();
    await seedSchool(
      db,
      results: [
        testResult(1, [0, 1, 2, 3, 0]),
      ],
    );
    await DriftClassRepository(db).setGrading(
      'c1',
      policyId: do015Sy2026.id,
      subjectGroupId: null,
      customScheme: defaultScheme,
    );
    tasks = DriftGradedTaskRepository(db);
  });
  tearDown(() async {
    for (final vm in viewModels) {
      vm.dispose();
    }
    viewModels.clear();
    await db.close();
  });

  ScoreSheetViewModel make({GradedTaskRepository? repo}) {
    final vm = ScoreSheetViewModel(
      classId: 'c1',
      classes: DriftClassRepository(db),
      exams: DriftExamRepository(db),
      records: DriftClassRecordRepository(db),
      tasks: repo ?? tasks,
      attendance: DriftAttendanceRepository(db),
      workspace: DriftWorkspaceRepository(db),
    );
    viewModels.add(vm);
    return vm;
  }

  group('terms', () {
    test('the next term opens only once every part of this one has a '
        'score', () async {
      final vm = make();
      await _settle();
      expect(vm.shownPeriods, 1);
      expect(vm.nextPeriodLabel, 'Midterm');
      expect(vm.latestPeriodLabel, 'Prelim');
      expect(vm.canAddPeriod, isFalse);
      expect(await vm.addPeriod(), isFalse);

      for (final part in ['quizzes', 'assignments', 'term_exam']) {
        final id = await tasks.createTask(
          classId: 'c1',
          title: part,
          highestScore: 10,
          tag: GradeTag(period: 1, categoryId: part),
        );
        if (part == 'term_exam') {
          await _settle();
          // Every other part is in: only the exam is left.
          expect([for (final c in vm.latestPeriodGaps) c.label], ['Exam']);
        }
        await tasks.setMarks(id, {1: const ScoredMark(8)});
      }
      await _settle();
      expect(vm.latestPeriodGaps, isEmpty);
      expect(vm.canAddPeriod, isTrue);

      expect(await vm.addPeriod(), isTrue);
      await _settle();
      expect(vm.shownPeriods, 2);
      expect(vm.period, 2);
      expect(
        (await DriftClassRepository(db).watchClass('c1').first)?.openPeriods,
        2,
      );
    });

    test('a term with work in it is shown without adding it', () async {
      await tasks.createTask(
        classId: 'c1',
        title: 'Finals project',
        highestScore: 50,
        tag: const GradeTag(period: 3, categoryId: 'quizzes'),
      );
      final vm = make();
      await _settle();
      expect(vm.shownPeriods, 3);
      expect(vm.nextPeriodLabel, isNull);
    });
  });

  test('the teacher sets how much each category is worth', () async {
    final vm = make();
    await _settle();
    final scheme = vm.scheme!;
    final edited = scheme.copyWith(
      categories: [
        for (final c in scheme.categories)
          c.id == 'term_exam' ? c.copyWith(weight: 2) : c,
      ],
    );
    expect(await vm.saveScheme(edited), isTrue);
    await _settle();
    // Class standing 2 : exam 2, so quizzes are 70% of half.
    expect(vm.leafShares['quizzes'], closeTo(35, 0.001));
    expect(vm.leafShares['term_exam'], closeTo(50, 0.001));
  });

  test('shows the simple list first and remembers the table', () async {
    final vm = make();
    await _settle();
    expect(vm.layout, SheetLayout.list);
    vm.selectLayout(SheetLayout.table);
    expect(vm.layout, SheetLayout.table);
    await _settle();

    // Next time the sheet opens the way the teacher left it.
    final again = make();
    await _settle();
    expect(again.layout, SheetLayout.table);
    again.selectLayout(SheetLayout.list);
    await _settle();
    expect(make().layout, SheetLayout.list);
  });

  test('loads, then shows scanned tests and tasks of the period', () async {
    await DriftExamRepository(db).updateExam(
      testExam().copyWith(
        gradeTag: () => const GradeTag(period: 1, categoryId: 'quizzes'),
      ),
    );
    final vm = make();
    expect(vm.isLoading, isTrue);
    await _settle();
    expect(vm.isLoading, isFalse);
    expect(vm.hasGradingSetup, isTrue);

    final id = await vm.addTask(
      title: 'Oral',
      highestScore: 20,
      categoryId: 'quizzes',
    );
    await _settle();
    expect(id, isNotNull);
    expect(vm.columns.map((c) => c.title), ['Science Quiz', 'Oral']);
    final scanned = vm.columns.first as ScannedColumn;
    expect(scanned.scoreOf(1), 5);
    expect(vm.columnCounts, {'quizzes': 2});

    vm.selectCategory('assignments');
    expect(vm.columns, isEmpty);
    vm.selectPeriod(2);
    vm.selectCategory(null);
    expect(vm.allColumns, isEmpty);
  });

  test('a typed mark shows at once and updates the grade', () async {
    final vm = make();
    await _settle();
    final quiz = await vm.addTask(
      title: 'Quiz',
      highestScore: 10,
      categoryId: 'quizzes',
    );
    final hw = await vm.addTask(
      title: 'HW',
      highestScore: 10,
      categoryId: 'assignments',
    );
    final exam = await vm.addTask(
      title: 'Exam',
      highestScore: 50,
      categoryId: 'term_exam',
    );
    await _settle();
    expect(vm.grades[1]?.grade, isNull); // nothing scored yet
    final saving = vm.setMark(quiz!, 1, const ScoredMark(8));
    // Before storage answers, the cell already has it.
    final column = vm.columns.whereType<TaskColumn>().first;
    expect(column.scoreOf(1), 8);
    expect(await saving, isTrue);
    await vm.setMark(hw!, 1, const ScoredMark(10));
    await vm.setMark(exam!, 1, const ScoredMark(40));
    await _settle();
    // CS = 80×0.7 + 100×0.3 = 86; grade = 86×⅔ + 80×⅓ = 84.
    expect(vm.grades[1]?.grade, 84);
  });

  test('bonus points raise every score, up to the total', () async {
    final vm = make();
    await _settle();
    final exam = await vm.addTask(
      title: 'Exam',
      highestScore: 100,
      categoryId: 'term_exam',
    );
    await _settle();
    if (exam == null) fail('not added');
    await vm.setMark(exam, 1, const ScoredMark(68));
    await vm.setMark(exam, 2, const ScoredMark(98));
    await vm.setMark(exam, 3, const ExcusedMark());
    await _settle();
    expect(await vm.addBonus(exam, 5), 2);
    await _settle();
    final column = vm.columns.whereType<TaskColumn>().single;
    expect(column.scoreOf(1), 73);
    expect(column.scoreOf(2), 100);
    expect(column.isExcused(3), isTrue);
  });

  test('bonus points leave a blank blank', () async {
    final vm = make();
    await _settle();
    final exam = await vm.addTask(
      title: 'Exam',
      highestScore: 100,
      categoryId: 'term_exam',
    );
    await _settle();
    if (exam == null) fail('not added');
    expect(await vm.addBonus(exam, 5), 0);
    await _settle();
    expect(vm.columns.whereType<TaskColumn>().single.marks, isEmpty);
  });

  test('fill blanks gives only students without a mark', () async {
    final vm = make();
    await _settle();
    final id = await vm.addTask(
      title: 'Project',
      highestScore: 50,
      categoryId: 'quizzes',
    );
    await _settle();
    await vm.setMark(id!, 2, const ScoredMark(30));
    await _settle();
    expect(await vm.fillBlanks(id, const ScoredMark(50)), 2);
    await _settle();
    final column = vm.columns.single;
    expect(column.scoreOf(1), 50);
    expect(column.scoreOf(2), 30);
    expect(column.scoreOf(3), 50);
    expect(column.blankCount(vm.students.map((s) => s.number)), 0);

    expect(await vm.clearColumn(id), isTrue);
    await _settle();
    expect(vm.columns.single.blankCount([1, 2, 3]), 3);
  });

  test('a failed save puts the cell back and reports it', () async {
    final id = await tasks.createTask(
      classId: 'c1',
      title: 'Oral',
      highestScore: 10,
      tag: const GradeTag(period: 1, categoryId: 'quizzes'),
    );
    final vm = make(repo: _FailingTasks(tasks));
    await _settle();
    expect(await vm.setMark(id, 1, const ScoredMark(9)), isFalse);
    expect(vm.columns.single.scoreOf(1), isNull);
    expect(
      await vm.addTask(title: 'X', highestScore: 1, categoryId: 'quizzes'),
      isNull,
    );
  });

  test('suggests the next free number for a title', () async {
    final vm = make();
    await _settle();
    expect(vm.suggestTitle('Quiz'), 'Quiz 1');
    await vm.addTask(title: 'Quiz 1', highestScore: 10, categoryId: 'quizzes');
    await _settle();
    expect(vm.suggestTitle('Quiz'), 'Quiz 2');
  });

  test('says how much of the grade each category is worth', () async {
    final vm = make();
    await _settle();
    expect(vm.leafShares['quizzes'], closeTo(46.67, 0.01));
    expect(vm.leafShares['assignments'], closeTo(20, 1e-9));
    expect(vm.leafShares['term_exam'], closeTo(33.33, 0.01));
    // Midterm: ⅓ is the Prelim grade, so this term's parts share ⅔.
    vm.selectPeriod(2);
    expect(vm.leafShares['term_exam'], closeTo(22.22, 0.01));
  });

  test('short category labels fit a column header', () {
    GradeCategory c(String label, {String? code}) =>
        GradeCategory(id: label, label: label, weight: 1, code: code);
    expect(shortCategoryLabel(c('Quizzes & Activities')), 'Q&A');
    expect(shortCategoryLabel(c('Assignments')), 'Assign.');
    expect(shortCategoryLabel(c('Exam')), 'Exam');
    expect(shortCategoryLabel(c('Written Work', code: 'WW')), 'WW');
    expect(shortCategoryLabel(c('Performance Tasks')), 'PT');
    expect(formatGradeShare(20.000001), '20%');
    expect(formatGradeShare(46.6667), '46.7%');
  });

  group('attitude rubric', () {
    Future<(ScoreSheetViewModel, String)> started() async {
      final vm = make();
      await _settle();
      final id = await vm.startAttitudeRubric(categoryId: 'quizzes');
      await _settle();
      return (vm, id!);
    }

    RubricColumn totalOf(ScoreSheetViewModel vm) =>
        vm.allColumns.whereType<RubricColumn>().single;

    test('starts with the ten criteria, out of 10, in the period', () async {
      final (vm, id) = await started();
      final rubric = vm.attitudeRubric!;
      expect(rubric.id, id);
      expect(rubric.title, 'Attitude');
      expect(rubric.highestScore, 10);
      expect(rubric.criteria, attitudeCriteria);
      // Ten criteria, then the total.
      expect(vm.rubricColumns, hasLength(11));
      expect(vm.rubricColumns.last, isA<RubricColumn>());
      vm.selectPeriod(2);
      expect(vm.attitudeRubric, isNull);
    });

    test('ratings average into the attitude score and the grade', () async {
      final (vm, id) = await started();
      final before = vm.grades[1]!.components['class_standing']?.percentage;

      await vm.setCriterionMark(
        criterionColumnId(id, 0),
        1,
        const ScoredMark(10),
      );
      await vm.setCriterionMark(
        criterionColumnId(id, 2),
        1,
        const ScoredMark(8),
      );
      // Shown at once, before storage answers.
      expect(totalOf(vm).scoreOf(1), 9);
      await _settle();
      expect(totalOf(vm).scoreOf(1), 9);
      expect(
        vm.grades[1]!.components['class_standing']?.percentage,
        isNot(before),
      );

      await vm.setCriterionMark(criterionColumnId(id, 2), 1, null);
      await _settle();
      expect(totalOf(vm).scoreOf(1), 10);
    });

    test('the attendance criterion comes from the attendance', () async {
      final attendance = DriftAttendanceRepository(db);
      final day = await attendance.addSession(
        classId: 'c1',
        period: 1,
        date: DateTime(2026, 6, 11),
      );
      await attendance.setMarks(day, {1: AttendanceStatus.late});
      final (vm, id) = await started();

      final criterion = vm.rubricColumns[1] as TaskColumn;
      expect(vm.isAttendanceCriterion(criterion), isTrue);
      expect(criterion.scoreOf(1), 5);
      expect(totalOf(vm).scoreOf(1), 5);
      expect(criterion.scoreOf(2), isNull);
    });

    test('gives the blanks of a criterion the same rating', () async {
      final (vm, id) = await started();
      final column = criterionColumnId(id, 0);
      await vm.setCriterionMark(column, 1, const ScoredMark(7));
      final filled = await vm.fillCriterion(column, 10);
      await _settle();
      expect(filled, vm.students.length - 1);
      final criterion = vm.rubricColumns.first;
      expect(criterion.scoreOf(1), 7);
      expect(criterion.scoreOf(2), 10);

      expect(await vm.clearCriterion(column), isTrue);
      await _settle();
      expect(vm.rubricColumns.first.scoreOf(1), isNull);
    });

    test('renames a criterion', () async {
      final (vm, id) = await started();
      expect(await vm.renameCriterion(id, 0, 'Courtesy'), isTrue);
      await _settle();
      expect(vm.rubricColumns.first.title, 'Courtesy');
    });

    test('a failed rating is put back', () async {
      await tasks.createTask(
        classId: 'c1',
        title: 'Attitude',
        highestScore: 10,
        tag: const GradeTag(period: 1, categoryId: 'quizzes'),
        criteria: attitudeCriteria,
      );
      final vm = make(repo: _FailingTasks(tasks));
      await _settle();
      final id = vm.attitudeRubric!.id;
      final saved = await vm.setCriterionMark(
        criterionColumnId(id, 0),
        1,
        const ScoredMark(9),
      );
      expect(saved, isFalse);
      expect(vm.rubricColumns.first.scoreOf(1), isNull);
    });
  });
}
