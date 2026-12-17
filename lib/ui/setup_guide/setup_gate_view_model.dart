import 'dart:async';

import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/ui/core/view_model.dart';

enum SetupGateState { loading, guide, app }

/// Decides whether a teacher still needs the setup guide: they have no
/// class or test, and haven't finished or skipped the guide before.
///
/// Right after sign-in on a new device, the teacher's classes are still
/// coming down from the cloud, so an empty device doesn't yet mean a new
/// teacher. The guide waits for [downloaded] (at most [waitLimit], for
/// when there is no connection) before it is offered.
class SetupGateViewModel extends ViewModel {
  SetupGateViewModel(
    ClassRepository classes,
    ExamRepository exams,
    this._workspace, {
    Future<void>? downloaded,
    this.waitLimit = const Duration(seconds: 10),
  }) {
    listen(classes.watchOverviews(), (list) {
      _hasClasses = list.isNotEmpty;
      _decide();
    });
    listen(exams.watchAllOverviews(), (list) {
      _hasTests = list.isNotEmpty;
      _decide();
    });
    listen(_workspace.watchGuideDone(), (done) {
      _isDone = done;
      _decide();
    });
    if (downloaded == null) {
      _isDownloaded = true;
    } else {
      unawaited(_waitFor(downloaded));
    }
  }

  final WorkspaceRepository _workspace;

  /// The longest the teacher waits for their data before the guide is
  /// offered anyway; it still gives way if their classes arrive later.
  final Duration waitLimit;

  SetupGateState _state = SetupGateState.loading;
  bool? _hasClasses;
  bool? _hasTests;
  bool? _isDone;
  bool _isDownloaded = false;
  bool _isStarted = false;
  bool _madeClass = false;

  SetupGateState get state => _state;

  /// Whether the teacher made a class in the guide.
  bool get madeClass => _madeClass;

  /// The teacher is following the guide: from now on only they end it.
  void start() => _isStarted = true;

  /// The guide was finished, or left early. [classId] is the class made.
  Future<void> finish(String? classId) async {
    _madeClass = classId != null;
    _set(SetupGateState.app);
    // If this fails, the worst case is being offered the guide once more.
    await runCommand(_workspace.setGuideDone);
  }

  Future<void> _waitFor(Future<void> downloaded) async {
    try {
      await downloaded.timeout(waitLimit);
    } on TimeoutException {
      // Offline or slow: go on with what this device has.
    }
    _isDownloaded = true;
    _decide();
  }

  /// Anything already saved opens the app at once. Otherwise the guide
  /// waits for the download, and until it is started it can still give
  /// way to classes that arrive late.
  void _decide() {
    final hasClasses = _hasClasses;
    final hasTests = _hasTests;
    final isDone = _isDone;
    if (hasClasses == null || hasTests == null || isDone == null) return;
    if (_isStarted || _state == SetupGateState.app) return;
    if (hasClasses || hasTests || isDone) return _set(SetupGateState.app);
    if (_isDownloaded) _set(SetupGateState.guide);
  }

  void _set(SetupGateState value) {
    if (_state == value) return;
    _state = value;
    notifyListeners();
  }

  /// The app itself explains unreadable data.
  @override
  void onStreamError(Object error) => _set(SetupGateState.app);
}
