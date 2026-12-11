import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egrado/data/links/results_link_repository.dart';
import 'package:egrado/domain/results_link.dart';
import 'package:flutter/foundation.dart';

/// Field names of a link document; `firestore.rules` checks them, and the
/// results page (`web/r/results.js`) reads them.
abstract final class LinkFields {
  static const teacher = 'teacher';
  static const classId = 'classId';
  static const className = 'className';
  static const scope = 'scope';
  static const title = 'title';
  static const showsAnswers = 'showsAnswers';
  static const updatedAt = 'updatedAt';
  static const expiresAt = 'expiresAt';

  /// On a student's results.
  static const report = 'report';
}

/// Links in Firestore: `shares/{link}`, with each student's results in
/// `shares/{link}/students/{resultsKey}`. Anyone may read one of those by
/// its exact key while the link works; only the teacher can list them.
class FirestoreResultsLinks implements ResultsLinkRepository {
  FirestoreResultsLinks(this.uid, [FirebaseFirestore? firestore])
    : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Under Firestore's limit of 500 writes at once.
  static const _batchSize = 400;
  static const _timeout = Duration(seconds: 20);

  final String uid;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, Object?>> get _links =>
      _firestore.collection('shares');

  CollectionReference<Map<String, Object?>> _students(String linkId) =>
      _links.doc(linkId).collection('students');

  @override
  Stream<List<ResultsLink>> watchLinks(String classId) => _links
      .where(LinkFields.teacher, isEqualTo: uid)
      .where(LinkFields.classId, isEqualTo: classId)
      .snapshots()
      .map(
        (snapshot) =>
            [for (final doc in snapshot.docs) ?linkFrom(doc.id, doc.data())]
              ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)),
      );

  @override
  Future<List<ResultsLink>> fetchLinks(String classId) => _online(() async {
    final found = await _links
        .where(LinkFields.teacher, isEqualTo: uid)
        .where(LinkFields.classId, isEqualTo: classId)
        .get(const GetOptions(source: Source.server));
    return [for (final doc in found.docs) ?linkFrom(doc.id, doc.data())];
  });

  @override
  Future<void> moveReports(String linkId, Map<String, String?> moves) =>
      _online(() async {
        final found = await _students(linkId)
            .get(const GetOptions(source: Source.server));
        final kept = moves.values.toSet();
        await _inBatches([
          for (final doc in found.docs)
            if (moves.containsKey(doc.id)) ...[
              if (moves[doc.id] case final key?)
                (batch) => batch.set(_students(linkId).doc(key), doc.data()),
              if (!kept.contains(doc.id))
                (batch) => batch.delete(doc.reference),
            ],
        ]);
      });

  @override
  Future<void> publish(ResultsLink link, Map<String, String> reports) =>
      _online(() async {
        final exists = (await _ownLinkIds()).contains(link.id);
        final old = exists ? await _studentKeys(link.id) : const <String>[];
        // The link first: results can only be put under an existing one.
        await _links.doc(link.id).set(linkDocument(uid, link));
        await _inBatches([
          for (final MapEntry(key: key, value: report) in reports.entries)
            (batch) => batch.set(_students(link.id).doc(key), {
              LinkFields.report: report,
            }),
          for (final key in old)
            if (!reports.containsKey(key))
              (batch) => batch.delete(_students(link.id).doc(key)),
        ]);
      });

  @override
  Future<void> stop(String linkId) => _online(() async {
    if (!(await _ownLinkIds()).contains(linkId)) return;
    final keys = await _studentKeys(linkId);
    await _inBatches([
      for (final key in keys)
        (batch) => batch.delete(_students(linkId).doc(key)),
    ]);
    await _links.doc(linkId).delete();
  });

  @override
  Future<void> stopAll() async {
    for (final linkId in await _online(_ownLinkIds)) {
      await stop(linkId);
    }
  }

  /// Asked of the server, so being offline fails here at once instead of
  /// leaving a half-sent link waiting in the queue.
  Future<Set<String>> _ownLinkIds() async {
    final found = await _links
        .where(LinkFields.teacher, isEqualTo: uid)
        .get(const GetOptions(source: Source.server));
    return {for (final doc in found.docs) doc.id};
  }

  Future<List<String>> _studentKeys(String linkId) async {
    final found = await _students(linkId)
        .get(const GetOptions(source: Source.server));
    return [for (final doc in found.docs) doc.id];
  }

  Future<void> _inBatches(List<void Function(WriteBatch)> writes) async {
    for (var i = 0; i < writes.length; i += _batchSize) {
      final batch = _firestore.batch();
      for (final write in writes.skip(i).take(_batchSize)) {
        write(batch);
      }
      await batch.commit();
    }
  }

  static Future<T> _online<T>(Future<T> Function() work) async {
    try {
      return await work().timeout(_timeout);
    } on FirebaseException catch (e) {
      throw ResultsLinkException(e.code);
    } on TimeoutException {
      throw const ResultsLinkException('no connection');
    }
  }
}

/// What is stored for [link].
@visibleForTesting
Map<String, Object?> linkDocument(String uid, ResultsLink link) => {
  LinkFields.teacher: uid,
  LinkFields.classId: link.classId,
  LinkFields.className: link.className,
  LinkFields.scope: link.scope.key,
  LinkFields.title: link.title,
  LinkFields.showsAnswers: link.showsAnswers,
  LinkFields.updatedAt: FieldValue.serverTimestamp(),
  LinkFields.expiresAt: Timestamp.fromDate(link.expiresAt),
};

/// Reads a link document; null when it doesn't look like one.
@visibleForTesting
ResultsLink? linkFrom(String id, Map<String, Object?> doc) {
  final classId = doc[LinkFields.classId];
  final className = doc[LinkFields.className];
  final scope = LinkScope.parse(doc[LinkFields.scope]);
  final title = doc[LinkFields.title];
  final expiresAt = doc[LinkFields.expiresAt];
  final updatedAt = doc[LinkFields.updatedAt];
  if (classId is! String || className is! String || title is! String) {
    return null;
  }
  if (scope == null || expiresAt is! Timestamp) return null;
  return ResultsLink(
    id: id,
    classId: classId,
    className: className,
    scope: scope,
    title: title,
    showsAnswers: doc[LinkFields.showsAnswers] == true,
    // Not confirmed by the server yet: just now.
    updatedAt: updatedAt is Timestamp ? updatedAt.toDate() : DateTime.now(),
    expiresAt: expiresAt.toDate(),
  );
}
