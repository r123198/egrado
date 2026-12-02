import 'package:meta/meta.dart';

/// A table whose rows are kept in step with the cloud.
@immutable
class SyncTable {
  const SyncTable(this.name, this.keyColumns, {this.parent});

  /// The SQL table name.
  final String name;

  /// Its primary key columns, in order.
  final List<String> keyColumns;

  /// The row it belongs to, which must arrive first.
  final SyncParent? parent;
}

/// A row's owner: [columns] of the child match [parentColumns] of [table].
@immutable
class SyncParent {
  const SyncParent(this.table, this.columns, this.parentColumns);

  final String table;
  final List<String> columns;
  final List<String> parentColumns;
}

const _inClass = SyncParent('school_classes', ['class_id'], ['id']);

/// Every table that syncs, owners before what they own, so a download can
/// always be applied in this order.
const syncTables = [
  SyncTable('settings', ['key']),
  SyncTable('school_classes', ['id']),
  SyncTable('students', ['class_id', 'number'], parent: _inClass),
  SyncTable('exams', ['id'], parent: _inClass),
  SyncTable('exam_results', [
    'exam_id',
    'student_number',
  ], parent: SyncParent('exams', ['exam_id'], ['id'])),
  SyncTable('record_names', ['class_id', 'student_number'], parent: _inClass),
  SyncTable('record_placements', [
    'exam_id',
  ], parent: SyncParent('exams', ['exam_id'], ['id'])),
  SyncTable('graded_tasks', ['id'], parent: _inClass),
  SyncTable('task_scores', [
    'task_id',
    'student_number',
  ], parent: SyncParent('graded_tasks', ['task_id'], ['id'])),
  SyncTable('rubric_ratings', [
    'task_id',
    'student_number',
    'criterion',
  ], parent: SyncParent('graded_tasks', ['task_id'], ['id'])),
  SyncTable('attendance_sessions', ['id'], parent: _inClass),
  SyncTable('attendance_marks', [
    'session_id',
    'student_number',
  ], parent: SyncParent('attendance_sessions', ['session_id'], ['id'])),
];

SyncTable? syncTable(String name) {
  for (final t in syncTables) {
    if (t.name == name) return t;
  }
  return null;
}

/// SQL that sets up change tracking: the outbox, the guard that keeps
/// downloaded rows out of it, the download cursors, and a trigger per
/// table and change.
List<String> syncSetupStatements() => [
  'CREATE TABLE IF NOT EXISTS sync_outbox ('
      'id INTEGER PRIMARY KEY AUTOINCREMENT, '
      'table_name TEXT NOT NULL, row_key TEXT NOT NULL)',
  'CREATE INDEX IF NOT EXISTS sync_outbox_row '
      'ON sync_outbox (table_name, row_key)',
  'CREATE TABLE IF NOT EXISTS sync_guard (id INTEGER PRIMARY KEY)',
  'CREATE TABLE IF NOT EXISTS sync_cursor ('
      'table_name TEXT NOT NULL PRIMARY KEY, updated_at INTEGER NOT NULL)',
  for (final t in syncTables) ..._triggers(t),
];

/// Queues every row already on the device, for the first upload.
List<String> syncQueueEverything() => [
  for (final t in syncTables)
    'INSERT INTO sync_outbox (table_name, row_key) '
        "SELECT '${t.name}', ${keyExpression(t, '')} FROM ${q(t.name)}",
];

List<String> _triggers(SyncTable t) {
  const unguarded = 'WHEN NOT EXISTS (SELECT 1 FROM sync_guard)';
  String queue(String row) =>
      'INSERT INTO sync_outbox (table_name, row_key) '
      "VALUES ('${t.name}', ${keyExpression(t, '$row.')});";
  final name = q(t.name);
  return [
    'CREATE TRIGGER IF NOT EXISTS sync_${t.name}_insert AFTER INSERT ON '
        '$name $unguarded BEGIN ${queue('NEW')} END',
    // The old key too, in case the key itself changed.
    'CREATE TRIGGER IF NOT EXISTS sync_${t.name}_update AFTER UPDATE ON '
        '$name $unguarded BEGIN ${queue('OLD')} ${queue('NEW')} END',
    'CREATE TRIGGER IF NOT EXISTS sync_${t.name}_delete AFTER DELETE ON '
        '$name $unguarded BEGIN ${queue('OLD')} END',
  ];
}

/// The row key as stored in the outbox: a JSON array of the key values.
String keyExpression(SyncTable t, String prefix) =>
    'json_array(${t.keyColumns.map((c) => '$prefix${q(c)}').join(', ')})';

/// A quoted SQL identifier (`key` is a keyword).
String q(String identifier) => '"$identifier"';
