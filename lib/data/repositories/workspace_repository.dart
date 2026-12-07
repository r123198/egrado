import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/domain/teaching_level.dart';

/// How the signed-in teacher's workspace is set up.
abstract interface class WorkspaceRepository {
  /// DepEd or college; null until the teacher has been asked. Updates live.
  Stream<TeachingLevel?> watchLevel();

  /// Records the answer to "Where do you teach?" without touching data.
  /// Only for a workspace that has nothing in it yet.
  Future<void> setLevel(TeachingLevel level);

  /// Starts over as [level]: deletes every class, student, test, scanned
  /// score and class-record pairing, all at once, then saves the level.
  /// A teacher is DepEd or college, never both, so nothing carries over.
  Future<void> resetTo(TeachingLevel level);

  /// How the teacher last left the score sheet ("list" or "table"); null
  /// until they choose. Updates live.
  Stream<String?> watchSheetView();
  Future<void> setSheetView(String view);
}

class DriftWorkspaceRepository implements WorkspaceRepository {
  DriftWorkspaceRepository(this._db);

  static const _levelKey = 'teaching_level';
  static const _sheetViewKey = 'score_sheet_view';

  final AppDatabase _db;

  /// A value this version doesn't know reads as "not asked yet".
  @override
  Stream<TeachingLevel?> watchLevel() =>
      (_db.select(_db.settings)..where((s) => s.key.equals(_levelKey)))
          .watchSingleOrNull()
          .map((row) => TeachingLevel.values.asNameMap()[row?.value]);

  @override
  Future<void> setLevel(TeachingLevel level) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(key: _levelKey, value: level.name),
      );

  @override
  Stream<String?> watchSheetView() =>
      (_db.select(_db.settings)..where((s) => s.key.equals(_sheetViewKey)))
          .watchSingleOrNull()
          .map((row) => row?.value);

  @override
  Future<void> setSheetView(String view) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(key: _sheetViewKey, value: view),
      );

  /// Every table is cleared by name rather than trusting cascades, so a
  /// table added later can't be left half-deleted by a missed foreign
  /// key. One transaction: either all of it goes, or none of it.
  @override
  Future<void> resetTo(TeachingLevel level) => _db.transaction(() async {
    await _db.delete(_db.attendanceMarks).go();
    await _db.delete(_db.attendanceSessions).go();
    await _db.delete(_db.rubricRatings).go();
    await _db.delete(_db.taskScores).go();
    await _db.delete(_db.gradedTasks).go();
    await _db.delete(_db.recordPlacements).go();
    await _db.delete(_db.recordNames).go();
    await _db.delete(_db.examResults).go();
    await _db.delete(_db.exams).go();
    await _db.delete(_db.students).go();
    await _db.delete(_db.schoolClasses).go();
    await _db.delete(_db.settings).go();
    await setLevel(level);
  });
}
