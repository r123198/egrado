import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/domain/score_entry.dart';
import 'package:flutter_test/flutter_test.dart';

TaskMark? _mark(String input, [double outOf = 25]) =>
    switch (parseScoreEntry(input, outOf)) {
      MarkEntry(:final mark) => mark,
      _ => null,
    };

void main() {
  group('parseScoreEntry', () {
    test('reads whole and decimal scores, with comma decimals', () {
      expect(_mark('18'), const ScoredMark(18));
      expect(_mark(' 9.5 '), const ScoredMark(9.5));
      expect(_mark('9,5'), const ScoredMark(9.5));
    });

    test('empty input clears the mark', () {
      expect(parseScoreEntry('  ', 25), isA<ClearEntry>());
    });

    test('full-mark words give the highest score', () {
      for (final word in ['f', 'FULL', 'p', 'perfect']) {
        expect(_mark(word), const ScoredMark(25), reason: word);
      }
    });

    test('excused words mark the student excused', () {
      for (final word in ['x', 'X', 'ex', 'excused']) {
        expect(_mark(word), const ExcusedMark(), reason: word);
      }
    });

    test('a percentage becomes that share of the highest score', () {
      expect(_mark('80%'), const ScoredMark(20));
      expect(_mark('90 %', 30), const ScoredMark(27));
      expect(_mark('33%', 10), const ScoredMark(3.3));
    });

    test('refuses scores above the highest instead of capping them', () {
      final entry = parseScoreEntry('180', 25);
      expect(entry, isA<InvalidEntry>());
      expect((entry as InvalidEntry).message, contains('25'));
    });

    test('refuses negatives, over 100% and words it does not know', () {
      expect(parseScoreEntry('-1', 25), isA<InvalidEntry>());
      expect(parseScoreEntry('120%', 25), isA<InvalidEntry>());
      expect(parseScoreEntry('abc', 25), isA<InvalidEntry>());
    });
  });

  test('entryText shows what editing starts from', () {
    expect(entryText(null), '');
    expect(entryText(const ScoredMark(9.5)), '9.5');
    expect(entryText(const ScoredMark(20)), '20');
    expect(entryText(const ExcusedMark()), 'X');
  });

  test('formatScore drops trailing zeros', () {
    expect(formatScore(25), '25');
    expect(formatScore(9.50), '9.5');
    expect(formatScore(9.25), '9.25');
    expect(formatScore(3.333), '3.33');
  });
}
