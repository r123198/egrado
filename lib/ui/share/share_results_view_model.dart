import 'package:egrado/data/links/results_publisher.dart';
import 'package:egrado/domain/class_results.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/results_link.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/domain/student_report.dart';
import 'package:egrado/services/link_share_service.dart';
import 'package:egrado/ui/core/view_model.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Something a teacher can share: "Prelim", "Quiz 1", "Whole semester".
typedef ShareChoice = ({LinkScope scope, String label});

/// Makes and manages a class's results links.
class ShareResultsViewModel extends ViewModel {
  ShareResultsViewModel({
    required this.classId,
    required this._publisher,
    required this._sharer,
    this._wanted,
    this.canPublish = true,
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now {
    listen(_publisher.classes.watchClass(classId), (_) => _read());
    listen(
      _publisher.links.watchLinks(classId).handleError((Object e) {
        debugPrint('$runtimeType links: $e');
        _linksFailed = true;
        notifyListeners();
      }),
      (list) {
        _links = list;
        _linksFailed = false;
        notifyListeners();
      },
    );
  }

  final String classId;

  /// Making and updating links is part of Pro. Without it, links already
  /// made can still be given out and stopped.
  final bool canPublish;

  final ResultsPublisher _publisher;
  final LinkShareService _sharer;
  final DateTime Function() _now;

  /// What the teacher picked; null until then.
  LinkScope? _wanted;
  ClassResults? _results;
  bool _isLoaded = false;
  List<ResultsLink> _links = const [];
  bool _linksFailed = false;
  bool _isBusy = false;

  bool get isLoading => !_isLoaded;

  /// Sending scores or stopping a link right now.
  bool get isBusy => _isBusy;

  /// The links already made can't be read (usually: no connection).
  bool get linksFailed => _linksFailed;

  /// Null after the class was deleted.
  SchoolClass? get schoolClass => _results?.schoolClass;

  /// Newest first, expired ones included.
  List<ResultsLink> get links => _links;

  List<Student> get students => schoolClass?.students ?? const [];

  int get withoutId =>
      students.where((s) => (s.studentId ?? '').isEmpty).length;

  List<String> get emails => [
    for (final s in students)
      if (s.email case final email? when email.isNotEmpty) email,
  ];

  Future<void> _read() async {
    await runCommand(() async {
      _results = await _publisher.read(classId);
      _isLoaded = true;
    });
    notifyListeners();
  }

  /// Everything that has scores to share.
  List<ShareChoice> get choices {
    final results = _results;
    if (results == null) return const [];
    final scheme = results.scheme;
    final terms = results.schoolClass.hasGradingSetup
        ? results.shownPeriods
        : 0;
    return [
      if (terms > 0)
        (scope: const SemesterScope(), label: 'Whole semester – all grades'),
      for (var p = 1; p <= terms; p++)
        (scope: TermScope(p), label: '${scheme.periodLabel(p)} – one term'),
      for (final e in results.scoredExams)
        (scope: TestScope(e.id), label: '${_title(e.id, e.title)} – one test'),
      for (final t in results.scoredTasks)
        (
          scope: TestScope(t.id),
          label: '${_title(t.id, t.title)} – one activity',
        ),
    ];
  }

  String _title(String id, String plain) => switch (_results) {
    final results? => StudentReports.testTitle(results, id) ?? plain,
    null => plain,
  };

  /// The picked scope, or the first one. Null when nothing is scored yet.
  LinkScope? get scope {
    final all = choices;
    for (final c in all) {
      if (c.scope == _wanted) return c.scope;
    }
    return all.firstOrNull?.scope;
  }

  /// The page was opened for one test that has no scores to share yet.
  bool get wantedHasNoScores {
    final wanted = _wanted;
    return wanted != null && choices.every((c) => c.scope != wanted);
  }

  void pick(LinkScope scope) {
    _wanted = scope;
    notifyListeners();
  }

  /// The link that already shares [scope], if any.
  ResultsLink? linkFor(LinkScope? scope) =>
      _links.where((l) => l.scope == scope).firstOrNull;

  ResultsLink? linkById(String id) =>
      _links.where((l) => l.id == id).firstOrNull;

  bool isExpired(ResultsLink link) => link.isExpired(_now());

  /// A scanned test has answers to show; nothing else does.
  /// True when the link shows a scanned test, so the correct answers
  /// could be shown with it.
  bool hasAnswers(ResultsLink link) {
    final exams = _results?.scoredExams ?? const <Exam>[];
    return switch (link.scope) {
      TestScope(:final id) => exams.any((e) => e.id == id),
      TermScope(:final period) => exams.any(
        (e) => e.gradeTag?.period == period,
      ),
      SemesterScope() => exams.any((e) => e.gradeTag != null),
    };
  }

  /// False when what the link showed is gone, such as a deleted test.
  bool canUpdate(ResultsLink link) => choices.any((c) => c.scope == link.scope);

  /// Makes the link for the picked scope, or null if it failed.
  Future<ResultsLink?> create() async {
    final picked = scope;
    if (picked == null) return null;
    return _publish(picked, linkFor(picked));
  }

  /// Sends the current scores to [link] and restarts its 3 months.
  Future<bool> update(ResultsLink link, {bool? showsAnswers}) async =>
      await _publish(link.scope, link, showsAnswers: showsAnswers) != null;

  Future<ResultsLink?> _publish(
    LinkScope scope,
    ResultsLink? existing, {
    bool? showsAnswers,
  }) async {
    if (!canPublish) return null;
    ResultsLink? made;
    await _whileBusy(() async {
      made = await _publisher.publish(
        classId: classId,
        scope: scope,
        now: _now(),
        existing: existing,
        showsAnswers: showsAnswers,
      );
    });
    return made;
  }

  Future<bool> stop(ResultsLink link) =>
      _whileBusy(() => _publisher.links.stop(link.id));

  Future<bool> _whileBusy(Future<void> Function() work) async {
    if (_isBusy) return false;
    _isBusy = true;
    notifyListeners();
    final ok = await runCommand(work);
    _isBusy = false;
    notifyListeners();
    return ok;
  }

  Future<void> copy(ResultsLink link) => _sharer.copy(link.url);

  Future<void> share(ResultsLink link, {Rect? origin}) =>
      _sharer.share(messageFor(link), origin: origin);

  /// Sends the QR code that [draw] makes. False when it couldn't.
  Future<bool> shareQr(
    ResultsLink link,
    Future<Uint8List?> Function() draw, {
    Rect? origin,
  }) => runCommand(() async {
    final png = await draw();
    if (png == null) throw const FormatException('no QR picture');
    final name = '${link.title} QR'.replaceAll(RegExp(r'[^\w \-]'), '');
    await _sharer.sharePicture(png, name: name.trim(), origin: origin);
  });

  Future<bool> email(ResultsLink link) => _sharer.email(
    bcc: emails,
    subject: '${link.title} results – ${link.className}',
    body: messageFor(link),
  );

  /// What students read. Codes are never in it: everyone gets this same
  /// message.
  static String messageFor(ResultsLink link) =>
      'Your ${link.title} results for ${link.className} are ready.\n\n'
      '${link.url}\n\n'
      'Open the link, then type your Student ID and the 6-character code '
      'your teacher gave you.';
}
