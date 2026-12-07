import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/domain/overviews.dart';
import 'package:egrado/domain/teaching_level.dart';
import 'package:egrado/grading/scheme_presets.dart';
import 'package:egrado/ui/core/view_model.dart';

class HomeViewModel extends ViewModel {
  HomeViewModel(this._classes, this._workspace) {
    listen(_classes.watchOverviews(), (list) {
      _overviews = list;
      notifyListeners();
    });
    listen(_workspace.watchLevel(), (level) {
      _level = level;
      _isLevelLoaded = true;
      notifyListeners();
    });
  }

  final ClassRepository _classes;
  final WorkspaceRepository _workspace;

  List<ClassOverview>? _overviews;
  TeachingLevel? _level;
  bool _isLevelLoaded = false;

  bool get isLoading => _overviews == null || !_isLevelLoaded;
  List<ClassOverview> get classes => _overviews ?? const [];

  /// True before the very first class: the teacher hasn't said whether
  /// they teach under DepEd or in college. Asked once, never again.
  bool get needsLevel => _level == null && classes.isEmpty;

  /// What new classes are set up for. A teacher who had classes before
  /// the question existed was on DepEd, the only kind there was.
  TeachingLevel get level => _level ?? TeachingLevel.depEd;

  /// Adds a class set up for [chosenLevel] (the answer just given, which
  /// is then remembered) or the workspace's level: college grading for a
  /// block, or the DepEd order and weights its grade level and subject
  /// call for. Returns the new class's id, or null if it wasn't saved.
  Future<String?> addClass(
    ClassIdentity identity, {
    TeachingLevel? chosenLevel,
  }) async {
    String? id;
    final ok = await runCommand(() async {
      if (chosenLevel != null) await _workspace.setLevel(chosenLevel);
      id = switch (identity.gradeLevel) {
        final grade? when (chosenLevel ?? level) == TeachingLevel.depEd =>
          await _createDepEd(identity, grade),
        _ => await _classes.createClass(identity, customScheme: collegeScheme),
      };
    });
    return ok ? id : null;
  }

  Future<String> _createDepEd(ClassIdentity identity, GradeLevel grade) {
    final start = depEdStartFor(grade, identity.subject);
    return _classes.createClass(
      identity,
      policyId: start.policyId,
      subjectGroupId: start.subjectGroupId,
    );
  }
}
