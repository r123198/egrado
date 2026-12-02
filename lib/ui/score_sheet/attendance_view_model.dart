import 'package:egrado/data/repositories/attendance_repository.dart';
import 'package:egrado/domain/attendance.dart';
import 'package:egrado/ui/core/view_model.dart';

/// The attendance sheet: class days as columns, a tap per student to
/// mark them present, late, absent or excused.
class AttendanceViewModel extends ViewModel {
  AttendanceViewModel({
    required this.classId,
    required AttendanceRepository attendance,
  }) : _repo = attendance {
    listen(attendance.watchSessions(classId), (list) {
      _sessions = list;
      notifyListeners();
    });
    listen(attendance.watchMarks(classId), (list) {
      _saved = list;
      final stored = {for (final m in list) (m.sessionId, m.studentNumber): m};
      _pending.removeWhere((key, status) => stored[key]?.status == status);
      notifyListeners();
    });
  }

  final String classId;
  final AttendanceRepository _repo;

  List<AttendanceSession>? _sessions;
  List<AttendanceMark>? _saved;

  /// Taps not yet back from storage, so a cell never flickers back.
  /// Key: (day id, student number).
  final _pending = <(String, int), AttendanceStatus?>{};

  bool get isLoading => _sessions == null || _saved == null;

  /// The days in [period], earliest first.
  List<AttendanceSession> sessionsIn(int period) => List.unmodifiable(
    (_sessions ?? const <AttendanceSession>[]).where((s) => s.period == period),
  );

  /// Every mark, with taps still being saved.
  List<AttendanceMark> get marks => List.unmodifiable([
    for (final m in _saved ?? const <AttendanceMark>[])
      if (!_pending.containsKey((m.sessionId, m.studentNumber))) m,
    for (final MapEntry(key: (day, number), value: status) in _pending.entries)
      if (status != null)
        AttendanceMark(sessionId: day, studentNumber: number, status: status),
  ]);

  AttendanceStatus? statusOf(String sessionId, int studentNumber) {
    final key = (sessionId, studentNumber);
    if (_pending.containsKey(key)) return _pending[key];
    for (final m in _saved ?? const <AttendanceMark>[]) {
      if (m.sessionId == sessionId && m.studentNumber == studentNumber) {
        return m.status;
      }
    }
    return null;
  }

  /// Each student's attendance in [period], in percent.
  Map<int, double> percents(int period) =>
      attendancePercents(_sessions ?? const [], marks, period: period);

  /// How many students got each status on a day.
  Map<AttendanceStatus, int> countsFor(String sessionId) =>
      statusCounts(marks.where((m) => m.sessionId == sessionId));

  /// Returns the new day's id, or null when saving failed.
  Future<String?> addSession({
    required int period,
    required DateTime date,
  }) async {
    String? id;
    final saved = await runCommand(() async {
      id = await _repo.addSession(classId: classId, period: period, date: date);
    });
    return saved ? id : null;
  }

  Future<bool> moveSession(String sessionId, DateTime date) =>
      runCommand(() => _repo.moveSession(sessionId, date));

  Future<bool> deleteSession(String sessionId) =>
      runCommand(() => _repo.deleteSession(sessionId));

  /// Moves the student to the next status (present first).
  Future<bool> cycle(String sessionId, int studentNumber) => setStatus(
    sessionId,
    studentNumber,
    nextStatus(statusOf(sessionId, studentNumber)),
  );

  /// Saves one student's status (null clears it). Shown at once; put
  /// back if storage fails.
  Future<bool> setStatus(
    String sessionId,
    int studentNumber,
    AttendanceStatus? status,
  ) => _save(sessionId, {studentNumber: status});

  /// Marks every student in [studentNumbers] with no status yet present,
  /// so roll call is: tap the late and absent ones, then this. Returns how
  /// many were marked, or null when saving failed.
  Future<int?> markRestPresent(
    String sessionId,
    Iterable<int> studentNumbers,
  ) async {
    final rest = {
      for (final n in studentNumbers)
        if (statusOf(sessionId, n) == null) n: AttendanceStatus.present,
    };
    if (rest.isEmpty) return 0;
    return await _save(sessionId, rest) ? rest.length : null;
  }

  Future<bool> _save(
    String sessionId,
    Map<int, AttendanceStatus?> statuses,
  ) async {
    final previous = {
      for (final n in statuses.keys)
        if (_pending.containsKey((sessionId, n))) n: _pending[(sessionId, n)],
    };
    for (final MapEntry(key: n, value: status) in statuses.entries) {
      _pending[(sessionId, n)] = status;
    }
    notifyListeners();
    final saved = await runCommand(() => _repo.setMarks(sessionId, statuses));
    if (!saved) {
      for (final n in statuses.keys) {
        if (previous.containsKey(n)) {
          _pending[(sessionId, n)] = previous[n];
        } else {
          _pending.remove((sessionId, n));
        }
      }
      notifyListeners();
    }
    return saved;
  }
}
