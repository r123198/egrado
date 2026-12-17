import 'dart:async';

import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/domain/access_control.dart';
import 'package:egrado/domain/overviews.dart';
import 'package:egrado/domain/plan.dart';
import 'package:egrado/services/error_reporter.dart';
import 'package:flutter/foundation.dart';

/// The signed-in teacher's plan, kept current for every screen: Pro or
/// free, which classes can be changed, and whether classes can be added.
/// Screens read it with `context.watch<PlanAccess>()`.
class PlanAccess extends ChangeNotifier {
  PlanAccess({
    required ClassRepository classes,
    required WorkspaceRepository workspace,
    this.onWeb = false,
    DateTime Function()? clock,
  }) : _workspace = workspace,
       _now = clock ?? DateTime.now {
    _subscriptions
      ..add(
        classes.watchOverviews().listen((list) {
          _classes = list;
          _changed();
        }, onError: _reportError),
      )
      ..add(
        workspace.watchKeptClasses().listen((ids) {
          _kept = ids;
          _changed();
        }, onError: _reportError),
      );
  }

  /// In the browser, where the teacher app is part of Pro.
  final bool onWeb;

  final WorkspaceRepository _workspace;
  final DateTime Function() _now;
  final _subscriptions = <StreamSubscription<Object?>>[];

  ProGrant? _pro;
  Timer? _proEnds;
  List<ClassOverview> _classes = const [];
  Set<String> _kept = const {};
  Set<String> _editable = const {};
  bool _isDisposed = false;

  /// Follows the account's Pro, including the moment it runs out.
  void setProfile(AccountProfile? profile) {
    final pro = profile?.pro;
    if (pro == _pro) return;
    _pro = pro;
    _proEnds?.cancel();
    final left = pro?.until.difference(_now());
    if (left != null && !left.isNegative) {
      // Timers can't wait longer than this; a session is never that long.
      const longest = Duration(days: 24);
      if (left < longest) _proEnds = Timer(left, _changed);
    }
    _changed();
  }

  bool get hasPro => _pro?.isActiveAt(_now()) ?? false;

  /// The account's Pro, possibly ended; null when it never had any.
  ProGrant? get pro => _pro;

  PlanState get state =>
      PlanState(hasPro: hasPro, onWeb: onWeb, keptClassIds: _kept);

  List<ClassOverview> get classes => _classes;

  /// Whether [classId] can be changed: tests made, papers scanned, scores
  /// typed, students edited.
  bool canEdit(String classId) => _editable.contains(classId);

  /// Whether one more class may be added.
  bool get canAddClass => state.canAddClass(_classes.length);

  /// A free teacher has more classes than the plan allows and hasn't
  /// chosen all the ones to keep editing.
  bool get mustChoose => state.mustChoose(_ids);

  /// Some classes are view-only.
  bool get hasViewOnly => _editable.length < _classes.length;

  /// The classes chosen to keep editing, among those that still exist.
  Set<String> get kept => _kept.intersection(_ids.toSet());

  List<String> get _ids => [for (final c in _classes) c.id];

  /// Saves the classes to keep editing; at most [kFreeClassLimit]. Returns
  /// false if it couldn't be saved.
  Future<bool> keep(Set<String> classIds) async {
    if (classIds.length > kFreeClassLimit) return false;
    try {
      await _workspace.setKeptClasses(classIds);
      return true;
    } on Exception catch (e, s) {
      ErrorReporter.report(e, s, reason: 'Kept classes not saved');
      return false;
    }
  }

  void _changed() {
    if (_isDisposed) return;
    _editable = state.editable(_ids);
    notifyListeners();
  }

  void _reportError(Object error, StackTrace stack) {
    debugPrint('$runtimeType: $error');
  }

  @override
  void dispose() {
    _isDisposed = true;
    _proEnds?.cancel();
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
    super.dispose();
  }
}
