import 'dart:async';
import 'dart:typed_data';

import 'package:egrado/data/links/results_link_repository.dart';
import 'package:egrado/domain/results_link.dart';
import 'package:egrado/services/link_share_service.dart';
import 'package:flutter/painting.dart';

/// Keeps links in memory, like Firestore would.
class FakeResultsLinks implements ResultsLinkRepository {
  final links = <String, ResultsLink>{};
  final reports = <String, Map<String, String>>{};
  bool offline = false;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<List<ResultsLink>> watchLinks(String classId) async* {
    List<ResultsLink> now() => [
      for (final l in links.values)
        if (l.classId == classId) l,
    ];
    yield now();
    yield* _changes.stream.map((_) => now());
  }

  @override
  Future<List<ResultsLink>> fetchLinks(String classId) async {
    if (offline) throw const ResultsLinkException('unavailable');
    return [
      for (final l in links.values)
        if (l.classId == classId) l,
    ];
  }

  @override
  Future<void> moveReports(String linkId, Map<String, String?> moves) async {
    if (offline) throw const ResultsLinkException('unavailable');
    reports[linkId] = {
      for (final MapEntry(:key, :value)
          in (reports[linkId] ?? const <String, String>{}).entries)
        if (moves.containsKey(key)) ?moves[key]: value else key: value,
    };
  }

  @override
  Future<void> publish(ResultsLink link, Map<String, String> reports) async {
    if (offline) throw const ResultsLinkException('unavailable');
    links[link.id] = link;
    this.reports[link.id] = reports;
    _changes.add(null);
  }

  @override
  Future<void> stop(String linkId) async {
    if (offline) throw const ResultsLinkException('unavailable');
    links.remove(linkId);
    reports.remove(linkId);
    _changes.add(null);
  }

  @override
  Future<void> stopAll() async {
    if (offline) throw const ResultsLinkException('unavailable');
    links.clear();
    reports.clear();
    _changes.add(null);
  }
}

class FakeLinkShare implements LinkShareService {
  String? copied;
  String? shared;
  Uint8List? picture;
  List<String>? bcc;
  bool hasEmailApp = true;

  @override
  Future<void> copy(String text) async => copied = text;

  @override
  Future<void> share(String text, {Rect? origin}) async => shared = text;

  @override
  Future<void> sharePicture(
    Uint8List png, {
    required String name,
    Rect? origin,
  }) async => picture = png;

  @override
  Future<bool> email({
    required List<String> bcc,
    required String subject,
    required String body,
  }) async {
    this.bcc = bcc;
    return hasEmailApp;
  }
}
