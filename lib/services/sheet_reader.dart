import 'package:egrado/domain/exam.dart';
import 'package:egrado/omr/omr_reader.dart';
import 'package:egrado/omr/omr_reading.dart';
import 'package:flutter/foundation.dart';

abstract interface class SheetReader {
  Future<SheetScan> read(Uint8List photo, Exam exam);

  /// Reads one grey camera frame from the live viewfinder.
  Future<SheetScan> readFrame(GreyFrame frame, Exam exam);
}

/// One camera frame as 8-bit brightness, [rowStride] bytes per row.
@immutable
class GreyFrame {
  const GreyFrame({
    required this.bytes,
    required this.width,
    required this.height,
    required this.rowStride,
  });

  final Uint8List bytes;
  final int width;
  final int height;
  final int rowStride;
}

/// Reads sheets on a background isolate so the screen never freezes.
class BackgroundSheetReader implements SheetReader {
  const BackgroundSheetReader();

  /// A photo the image decoder rejects becomes a friendly "could not be
  /// opened" result instead of an error.
  @override
  Future<SheetScan> read(Uint8List photo, Exam exam) async {
    try {
      return await compute(_readJob, (
        bytes: photo,
        questions: exam.questionCount,
        choices: exam.choiceCount,
      ));
    } on Exception {
      return const SheetScanFailure(ScanProblem.unreadableImage);
    }
  }

  @override
  Future<SheetScan> readFrame(GreyFrame frame, Exam exam) async {
    try {
      return await compute(_readFrameJob, (
        frame: frame,
        questions: exam.questionCount,
        choices: exam.choiceCount,
      ));
    } on Exception {
      return const SheetScanFailure(ScanProblem.unreadableImage);
    }
  }
}

SheetScan _readFrameJob(({GreyFrame frame, int questions, int choices}) job) =>
    readAnswerSheetFrame(
      job.frame.bytes,
      width: job.frame.width,
      height: job.frame.height,
      rowStride: job.frame.rowStride,
      questionCount: job.questions,
      choiceCount: job.choices,
    );

SheetScan _readJob(({Uint8List bytes, int questions, int choices}) job) =>
    readAnswerSheet(
      job.bytes,
      questionCount: job.questions,
      choiceCount: job.choices,
    );
