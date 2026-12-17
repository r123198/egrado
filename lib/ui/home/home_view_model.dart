import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/domain/overviews.dart';
import 'package:egrado/domain/plan.dart';
import 'package:egrado/grading/scheme_presets.dart';
import 'package:egrado/ui/core/view_model.dart';

class HomeViewModel extends ViewModel {
  HomeViewModel(this._classes) {
    listen(_classes.watchOverviews(), (list) {
      _overviews = list;
      notifyListeners();
    });
  }

  final ClassRepository _classes;

  List<ClassOverview>? _overviews;

  bool get isLoading => _overviews == null;
  List<ClassOverview> get classes => _overviews ?? const [];

  /// False once a free account has [kFreeClassLimit] classes, and always
  /// for a free account in the browser.
  bool canAddClass(PlanState plan) => plan.canAddClass(classes.length);

  /// Adds a class. Returns its id, or null if it wasn't saved, including
  /// when the free plan's limit is reached (check [canAddClass] first).
  Future<String?> addClass(
    ClassIdentity identity, {
    required PlanState plan,
  }) async {
    if (!canAddClass(plan)) return null;
    String? id;
    final ok = await runCommand(() async {
      id = await _classes.createClass(identity, customScheme: defaultScheme);
    });
    return ok ? id : null;
  }
}
