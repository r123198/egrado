import 'dart:math' as math;

import 'package:egrado/domain/attendance.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/grading/term_grade.dart';

/// How many grading periods to show, counting from the first: the ones
/// the teacher added ([opened]), every period that already has work in it
/// ([used]) and the one on screen ([selected]). Never fewer than one, never
/// more than the rules have ([periodCount]).
int shownPeriodCount({
  required int periodCount,
  required int opened,
  Iterable<int> used = const [],
  int selected = 1,
}) {
  final highest = used.fold(math.max(opened, selected), math.max);
  return highest.clamp(1, math.max(1, periodCount));
}

/// Every grading period that has a test, a hand-scored activity or a
/// class day in it.
Set<int> periodsInUse({
  Iterable<Exam> exams = const [],
  Iterable<GradedTask> tasks = const [],
  Iterable<AttendanceSession> sessions = const [],
}) => {
  for (final e in exams) ?e.gradeTag?.period,
  for (final t in tasks) t.tag.period,
  for (final s in sessions) s.period,
};

/// The parts of the grade [period] has no scored activity in yet. A term
/// is done, and the next one may be started, once this is empty: every
/// part has something in it, so its grade can be worked out.
List<GradeCategory> unfinishedParts({
  required GradingScheme scheme,
  required int period,
  required Map<int, List<GradedActivity>> activitiesByPeriod,
}) => computePeriodGrades(
  scheme: scheme,
  period: period,
  // Which parts are missing is the same for every student.
  studentNumbers: const [0],
  activitiesByPeriod: activitiesByPeriod,
).single.missingComponents;
