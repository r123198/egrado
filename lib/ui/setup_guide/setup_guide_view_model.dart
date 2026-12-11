import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/domain/class_identity.dart';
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
  SetupGuideViewModel(this._classes);

  final ClassRepository _classes;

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
  /// false only if it could not be saved.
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
