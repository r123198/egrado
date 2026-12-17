import 'package:egrado/domain/attendance.dart';
import 'package:egrado/domain/class_results.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/exam_result.dart';
import 'package:egrado/domain/grade_book.dart';
import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/domain/results_link.dart';
import 'package:egrado/domain/rubric.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/grading/grade_summary.dart';
import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/grading/term_grade.dart';
import 'package:egrado/omr/sheet_layout.dart';

/// What the results page shows each student, as JSON (read by
/// `web/r/results.js`). A report only ever holds that one student's data.
class StudentReports {
  StudentReports(this._class, this._scope, {this.showsAnswers = false});

  /// Raised when the page has to read reports differently.
  static const version = 1;

  final ClassResults _class;
  final LinkScope _scope;
  final bool showsAnswers;

  GradingScheme get _scheme => _class.scheme;

  Iterable<int> get _numbers =>
      _class.schoolClass.students.map((s) => s.number);

  late final _summary = {
    for (final g in summarizeGrades(
      scheme: _scheme,
      studentNumbers: _numbers,
      activitiesByPeriod: _class.activities,
    ))
      g.studentNumber: g,
  };

  /// Period → student number → that period's grade.
  final _grades = <int, Map<int, TermGrade>>{};

  /// (Period, leaf id) → student number → percentage.
  final _leafPercents = <(int, String), Map<int, double>>{};

  /// A test's title with its term, since every term may have a "Quiz 1".
  /// Null when it is gone or has no scores.
  static String? testTitle(ClassResults results, String id) {
    final scheme = results.scheme;
    String name(String title, int? period) =>
        period == null || period > scheme.periodCount
        ? title
        : '$title (${scheme.periodLabel(period)})';
    for (final e in results.scoredExams) {
      if (e.id == id) return name(e.title, e.gradeTag?.period);
    }
    for (final t in results.scoredTasks) {
      if (t.id == id) return name(t.title, t.tag.period);
    }
    return null;
  }

  /// What the scope is called, or null when it is gone (a deleted test).
  String? get title => switch (_scope) {
    TestScope(:final id) => testTitle(_class, id),
    TermScope(:final period) when period <= _scheme.periodCount =>
      _scheme.periodLabel(period),
    TermScope() => null,
    SemesterScope() => 'Whole semester',
  };

  Map<String, Object?> reportFor(Student student) => {
    'v': version,
    'name': student.name,
    ...switch (_scope) {
      TestScope(:final id) => {'test': _test(id, student.number)},
      TermScope(:final period) => {
        'terms': [_term(period, student.number)],
      },
      SemesterScope() => {
        'terms': [
          for (var p = 1; p <= _class.shownPeriods; p++)
            _term(p, student.number),
        ],
        'final': _gradeJson(_summary[student.number]?.finalGrade),
      },
    },
  };

  Exam? _exam(String id) =>
      _class.scoredExams.where((e) => e.id == id).firstOrNull;

  GradedTask? _task(String id) =>
      _class.scoredTasks.where((t) => t.id == id).firstOrNull;

  Map<String, Object?>? _test(String id, int number) {
    final exam = _exam(id);
    if (exam != null) return _examItem(exam, number);
    final task = _task(id);
    return task == null ? null : _taskItem(task, number);
  }

  Map<String, Object?> _term(int period, int number) {
    final grade = _gradesIn(period)[number];
    final shares = _shares();
    return {
      'name': _scheme.periodLabel(period),
      'grade': _gradeJson(grade?.grade),
      if (grade != null) 'note': ?_note(period, grade),
      'parts': [
        for (final leaf in _scheme.leaves)
          {
            'label': leaf.label,
            'share': shares[leaf.id],
            'percent': _percentsIn(period, leaf)[number],
            'items': _items(period, leaf.id, number),
          },
      ],
      'attendance': _attendance(period, number),
    };
  }

  /// Why the grade is missing, or how the term before counts in it.
  String? _note(int period, TermGrade grade) {
    final name = _scheme.periodLabel(period);
    if (grade.missingComponents.isNotEmpty) {
      final parts = grade.missingComponents.map((c) => c.label).join(' and ');
      return 'Not final yet: no scores for $parts.';
    }
    if (grade.needsPreviousPeriod) {
      return 'Not final yet: ${_scheme.periodLabel(period - 1)} '
          'is not complete.';
    }
    if (!_scheme.carriesPrevious || period == 1) return null;
    final total = _scheme.previousWeight + _scheme.currentWeight;
    return 'This grade is ${formatShare(_scheme.previousWeight, total)} your '
        '${_scheme.periodLabel(period - 1)} grade and '
        '${formatShare(_scheme.currentWeight, total)} your $name scores.';
  }

  Map<int, TermGrade> _gradesIn(int period) => _grades[period] ??= {
    for (final g in computePeriodGrades(
      scheme: _scheme,
      period: period,
      studentNumbers: _numbers,
      activitiesByPeriod: _class.activities,
    ))
      g.studentNumber: g,
  };

  /// One leaf on its own, by grading with only that leaf.
  Map<int, double> _percentsIn(int period, GradeCategory leaf) =>
      _leafPercents[(period, leaf.id)] ??= {
        for (final g in computePeriodGrades(
          scheme: _scheme.copyWith(
            categories: [leaf.copyWith(weight: 1)],
            previousWeight: 0,
            currentWeight: 1,
          ),
          period: period,
          studentNumbers: _numbers,
          activitiesByPeriod: _class.activities,
        ))
          if (g.components[leaf.id] case final score?)
            g.studentNumber: _tenths(score.percentage),
      };

  /// Each leaf's share of a term's own score, in percent.
  Map<String, double> _shares() {
    final shares = <String, double>{};
    void walk(List<GradeCategory> siblings, double share) {
      final total = siblings.fold<double>(0, (sum, c) => sum + c.weight);
      for (final c in siblings) {
        final own = total <= 0 ? 0.0 : share * c.weight / total;
        if (c.isLeaf) {
          shares[c.id] = _tenths(own);
        } else {
          walk(c.children, own);
        }
      }
    }

    walk(_scheme.categories, 100);
    return shares;
  }

  List<Map<String, Object?>> _items(int period, String leafId, int number) {
    bool counts(GradeTag? tag) =>
        tag != null &&
        tag.period == period &&
        effectiveTag(tag, _scheme)?.categoryId == leafId;
    return [
      for (final e in _class.scoredExams)
        if (counts(e.gradeTag)) _examItem(e, number),
      for (final t in _class.scoredTasks)
        if (counts(t.tag)) _taskItem(t, number),
    ];
  }

  /// A scanned test, with what the student got right and wrong on each
  /// question (the page keeps that folded away until asked).
  Map<String, Object?> _examItem(Exam exam, int number) {
    final paper = _class.paperOf(exam.id, number);
    return {
      ..._item(
        exam.title,
        exam.questionCount,
        paper == null ? null : scoreAnswers(exam, paper.answers),
      ),
      if (paper != null) 'questions': _questions(exam, paper),
    };
  }

  Map<String, Object?> _taskItem(GradedTask task, int number) {
    final mark = _class.markOf(task.id, number);
    final criteria = task.criteria;
    return {
      ..._item(task.title, task.highestScore, switch (mark) {
        ScoredMark(:final score) => score,
        _ => null,
      }, isExcused: mark is ExcusedMark),
      if (criteria != null && mark is ScoredMark)
        'ratings': _ratings(task, criteria, number),
    };
  }

  List<Map<String, Object?>> _ratings(
    GradedTask task,
    List<String> criteria,
    int number,
  ) {
    final rated = rubricRatings(
      task,
      ratingsByStudent(_class.ratings, task.id),
      attendancePercents(
        _class.sessions,
        _class.marks,
        period: task.tag.period,
      ),
    )[number];
    return [
      for (var i = 0; i < criteria.length; i++)
        if (rated?[i] case final rating?)
          {'label': criteria[i], 'score': _hundredths(rating)},
    ];
  }

  static Map<String, Object?> _item(
    String title,
    num total,
    num? score, {
    bool isExcused = false,
  }) => {
    'title': title,
    'total': total,
    'score': score == null ? null : _hundredths(score),
    'status': isExcused
        ? 'excused'
        : score == null
        ? 'missing'
        : 'scored',
  };

  List<Map<String, Object?>> _questions(Exam exam, ExamResult paper) => [
    for (var q = 0; q < exam.questionCount; q++)
      _question(
        exam.answerKey[q],
        q < paper.answers.length ? paper.answers[q] : null,
      ),
  ];

  Map<String, Object?> _question(int? key, int? answer) {
    final isRight = key != null && answer == key;
    return {
      'right': isRight,
      'answer': answer == null ? null : kChoiceLetters[answer],
      if (showsAnswers && !isRight && key != null) 'key': kChoiceLetters[key],
    };
  }

  /// Null when no class day was recorded for the student.
  Map<String, Object?>? _attendance(int period, int number) {
    final byDay = {
      for (final m in _class.marks)
        if (m.studentNumber == number) m.sessionId: m.status,
    };
    final days = [
      for (final s in _class.sessions)
        if (s.period == period)
          if (byDay[s.id] case final status?) (s.date, status),
    ];
    if (days.isEmpty) return null;
    final percent = attendancePercents(
      _class.sessions,
      _class.marks,
      period: period,
    )[number];
    return {
      'percent': percent == null ? null : _tenths(percent),
      for (final status in AttendanceStatus.values)
        status.name: days.where((d) => d.$2 == status).length,
      'days': [
        for (final (date, status) in days)
          {'date': _isoDate(date), 'status': status.name},
      ],
    };
  }

  Map<String, Object?>? _gradeJson(int? grade) => grade == null
      ? null
      : {
          'number': grade,
          'mark': _scheme.scale.mark(grade),
          'marksFirst': _scheme.scale.marksFirst,
          'passed': _scheme.scale.passes(grade),
        };

  static String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static double _tenths(num value) => (value * 10).round() / 10;
  static double _hundredths(num value) => (value * 100).round() / 100;
}
