import 'dart:async';
import 'dart:math';

import 'package:egrado/data/repositories/attendance_repository.dart';
import 'package:egrado/data/repositories/class_record_repository.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/data/repositories/graded_task_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/domain/attendance.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/exam_result.dart';
import 'package:egrado/domain/grade_book.dart';
import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/domain/rubric.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/grading/shown_periods.dart';
import 'package:egrado/grading/term_grade.dart';
import 'package:egrado/ui/core/view_model.dart';
import 'package:egrado/ui/score_sheet/sheet_column.dart';

/// Which sheet of the class record is on screen.
enum SheetMode { scores, attendance, attitude }

/// How the sheet is laid out: a spreadsheet-like table, or a simple list
/// that shows one activity, day or student at a time.
enum SheetLayout { table, list }

/// The class's score sheet for one grading period: every scanned test and
/// hand-scored task as a column, every student as a row, and the grade
/// worked out live as scores are typed in. Also the attitude rubric, whose
/// ratings become the attitude score.
class ScoreSheetViewModel extends ViewModel {
  ScoreSheetViewModel({
    required this.classId,
    required ClassRepository classes,
    required ExamRepository exams,
    required ClassRecordRepository records,
    required GradedTaskRepository tasks,
    required AttendanceRepository attendance,
    WorkspaceRepository? workspace,
    int initialPeriod = 1,
    SheetMode initialMode = SheetMode.scores,
  }) : _workspace = workspace,
       _classes = classes,
       _tasksRepo = tasks,
       _period = initialPeriod,
       _mode = initialMode {
    if (workspace != null) {
      listen(workspace.watchSheetView(), (saved) {
        _layout = SheetLayout.values.asNameMap()[saved] ?? _layout;
        notifyListeners();
      });
      listen(workspace.watchClosedNotices(), (ids) {
        _closedNotices = ids;
        notifyListeners();
      });
    }
    listen(classes.watchClass(classId), (c) {
      _schoolClass = c;
      _isClassLoaded = true;
      notifyListeners();
    });
    listen(exams.watchOverviews(classId), (list) {
      _exams = [for (final o in list) o.exam];
      notifyListeners();
    });
    listen(records.watchClassResults(classId), (list) {
      _results = list;
      notifyListeners();
    });
    listen(tasks.watchTasks(classId), (list) {
      _tasks = list;
      notifyListeners();
    });
    listen(tasks.watchScores(classId), (list) {
      _savedScores = list;
      _dropConfirmed(list);
      notifyListeners();
    });
    listen(tasks.watchRatings(classId), (list) {
      _savedRatings = list;
      final stored = {
        for (final r in list)
          (r.taskId, r.studentNumber, r.criterion): r.rating,
      };
      _pendingRatings.removeWhere((key, rating) => stored[key] == rating);
      notifyListeners();
    });
    // Attendance fills the rubric's attendance criterion.
    listen(attendance.watchSessions(classId), (list) {
      _sessions = list;
      notifyListeners();
    });
    listen(attendance.watchMarks(classId), (list) {
      _attendanceMarks = list;
      notifyListeners();
    });
  }

  final String classId;
  final WorkspaceRepository? _workspace;
  final ClassRepository _classes;
  final GradedTaskRepository _tasksRepo;

  SchoolClass? _schoolClass;
  bool _isClassLoaded = false;
  List<Exam>? _exams;
  List<ExamResult>? _results;
  List<GradedTask>? _tasks;
  List<TaskScore>? _savedScores;
  List<RubricRating>? _savedRatings;
  List<AttendanceSession>? _sessions;
  List<AttendanceMark>? _attendanceMarks;
  int _period;
  SheetMode _mode;
  SheetLayout _layout = SheetLayout.list;
  String? _categoryFilter;
  Set<String> _closedNotices = const {};

  /// Marks typed in but not yet back from storage, so a cell never
  /// flickers to its old value. Key: (taskId, student number).
  final _pending = <(String, int), TaskMark?>{};

  /// Ratings typed in but not yet saved. Key: (task, student, criterion).
  final _pendingRatings = <(String, int, int), double?>{};

  bool get isLoading =>
      !_isClassLoaded ||
      _exams == null ||
      _results == null ||
      _tasks == null ||
      _savedScores == null ||
      _savedRatings == null ||
      _sessions == null ||
      _attendanceMarks == null;

  SheetMode get mode => _mode;

  void selectMode(SheetMode value) {
    _mode = value;
    notifyListeners();
  }

  /// The simple list until the teacher picks the table; remembered.
  SheetLayout get layout => _layout;

  void selectLayout(SheetLayout value) {
    if (_layout == value) return;
    _layout = value;
    notifyListeners();
    final workspace = _workspace;
    if (workspace != null) {
      // Only a convenience: the sheet works the same if it isn't saved.
      unawaited(runCommand(() => workspace.setSheetView(value.name)));
    }
  }

  SchoolClass? get schoolClass => _schoolClass;
  bool get hasGradingSetup => _schoolClass?.hasGradingSetup ?? false;
  GradingScheme? get scheme => _schoolClass?.scheme;

  List<Student> get students => _schoolClass?.students ?? const [];

  int get period => _period.clamp(1, scheme?.periodCount ?? 1);

  void selectPeriod(int value) {
    _period = value.clamp(1, scheme?.periodCount ?? 1);
    notifyListeners();
  }

  /// How many periods the switcher offers: the ones started, and any
  /// with work in them.
  int get shownPeriods => shownPeriodCount(
    periodCount: scheme?.periodCount ?? 1,
    opened: _schoolClass?.openPeriods ?? 1,
    selected: period,
    used: periodsInUse(
      exams: _exams ?? const [],
      tasks: _tasks ?? const [],
      sessions: _sessions ?? const [],
    ),
  );

  /// The period the teacher can start next ("Term 2"), or null when every
  /// one is already shown.
  String? get nextPeriodLabel {
    final scheme = this.scheme;
    final shown = shownPeriods;
    if (scheme == null || shown >= scheme.periodCount) return null;
    return scheme.periodLabel(shown + 1);
  }

  /// The latest period started ("Prelim" before Midterm is added).
  String get latestPeriodLabel => scheme?.periodLabel(shownPeriods) ?? '';

  /// Parts of the grade the latest period has nothing scored in yet. The
  /// next period can only be added once this is empty.
  List<GradeCategory> get latestPeriodGaps {
    final scheme = this.scheme;
    if (scheme == null || !hasGradingSetup) return const [];
    return unfinishedParts(
      scheme: scheme,
      period: shownPeriods,
      activitiesByPeriod: _activities(scheme),
    );
  }

  bool get canAddPeriod => nextPeriodLabel != null && latestPeriodGaps.isEmpty;

  /// Starts the next period and shows it, once the latest one is done.
  Future<bool> addPeriod() async {
    if (!canAddPeriod) return false;
    final next = shownPeriods + 1;
    final saved = await runCommand(
      () => _classes.setOpenPeriods(classId, next),
    );
    if (saved) selectPeriod(next);
    return saved;
  }

  /// Saves the class's categories and weights as the teacher changed them.
  Future<bool> saveScheme(GradingScheme edited) {
    final schoolClass = _schoolClass;
    if (schoolClass == null) return Future.value(false);
    return runCommand(
      () => _classes.setGrading(
        classId,
        policyId: schoolClass.gradingPolicy.id,
        subjectGroupId: schoolClass.subjectGroupId,
        customScheme: edited,
      ),
    );
  }

  /// The scheme leaf shown, or null for every column.
  String? get categoryFilter =>
      scheme?.leaf(_categoryFilter) == null ? null : _categoryFilter;

  void selectCategory(String? leafId) {
    _categoryFilter = leafId;
    notifyListeners();
  }

  /// Every column in the selected period, oldest first.
  List<SheetColumn> get allColumns {
    final scheme = this.scheme;
    if (scheme == null) return const [];
    final scoresByTask = <String, Map<int, TaskMark>>{};
    for (final s in _effectiveScores) {
      (scoresByTask[s.taskId] ??= {})[s.studentNumber] = s.mark;
    }
    final resultsByExam = <String, Map<int, int>>{};
    final examsById = {for (final e in _exams ?? const <Exam>[]) e.id: e};
    for (final r in _results ?? const <ExamResult>[]) {
      final exam = examsById[r.examId];
      if (exam == null) continue;
      (resultsByExam[r.examId] ??= {})[r.studentNumber] = scoreAnswers(
        exam,
        r.answers,
      );
    }
    final columns = <SheetColumn>[
      for (final e in _exams ?? const <Exam>[])
        if (e.gradeTag case final tag? when tag.period == period)
          if (effectiveTag(tag, scheme) case final effective?)
            ScannedColumn(
              exam: e,
              categoryId: effective.categoryId,
              scores: resultsByExam[e.id] ?? const {},
            ),
      for (final t in _tasks ?? const <GradedTask>[])
        if (t.tag.period == period)
          if (effectiveTag(t.tag, scheme) case final effective?)
            t.isRubric
                ? RubricColumn(
                    task: t,
                    categoryId: effective.categoryId,
                    marks: scoresByTask[t.id] ?? const {},
                  )
                : TaskColumn(
                    task: t,
                    categoryId: effective.categoryId,
                    marks: scoresByTask[t.id] ?? const {},
                  ),
    ];
    columns.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return List.unmodifiable(columns);
  }

  /// The columns under the chosen category.
  List<SheetColumn> get columns {
    final filter = categoryFilter;
    final all = allColumns;
    return filter == null
        ? all
        : List.unmodifiable(all.where((c) => c.categoryId == filter));
  }

  /// How many columns each leaf has in the selected period.
  Map<String, int> get columnCounts {
    final counts = <String, int>{};
    for (final c in allColumns) {
      counts[c.categoryId] = (counts[c.categoryId] ?? 0) + 1;
    }
    return counts;
  }

  /// How much of this period's grade each leaf is worth, in percent:
  /// college Quizzes & Activities = ⅔ × 70% ≈ 46.7%. From the second
  /// period on, a scheme that carries the previous grade shrinks every
  /// share to this period's part.
  Map<String, double> get leafShares {
    final scheme = this.scheme;
    if (scheme == null) return const {};
    final shares = <String, double>{};
    void walk(List<GradeCategory> siblings, double share) {
      final total = siblings.fold<double>(0, (sum, c) => sum + c.weight);
      for (final c in siblings) {
        final own = total <= 0 ? 0.0 : share * c.weight / total;
        if (c.isLeaf) {
          shares[c.id] = own;
        } else {
          walk(c.children, own);
        }
      }
    }

    final carried = scheme.carriesPrevious && period > 1;
    walk(
      scheme.categories,
      carried
          ? 100 *
                scheme.currentWeight /
                (scheme.previousWeight + scheme.currentWeight)
          : 100,
    );
    return Map.unmodifiable(shares);
  }

  /// Every student's grade for the selected period, by student number.
  Map<int, TermGrade> get grades {
    final schoolClass = _schoolClass;
    final scheme = this.scheme;
    if (schoolClass == null || scheme == null || !hasGradingSetup) {
      return const {};
    }
    final list = computePeriodGrades(
      scheme: scheme,
      period: period,
      studentNumbers: schoolClass.students.map((s) => s.number),
      activitiesByPeriod: _activities(scheme),
    );
    return Map.unmodifiable({for (final g in list) g.studentNumber: g});
  }

  Map<int, List<GradedActivity>> _activities(GradingScheme scheme) =>
      allGradedActivities(
        scheme,
        exams: _exams ?? const [],
        results: _results ?? const [],
        tasks: _tasks ?? const [],
        taskScores: _effectiveScores,
      );

  bool isClosed(String noticeId) => _closedNotices.contains(noticeId);

  /// Puts an info card away for good (until it has something new to say).
  Future<bool> closeNotice(String noticeId) async {
    final workspace = _workspace;
    if (workspace == null) return false;
    _closedNotices = {..._closedNotices, noticeId};
    notifyListeners();
    return runCommand(() => workspace.closeNotice(noticeId));
  }

  /// Leaf categories with nothing at all yet this period, so the grade
  /// can't be final.
  List<GradeCategory> get missingCategories {
    final grades = this.grades;
    return grades.isEmpty ? const [] : grades.values.first.missingComponents;
  }

  /// Saved marks with the ones still being saved on top.
  List<TaskScore> get _currentScores => [
    for (final s in _savedScores ?? const <TaskScore>[])
      if (!_pending.containsKey((s.taskId, s.studentNumber))) s,
    for (final MapEntry(key: (taskId, number), value: mark) in _pending.entries)
      if (mark != null)
        TaskScore(taskId: taskId, studentNumber: number, mark: mark),
  ];

  List<RubricRating> get _currentRatings => [
    for (final r in _savedRatings ?? const <RubricRating>[])
      if (!_pendingRatings.containsKey((
        r.taskId,
        r.studentNumber,
        r.criterion,
      )))
        r,
    for (final MapEntry(key: (taskId, number, criterion), value: rating)
        in _pendingRatings.entries)
      if (rating != null)
        RubricRating(
          taskId: taskId,
          studentNumber: number,
          criterion: criterion,
          rating: rating,
        ),
  ];

  Map<int, Map<int, double>> get _attendance =>
      attendanceByPeriod(_sessions ?? const [], _attendanceMarks ?? const []);

  /// Every mark that counts, rubric scores worked out from their ratings.
  List<TaskScore> get _effectiveScores => withRubricScores(
    tasks: _tasks ?? const [],
    scores: _currentScores,
    ratings: _currentRatings,
    attendanceByPeriod: _attendance,
  );

  /// The selected period's attitude rubric, if started.
  GradedTask? get attitudeRubric {
    for (final t in _tasks ?? const <GradedTask>[]) {
      if (t.isRubric && t.tag.period == period) return t;
    }
    return null;
  }

  /// The Attitude tab's columns: one per criterion, then the total.
  List<SheetColumn> get rubricColumns {
    final rubric = attitudeRubric;
    final scheme = this.scheme;
    if (rubric == null || scheme == null) return const [];
    final categoryId =
        effectiveTag(rubric.tag, scheme)?.categoryId ?? rubric.tag.categoryId;
    final ratings = rubricRatings(
      rubric,
      ratingsByStudent(_currentRatings, rubric.id),
      _attendance[rubric.tag.period] ?? const {},
    );
    final criteria = rubric.criteria ?? const <String>[];
    return List.unmodifiable([
      for (var i = 0; i < criteria.length; i++)
        TaskColumn(
          task: GradedTask(
            id: criterionColumnId(rubric.id, i),
            classId: rubric.classId,
            title: criteria[i],
            highestScore: rubric.highestScore,
            tag: rubric.tag,
            createdAt: rubric.createdAt,
          ),
          categoryId: categoryId,
          marks: {
            for (final MapEntry(key: n, value: byCriterion) in ratings.entries)
              if (byCriterion[i] case final rating?) n: ScoredMark(rating),
          },
        ),
      ...allColumns.whereType<RubricColumn>().where((c) => c.id == rubric.id),
    ]);
  }

  /// Whether [column] is the criterion the attendance fills.
  bool isAttendanceCriterion(SheetColumn column) {
    final rubric = attitudeRubric;
    final parsed = parseCriterionColumnId(column.id);
    if (rubric == null || parsed == null || parsed.$1 != rubric.id) {
      return false;
    }
    return attendanceCriterion(rubric.criteria ?? const []) == parsed.$2;
  }

  /// Starts the selected period's attitude rubric: the ten criteria of the
  /// class record, each out of 10, counted under [categoryId]. Returns its
  /// id, or null when saving failed.
  Future<String?> startAttitudeRubric({required String categoryId}) async {
    String? id;
    final saved = await runCommand(() async {
      id = await _tasksRepo.createTask(
        classId: classId,
        title: 'Attitude',
        highestScore: 10,
        tag: GradeTag(period: period, categoryId: categoryId),
        criteria: attitudeCriteria,
      );
    });
    return saved ? id : null;
  }

  /// Saves one student's rating on a criterion column (null clears it).
  /// Excused isn't a rating: it is refused.
  Future<bool> setCriterionMark(
    String columnId,
    int studentNumber,
    TaskMark? mark,
  ) async {
    final parsed = parseCriterionColumnId(columnId);
    if (parsed == null) return false;
    final (taskId, criterion) = parsed;
    return switch (mark) {
      null => _saveRatings(taskId, {(studentNumber, criterion): null}),
      ScoredMark(:final score) => _saveRatings(taskId, {
        (studentNumber, criterion): score,
      }),
      ExcusedMark() => Future.value(false),
    };
  }

  /// Gives every student without a rating on the criterion [rating].
  /// Returns how many, or null when saving failed.
  Future<int?> fillCriterion(String columnId, double rating) async {
    final parsed = parseCriterionColumnId(columnId);
    final column = _criterionColumn(columnId);
    if (parsed == null || column == null) return 0;
    final blanks = {
      for (final s in students)
        if (!column.marks.containsKey(s.number)) (s.number, parsed.$2): rating,
    };
    if (blanks.isEmpty) return 0;
    return await _saveRatings(parsed.$1, blanks) ? blanks.length : null;
  }

  /// Removes every rating typed in on the criterion.
  Future<bool> clearCriterion(String columnId) async {
    final parsed = parseCriterionColumnId(columnId);
    if (parsed == null) return true;
    final (taskId, criterion) = parsed;
    final typed = {
      for (final r in _currentRatings)
        if (r.taskId == taskId && r.criterion == criterion)
          (r.studentNumber, criterion): null,
    };
    return typed.isEmpty || await _saveRatings(taskId, typed);
  }

  Future<bool> renameCriterion(String taskId, int index, String label) {
    final task = (_tasks ?? const <GradedTask>[])
        .where((t) => t.id == taskId)
        .firstOrNull;
    final criteria = task?.criteria;
    final trimmed = label.trim();
    if (task == null ||
        criteria == null ||
        index < 0 ||
        index >= criteria.length ||
        trimmed.isEmpty) {
      return Future.value(false);
    }
    return updateTask(
      task.copyWith(criteria: [...criteria]..[index] = trimmed),
    );
  }

  TaskColumn? _criterionColumn(String columnId) {
    for (final c in rubricColumns) {
      if (c is TaskColumn && c.id == columnId) return c;
    }
    return null;
  }

  Future<bool> _saveRatings(
    String taskId,
    Map<(int, int), double?> ratings,
  ) async {
    for (final MapEntry(key: (n, criterion), value: r) in ratings.entries) {
      _pendingRatings[(taskId, n, criterion)] = r;
    }
    notifyListeners();
    final saved = await runCommand(
      () => _tasksRepo.setRatings(taskId, ratings),
    );
    if (!saved) {
      for (final (n, criterion) in ratings.keys) {
        _pendingRatings.remove((taskId, n, criterion));
      }
      notifyListeners();
    }
    return saved;
  }

  /// "Quiz 3" when Quiz 1 and Quiz 2 already exist this period.
  String suggestTitle(String base) {
    final taken = {for (final c in allColumns) c.title.trim().toLowerCase()};
    for (var n = 1; n < 100; n++) {
      final title = '$base $n';
      if (!taken.contains(title.toLowerCase())) return title;
    }
    return base;
  }

  /// Adds a hand-scored task to the selected period. Returns its id, or
  /// null when saving failed.
  Future<String?> addTask({
    required String title,
    required double highestScore,
    required String categoryId,
  }) async {
    String? id;
    final saved = await runCommand(() async {
      id = await _tasksRepo.createTask(
        classId: classId,
        title: title,
        highestScore: highestScore,
        tag: GradeTag(period: period, categoryId: categoryId),
      );
    });
    return saved ? id : null;
  }

  Future<bool> updateTask(GradedTask task) =>
      runCommand(() => _tasksRepo.updateTask(task));

  Future<bool> deleteTask(String taskId) =>
      runCommand(() => _tasksRepo.deleteTask(taskId));

  /// Saves one student's mark (null clears it). Shown at once; put back
  /// if storage fails.
  Future<bool> setMark(String taskId, int studentNumber, TaskMark? mark) =>
      _save(taskId, {studentNumber: mark});

  /// Gives every student without a mark on [taskId] the same [mark]
  /// (full marks, or excused). Returns how many were filled, or null when
  /// saving failed.
  Future<int?> fillBlanks(String taskId, TaskMark mark) async {
    final column = _taskColumn(taskId);
    if (column == null) return 0;
    final blanks = {
      for (final s in students)
        if (!column.marks.containsKey(s.number)) s.number: mark,
    };
    if (blanks.isEmpty) return 0;
    return await _save(taskId, blanks) ? blanks.length : null;
  }

  /// Adds [points] to every score on [taskId], up to the highest possible
  /// score. Blanks and excused students are left as they are. Returns how
  /// many scores went up, or null when saving failed.
  Future<int?> addBonus(String taskId, double points) async {
    final column = _taskColumn(taskId);
    if (column == null || points <= 0) return 0;
    final highest = column.task.highestScore;
    final raised = <int, TaskMark?>{
      for (final MapEntry(key: n, value: mark) in column.marks.entries)
        if (mark case ScoredMark(:final score) when score < highest)
          n: ScoredMark(min(score + points, highest)),
    };
    if (raised.isEmpty) return 0;
    return await _save(taskId, raised) ? raised.length : null;
  }

  /// Removes every mark on [taskId].
  Future<bool> clearColumn(String taskId) async {
    final column = _taskColumn(taskId);
    if (column == null) return true;
    return _save(taskId, {for (final n in column.marks.keys) n: null});
  }

  TaskColumn? _taskColumn(String taskId) {
    for (final c in allColumns) {
      if (c is TaskColumn && c.task.id == taskId) return c;
    }
    return null;
  }

  /// Forgets typed-in marks that storage now has, keeping ones still on
  /// their way so a quick second entry doesn't flicker.
  void _dropConfirmed(List<TaskScore> saved) {
    final stored = {for (final s in saved) (s.taskId, s.studentNumber): s.mark};
    _pending.removeWhere((key, mark) => stored[key] == mark);
  }

  Future<bool> _save(String taskId, Map<int, TaskMark?> marks) async {
    for (final MapEntry(key: n, value: m) in marks.entries) {
      _pending[(taskId, n)] = m;
    }
    notifyListeners();
    final saved = await runCommand(() => _tasksRepo.setMarks(taskId, marks));
    if (!saved) {
      for (final n in marks.keys) {
        _pending.remove((taskId, n));
      }
      notifyListeners();
    }
    return saved;
  }
}

/// A share of the grade: "20%", "46.7%".
String formatGradeShare(double percent) {
  final whole = percent.roundToDouble();
  return (percent - whole).abs() < 0.05
      ? '${whole.toInt()}%'
      : '${percent.toStringAsFixed(1)}%';
}
