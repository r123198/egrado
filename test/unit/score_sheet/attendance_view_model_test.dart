import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/attendance_repository.dart';
import 'package:egrado/domain/attendance.dart';
import 'package:egrado/ui/score_sheet/attendance_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';
import '../../support/seed.dart';

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

/// Fails every save.
class _FailingAttendance implements AttendanceRepository {
  _FailingAttendance(this._real);

  final AttendanceRepository _real;

  @override
  Stream<List<AttendanceSession>> watchSessions(String classId) =>
      _real.watchSessions(classId);
  @override
  Stream<List<AttendanceMark>> watchMarks(String classId) =>
      _real.watchMarks(classId);
  @override
  Future<String> addSession({
    required String classId,
    required int period,
    required DateTime date,
  }) => throw Exception('disk full');
  @override
  Future<void> moveSession(String sessionId, DateTime date) =>
      throw Exception('disk full');
  @override
  Future<void> deleteSession(String sessionId) => throw Exception('disk full');
  @override
  Future<void> setMarks(String sessionId, Map<int, AttendanceStatus?> marks) =>
      throw Exception('disk full');
}

void main() {
  late AppDatabase db;
  late DriftAttendanceRepository repo;
  final viewModels = <AttendanceViewModel>[];

  setUp(() async {
    db = memoryDatabase();
    await seedSchool(db);
    repo = DriftAttendanceRepository(db);
  });
  tearDown(() async {
    for (final vm in viewModels) {
      vm.dispose();
    }
    viewModels.clear();
    await db.close();
  });

  AttendanceViewModel make([AttendanceRepository? attendance]) {
    final vm = AttendanceViewModel(
      classId: 'c1',
      attendance: attendance ?? repo,
    );
    viewModels.add(vm);
    return vm;
  }

  test('adds class days to a period, in date order', () async {
    final vm = make();
    expect(vm.isLoading, isTrue);
    await _settle();
    expect(vm.isLoading, isFalse);

    await vm.addSession(period: 1, date: DateTime(2026, 6, 18));
    await vm.addSession(period: 1, date: DateTime(2026, 6, 11));
    await vm.addSession(period: 2, date: DateTime(2026, 8, 14));
    await _settle();

    expect([for (final d in vm.sessionsIn(1)) d.date.day], [11, 18]);
    expect(vm.sessionsIn(2), hasLength(1));
  });

  test('a tap moves a student to the next status', () async {
    final vm = make();
    await _settle();
    final day = (await vm.addSession(period: 1, date: DateTime(2026, 6, 11)))!;
    await _settle();

    await vm.cycle(day, 1);
    expect(vm.statusOf(day, 1), AttendanceStatus.present);
    await vm.cycle(day, 1);
    await _settle();
    expect(vm.statusOf(day, 1), AttendanceStatus.late);
    expect(vm.percents(1), {1: 50});
  });

  test('marks everyone not yet marked present', () async {
    final vm = make();
    await _settle();
    final day = (await vm.addSession(period: 1, date: DateTime(2026, 6, 11)))!;
    await vm.setStatus(day, 2, AttendanceStatus.absent);

    final marked = await vm.markRestPresent(day, [1, 2, 3]);
    await _settle();

    expect(marked, 2);
    expect(vm.statusOf(day, 1), AttendanceStatus.present);
    expect(vm.statusOf(day, 2), AttendanceStatus.absent);
    expect(vm.statusOf(day, 3), AttendanceStatus.present);
    expect(vm.countsFor(day)[AttendanceStatus.present], 2);
  });

  test('changes a day’s date and deletes it', () async {
    final vm = make();
    await _settle();
    final day = (await vm.addSession(period: 1, date: DateTime(2026, 6, 11)))!;
    await vm.moveSession(day, DateTime(2026, 6, 12));
    await _settle();
    expect(vm.sessionsIn(1).single.date, DateTime(2026, 6, 12));

    await vm.deleteSession(day);
    await _settle();
    expect(vm.sessionsIn(1), isEmpty);
  });

  test('a failed save puts the old status back', () async {
    final day = await repo.addSession(
      classId: 'c1',
      period: 1,
      date: DateTime(2026, 6, 11),
    );
    final vm = make(_FailingAttendance(repo));
    await _settle();

    expect(await vm.setStatus(day, 1, AttendanceStatus.present), isFalse);
    expect(vm.statusOf(day, 1), isNull);
    expect(await vm.addSession(period: 1, date: DateTime(2026)), isNull);
  });
}
