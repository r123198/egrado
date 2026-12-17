import 'package:egrado/domain/paper_check.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/omr/sheet_code.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

PaperCheck _check(SheetCode? code, {int? shaded, SchoolClass? inClass}) =>
    checkPaper(
      code: code,
      examId: 'e1',
      schoolClass: inClass ?? testClass,
      shaded: shaded,
    );

void main() {
  test('a sheet without a code is taken as shaded', () {
    final check = _check(null, shaded: 2);
    expect(check.isOtherTest, isFalse);
    expect(check.printedFor, isNull);
    expect(check.studentNumber(2), 2);
  });

  test('a sheet printed for another test is flagged', () {
    final check = _check(
      SheetCode.forSheet('other-test', studentName: 'Dela Cruz, Juan'),
      shaded: 1,
    );
    expect(check.isOtherTest, isTrue);
    expect(check.studentNumber(1), 1);
  });

  test('a blank sheet of this test is taken as shaded', () {
    final check = _check(SheetCode.forSheet('e1'), shaded: 3);
    expect(check.isOtherTest, isFalse);
    expect(check.isPrintedForSomeoneElse, isFalse);
    expect(check.studentNumber(3), 3);
  });

  test('a named sheet whose number matches the name is fine', () {
    final check = _check(
      SheetCode.forSheet('e1', studentName: 'Dela Cruz, Juan'),
      shaded: 1,
    );
    expect(check.printedFor, isNull);
    expect(check.isPrintedForSomeoneElse, isFalse);
  });

  test('after renumbering, the score goes to the student it was printed '
      'for', () {
    // Printed when Ana was No. 1; she is No. 3 on the list now.
    final check = _check(
      SheetCode.forSheet('e1', studentName: 'Reyes, Ana'),
      shaded: 1,
    );
    expect(check.printedFor?.name, 'Reyes, Ana');
    expect(check.studentNumber(1), 3);
  });

  test('an unreadable number is found from the printed name', () {
    final check = _check(
      SheetCode.forSheet('e1', studentName: 'Santos, María'),
    );
    expect(check.studentNumber(null), 2);
  });

  test('a name no longer on the class list is flagged', () {
    final check = _check(
      SheetCode.forSheet('e1', studentName: 'Bautista, Leo'),
      shaded: 1,
    );
    expect(check.isPrintedForSomeoneElse, isTrue);
    expect(check.printedFor, isNull);
    expect(check.studentNumber(1), 1);
  });
}
