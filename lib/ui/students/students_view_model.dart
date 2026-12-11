import 'package:egrado/data/links/results_link_repository.dart';
import 'package:egrado/data/links/results_publisher.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/domain/student_contacts.dart';
import 'package:egrado/services/sheet_print_service.dart';
import 'package:egrado/ui/core/view_model.dart';
import 'package:egrado/ui/core/action_outcome.dart';
import 'package:flutter/foundation.dart';

class StudentsViewModel extends ViewModel {
  StudentsViewModel(
    this.classId,
    this._classes,
    this._printer, {
    this._publisher,
  }) {
    listen(_classes.watchClass(classId), (c) {
      _schoolClass = c;
      _isLoaded = true;
      notifyListeners();
    });
  }

  final String classId;
  final ClassRepository _classes;
  final SheetPrintService _printer;

  /// Keeps results links in step with the class list.
  final ResultsPublisher? _publisher;

  /// The last change was saved here but didn't reach the results links.
  bool get linksOutOfDate => _linksOutOfDate;
  bool _linksOutOfDate = false;

  SchoolClass? _schoolClass;
  bool _isLoaded = false;

  bool get isLoading => !_isLoaded;
  SchoolClass? get schoolClass => _schoolClass;
  List<Student> get students => _schoolClass?.students ?? const [];
  bool get isFull => _schoolClass?.nextFreeNumber == null;

  Future<bool> rename(int number, String name) =>
      runCommand(() => _classes.renameStudent(classId, number, name.trim()));

  Future<bool> remove(int number) =>
      _saveAndFollow(() => _classes.removeStudent(classId, number));

  /// Saves a change to who students are, then makes links follow it.
  Future<bool> _saveAndFollow(Future<void> Function() save) async {
    final before = students;
    _linksOutOfDate = false;
    if (!await runCommand(save)) return false;
    try {
      await _publisher?.followStudents(classId, before);
    } on ResultsLinkException catch (e) {
      debugPrint('$runtimeType links: $e');
      _linksOutOfDate = true;
    }
    return true;
  }

  /// The student's old code stops working.
  Future<bool> replaceCode(int number) =>
      _saveAndFollow(() => _classes.replaceAccessCode(classId, number));

  /// Why student [number] can't have [id]; null when they can.
  String? idProblem(int number, String id) => contactsProblem([
    for (final s in students)
      (studentId: s.number == number ? id : s.studentId ?? '', email: ''),
  ]);

  /// Saves IDs and emails, by student number.
  Future<bool> saveContacts(Map<int, StudentContact> contacts) =>
      _saveAndFollow(() => _classes.setContacts(classId, contacts));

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
