import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/domain/overviews.dart';
import 'package:egrado/domain/roster_import.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/domain/student_contacts.dart';
import 'package:egrado/services/error_reporter.dart';
import 'package:egrado/services/name_list_reader.dart';
import 'package:egrado/services/photo_service.dart';
import 'package:egrado/services/roster_file_service.dart';
import 'package:egrado/ui/core/view_model.dart';

/// What happened when the teacher tried to read names from a photo.
sealed class NamePhotoOutcome {
  const NamePhotoOutcome();
}

final class NamesFound extends NamePhotoOutcome {
  const NamesFound(this.count);

  final int count;
}

final class NoNamesFound extends NamePhotoOutcome {
  const NoNamesFound();
}

final class NamePhotoCancelled extends NamePhotoOutcome {
  const NamePhotoCancelled();
}

final class NamePhotoFailed extends NamePhotoOutcome {
  const NamePhotoFailed(this.message);

  final String message;
}

/// What happened when the teacher opened a class list file.
sealed class RosterImportOutcome {
  const RosterImportOutcome();
}

final class RosterImported extends RosterImportOutcome {
  const RosterImported(this.count, this.kind);

  final int count;
  final RosterFileKind kind;
}

final class RosterImportCancelled extends RosterImportOutcome {
  const RosterImportCancelled();
}

final class RosterImportFailed extends RosterImportOutcome {
  const RosterImportFailed(this.message);

  final String message;
}

enum TemplateSave { saved, cancelled, failed }

/// Adding many students at once: typed, pasted from a spreadsheet, read
/// from a photo or a file of the class list, or copied from another class.
/// Everything lands in the names box first, so the teacher can check and
/// fix it before saving.
class AddStudentsViewModel extends ViewModel {
  AddStudentsViewModel(
    this.classId,
    this._classes, {
    required this._photos,
    required this._nameReader,
    required this._rosterFiles,
  }) {
    listen(_classes.watchClass(classId), (c) {
      _schoolClass = c;
      _recompute();
    });
    listen(_classes.watchOverviews(), (all) {
      _otherClasses = List.unmodifiable([
        for (final c in all)
          if (c.id != classId && c.studentCount > 0) c,
      ]);
      notifyListeners();
    });
  }

  final String classId;
  final ClassRepository _classes;
  final PhotoService _photos;
  final NameListReader _nameReader;
  final RosterFileService _rosterFiles;

  SchoolClass? _schoolClass;
  String _text = '';
  List<RosterEntry> _entries = const [];
  List<Student> _preview = const [];
  int _skippedCount = 0;
  int _droppedCount = 0;
  String? _problem;
  List<ClassOverview> _otherClasses = const [];
  bool _isReadingPhoto = false;
  bool _isBusy = false;

  /// The names box, one student per line. The View mirrors this.
  String get text => _text;

  /// True while a photo is being read; the screen shows a spinner.
  bool get isReadingPhoto => _isReadingPhoto;

  /// True while a file is open or a class is being copied.
  bool get isBusy => _isBusy;

  /// The teacher's other classes that have students to copy.
  List<ClassOverview> get otherClasses => _otherClasses;

  /// The students that will be added, with their numbers.
  List<Student> get preview => _preview;

  /// Students already in the class.
  int get existingCount => _schoolClass?.students.length ?? 0;

  /// Lines left out because the class (or the list itself) already has
  /// that name.
  int get skippedCount => _skippedCount;

  /// Names left out because the class has run out of numbers.
  int get droppedCount => _droppedCount;

  /// Why the list can't be saved yet (a repeated ID, a broken email).
  String? get problem => _problem;

  /// One student per line; blank lines and extra spaces are ignored.
  /// Cells pasted from a spreadsheet arrive separated by tabs and are
  /// shown as "Name | ID | email".
  void updateNames(String text) {
    _text = text.contains('\t') ? text.replaceAll('\t', rosterSeparator) : text;
    _entries = parseRosterText(_text);
    _recompute();
  }

  /// Reads names from a photo and adds them below any already typed.
  Future<NamePhotoOutcome> readNamesFromPhoto(PhotoSource source) async {
    if (_isReadingPhoto) return const NamePhotoCancelled();
    try {
      final photo = await _photos.take(source);
      if (photo == null) return const NamePhotoCancelled();
      _isReadingPhoto = true;
      notifyListeners();
      final found = await _nameReader.readNames(photo);
      if (found.isEmpty) return const NoNamesFound();
      _append([for (final n in found) RosterEntry(n)]);
      return NamesFound(found.length);
    } on PhotoUnavailableException catch (e) {
      return NamePhotoFailed(
        e.permissionDenied
            ? 'eGrado needs permission to use the camera and photos. '
                  'Please allow it in your phone Settings.'
            : 'The camera could not be opened. Please try again.',
      );
    } on NameReadException {
      return const NamePhotoFailed(
        'The names could not be read on this device. '
        'Please type them instead.',
      );
    } finally {
      if (_isReadingPhoto) {
        _isReadingPhoto = false;
        notifyListeners();
      }
    }
  }

  /// Opens a class list file (E-Class Record, SF1, any .xlsx or .csv) and
  /// adds its students below any already typed.
  Future<RosterImportOutcome> importFile() async {
    if (_isBusy) return const RosterImportCancelled();
    _setBusy(true);
    try {
      final file = await _rosterFiles.open();
      if (file == null) return const RosterImportCancelled();
      _append(file.entries);
      return RosterImported(file.entries.length, file.kind);
    } on RosterFileException catch (e) {
      return RosterImportFailed(_fileMessage(e.problem));
    } finally {
      _setBusy(false);
    }
  }

  /// Adds the students of another class (with their IDs and emails) below
  /// any already typed. Returns how many there were.
  Future<int> copyFrom(String otherClassId) async {
    if (_isBusy) return 0;
    _setBusy(true);
    try {
      final other = await _classes.watchClass(otherClassId).first;
      final students = other?.students ?? const <Student>[];
      _append([
        for (final s in students)
          RosterEntry(s.name, studentId: s.studentId, email: s.email),
      ]);
      return students.length;
    } on Exception catch (e, s) {
      ErrorReporter.report(e, s, reason: 'copying students failed');
      return 0;
    } finally {
      _setBusy(false);
    }
  }

  /// Saves the blank CSV template where the teacher chooses.
  Future<TemplateSave> downloadTemplate() async {
    try {
      return await _rosterFiles.saveTemplate()
          ? TemplateSave.saved
          : TemplateSave.cancelled;
    } on RosterFileException {
      return TemplateSave.failed;
    }
  }

  Future<bool> save() async {
    if (_problem != null || _preview.isEmpty) return false;
    final added = _preview;
    return runCommand(() => _classes.addStudents(classId, added));
  }

  void _append(List<RosterEntry> entries) {
    final typed = _text.trimRight();
    updateNames(
      [
        if (typed.isNotEmpty) typed,
        ...entries.map(formatRosterLine),
      ].join('\n'),
    );
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }

  /// Works out what Add would save: duplicates left out, numbers given,
  /// and whether the IDs and emails can be saved together with the
  /// class's.
  void _recompute() {
    final existing = _schoolClass?.students ?? const <Student>[];
    final seen = {for (final s in existing) rosterNameKey(s.name)};
    final fresh = [
      for (final e in _entries)
        if (seen.add(rosterNameKey(e.name))) e,
    ];
    final numbered = _schoolClass?.numberNewStudents([
      for (final e in fresh) e.name,
    ]);
    _preview = [
      for (final (i, s) in (numbered ?? const <Student>[]).indexed)
        Student(
          number: s.number,
          name: s.name,
          studentId: fresh[i].studentId,
          email: fresh[i].email,
        ),
    ];
    _skippedCount = _entries.length - fresh.length;
    _droppedCount = numbered == null ? 0 : fresh.length - numbered.length;
    _problem = contactsProblem([
      for (final s in [...existing, ..._preview])
        (studentId: s.studentId ?? '', email: s.email ?? ''),
    ]);
    notifyListeners();
  }
}

String _fileMessage(RosterFileProblem problem) => switch (problem) {
  RosterFileProblem.couldNotOpen =>
    'The file could not be opened. Please try again.',
  RosterFileProblem.notASpreadsheet =>
    'This file could not be read. Please choose an Excel (.xlsx) '
        'or CSV file.',
  RosterFileProblem.noNames =>
    'No student names were found in this file. Check that it has a '
        'Name column, or use the template.',
  RosterFileProblem.couldNotSave =>
    'The file could not be saved. Please try again.',
};
