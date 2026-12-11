import 'package:egrado/domain/results_link.dart';

/// A results link could not be made, updated or stopped, usually because
/// there is no connection.
class ResultsLinkException implements Exception {
  const ResultsLinkException(this.reason);

  final String reason;

  @override
  String toString() => 'ResultsLinkException: $reason';
}

/// The teacher's results links, kept online where students can open them.
abstract interface class ResultsLinkRepository {
  /// A class's links, newest first; updates live.
  Stream<List<ResultsLink>> watchLinks(String classId);

  /// The same links, asked of the server. Throws [ResultsLinkException].
  Future<List<ResultsLink>> fetchLinks(String classId);

  /// Moves students' results under a link from old [resultsKey]s to new
  /// ones; a null new key removes them. Throws [ResultsLinkException].
  Future<void> moveReports(String linkId, Map<String, String?> moves);

  /// Saves [link] with [reports]: each student's results as JSON, by
  /// [resultsKey]. Results from an earlier publish that aren't in
  /// [reports] are removed. Throws [ResultsLinkException].
  Future<void> publish(ResultsLink link, Map<String, String> reports);

  /// Removes the link and every result under it, for good. Throws
  /// [ResultsLinkException].
  Future<void> stop(String linkId);

  /// Stops every link this teacher made, in every class. For account
  /// deletion. Throws [ResultsLinkException].
  Future<void> stopAll();
}

/// For a session that keeps nothing online: there are no links.
class NoResultsLinks implements ResultsLinkRepository {
  const NoResultsLinks();

  @override
  Stream<List<ResultsLink>> watchLinks(String classId) =>
      Stream.value(const []);

  @override
  Future<List<ResultsLink>> fetchLinks(String classId) async => const [];

  @override
  Future<void> moveReports(String linkId, Map<String, String?> moves) =>
      Future.error(const ResultsLinkException('not online'));

  @override
  Future<void> publish(ResultsLink link, Map<String, String> reports) =>
      Future.error(const ResultsLinkException('not online'));

  @override
  Future<void> stop(String linkId) =>
      Future.error(const ResultsLinkException('not online'));

  /// Nothing was ever put online.
  @override
  Future<void> stopAll() async {}
}
