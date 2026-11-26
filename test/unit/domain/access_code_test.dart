import 'dart:math';

import 'package:egrado/domain/access_code.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AccessCodeGenerator', () {
    test('makes 6 characters from the easy-to-read alphabet', () {
      final codes = AccessCodeGenerator(Random(1));
      for (var i = 0; i < 500; i++) {
        final code = codes.next();
        expect(code, hasLength(kAccessCodeLength));
        expect(isValidAccessCode(code), isTrue, reason: code);
      }
    });

    test('never repeats a code already taken in the class', () {
      // First draw is 222222 (taken), the retry draws 333333.
      final codes = AccessCodeGenerator(
        _Repeating([...List.filled(6, 0), ...List.filled(6, 1)]),
      );
      expect(codes.next(taken: {'222222'}), '333333');
    });

    test('the alphabet leaves out look-alikes', () {
      for (final c in ['0', 'O', '1', 'I', 'L']) {
        expect(kAccessCodeAlphabet.contains(c), isFalse, reason: c);
      }
      expect(kAccessCodeAlphabet, hasLength(31));
    });
  });

  group('normalizeAccessCode', () {
    test('ignores case, spaces and the dash', () {
      expect(normalizeAccessCode('k7p-4qm'), 'K7P4QM');
      expect(normalizeAccessCode(' K7P 4QM '), 'K7P4QM');
    });

    test('a code with a look-alike character is not valid', () {
      expect(isValidAccessCode(normalizeAccessCode('K7P-4Q0')), isFalse);
      expect(isValidAccessCode('K7P4Q'), isFalse);
      expect(isValidAccessCode('K7P4QMM'), isFalse);
    });
  });

  test('formatAccessCode splits the code in two for reading aloud', () {
    expect(formatAccessCode('K7P4QM'), 'K7P-4QM');
  });
}

/// Returns the same sequence of ints over and over.
class _Repeating implements Random {
  _Repeating(this._values);

  final List<int> _values;
  var _i = 0;

  @override
  int nextInt(int max) => _values[_i++ % _values.length] % max;

  @override
  bool nextBool() => throw UnimplementedError();

  @override
  double nextDouble() => throw UnimplementedError();
}
