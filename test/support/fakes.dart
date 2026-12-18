import 'dart:typed_data';
import 'dart:ui';

import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/exam_result.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/grading/grade_summary.dart';
import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/omr/omr_reading.dart';
import 'package:egrado/omr/sheet_code.dart';
import 'package:egrado/services/name_list_reader.dart';
import 'package:egrado/services/photo_service.dart';
import 'package:egrado/services/results_export_service.dart';
import 'package:egrado/services/roster_file_service.dart';
import 'package:egrado/services/sheet_camera.dart';
import 'package:egrado/services/sheet_print_service.dart';
import 'package:egrado/services/sheet_reader.dart';
import 'package:flutter/widgets.dart' show SizedBox, Widget;

class FakePhotoService implements PhotoService {
  Uint8List? nextPhoto = Uint8List.fromList([1, 2, 3]);
  PhotoUnavailableException? error;
  int calls = 0;

  @override
  Future<Uint8List?> take(PhotoSource source) async {
    calls++;
    final e = error;
    if (e != null) throw e;
    return nextPhoto;
  }
}

class FakeNameListReader implements NameListReader {
  List<String> names = const ['Abad, Ben', 'Cruz, Leo'];
  NameReadException? error;

  @override
  Future<List<String>> readNames(Uint8List photo) async {
    final e = error;
    if (e != null) throw e;
    return names;
  }
}

/// Hands back a chosen class list file and counts template saves.
class FakeRosterFiles implements RosterFileService {
  RosterFile? toOpen;
  RosterFileException? openError;
  bool templateSaved = true;
  RosterFileException? saveError;
  int templateSaves = 0;

  @override
  Future<RosterFile?> open() async {
    final e = openError;
    if (e != null) throw e;
    return toOpen;
  }

  @override
  Future<bool> saveTemplate() async {
    final e = saveError;
    if (e != null) throw e;
    templateSaves++;
    return templateSaved;
  }
}

class FakeSheetReader implements SheetReader {
  FakeSheetReader(this.result);

  SheetScan result;

  /// Frames read so far by the live viewfinder.
  int frames = 0;

  @override
  Future<SheetScan> read(Uint8List photo, Exam exam) async => result;

  @override
  Future<SheetScan> readFrame(GreyFrame frame, Exam exam) async {
    frames++;
    return result;
  }
}

class FakePrintService implements SheetPrintService {
  bool? lastNamed;
  SchoolClass? lastCardClass;
  bool unavailable = false;

  @override
  Future<void> printAccessCards(SchoolClass schoolClass) async {
    if (unavailable) throw const PrintUnavailableException();
    lastCardClass = schoolClass;
  }

  @override
  Future<void> printSheets(
    Exam exam,
    SchoolClass schoolClass, {
    required bool named,
  }) async {
    if (unavailable) throw const PrintUnavailableException();
    lastNamed = named;
  }
}

class FakeExportService implements ResultsExportService {
  List<ExamResult>? exported;

  @override
  Future<void> export({
    required SchoolClass schoolClass,
    required Exam exam,
    required List<ExamResult> results,
    Rect? origin,
  }) async => exported = results;

  List<StudentGrades>? exportedGrades;

  @override
  Future<void> exportGrades({
    required SchoolClass schoolClass,
    required GradingScheme scheme,
    required List<StudentGrades> grades,
    Rect? origin,
  }) async => exportedGrades = grades;
}

OmrReading reading({
  required List<MarkReading> digits,
  required List<MarkReading> answers,
  SheetCode? code,
}) => OmrReading(studentDigits: digits, answers: answers, code: code);

/// Stands in for the live camera: frames are sent with [sendFrame].
class FakeSheetCameras implements SheetCameras {
  CameraUnavailableException? error;
  void Function(GreyFrame frame)? _onFrame;
  bool torch = false;
  bool isOpen = false;

  @override
  Future<SheetCamera> open(void Function(GreyFrame frame) onFrame) async {
    final e = error;
    if (e != null) throw e;
    _onFrame = onFrame;
    isOpen = true;
    return _FakeSheetCamera(this);
  }

  void sendFrame() => _onFrame?.call(
    GreyFrame(bytes: Uint8List(4), width: 2, height: 2, rowStride: 2),
  );
}

class _FakeSheetCamera implements SheetCamera {
  _FakeSheetCamera(this._cameras);

  final FakeSheetCameras _cameras;

  @override
  Widget preview() => const SizedBox.expand();

  @override
  Future<bool> setTorch({required bool on}) async {
    _cameras.torch = on;
    return true;
  }

  @override
  Future<void> close() async => _cameras.isOpen = false;
}
