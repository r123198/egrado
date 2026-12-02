import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/attendance_repository.dart';
import 'package:egrado/domain/attendance.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';
import '../../support/seed.dart';

void main() {
  late AppDatabase db;
  late DriftAttendanceRepository repo;

  setUp(() async {
    db = memoryDatabase();
    await seedSchool(db);
    repo = DriftAttendanceRepository(db);
  });
  tearDown(() => db.close());

  Future<String> addDay(DateTime date, {int period = 1}) =>
      repo.addSession(classId: 'c1', period: period, date: date);

  test('lists class days by date, and moves one to another date', () async {
    final later = await addDay(DateTime(2026, 6, 18));
    final first = await addDay(DateTime(2026, 6, 11));

    var days = await repo.watchSessions('c1').first;
    expect([for (final d in days) d.id], [first, later]);
    expect(days.first.period, 1);

    await repo.moveSession(later, DateTime(2026, 6, 4));
    days = await repo.watchSessions('c1').first;
    expect([for (final d in days) d.id], [later, first]);
    expect(days.first.date, DateTime(2026, 6, 4));
  });

  test('saves, changes and clears marks', () async {
    final day = await addDay(DateTime(2026, 6, 11));
    await repo.setMarks(day, {
      1: AttendanceStatus.present,
      2: AttendanceStatus.absent,
      3: AttendanceStatus.excused,
    });
    await repo.setMarks(day, {2: AttendanceStatus.late, 3: null});

    final marks = {
      for (final m in await repo.watchMarks('c1').first)
        m.studentNumber: m.status,
    };
    expect(marks, {1: AttendanceStatus.present, 2: AttendanceStatus.late});
  });

  test('deleting a day deletes its marks', () async {
    final day = await addDay(DateTime(2026, 6, 11));
    await repo.setMarks(day, {1: AttendanceStatus.present});
    await repo.deleteSession(day);
    expect(await repo.watchSessions('c1').first, isEmpty);
    expect(await repo.watchMarks('c1').first, isEmpty);
  });

  test('deleting the class deletes its attendance', () async {
    final day = await addDay(DateTime(2026, 6, 11));
    await repo.setMarks(day, {1: AttendanceStatus.present});
    await db.delete(db.schoolClasses).go();
    expect(await db.select(db.attendanceSessions).get(), isEmpty);
    expect(await db.select(db.attendanceMarks).get(), isEmpty);
  });
}
