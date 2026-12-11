import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/exam_result.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/export/grades_csv.dart';
import 'package:egrado/export/results_csv.dart';
import 'package:egrado/grading/grade_summary.dart';
import 'package:egrado/grading/grading_scheme.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// The spreadsheet could not be created.
class ExportFailedException implements Exception {
  const ExportFailedException();
}

abstract interface class ResultsExportService {
  /// Saves the scores as a spreadsheet and opens the share menu.
  /// [origin] is where the share popover points on iPad.
  /// Throws [ExportFailedException].
  Future<void> export({
    required SchoolClass schoolClass,
    required Exam exam,
    required List<ExamResult> results,
    Rect? origin,
  });

  /// Saves the class's grades summary as a spreadsheet and opens the share
  /// menu. Throws [ExportFailedException].
  Future<void> exportGrades({
    required SchoolClass schoolClass,
    required GradingScheme scheme,
    required List<StudentGrades> grades,
    Rect? origin,
  });
}

class CsvShareExportService implements ResultsExportService {
  const CsvShareExportService();

  @override
  Future<void> export({
    required SchoolClass schoolClass,
    required Exam exam,
    required List<ExamResult> results,
    Rect? origin,
  }) => _share(
    csv: buildResultsCsv(
      schoolClass: schoolClass,
      exam: exam,
      results: results,
    ),
    title: '${schoolClass.name} - ${exam.title}',
    subject: '${exam.title} scores – ${schoolClass.name}',
    origin: origin,
  );

  @override
  Future<void> exportGrades({
    required SchoolClass schoolClass,
    required GradingScheme scheme,
    required List<StudentGrades> grades,
    Rect? origin,
  }) => _share(
    csv: buildGradesCsv(
      schoolClass: schoolClass,
      scheme: scheme,
      grades: grades,
    ),
    title: '${schoolClass.name} - Grades summary',
    subject: 'Grades summary – ${schoolClass.name}',
    origin: origin,
  );

  static Future<void> _share({
    required String csv,
    required String title,
    required String subject,
    Rect? origin,
  }) async {
    final name = title.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), '').trim();
    final fileName = '${name.isEmpty ? 'scores' : name}.csv';
    try {
      // Browsers have no file system: share (or download) from memory.
      final XFile shared;
      if (kIsWeb) {
        shared = XFile.fromData(
          utf8.encode(csv),
          name: fileName,
          mimeType: 'text/csv',
        );
      } else {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/$fileName');
        await file.writeAsString(csv, flush: true);
        shared = XFile(file.path, mimeType: 'text/csv');
      }
      await SharePlus.instance.share(
        ShareParams(
          files: [shared],
          fileNameOverrides: [fileName],
          subject: subject,
          sharePositionOrigin: origin,
        ),
      );
    } on FileSystemException {
      throw const ExportFailedException();
    }
  }
}
