import 'package:meta/meta.dart';

/// How a student came to class on one day. Points follow the class
/// record's legend; an excused day is left out of the average.
enum AttendanceStatus {
  present(100, 'P', 'Present'),
  late(50, 'L', 'Late'),
  absent(0, 'A', 'Absent'),
  excused(null, 'E', 'Excused');

  const AttendanceStatus(this.points, this.letter, this.label);

  final int? points;
  final String letter;
  final String label;
}

/// What one tap on a cell changes it to: present first, since most
/// students are.
AttendanceStatus nextStatus(AttendanceStatus? current) => switch (current) {
  null => AttendanceStatus.present,
  AttendanceStatus.present => AttendanceStatus.late,
  AttendanceStatus.late => AttendanceStatus.absent,
  AttendanceStatus.absent => AttendanceStatus.excused,
  AttendanceStatus.excused => AttendanceStatus.present,
};

/// One class meeting in a grading period.
@immutable
class AttendanceSession {
  const AttendanceSession({
    required this.id,
    required this.classId,
    required this.period,
    required this.date,
    required this.createdAt,
  });

  final String id;
  final String classId;
  final int period;
  final DateTime date;
  final DateTime createdAt;
}

/// One student's status on one day.
@immutable
class AttendanceMark {
  const AttendanceMark({
    required this.sessionId,
    required this.studentNumber,
    required this.status,
  });

  final String sessionId;
  final int studentNumber;
  final AttendanceStatus status;
}

/// Each student's attendance in [period], in percent: the average of
/// their days' points. Unmarked and excused days are left out, like
/// blanks in the class record's AVERAGE; a student with no counted day
/// has no entry.
Map<int, double> attendancePercents(
  List<AttendanceSession> sessions,
  List<AttendanceMark> marks, {
  required int period,
}) {
  final inPeriod = {
    for (final s in sessions)
      if (s.period == period) s.id,
  };
  final sums = <int, (int, int)>{};
  for (final m in marks) {
    final points = m.status.points;
    if (points == null || !inPeriod.contains(m.sessionId)) continue;
    final (sum, count) = sums[m.studentNumber] ?? (0, 0);
    sums[m.studentNumber] = (sum + points, count + 1);
  }
  return Map.unmodifiable({
    for (final MapEntry(key: n, value: (sum, count)) in sums.entries)
      n: sum / count,
  });
}

/// Attendance per period, for every period with a class meeting.
Map<int, Map<int, double>> attendanceByPeriod(
  List<AttendanceSession> sessions,
  List<AttendanceMark> marks,
) => Map.unmodifiable({
  for (final period in {for (final s in sessions) s.period})
    period: attendancePercents(sessions, marks, period: period),
});

/// How many students got each status.
Map<AttendanceStatus, int> statusCounts(Iterable<AttendanceMark> marks) {
  final counts = <AttendanceStatus, int>{};
  for (final m in marks) {
    counts[m.status] = (counts[m.status] ?? 0) + 1;
  }
  return Map.unmodifiable(counts);
}
