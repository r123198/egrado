import 'package:egrado/domain/attendance.dart';
import 'package:flutter_test/flutter_test.dart';

AttendanceSession _day(String id, {int period = 1}) => AttendanceSession(
  id: id,
  classId: 'c1',
  period: period,
  date: DateTime(2026, 6, 11),
  createdAt: DateTime(2026, 6, 11),
);

AttendanceMark _mark(String day, int student, AttendanceStatus status) =>
    AttendanceMark(sessionId: day, studentNumber: student, status: status);

void main() {
  test('present 100, late 50, absent 0, like the class record legend', () {
    expect(AttendanceStatus.present.points, 100);
    expect(AttendanceStatus.late.points, 50);
    expect(AttendanceStatus.absent.points, 0);
    expect(AttendanceStatus.excused.points, isNull);
  });

  test('a tap goes present → late → absent → excused → present', () {
    expect(nextStatus(null), AttendanceStatus.present);
    expect(nextStatus(AttendanceStatus.present), AttendanceStatus.late);
    expect(nextStatus(AttendanceStatus.late), AttendanceStatus.absent);
    expect(nextStatus(AttendanceStatus.absent), AttendanceStatus.excused);
    expect(nextStatus(AttendanceStatus.excused), AttendanceStatus.present);
  });

  test('averages each student over their marked days in the period', () {
    final days = [_day('d1'), _day('d2'), _day('d3'), _day('q2', period: 2)];
    final marks = [
      _mark('d1', 1, AttendanceStatus.present),
      _mark('d2', 1, AttendanceStatus.late),
      _mark('d3', 1, AttendanceStatus.absent),
      _mark('q2', 1, AttendanceStatus.absent), // another period
      _mark('d1', 2, AttendanceStatus.present),
      _mark('d2', 2, AttendanceStatus.excused), // left out
      // student 2 has no mark on d3: left out, like a blank Excel cell
    ];

    final percents = attendancePercents(days, marks, period: 1);

    expect(percents[1], 50);
    expect(percents[2], 100);
    expect(percents.containsKey(3), isFalse);
  });

  test('a student excused every day has no attendance yet', () {
    final percents = attendancePercents(
      [_day('d1')],
      [_mark('d1', 1, AttendanceStatus.excused)],
      period: 1,
    );
    expect(percents, isEmpty);
  });

  test('counts each status for a day', () {
    final counts = statusCounts([
      _mark('d1', 1, AttendanceStatus.present),
      _mark('d1', 2, AttendanceStatus.present),
      _mark('d1', 3, AttendanceStatus.late),
    ]);
    expect(counts[AttendanceStatus.present], 2);
    expect(counts[AttendanceStatus.late], 1);
    expect(counts[AttendanceStatus.absent], isNull);
  });
}
