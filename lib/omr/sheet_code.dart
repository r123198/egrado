import 'dart:convert';

import 'package:meta/meta.dart';

/// Bits that say which test a sheet was printed for.
const int kExamCodeBits = 10;

/// Bits that say which student a named sheet was printed for; 0 means a
/// blank sheet.
const int kStudentCodeBits = 9;

/// Checksum bits, so a misread strip is ignored rather than trusted.
const int kCheckBits = 8;

/// Cells in the printed strip: a black guard cell at each end around the
/// test code, student code and checksum. A sheet without a strip (printed
/// before it was added) reads as white guards and so has no code.
const int kCodeCellCount =
    1 + kExamCodeBits + kStudentCodeBits + kCheckBits + 1;

/// A cell this dark or more is black; below [_whiteBelow] it is white;
/// anything between makes the whole strip unreadable.
const double _blackFrom = 0.5;
const double _whiteBelow = 0.25;

/// The row of small squares along the bottom of an answer sheet. It ties
/// the paper to the test it was printed for and, on sheets printed with a
/// name, to that student, so a paper scanned under the wrong test or with
/// an out-of-date number can be caught.
///
/// Codes are short hashes: two different tests or names may share one, so
/// a match is a strong hint and a mismatch is certain.
@immutable
class SheetCode {
  const SheetCode({required this.examCode, required this.studentCode});

  /// The code printed on a sheet of test [examId], for [studentName] or a
  /// blank sheet when null.
  factory SheetCode.forSheet(String examId, {String? studentName}) => SheetCode(
    examCode: codeForExam(examId),
    studentCode: studentName == null ? 0 : codeForName(studentName),
  );

  final int examCode;

  /// 0 on a blank sheet.
  final int studentCode;

  bool get isNamed => studentCode != 0;

  bool isForExam(String examId) => examCode == codeForExam(examId);

  bool isForName(String name) => studentCode == codeForName(name);

  /// Black (true) or white for each printed cell, left to right.
  List<bool> get cells {
    final data = [
      ..._bits(examCode, kExamCodeBits),
      ..._bits(studentCode, kStudentCodeBits),
    ];
    return List.unmodifiable([
      true,
      ...data,
      ..._bits(_checksum(data), kCheckBits),
      true,
    ]);
  }

  /// Reads a strip from each cell's darkness (0–1). Null when the sheet
  /// has no strip, or it is smudged or misread.
  static SheetCode? fromFills(List<double> fills) {
    if (fills.length != kCodeCellCount) return null;
    final bits = <bool>[];
    for (final f in fills) {
      if (f >= _blackFrom) {
        bits.add(true);
      } else if (f < _whiteBelow) {
        bits.add(false);
      } else {
        return null;
      }
    }
    if (!bits.first || !bits.last) return null;
    final data = bits.sublist(1, 1 + kExamCodeBits + kStudentCodeBits);
    final check = bits.sublist(1 + data.length, bits.length - 1);
    if (_value(check) != _checksum(data)) return null;
    return SheetCode(
      examCode: _value(data.sublist(0, kExamCodeBits)),
      studentCode: _value(data.sublist(kExamCodeBits)),
    );
  }

  static int codeForExam(String examId) => _hash(examId) % (1 << kExamCodeBits);

  /// Never 0, which marks a blank sheet. Spaces, commas and case are
  /// ignored, so "Dela Cruz, Juan" and "dela cruz juan" match.
  static int codeForName(String name) {
    final plain = name.toLowerCase().replaceAll(
      RegExp(r'[\s\p{P}]', unicode: true),
      '',
    );
    return _hash(plain) % ((1 << kStudentCodeBits) - 1) + 1;
  }

  @override
  bool operator ==(Object other) =>
      other is SheetCode &&
      other.examCode == examCode &&
      other.studentCode == studentCode;

  @override
  int get hashCode => Object.hash(examCode, studentCode);

  @override
  String toString() => 'SheetCode($examCode, $studentCode)';
}

/// FNV-1a: the same on every phone and every run, unlike `String.hashCode`.
int _hash(String text) {
  var h = 0x811c9dc5;
  for (final byte in utf8.encode(text)) {
    h = ((h ^ byte) * 0x01000193) & 0xFFFFFFFF;
  }
  return h;
}

/// CRC-8 (polynomial 0x07) over [bits].
int _checksum(List<bool> bits) {
  var crc = 0;
  for (final bit in bits) {
    final feedback = ((crc >> 7) & 1) ^ (bit ? 1 : 0);
    crc = (crc << 1) & 0xFF;
    if (feedback == 1) crc ^= 0x07;
  }
  return crc;
}

List<bool> _bits(int value, int count) => [
  for (var i = count - 1; i >= 0; i--) (value >> i) & 1 == 1,
];

int _value(List<bool> bits) =>
    bits.fold(0, (value, bit) => (value << 1) | (bit ? 1 : 0));
