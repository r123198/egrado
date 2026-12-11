import 'package:flutter/foundation.dart';

/// Where an unexpected error goes. [reason] says what was being done.
typedef ErrorSink = void Function(
  Object error,
  StackTrace? stack, {
  required String reason,
});

/// Reports errors the teacher was shown only as a plain message (a save
/// that failed, a screen that could not load), so they can be fixed.
///
/// `main()` points [sink] at crash reporting; tests and debug runs keep
/// the default, which only prints.
abstract final class ErrorReporter {
  static ErrorSink sink = _print;

  static void report(
    Object error,
    StackTrace? stack, {
    required String reason,
  }) {
    try {
      sink(error, stack, reason: reason);
    } on Exception catch (e) {
      // Reporting must never break the screen that hit the error.
      debugPrint('Error report failed: $e');
    }
  }

  static void _print(
    Object error,
    StackTrace? stack, {
    required String reason,
  }) => debugPrint('$reason: $error');
}
