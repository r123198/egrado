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
import 'package:meta/meta.dart';

/// Everything recorded for one class at one moment, for making the
/// students' results.
@immutable
class ClassResults {
  ClassResults({
    required this.schoolClass,
    required List<Exam> exams,
    required List<ExamResult> papers,
    required List<GradedTask> tasks,
    required List<TaskScore> savedScores,
    required List<RubricRating> ratings,
    required List<AttendanceSession> sessions,
    required List<AttendanceMark> marks,
  }) : exams = List.unmodifiable(
         [...exams]..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
       ),
       papers = List.unmodifiable(papers),
       tasks = List.unmodifiable(tasks),
       ratings = List.unmodifiable(ratings),
       sessions = List.unmodifiable(
         [...sessions]..sort((a, b) => a.date.compareTo(b.date)),
       ),
       marks = List.unmodifiable(marks),
       scores = withRubricScores(
         tasks: tasks,
         scores: savedScores,
         ratings: ratings,
         attendanceByPeriod: attendanceByPeriod(sessions, marks),
       );

  final SchoolClass schoolClass;

  /// Oldest first.
  final List<Exam> exams;
  final List<ExamResult> papers;
  final List<GradedTask> tasks;
  final List<RubricRating> ratings;

  /// By date.
  final List<AttendanceSession> sessions;
  final List<AttendanceMark> marks;

  /// Every mark that counts, rubric scores worked out.
  final List<TaskScore> scores;

  GradingScheme get scheme => schoolClass.scheme;

  late final Map<int, List<GradedActivity>> activities = allGradedActivities(
    scheme,
    exams: exams,
    results: papers,
    tasks: tasks,
    taskScores: scores,
  );

  /// The grading periods the class has started.
  int get shownPeriods => shownPeriodCount(
    periodCount: scheme.periodCount,
    opened: schoolClass.openPeriods,
    selected: 1,
    used: periodsInUse(exams: exams, tasks: tasks, sessions: sessions),
  );

  /// Tests with a finished key and at least one checked paper.
  late final List<Exam> scoredExams = [
    for (final e in exams)
      if (e.hasCompleteKey && papers.any((p) => p.examId == e.id)) e,
  ];

  /// Hand-scored work at least one student has a score for.
  late final List<GradedTask> scoredTasks = [
    for (final t in tasks)
      if (scores.any((s) => s.taskId == t.id && s.mark is ScoredMark)) t,
  ];

  ExamResult? paperOf(String examId, int number) {
    for (final p in papers) {
      if (p.examId == examId && p.studentNumber == number) return p;
    }
    return null;
  }

  TaskMark? markOf(String taskId, int number) {
    for (final s in scores) {
      if (s.taskId == taskId && s.studentNumber == number) return s.mark;
    }
    return null;
  }
}
