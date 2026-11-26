import 'dart:math';

/// A student's personal code for opening their results on the share page.
/// The teacher hands it out; together with the student's name it is what
/// keeps one student from looking up another's score.
///
/// Codes are stored and compared in their plain form (`K7P4QM`) and shown
/// split in two (`K7P-4QM`) so they are easy to read aloud and copy.

const int kAccessCodeLength = 6;

/// Digits and capitals without the look-alikes 0/O, 1/I/L: 31 characters,
/// so about 887 million possible codes.
const String kAccessCodeAlphabet = '23456789ABCDEFGHJKMNPQRSTUVWXYZ';

/// Makes new codes. Uses the system's secure random source unless a
/// [Random] is given (tests).
class AccessCodeGenerator {
  AccessCodeGenerator([Random? random]) : _random = random ?? Random.secure();

  final Random _random;

  /// A new code that is not in [taken] (the class's other codes).
  String next({Set<String> taken = const {}}) {
    while (true) {
      final code = String.fromCharCodes([
        for (var i = 0; i < kAccessCodeLength; i++)
          kAccessCodeAlphabet.codeUnitAt(
            _random.nextInt(kAccessCodeAlphabet.length),
          ),
      ]);
      if (!taken.contains(code)) return code;
    }
  }
}

/// What the student typed, in plain form: capitals, without spaces or the
/// dash. The result may still be invalid; check with [isValidAccessCode].
String normalizeAccessCode(String input) =>
    input.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');

bool isValidAccessCode(String code) =>
    code.length == kAccessCodeLength &&
    code.split('').every(kAccessCodeAlphabet.contains);

/// `K7P4QM` → `K7P-4QM`.
String formatAccessCode(String code) {
  const half = kAccessCodeLength ~/ 2;
  if (code.length != kAccessCodeLength) return code;
  return '${code.substring(0, half)}-${code.substring(half)}';
}
