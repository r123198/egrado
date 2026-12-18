import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:egrado/class_record/class_record_layout.dart';
import 'package:egrado/class_record/xlsx_workbook.dart';
import 'package:egrado/domain/roster_import.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:meta/meta.dart';

/// Why a class list file gave no students.
enum RosterFileProblem {
  /// The phone could not open the picker or read the file.
  couldNotOpen,

  /// Not an .xlsx, .csv or text file (or a damaged one).
  notASpreadsheet,

  /// It opened, but no student names were found in it.
  noNames,

  /// The template could not be saved.
  couldNotSave,
}

class RosterFileException implements Exception {
  const RosterFileException(this.problem);

  final RosterFileProblem problem;
}

/// Where the students in a file were found.
enum RosterFileKind {
  /// The learner list of a DepEd E-Class Record.
  classRecord,

  /// A sheet or CSV with a list of students (SF1, a school export, the
  /// eGrado template…).
  table,
}

@immutable
class RosterFile {
  RosterFile(List<RosterEntry> entries, this.kind)
    : entries = List.unmodifiable(entries);

  final List<RosterEntry> entries;
  final RosterFileKind kind;
}

/// Opening a class list file and saving the blank template.
abstract interface class RosterFileService {
  /// Lets the teacher choose a file and reads the students in it. Null if
  /// they cancel. Throws [RosterFileException].
  Future<RosterFile?> open();

  /// Asks where to save the blank template. False if the teacher cancels.
  /// Throws [RosterFileException].
  Future<bool> saveTemplate();
}

const rosterTemplateFileName = 'eGrado students template.csv';

class DeviceRosterFileService implements RosterFileService {
  const DeviceRosterFileService();

  @override
  Future<RosterFile?> open() async {
    final String name;
    final Uint8List bytes;
    try {
      final file = await FilePicker.pickFile(
        dialogTitle: 'Choose your class list',
        type: FileType.custom,
        allowedExtensions: const ['xlsx', 'csv', 'txt'],
      );
      if (file == null) return null;
      name = file.name;
      bytes = await file.readAsBytes();
      // The picker may keep a copy (learner names) in its cache.
      await FilePicker.clearTemporaryFiles();
    } on PlatformException {
      throw const RosterFileException(RosterFileProblem.couldNotOpen);
    } on FileSystemException {
      throw const RosterFileException(RosterFileProblem.couldNotOpen);
    }
    // Browsers have no isolates, so on web the work runs on the main thread.
    return kIsWeb
        ? readRosterFile(name, bytes)
        : Isolate.run(() => readRosterFile(name, bytes));
  }

  @override
  Future<bool> saveTemplate() async {
    try {
      final uri = await FilePicker.saveFile(
        dialogTitle: 'Save the class list template',
        fileName: rosterTemplateFileName,
        bytes: rosterTemplateBytes(),
        mimeType: 'text/csv',
      );
      return uri != null;
    } on PlatformException {
      throw const RosterFileException(RosterFileProblem.couldNotSave);
    }
  }
}

/// The template as UTF-8 with a byte order mark, so Excel shows ñ and
/// other accented letters correctly.
Uint8List rosterTemplateBytes() =>
    Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(rosterTemplateCsv)]);

/// The students in a chosen file. An E-Class Record gives its learner
/// list; any other workbook, the first sheet with students in it; a CSV or
/// text file, its rows. Throws [RosterFileException].
RosterFile readRosterFile(String fileName, Uint8List bytes) {
  final isZip = bytes.length > 1 && bytes[0] == 0x50 && bytes[1] == 0x4B;
  if (isZip || fileName.toLowerCase().endsWith('.xlsx')) {
    return _readWorkbook(bytes);
  }
  if (_looksBinary(bytes)) {
    throw const RosterFileException(RosterFileProblem.notASpreadsheet);
  }
  final entries = rosterFromRows(
    parseDelimited(utf8.decode(bytes, allowMalformed: true)),
  );
  if (entries.isEmpty) {
    throw const RosterFileException(RosterFileProblem.noNames);
  }
  return RosterFile(entries, RosterFileKind.table);
}

RosterFile _readWorkbook(Uint8List bytes) {
  final XlsxWorkbook workbook;
  try {
    workbook = XlsxWorkbook.decode(bytes);
  } on WorkbookFormatException {
    throw const RosterFileException(RosterFileProblem.notASpreadsheet);
  }
  try {
    final names = ClassRecordLayout.detect(workbook).learnerNames;
    if (names.isNotEmpty) {
      return RosterFile([
        for (final n in names) RosterEntry(n),
      ], RosterFileKind.classRecord);
    }
  } on NotAClassRecordException {
    // An ordinary sheet: read it as a table below.
  }
  try {
    for (final name in workbook.sheetNames) {
      final sheet = workbook.sheet(name);
      if (sheet == null) continue;
      final entries = rosterFromRows(_rowsOf(sheet));
      if (entries.isNotEmpty) return RosterFile(entries, RosterFileKind.table);
    }
  } on WorkbookFormatException {
    throw const RosterFileException(RosterFileProblem.notASpreadsheet);
  }
  throw const RosterFileException(RosterFileProblem.noNames);
}

/// A sheet as rows of cell text, top to bottom, blanks filled in.
const _maxRows = 5000;
const _maxColumns = 40;

List<List<String>> _rowsOf(Sheet sheet) {
  final byRow = <int, Map<int, String>>{};
  for (final MapEntry(key: ref, value: cell) in sheet.cells) {
    final text = cell.text;
    if (text == null || text.trim().isEmpty) continue;
    if (ref.row > _maxRows || ref.column > _maxColumns) continue;
    (byRow[ref.row] ??= {})[ref.column] = text;
  }
  final rows = byRow.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
  return [
    for (final MapEntry(value: cells) in rows)
      [
        for (var c = 1; c <= cells.keys.reduce((a, b) => a > b ? a : b); c++)
          cells[c] ?? '',
      ],
  ];
}

/// NUL bytes mean a binary file (an old .xls, a PDF, a picture).
bool _looksBinary(Uint8List bytes) => bytes.take(1024).any((b) => b == 0);
