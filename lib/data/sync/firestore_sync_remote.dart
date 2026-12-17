import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egrado/data/sync/sync_models.dart';
import 'package:flutter/foundation.dart';

/// Field names of a synced row document; `firestore.rules` checks them.
abstract final class SyncFields {
  static const key = 'key';
  static const data = 'data';
  static const deleted = 'deleted';
  static const updatedAt = 'updatedAt';
}

/// The teacher's rows in Firestore, one collection per table under their
/// own account: `users/{uid}/{table}/{row}`. Deleted rows stay as
/// `deleted: true` markers so other devices learn of the deletion.
///
/// Firestore keeps writes made offline in its own queue and sends them
/// when the connection returns, so [write] simply waits while offline.
class FirestoreSyncRemote implements SyncRemote {
  FirestoreSyncRemote(this.uid, [FirebaseFirestore? firestore])
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final String uid;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, Object?>> _table(String table) =>
      _firestore.collection('users').doc(uid).collection(table);

  @override
  Future<void> write(List<RowChange> changes) async {
    final batch = _firestore.batch();
    for (final c in changes) {
      batch.set(_table(c.table).doc(c.docId), syncDocument(c));
    }
    try {
      await batch.commit();
    } on FirebaseException catch (e) {
      throw SyncFailure(e.code);
    }
  }

  /// Metadata changes are included so the first answer from the server
  /// is reported even when it brings nothing new; a document is only
  /// passed on again when its saved time changed.
  @override
  Stream<RemoteBatch> watch(String table, {DateTime? since}) {
    Query<Map<String, Object?>> query = _table(table)
        .orderBy(SyncFields.updatedAt);
    if (since != null) {
      query = query.where(
        SyncFields.updatedAt,
        isGreaterThan: Timestamp.fromDate(since),
      );
    }
    final seen = <String, DateTime>{};
    var wasCurrent = false;
    return query
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) {
          final rows = <RemoteRow>[];
          for (final change in snapshot.docChanges) {
            if (change.type == DocumentChangeType.removed ||
                change.doc.metadata.hasPendingWrites) {
              continue;
            }
            final row = remoteRowFrom(table, change.doc.data());
            if (row == null || seen[change.doc.id] == row.updatedAt) continue;
            seen[change.doc.id] = row.updatedAt;
            rows.add(row);
          }
          final isCurrent = !snapshot.metadata.isFromCache;
          final isNews = rows.isNotEmpty || (isCurrent && !wasCurrent);
          wasCurrent = wasCurrent || isCurrent;
          return isNews ? RemoteBatch(rows, isCurrent: isCurrent) : null;
        })
        .where((batch) => batch != null)
        .cast<RemoteBatch>();
  }
}

/// What is stored for [change].
@visibleForTesting
Map<String, Object?> syncDocument(RowChange change) => {
  SyncFields.key: change.key,
  SyncFields.data: change.data,
  SyncFields.deleted: change.isDeleted,
  SyncFields.updatedAt: FieldValue.serverTimestamp(),
};

/// Reads a row document; null while it isn't confirmed by the server yet
/// or doesn't look like one.
@visibleForTesting
RemoteRow? remoteRowFrom(String table, Map<String, Object?>? doc) {
  final key = doc?[SyncFields.key];
  final data = doc?[SyncFields.data];
  final updatedAt = doc?[SyncFields.updatedAt];
  if (key is! Map || updatedAt is! Timestamp) return null;
  final deleted = doc?[SyncFields.deleted] == true;
  return RemoteRow(
    table: table,
    key: Map<String, Object?>.from(key),
    data: deleted || data is! Map ? null : Map<String, Object?>.from(data),
    updatedAt: updatedAt.toDate().toUtc(),
  );
}
