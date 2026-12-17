import 'dart:io';
import 'dart:typed_data';

import 'package:egrado/omr/omr_reader.dart';
import 'package:egrado/omr/omr_reading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// Turns a fixture photo into what the live camera sends: a sideways
/// 1280×720-class grey frame whose rows are padded past the width.
({Uint8List bytes, int width, int height, int stride}) _cameraFrame(
  String file, {
  int padding = 64,
}) {
  final photo = img.bakeOrientation(
    img.decodeImage(File('test/fixtures/$file').readAsBytesSync())!,
  );
  final upright = photo.height >= photo.width
      ? img.copyResize(photo, height: 1280)
      : img.copyResize(photo, width: 1280);
  // Phone sensors deliver frames turned a quarter.
  final frame = img.copyRotate(upright, angle: 90);
  final stride = frame.width + padding;
  final bytes = Uint8List(stride * frame.height);
  for (final p in frame) {
    bytes[p.y * stride + p.x] = p.luminanceNormalized * 255 ~/ 1;
  }
  return (
    bytes: bytes,
    width: frame.width,
    height: frame.height,
    stride: stride,
  );
}

void main() {
  final cases = {
    'phone_photo_named_sheet.jpg': 23,
    'phone_photo_blank_sheet.jpg': 17,
  };

  cases.forEach((file, studentNumber) {
    test('reads a sideways camera frame of $file', () {
      final frame = _cameraFrame(file);
      final scan = readAnswerSheetFrame(
        frame.bytes,
        width: frame.width,
        height: frame.height,
        rowStride: frame.stride,
        questionCount: 50,
        choiceCount: 4,
      );
      final reading = switch (scan) {
        SheetScanSuccess(:final reading) => reading,
        SheetScanFailure(:final problem) => fail(problem.title),
      };
      expect(reading.studentNumber, studentNumber);
      for (var q = 0; q < 50; q++) {
        if (q == 10 || q == 20) continue; // blank and double-shaded
        expect(reading.answers[q].choice, q % 4, reason: 'Q${q + 1}');
      }
    });
  });

  test('a frame with no sheet in it reports the corners missing', () {
    final scan = readAnswerSheetFrame(
      Uint8List(1280 * 720)..fillRange(0, 1280 * 720, 200),
      width: 1280,
      height: 720,
      rowStride: 1280,
      questionCount: 20,
      choiceCount: 4,
    );
    expect(
      scan,
      isA<SheetScanFailure>().having(
        (f) => f.problem,
        'problem',
        ScanProblem.cornersNotFound,
      ),
    );
  });

  test('a frame shorter than its size says is refused', () {
    final scan = readAnswerSheetFrame(
      Uint8List(100),
      width: 1280,
      height: 720,
      rowStride: 1280,
      questionCount: 20,
      choiceCount: 4,
    );
    expect(
      scan,
      isA<SheetScanFailure>().having(
        (f) => f.problem,
        'problem',
        ScanProblem.unreadableImage,
      ),
    );
  });
}
