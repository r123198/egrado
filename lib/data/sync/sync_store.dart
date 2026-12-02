import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:egrado/data/sync/sync_models.dart';
import 'package:egrado/data/sync/sync_tables.dart';
import 'package:meta/meta.dart';

/// Changes waiting to go up, up to and including outbox entry [lastId].
@immutable
class OutboxBatch {
  const OutboxBatch(this.lastId, this.changes);

  final int lastId;
  final List<RowChange> changes;

  bool get isEmpty => changes.isEmpty;
}

/// The device side of syncing: reads the outbox the triggers fill, and
/// writes downloaded rows without putting them back in it.
class SyncStore {
  SyncStore(this._db);

  final GeneratedDatabase _db;
  final _columns = <String, Set<String>>{};

  /// Rows changed here and not yet saved online.
  Future<int> pendingCount() async {
    final row = await _db
        .customSelect(
          'SELECT COUNT(*) AS n FROM '
          '(SELECT DISTINCT table_name, row_key FROM sync_outbox)',
        )
        .getSingle();
    return row.read<int>('n');
  }

  /// The oldest waiting changes, each row once and as it is now.
  Future<OutboxBatch> nextBatch({int limit = 400}) async {
    final entries = await _db
        .customSelect(
          'SELECT id, table_name, row_key FROM sync_outbox '
          'ORDER BY id LIMIT ?',
          variables: [Variable.withInt(limit)],
        )
        .get();
    if (entries.isEmpty) return const OutboxBatch(0, []);
    final seen = <(String, String)>{};
    final changes = <RowChange>[];
    for (final e in entries) {
      final table = syncTable(e.read<String>('table_name'));
      final rowKey = e.read<String>('row_key');
      if (table == null || !seen.add((table.name, rowKey))) continue;
      final values = jsonDecode(rowKey) as List<Object?>;
      final key = {
        for (var i = 0; i < table.keyColumns.length; i++)
          table.keyColumns[i]: values[i],
      };
      changes.add(
        RowChange(table: table.name, key: key, data: await _read(table, key)),
      );
    }
    return OutboxBatch(entries.last.read<int>('id'), changes);
  }

  /// The cloud has everything up to outbox entry [lastId].
  Future<void> markPushed(int lastId) =>
      _db.customStatement('DELETE FROM sync_outbox WHERE id <= ?', [lastId]);

  /// Saves downloaded rows. A row changed here and not uploaded yet is
  /// left alone (this device's change wins). Rows whose owner hasn't
  /// arrived yet are returned, to try again later.
  Future<List<RemoteRow>> applyRemote(List<RemoteRow> rows) async {
    final order = {
      for (var i = 0; i < syncTables.length; i++) syncTables[i].name: i,
    };
    final sorted = [...rows.where((r) => order.containsKey(r.table))]
      ..sort((a, b) => (order[a.table] ?? 0).compareTo(order[b.table] ?? 0));
    final parked = <RemoteRow>[];
    final touched = <String>{};
    await _db.transaction(() async {
      await _db.customStatement('INSERT OR IGNORE INTO sync_guard VALUES (1)');
      for (final row in sorted) {
        final table = syncTable(row.table);
        if (table == null || await _isPending(table, row.key)) continue;
        final data = row.data;
        if (data == null) {
          await _delete(table, row.key);
        } else if (await _hasParent(table, data)) {
          await _upsert(table, data);
        } else {
          parked.add(row);
          continue;
        }
        touched.add(table.name);
      }
      await _db.customStatement('DELETE FROM sync_guard');
    });
    if (touched.isNotEmpty) {
      // Cascades may have removed rows of other tables too.
      _db.notifyUpdates({
        for (final t in _db.allTables) TableUpdate.onTable(t),
      });
    }
    return parked;
  }

  /// Where downloads of [table] carry on from.
  Future<DateTime?> cursor(String table) async {
    final row = await _db
        .customSelect(
          'SELECT updated_at FROM sync_cursor WHERE table_name = ?',
          variables: [Variable.withString(table)],
        )
        .getSingleOrNull();
    final micros = row?.read<int>('updated_at');
    return micros == null
        ? null
        : DateTime.fromMicrosecondsSinceEpoch(micros, isUtc: true);
  }

  Future<void> saveCursor(String table, DateTime at) => _db.customStatement(
    'INSERT INTO sync_cursor (table_name, updated_at) VALUES (?, ?) '
    'ON CONFLICT (table_name) DO UPDATE SET updated_at = excluded.updated_at',
    [table, at.toUtc().microsecondsSinceEpoch],
  );

  Future<Map<String, Object?>?> _read(
    SyncTable table,
    Map<String, Object?> key,
  ) async {
    final row = await _db
        .customSelect(
          'SELECT * FROM ${q(table.name)} WHERE ${_where(key.keys)}',
          variables: _vars(key.values),
        )
        .getSingleOrNull();
    return row == null ? null : Map.unmodifiable(row.data);
  }

  Future<bool> _isPending(SyncTable table, Map<String, Object?> key) async {
    final rowKey = jsonEncode([for (final c in table.keyColumns) key[c]]);
    final row = await _db
        .customSelect(
          'SELECT 1 FROM sync_outbox WHERE table_name = ? AND row_key = ? '
          'LIMIT 1',
          variables: _vars([table.name, rowKey]),
        )
        .getSingleOrNull();
    return row != null;
  }

  Future<bool> _hasParent(SyncTable table, Map<String, Object?> data) async {
    final parent = table.parent;
    if (parent == null) return true;
    final row = await _db
        .customSelect(
          'SELECT 1 FROM ${q(parent.table)} '
          'WHERE ${_where(parent.parentColumns)} LIMIT 1',
          variables: _vars([for (final c in parent.columns) data[c]]),
        )
        .getSingleOrNull();
    return row != null;
  }

  Future<void> _delete(SyncTable table, Map<String, Object?> key) =>
      _db.customStatement(
        'DELETE FROM ${q(table.name)} WHERE ${_where(table.keyColumns)}',
        [for (final c in table.keyColumns) key[c]],
      );

  /// Inserts or updates in place (never REPLACE, which would delete the
  /// row first and cascade to everything it owns).
  Future<void> _upsert(SyncTable table, Map<String, Object?> data) async {
    final known = await _columnsOf(table.name);
    final columns = [
      for (final c in data.keys)
        if (known.contains(c)) c,
    ];
    final others = [
      for (final c in columns)
        if (!table.keyColumns.contains(c)) c,
    ];
    final onConflict = others.isEmpty
        ? 'DO NOTHING'
        : 'DO UPDATE SET '
              '${others.map((c) => '${q(c)} = excluded.${q(c)}').join(', ')}';
    await _db.customStatement(
      'INSERT INTO ${q(table.name)} (${columns.map(q).join(', ')}) '
      'VALUES (${List.filled(columns.length, '?').join(', ')}) '
      'ON CONFLICT (${table.keyColumns.map(q).join(', ')}) $onConflict',
      [for (final c in columns) data[c]],
    );
  }

  Future<Set<String>> _columnsOf(String table) async {
    final cached = _columns[table];
    if (cached != null) return cached;
    final rows = await _db.customSelect('PRAGMA table_info(${q(table)})').get();
    return _columns[table] = {for (final r in rows) r.read<String>('name')};
  }

  static String _where(Iterable<String> columns) =>
      columns.map((c) => '${q(c)} = ?').join(' AND ');

  static List<Variable> _vars(Iterable<Object?> values) => [
    for (final v in values) Variable<Object>(v),
  ];
}
