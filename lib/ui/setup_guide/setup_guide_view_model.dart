import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/domain/plan.dart';
import 'package:egrado/grading/scheme_presets.dart';
import 'package:egrado/ui/core/view_model.dart';

/// The guide's screens, in order. Each asks for one thing only.
enum SetupStep {
  welcome,
  subject,
  section,
  students,
  grading,
  done;

  /// The steps that ask for something, which are the ones counted.
  static const numbered = [subject, section, students, grading];

  /// 1-based place among [numbered], or null for welcome and done.
  int? get number => switch (numbered.indexOf(this)) {
    -1 => null,
    final i => i + 1,
  };
}

/// Walks a new teacher through making their first class.
class SetupGuideViewModel extends ViewModel {
  SetupGuideViewModel(this._classes, {this._plan = const PlanState.free()}) {
    listen(_classes.watchOverviews(), (list) {
      _classCount = list.length;
      notifyListeners();
    });
  }

  final ClassRepository _classes;
  final PlanState _plan;

  /// Null until the classes have been counted.
  int? _classCount;

  SetupStep _step = SetupStep.welcome;
  String _subject = '';
  String _section = '';
  String? _classId;
  bool _isSaving = false;

  SetupStep get step => _step;
  String get subject => _subject;
  String get section => _section;

  /// The class being set up; null until its section is saved.
  String? get classId => _classId;

  ClassIdentity get _identity =>
      ClassIdentity(subject: _subject, section: _section).trimmed();

  String get className => _identity.name;

  /// A free account already has [kFreeClassLimit] classes, so this guide
  /// can't make another. False once the guide's own class is saved.
  bool get atClassLimit =>
      _classId == null && !_plan.canAddClass(_classCount ?? 0);

  /// Whether the box on the current step has been filled in.
  bool get canContinue => switch (_step) {
    SetupStep.subject => _subject.trim().isNotEmpty,
    SetupStep.section => _section.trim().isNotEmpty && !_isSaving,
    _ => true,
  };

  void setSubject(String value) {
    _subject = value;
    notifyListeners();
  }

  void setSection(String value) {
    _section = value;
    notifyListeners();
  }

  /// Goes to the next step, saving the class after the section. Returns
  /// false only if it could not be saved; [atClassLimit] then says whether
  /// the free plan was the reason.
  Future<bool> next() async {
    if (!canContinue) return true;
    if (_step == SetupStep.section && !await _saveClass()) return false;
    _move(1);
    return true;
  }

  void back() => _move(-1);

  void _move(int by) {
    final index = _step.index + by;
    if (index < 0 || index >= SetupStep.values.length) return;
    _step = SetupStep.values[index];
    notifyListeners();
  }

  /// Makes the class, or renames it when the teacher came back to change
  /// what they typed.
  Future<bool> _saveClass() async {
    // Shown on the welcome screen; checked again here in case the classes
    // hadn't been counted yet.
    if (_classId == null) {
      _classCount ??= (await _classes.watchOverviews().first).length;
      if (atClassLimit) {
        notifyListeners();
        return false;
      }
    }
    _isSaving = true;
    notifyListeners();
    final saved = await runCommand(() async {
      final id = _classId;
      if (id != null) return _classes.updateIdentity(id, _identity);
      _classId = await _classes.createClass(
        _identity,
        customScheme: defaultScheme,
      );
    });
    _isSaving = false;
    notifyListeners();
    return saved;
  }
}
