import 'dart:async';

import 'package:egrado/data/sync/sync_models.dart';

/// Stands in for Firestore: records uploads, can fail or hang (offline),
/// and lets a test send rows "from another device".
class FakeRemote implements SyncRemote {
  final writes = <List<RowChange>>[];
  final since = <String, DateTime?>{};
  final _streams = <String, StreamController<List<RemoteRow>>>{};
  Completer<void>? hold;
  bool fail = false;

  List<RowChange> get uploaded => [for (final w in writes) ...w];

  @override
  Future<void> write(List<RowChange> changes) async {
    if (fail) throw const SyncFailure('permission-denied');
    writes.add(changes);
    await hold?.future;
  }

  @override
  Stream<List<RemoteRow>> watch(String table, {DateTime? since}) {
    this.since[table] = since;
    return (_streams[table] ??= StreamController.broadcast()).stream;
  }

  void send(String table, List<RemoteRow> rows) =>
      (_streams[table] ??= StreamController.broadcast()).add(rows);
}
