import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/services/sheet_print_service.dart';
import 'package:egrado/ui/core/view_model.dart';
import 'package:egrado/ui/core/action_outcome.dart';

class StudentsViewModel extends ViewModel {
  StudentsViewModel(this.classId, this._classes, this._printer) {
    listen(_classes.watchClass(classId), (c) {
      _schoolClass = c;
      _isLoaded = true;
      notifyListeners();
    });
  }

  final String classId;
  final ClassRepository _classes;
  final SheetPrintService _printer;

  SchoolClass? _schoolClass;
  bool _isLoaded = false;

  bool get isLoading => !_isLoaded;
  SchoolClass? get schoolClass => _schoolClass;
  List<Student> get students => _schoolClass?.students ?? const [];
  bool get isFull => _schoolClass?.nextFreeNumber == null;

  Future<bool> rename(int number, String name) =>
      runCommand(() => _classes.renameStudent(classId, number, name.trim()));

  Future<bool> remove(int number) =>
      runCommand(() => _classes.removeStudent(classId, number));

  /// The student's old code stops working.
  Future<bool> replaceCode(int number) =>
      runCommand(() => _classes.replaceAccessCode(classId, number));

  Future<ActionOutcome> printCodeCards() async {
    final schoolClass = _schoolClass;
    if (schoolClass == null || schoolClass.students.isEmpty) {
      return ActionOutcome.unavailable;
    }
    try {
      await _printer.printAccessCards(schoolClass);
      return ActionOutcome.done;
    } on PrintUnavailableException {
      return ActionOutcome.unavailable;
    }
  }
}
