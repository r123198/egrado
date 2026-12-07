import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/domain/overviews.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/ui/core/view_model.dart';

class ClassViewModel extends ViewModel {
  ClassViewModel(this.classId, this._classes, ExamRepository exams) {
    listen(_classes.watchClass(classId), (c) {
      _schoolClass = c;
      _isClassLoaded = true;
      notifyListeners();
    });
    listen(exams.watchOverviews(classId), (list) {
      _exams = list;
      notifyListeners();
    });
  }

  final String classId;
  final ClassRepository _classes;

  SchoolClass? _schoolClass;
  bool _isClassLoaded = false;
  List<ExamOverview>? _exams;

  bool get isLoading => !_isClassLoaded || _exams == null;

  /// Null after the class was deleted.
  SchoolClass? get schoolClass => _schoolClass;
  List<ExamOverview> get exams => _exams ?? const [];
  int get studentCount => _schoolClass?.students.length ?? 0;

  /// Saves the new subject, section or block. When a DepEd class's grade
  /// level or subject changes and the teacher hasn't picked its grading
  /// by hand, the grading follows (a class moved to Grade 12 gets the
  /// Grade 12 rules).
  Future<bool> updateIdentity(ClassIdentity identity) {
    final before = _schoolClass;
    return runCommand(() async {
      await _classes.updateIdentity(classId, identity);
      final grade = identity.gradeLevel;
      if (grade == null || before == null) return;
      if (!before.hasStartingDepEdGrading) return;
      final start = depEdStartFor(grade, identity.subject);
      await _classes.setGrading(
        classId,
        policyId: start.policyId,
        subjectGroupId: start.subjectGroupId,
      );
    });
  }

  Future<bool> delete() => runCommand(() => _classes.deleteClass(classId));
}
