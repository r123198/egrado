import 'package:drift/drift.dart';
import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/id_generator.dart';
import 'package:egrado/domain/attendance.dart';

/// The attendance sheet: class days per grading period and who came.
abstract interface class AttendanceRepository {
  /// A class's days, earliest first; updates live.
  Stream<List<AttendanceSession>> watchSessions(String classId);

  /// Every mark on every day of the class; updates live.
  Stream<List<AttendanceMark>> watchMarks(String classId);

  /// Returns the new day's id.
  Future<String> addSession({
    required String classId,
    required int period,
    required DateTime date,
  });

  /// Changes the day's date.
  Future<void> moveSession(String sessionId, DateTime date);

  /// Also deletes its marks.
  Future<void> deleteSession(String sessionId);

  /// Saves several students' status in one step; null clears it.
  Future<void> setMarks(String sessionId, Map<int, AttendanceStatus?> marks);
}

class DriftAttendanceRepository implements AttendanceRepository {
  DriftAttendanceRepository(this._db, [IdGenerator? ids])
    : _ids = ids ?? IdGenerator();

  final AppDatabase _db;
  final IdGenerator _ids;

  @override
  Stream<List<AttendanceSession>> watchSessions(String classId) =>
      (_db.select(_db.attendanceSessions)
            ..where((s) => s.classId.equals(classId))
            ..orderBy([
              (s) => OrderingTerm.asc(s.date),
              (s) => OrderingTerm.asc(s.createdAt),
              (s) => OrderingTerm.asc(s.id),
            ]))
          .watch()
          .map(
            (rows) => [
              for (final r in rows)
                AttendanceSession(
                  id: r.id,
                  classId: r.classId,
                  period: r.gradingPeriod < 1 ? 1 : r.gradingPeriod,
                  date: r.date,
                  createdAt: r.createdAt,
                ),
            ],
          );

  @override
  Stream<List<AttendanceMark>> watchMarks(String classId) {
    final query = _db.select(_db.attendanceMarks).join([
      innerJoin(
        _db.attendanceSessions,
        _db.attendanceSessions.id.equalsExp(_db.attendanceMarks.sessionId),
      ),
    ])..where(_db.attendanceSessions.classId.equals(classId));
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          if (row.readTable(_db.attendanceMarks) case final m)
            if (_statusByName[m.status] case final status?)
              AttendanceMark(
                sessionId: m.sessionId,
                studentNumber: m.studentNumber,
                status: status,
              ),
      ],
    );
  }

  static final _statusByName = {
    for (final s in AttendanceStatus.values) s.name: s,
  };

  @override
  Future<String> addSession({
    required String classId,
    required int period,
    required DateTime date,
  }) async {
    if (period < 1) {
      throw ArgumentError.value(period, 'period', 'must be 1 or more');
    }
    final id = _ids.next();
    await _db
        .into(_db.attendanceSessions)
        .insert(
          AttendanceSessionsCompanion.insert(
            id: id,
            classId: classId,
            gradingPeriod: period,
            date: date,
            createdAt: DateTime.now(),
          ),
        );
    return id;
  }

  @override
  Future<void> moveSession(String sessionId, DateTime date) =>
      (_db.update(_db.attendanceSessions)..where((s) => s.id.equals(sessionId)))
          .write(AttendanceSessionsCompanion(date: Value(date)));

  @override
  Future<void> deleteSession(String sessionId) => (_db.delete(
    _db.attendanceSessions,
  )..where((s) => s.id.equals(sessionId))).go();

  @override
  Future<void> setMarks(String sessionId, Map<int, AttendanceStatus?> marks) =>
      _db.batch((b) {
        for (final MapEntry(key: number, value: status) in marks.entries) {
          if (status == null) {
            b.deleteWhere(
              _db.attendanceMarks,
              (m) =>
                  m.sessionId.equals(sessionId) &
                  m.studentNumber.equals(number),
            );
          } else {
            b.insert(
              _db.attendanceMarks,
              AttendanceMarksCompanion.insert(
                sessionId: sessionId,
                studentNumber: number,
                status: status.name,
              ),
              mode: InsertMode.insertOrReplace,
            );
          }
        }
      });
}
