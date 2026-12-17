import 'package:egrado/omr/sheet_code.dart';
import 'package:flutter_test/flutter_test.dart';

List<double> _fills(List<bool> cells) => [
  for (final black in cells) black ? 0.9 : 0.05,
];

void main() {
  test('a printed strip reads back as the same code', () {
    final code = SheetCode.forSheet('exam-1', studentName: 'Dela Cruz, Juan');
    expect(code.cells, hasLength(kCodeCellCount));
    expect(SheetCode.fromFills(_fills(code.cells)), code);
  });

  test('ties the sheet to its test and, when named, its student', () {
    final code = SheetCode.forSheet('exam-1', studentName: 'Dela Cruz, Juan');
    expect(code.isForExam('exam-1'), isTrue);
    expect(code.isForExam('exam-2'), isFalse);
    expect(code.isNamed, isTrue);
    expect(code.isForName('dela cruz juan'), isTrue);
    expect(code.isForName('Santos, Maria'), isFalse);
  });

  test('a blank sheet carries the test but no student', () {
    final code = SheetCode.forSheet('exam-1');
    expect(code.isNamed, isFalse);
    expect(SheetCode.fromFills(_fills(code.cells)), code);
  });

  test('the same name always gets the same code, never 0', () {
    for (final name in ['A', 'Peña, Ana', 'Reyes, Jose Jr.', '']) {
      final first = SheetCode.codeForName(name);
      expect(SheetCode.codeForName(name), first);
      expect(first, inInclusiveRange(1, (1 << kStudentCodeBits) - 1));
    }
  });

  test('a sheet with no strip has no code', () {
    expect(SheetCode.fromFills(List.filled(kCodeCellCount, 0.02)), isNull);
  });

  test('one misread cell is caught by the checksum', () {
    final cells = SheetCode.forSheet('exam-1', studentName: 'Juan').cells;
    for (var i = 1; i < cells.length - 1; i++) {
      final flipped = [...cells]..[i] = !cells[i];
      expect(SheetCode.fromFills(_fills(flipped)), isNull, reason: 'cell $i');
    }
  });

  test('a smudged cell makes the strip unreadable, not a guess', () {
    final fills = _fills(SheetCode.forSheet('exam-1').cells)..[5] = 0.4;
    expect(SheetCode.fromFills(fills), isNull);
  });
}
