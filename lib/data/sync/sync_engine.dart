import 'dart:async';

import 'package:egrado/data/sync/sync_models.dart';
import 'package:egrado/data/sync/sync_store.dart';
import 'package:egrado/data/sync/sync_tables.dart';
import 'package:flutter/foundation.dart';

/// Keeps the device and the cloud in step. The device copy is the one the
/// teacher works on, so scanning, scoring and attendance never wait for a
/// connection: each change is queued here and uploaded when possible, and
/// changes made on other devices (or the web) are downloaded as they come.
class SyncEngine {
  SyncEngine({
    required this._store,
    required this._remote,
    required this._localChanges,
    this.debounce = const Duration(seconds: 2),
    this.waitAfter = const Duration(seconds: 8),
    this.retryAfter = const Duration(seconds: 30),
  });

  final SyncStore _store;
  final SyncRemote _remote;
  final Stream<void> _localChanges;

  /// Quiet time after a change before uploading, so a burst of typing
  /// goes up together.
  final Duration debounce;

  /// An upload still unanswered after this long means no connection.
  final Duration waitAfter;

  /// How often to try again after a refusal, and to check for leftovers.
  final Duration retryAfter;

  final status = ValueNotifier<SyncStatus>(const SyncStatus.upToDate());

  final _subscriptions = <StreamSubscription<Object?>>[];
  Timer? _debounceTimer;
  Timer? _retryTimer;
  Future<void>? _push;
  bool _pushAgain = false;
  bool _disposed = false;
  Future<void> _applying = Future.value();
  List<RemoteRow> _parked = const [];
  final _caughtUp = {for (final t in syncTables) t.name: Completer<void>()};

  /// Completes once what was online for each of [tables] is on this
  /// device, or the cloud could not be reached (or sync stopped): after
  /// it, an empty table really is empty, as far as can be known.
  Future<void> caughtUp(Iterable<String> tables) => Future.wait([
    for (final table in tables)
      if (_caughtUp[table] case final done?) done.future,
  ]);

  void _markCaughtUp(String table) {
    final done = _caughtUp[table];
    if (done != null && !done.isCompleted) done.complete();
  }

  /// Starts uploading queued work and listening for changes both ways.
  void start() {
    _subscriptions.add(
      _localChanges.listen((_) {
        _debounceTimer?.cancel();
        _debounceTimer = Timer(debounce, () => unawaited(pushNow()));
      }),
    );
    _retryTimer = Timer.periodic(retryAfter, (_) => unawaited(pushNow()));
    for (final table in syncTables) {
      unawaited(_download(table.name));
    }
    unawaited(pushNow());
  }

  /// Uploads everything queued. Completes when the queue is empty, or
  /// the cloud refused (the work stays queued for the next try).
  Future<void> pushNow() {
    final running = _push;
    if (running != null) {
      _pushAgain = true;
      return running;
    }
    return _push = _pushAll().whenComplete(() {
      _push = null;
      if (_pushAgain && !_disposed) {
        _pushAgain = false;
        unawaited(pushNow());
      }
    });
  }

  Future<void> _pushAll() async {
    while (!_disposed) {
      final batch = await _store.nextBatch();
      if (batch.isEmpty) {
        _set(const SyncStatus.upToDate());
        return;
      }
      final count = await _store.pendingCount();
      _set(SyncStatus.uploading(count));
      final offline = Timer(waitAfter, () => _set(SyncStatus.waiting(count)));
      try {
        await _remote.write(batch.changes);
      } on SyncFailure catch (e) {
        _set(SyncFailed(count, e.message));
        return;
      } finally {
        offline.cancel();
      }
      if (_disposed) return;
      await _store.markPushed(batch.lastId);
    }
  }

  Future<void> _download(String table) async {
    final since = await _store.cursor(table);
    if (_disposed) return;
    _subscriptions.add(
      _remote
          .watch(table, since: since)
          .listen(
            (batch) {
              _applying = _applying.then((_) => _apply(batch.rows));
              if (batch.isCurrent) {
                _applying.whenComplete(() => _markCaughtUp(table)).ignore();
              }
            },
            // Dropped (e.g. signed out elsewhere): listen again later, and
            // stop anyone waiting on what this device already has.
            onError: (Object _) {
              _markCaughtUp(table);
              Timer(retryAfter, () {
                if (!_disposed) unawaited(_download(table));
              });
            },
          ),
    );
  }

  Future<void> _apply(List<RemoteRow> rows) async {
    if (_disposed) return;
    final all = [..._parked, ...rows];
    final parked = await _store.applyRemote(all);
    _parked = parked;
    for (final table in {for (final r in all) r.table}) {
      final cursor = _cursorFor(
        [
          for (final r in all)
            if (r.table == table) r,
        ],
        [
          for (final r in parked)
            if (r.table == table) r,
        ],
      );
      if (cursor != null) await _store.saveCursor(table, cursor);
    }
  }

  /// The newest change applied, or just before the oldest one still
  /// waiting for its owner, so it is downloaded again after a restart.
  static DateTime? _cursorFor(List<RemoteRow> rows, List<RemoteRow> parked) {
    if (parked.isNotEmpty) {
      final oldest = parked
          .map((r) => r.updatedAt)
          .reduce((a, b) => a.isBefore(b) ? a : b);
      return oldest.subtract(const Duration(microseconds: 1));
    }
    if (rows.isEmpty) return null;
    return rows.map((r) => r.updatedAt).reduce((a, b) => a.isAfter(b) ? a : b);
  }

  void _set(SyncStatus value) {
    if (!_disposed) status.value = value;
  }

  /// Stops uploading and downloading for good, e.g. while the account
  /// is being deleted. [status] stays readable until [dispose].
  void stop() {
    if (_disposed) return;
    _disposed = true;
    _debounceTimer?.cancel();
    _retryTimer?.cancel();
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
    _caughtUp.keys.forEach(_markCaughtUp);
  }

  void dispose() {
    stop();
    status.dispose();
  }
}
