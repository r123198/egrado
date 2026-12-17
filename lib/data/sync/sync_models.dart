import 'package:meta/meta.dart';

/// One row to upload: as it is now on this device, or [data] null when it
/// was deleted here.
@immutable
class RowChange {
  const RowChange({required this.table, required this.key, this.data});

  /// The SQL table name, e.g. `task_scores`.
  final String table;

  /// The row's primary key, column → value.
  final Map<String, Object?> key;

  /// Every column of the row; null for a deletion.
  final Map<String, Object?>? data;

  bool get isDeleted => data == null;

  /// The cloud document id: the key values, joined and made path-safe.
  String get docId => syncDocId(key.values);
}

/// One row as the cloud has it, written by this or another device.
@immutable
class RemoteRow {
  const RemoteRow({
    required this.table,
    required this.key,
    required this.data,
    required this.updatedAt,
  });

  final String table;
  final Map<String, Object?> key;

  /// Null when the row was deleted.
  final Map<String, Object?>? data;

  /// When the cloud accepted it; downloads carry on from here.
  final DateTime updatedAt;
}

/// The cloud refused or failed an upload or download.
class SyncFailure implements Exception {
  const SyncFailure(this.message);

  final String message;

  @override
  String toString() => 'SyncFailure: $message';
}

/// Where the teacher's rows are kept online.
abstract interface class SyncRemote {
  /// Saves [changes] online. Completes once the cloud has them; while
  /// offline it simply waits. Throws [SyncFailure] when refused.
  Future<void> write(List<RowChange> changes);

  /// Rows of [table] changed online after [since] (all of them when null),
  /// then every later change as it happens.
  Stream<RemoteBatch> watch(String table, {DateTime? since});
}

/// One delivery of [SyncRemote.watch].
@immutable
class RemoteBatch {
  const RemoteBatch(this.rows, {this.isCurrent = true});

  final List<RemoteRow> rows;

  /// Whether the cloud itself answered, not only the device's offline
  /// copy: once a batch is current, everything that was online has come.
  final bool isCurrent;
}

/// How far the upload has got, for the cloud badge on screen.
@immutable
sealed class SyncStatus {
  const SyncStatus();

  /// Everything done here is saved online.
  const factory SyncStatus.upToDate() = SyncUpToDate;

  /// [count] changes are on their way up.
  const factory SyncStatus.uploading(int count) = SyncUploading;

  /// No connection: [count] changes are kept on this device until there
  /// is one.
  const factory SyncStatus.waiting(int count) = SyncWaiting;
}

final class SyncUpToDate extends SyncStatus {
  const SyncUpToDate();

  @override
  bool operator ==(Object other) => other is SyncUpToDate;

  @override
  int get hashCode => 0;
}

final class SyncUploading extends SyncStatus {
  const SyncUploading(this.count);

  final int count;

  @override
  bool operator ==(Object other) =>
      other is SyncUploading && other.count == count;

  @override
  int get hashCode => Object.hash('uploading', count);
}

final class SyncWaiting extends SyncStatus {
  const SyncWaiting(this.count);

  final int count;

  @override
  bool operator ==(Object other) =>
      other is SyncWaiting && other.count == count;

  @override
  int get hashCode => Object.hash('waiting', count);
}

/// The cloud refused the upload; the work is still safe on this device.
final class SyncFailed extends SyncStatus {
  const SyncFailed(this.count, this.reason);

  final int count;
  final String reason;

  @override
  bool operator ==(Object other) =>
      other is SyncFailed && other.count == count && other.reason == reason;

  @override
  int get hashCode => Object.hash('failed', count, reason);
}

/// The document id for a row with these key values.
String syncDocId(Iterable<Object?> keyValues) =>
    Uri.encodeComponent(keyValues.map((v) => '$v').join('|'));
