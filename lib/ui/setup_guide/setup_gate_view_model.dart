import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/ui/core/view_model.dart';

enum SetupGateState { loading, guide, app }

/// Decides whether a teacher still needs the setup guide: they have no
/// class, and haven't finished or skipped the guide before.
class SetupGateViewModel extends ViewModel {
  SetupGateViewModel(ClassRepository classes, this._workspace) {
    listen(classes.watchOverviews(), (list) {
      _hasClasses = list.isNotEmpty;
      _decide();
    });
    listen(_workspace.watchGuideDone(), (done) {
      _isDone = done;
      _decide();
    });
  }

  final WorkspaceRepository _workspace;

  SetupGateState _state = SetupGateState.loading;
  bool? _hasClasses;
  bool? _isDone;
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

  /// Until the guide is started it can still give way: a returning
  /// teacher's classes may arrive from the cloud a moment after sign-in.
  void _decide() {
    final hasClasses = _hasClasses;
    final isDone = _isDone;
    if (hasClasses == null || isDone == null) return;
    if (_isStarted || _state == SetupGateState.app) return;
    _set(hasClasses || isDone ? SetupGateState.app : SetupGateState.guide);
  }

  void _set(SetupGateState value) {
    _state = value;
    notifyListeners();
  }

  /// The app itself explains unreadable data.
  @override
  void onStreamError(Object error) => _set(SetupGateState.app);
}
