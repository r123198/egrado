import 'package:egrado/data/auth/auth_repository.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/domain/app_user.dart';
import 'package:egrado/domain/teaching_level.dart';
import 'package:egrado/ui/core/view_model.dart';

class AccountViewModel extends ViewModel {
  AccountViewModel(
    this._auth, {
    WorkspaceRepository? workspace,
    ClassRepository? classes,
    Future<String> Function()? loadVersion,
  }) : _workspace = workspace {
    if (classes != null) {
      listen(classes.watchOverviews(), (list) {
        _classCount = list.length;
        _studentCount = list.fold(0, (sum, c) => sum + c.studentCount);
        _testCount = list.fold(0, (sum, c) => sum + c.testCount);
        notifyListeners();
      });
    }
    listen(_auth.watchUser(), (user) {
      _user = user;
      notifyListeners();
    });
    if (workspace != null) {
      listen(workspace.watchLevel(), (level) {
        _level = level;
        notifyListeners();
      });
    }
    if (loadVersion != null) _loadVersion(loadVersion);
  }

  final AuthRepository _auth;
  final WorkspaceRepository? _workspace;
  TeachingLevel? _level;
  int _classCount = 0;
  int _studentCount = 0;
  int _testCount = 0;

  /// DepEd or college. A teacher who had classes before the question
  /// existed was on DepEd, the only kind there was. Null when nothing is
  /// set up yet.
  TeachingLevel? get level =>
      _level ?? (_classCount > 0 ? TeachingLevel.depEd : null);

  /// True when switching would delete something.
  bool get hasData => _classCount > 0;

  /// What a switch deletes, in words: "3 classes, 120 students and 14
  /// tests".
  String get dataSummary {
    String count(int n, String one, String many) => '$n ${n == 1 ? one : many}';
    final parts = [
      count(_classCount, 'class', 'classes'),
      if (_studentCount > 0) count(_studentCount, 'student', 'students'),
      if (_testCount > 0) count(_testCount, 'test', 'tests'),
    ];
    return parts.length == 1
        ? parts.single
        : '${parts.take(parts.length - 1).join(', ')} and ${parts.last}';
  }

  /// Makes [newLevel] the workspace. With classes already here this
  /// starts over and deletes them all; the View confirms first. Choosing
  /// the current level changes nothing.
  Future<bool> switchTo(TeachingLevel newLevel) async {
    final workspace = _workspace;
    if (workspace == null) return false;
    if (newLevel == level) {
      // Saves an answer that was only implied (older DepEd workspaces).
      return _level == newLevel ||
          await runCommand(() => workspace.setLevel(newLevel));
    }
    return runCommand(
      () =>
          hasData ? workspace.resetTo(newLevel) : workspace.setLevel(newLevel),
    );
  }

  AppUser? _user;
  String? _version;

  AppUser? get user => _user ?? _auth.currentUser;
  String? get version => _version;

  /// Initials for the profile circle.
  String get initials {
    final name = user?.displayName?.trim() ?? '';
    final parts = name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p[0].toUpperCase()).join();
    if (letters.isNotEmpty) return letters;
    return (user?.email ?? '?').substring(0, 1).toUpperCase();
  }

  /// The app then returns to the sign-in screen by itself.
  Future<bool> signOut() => runCommand(_auth.signOut);

  Future<void> _loadVersion(Future<String> Function() load) async {
    try {
      _version = await load();
      notifyListeners();
    } on Exception {
      // The version line is optional.
    }
  }
}
