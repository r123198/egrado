import 'dart:math' as math;

import 'package:egrado/domain/attendance.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/graded_task.dart';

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
