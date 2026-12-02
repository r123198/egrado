import 'package:egrado/grading/shown_periods.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('which terms to show', () {
    test('a new class shows only the first', () {
      expect(shownPeriodCount(periodCount: 3, opened: 1), 1);
    });

    test('terms the teacher added', () {
      expect(shownPeriodCount(periodCount: 3, opened: 2), 2);
    });

    test('any term that already has work in it, and the ones before', () {
      expect(shownPeriodCount(periodCount: 4, opened: 1, used: [3]), 3);
    });

    test('the term on screen', () {
      expect(shownPeriodCount(periodCount: 3, opened: 1, selected: 2), 2);
    });

    test('never more than the rules have, never fewer than one', () {
      expect(shownPeriodCount(periodCount: 3, opened: 9, used: [7]), 3);
      expect(shownPeriodCount(periodCount: 3, opened: 0), 1);
    });
  });
}
