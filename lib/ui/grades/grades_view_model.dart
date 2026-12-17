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
import 'package:egrado/grading/grade_summary.dart';
import 'package:egrado/grading/grading_policy.dart';
import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/grading/shown_periods.dart';
import 'package:egrado/grading/term_grade.dart';
import 'package:egrado/ui/core/view_model.dart';

/// One learner's line on the Grades screen.
class GradeLine {
  const GradeLine({required this.student, required this.grade});

  final Student student;
  final TermGrade grade;
}

/// A class's grades per term, worked out live from the scanned tests.
class GradesViewModel extends ViewModel {
  GradesViewModel({
    required this.classId,
    required this._classes,
    required ExamRepository exams,
    required ClassRecordRepository records,
    required GradedTaskRepository tasks,
    required AttendanceRepository attendance,
    WorkspaceRepository? workspace,
  }) : _workspace = workspace {
    if (workspace != null) {
      listen(workspace.watchClosedNotices(), (ids) {
        _closedNotices = ids;
        notifyListeners();
      });
    }
    listen(tasks.watchRatings(classId), (list) {
      _ratings = list;
      notifyListeners();
    });
    listen(attendance.watchSessions(classId), (list) {
      _sessions = list;
      notifyListeners();
    });
    listen(attendance.watchMarks(classId), (list) {
      _attendanceMarks = list;
      notifyListeners();
    });
    listen(tasks.watchTasks(classId), (list) {
      _tasks = list;
      notifyListeners();
    });
    listen(tasks.watchScores(classId), (list) {
      _taskScores = list;
      notifyListeners();
    });
    listen(_classes.watchClass(classId), (c) {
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
  }

  final String classId;
  final ClassRepository _classes;
  final WorkspaceRepository? _workspace;
  Set<String> _closedNotices = const {};

  SchoolClass? _schoolClass;
  bool _isClassLoaded = false;
  List<Exam>? _exams;
  List<ExamResult>? _results;
  List<GradedTask>? _tasks;
  List<TaskScore>? _taskScores;
  List<RubricRating>? _ratings;
  List<AttendanceSession>? _sessions;
  List<AttendanceMark>? _attendanceMarks;
  int _period = 1;

  bool get isLoading =>
      !_isClassLoaded ||
      _exams == null ||
      _results == null ||
      _tasks == null ||
      _taskScores == null ||
      _ratings == null ||
      _sessions == null ||
      _attendanceMarks == null;

  /// Hand-scored tasks counted toward the selected period.
  int get periodTaskCount => (_tasks ?? const <GradedTask>[])
      .where((t) => t.tag.period == period)
      .length;

  /// Null after the class was deleted.
  SchoolClass? get schoolClass => _schoolClass;

  /// The DepEd order the class follows (or last followed, once it has
  /// its own scheme).
  GradingPolicy get policy => _schoolClass?.gradingPolicy ?? policyById(null);

  /// The DepEd subject; null until picked, and unused with a custom scheme.
  SubjectGroup? get subject => _schoolClass?.subjectGroup;

  /// The rules in force. Only good for grades once [hasGradingSetup].
  GradingScheme get scheme =>
      _schoolClass?.scheme ??
      depEdScheme(policy, policy.subjects.first.weights);

  /// The teacher's own scheme, when the class isn't on DepEd's rules.
  GradingScheme? get customScheme =>
      (_schoolClass?.hasOwnRules ?? false) ? _schoolClass?.customScheme : null;

  /// False until the teacher picks a subject or their own scheme.
  bool get hasGradingSetup => _schoolClass?.hasGradingSetup ?? false;

  int get period => _period.clamp(1, scheme.periodCount);

  void selectPeriod(int value) {
    _period = value.clamp(1, scheme.periodCount);
    notifyListeners();
  }

  /// How many periods the switcher offers: the ones started, and any
  /// with work in them.
  int get shownPeriods => shownPeriodCount(
    periodCount: scheme.periodCount,
    opened: _schoolClass?.openPeriods ?? 1,
    selected: period,
    used: periodsInUse(
      exams: _exams ?? const [],
      tasks: _tasks ?? const [],
      sessions: _sessions ?? const [],
    ),
  );

  /// The period the teacher can start next, or null when all are shown.
  String? get nextPeriodLabel => shownPeriods >= scheme.periodCount
      ? null
      : scheme.periodLabel(shownPeriods + 1);

  /// The latest period started ("Prelim" before Midterm is added).
  String get latestPeriodLabel => scheme.periodLabel(shownPeriods);

  /// Parts of the grade the latest period has nothing scored in yet. The
  /// next period can only be added once this is empty.
  List<GradeCategory> get latestPeriodGaps => hasGradingSetup
      ? unfinishedParts(
          scheme: scheme,
          period: shownPeriods,
          activitiesByPeriod: _activities,
        )
      : const [];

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

  /// Tests counted toward the selected period.
  List<Exam> get periodExams => [
    for (final e in _exams ?? const <Exam>[])
      if (e.gradeTag?.period == period) e,
  ];

  /// Tests that don't count toward any grade yet.
  int get untaggedCount =>
      (_exams ?? const <Exam>[]).where((e) => e.gradeTag == null).length;

  /// Tests counted toward a period or category these rules don't have
  /// (Quarter 4 after switching to three terms, Written Work after
  /// switching to other rules).
  int get outOfRangeCount => (_exams ?? const <Exam>[])
      .where((e) => isOutsideScheme(e, scheme))
      .length;

  /// Tests counted here whose answer key isn't finished.
  int get unkeyedCount => periodExams.where((e) => !e.hasCompleteKey).length;

  /// Everything that counts toward a grade, by period.
  Map<int, List<GradedActivity>> get _activities => allGradedActivities(
    scheme,
    exams: _exams ?? const [],
    results: _results ?? const [],
    tasks: _tasks ?? const [],
    taskScores: withRubricScores(
      tasks: _tasks ?? const [],
      scores: _taskScores ?? const [],
      ratings: _ratings ?? const [],
      attendanceByPeriod: attendanceByPeriod(
        _sessions ?? const [],
        _attendanceMarks ?? const [],
      ),
    ),
  );

  /// Every student's grade in every period, and their final grade.
  List<StudentGrades> get summary {
    final schoolClass = _schoolClass;
    if (schoolClass == null || !hasGradingSetup) return const [];
    return summarizeGrades(
      scheme: scheme,
      studentNumbers: schoolClass.students.map((s) => s.number),
      activitiesByPeriod: _activities,
    );
  }

  List<GradeLine> get lines {
    final schoolClass = _schoolClass;
    if (schoolClass == null || !hasGradingSetup) return const [];
    final grades = computePeriodGrades(
      scheme: scheme,
      period: period,
      studentNumbers: schoolClass.students.map((s) => s.number),
      activitiesByPeriod: _activities,
    );
    return [
      for (var i = 0; i < grades.length; i++)
        GradeLine(student: schoolClass.students[i], grade: grades[i]),
    ];
  }

  /// Categories with weight but no test yet in the selected period.
  List<GradeCategory> get missingComponents =>
      lines.firstOrNull?.grade.missingComponents ?? const [];

  /// True when this period builds on the one before and that one has no
  /// grade yet.
  bool get needsPreviousPeriod =>
      lines.firstOrNull?.grade.needsPreviousPeriod ?? false;

  bool isClosed(String noticeId) => _closedNotices.contains(noticeId);

  /// Puts an info card away for good (until it has something new to say).
  Future<bool> closeNotice(String noticeId) async {
    final workspace = _workspace;
    if (workspace == null) return false;
    _closedNotices = {..._closedNotices, noticeId};
    notifyListeners();
    return runCommand(() => workspace.closeNotice(noticeId));
  }

  /// Follow the teacher's own [scheme].
  Future<bool> setCustomScheme(GradingScheme scheme) => runCommand(
    () => _classes.setGrading(
      classId,
      policyId: policy.id,
      subjectGroupId: subject?.id,
      customScheme: scheme,
    ),
  );
}
