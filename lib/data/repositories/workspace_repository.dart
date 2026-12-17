import 'package:drift/drift.dart';
import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/sync/sync_tables.dart';

/// How the signed-in teacher's workspace is set up.
abstract interface class WorkspaceRepository {
  /// Whether the teacher has finished or skipped the setup guide. Saved
  /// with their account, so another device doesn't ask again.
  Stream<bool> watchGuideDone();
  Future<void> setGuideDone();

  /// Deletes every class, student, test, scanned score and class-record
  /// pairing, and every setting, all at once.
  Future<void> clear();

  /// Like [clear], and also forgets what was waiting to be uploaded, so
  /// nothing of the account is left on this device. For account deletion.
  Future<void> erase();

  /// Queues every saved row to be uploaded again, for when the online
  /// copy may have lost some of them. Sent the next time sync runs.
  Future<void> uploadEverythingAgain();

  /// How the teacher last left the score sheet ("list" or "table"); null
  /// until they choose. Updates live.
  Stream<String?> watchSheetView();
  Future<void> setSheetView(String view);

  /// Info cards the teacher closed, by id. Saved with their account, so
  /// a closed card stays closed on every device. Updates live.
  Stream<Set<String>> watchClosedNotices();
  Future<void> closeNotice(String id);

  /// The classes a free teacher chose to keep editing (see `PlanState`).
  /// Saved with their account; updates live.
  Stream<Set<String>> watchKeptClasses();

  /// Replaces the chosen classes with [classIds].
  Future<void> setKeptClasses(Set<String> classIds);
}

class DriftWorkspaceRepository implements WorkspaceRepository {
  DriftWorkspaceRepository(this._db);

  static const _guideKey = 'setup_guide';
  static const _sheetViewKey = 'score_sheet_view';

  /// One setting per closed card, so two devices closing different cards
  /// never overwrite each other.
  static const _noticePrefix = 'closed_notice:';

  /// One setting per kept class, like closed cards.
  static const _keptPrefix = 'kept_class:';

  final AppDatabase _db;

  @override
  Stream<bool> watchGuideDone() =>
      (_db.select(_db.settings)..where((s) => s.key.equals(_guideKey)))
          .watchSingleOrNull()
          .map((row) => row != null);

  @override
  Future<void> setGuideDone() => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(key: _guideKey, value: 'done'),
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

  @override
  Stream<Set<String>> watchClosedNotices() => _watchPrefixed(_noticePrefix);

  @override
  Stream<Set<String>> watchKeptClasses() => _watchPrefixed(_keptPrefix);

  /// The rest of each setting key that starts with [prefix].
  Stream<Set<String>> _watchPrefixed(String prefix) =>
      (_db.select(_db.settings)
            // "_" matches any one letter here; startsWith below is exact.
            ..where((s) => s.key.like('$prefix%')))
          .watch()
          .map(
            (rows) => {
              for (final r in rows)
                if (r.key.startsWith(prefix)) r.key.substring(prefix.length),
            },
          );

  @override
  Future<void> setKeptClasses(Set<String> classIds) =>
      _db.transaction(() async {
        final kept = {for (final id in classIds) '$_keptPrefix$id'};
        final saved = await (_db.select(
          _db.settings,
        )..where((s) => s.key.like('$_keptPrefix%'))).get();
        for (final row in saved) {
          if (row.key.startsWith(_keptPrefix) && !kept.contains(row.key)) {
            await (_db.delete(
              _db.settings,
            )..where((s) => s.key.equals(row.key))).go();
          }
        }
        for (final key in kept) {
          await _db
              .into(_db.settings)
              .insertOnConflictUpdate(
                SettingsCompanion.insert(key: key, value: 'kept'),
              );
        }
      });

  @override
  Future<void> closeNotice(String id) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(key: '$_noticePrefix$id', value: 'closed'),
      );

  /// Every table is cleared by name rather than trusting cascades, so a
  /// table added later can't be left half-deleted by a missed foreign
  /// key. One transaction: either all of it goes, or none of it.
  @override
  Future<void> clear() => _db.transaction(() async {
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
  });

  @override
  Future<void> erase() => _db.transaction(() async {
    await clear();
    // The deletions above were queued for upload; the account is going.
    await _db.customStatement('DELETE FROM sync_outbox');
    await _db.customStatement('DELETE FROM sync_cursor');
  });

  @override
  Future<void> uploadEverythingAgain() => _db.transaction(() async {
    for (final sql in syncQueueEverything()) {
      await _db.customStatement(sql);
    }
  });
}
