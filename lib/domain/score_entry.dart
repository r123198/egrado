import 'package:egrado/domain/graded_task.dart';
import 'package:meta/meta.dart';

/// What a teacher typed into a score cell, understood.
@immutable
sealed class ScoreEntry {
  const ScoreEntry();
}

/// Empty: remove the mark (the student then counts as 0, flagged blank).
final class ClearEntry extends ScoreEntry {
  const ClearEntry();
}

/// A mark to save.
final class MarkEntry extends ScoreEntry {
  const MarkEntry(this.mark);

  final TaskMark mark;
}

/// Not usable; [message] says why in plain words.
final class InvalidEntry extends ScoreEntry {
  const InvalidEntry(this.message);

  final String message;
}

/// Reads a typed score against [highestScore]:
///
/// * `18`, `9.5`, `9,5` → that score
/// * `90%` → 90% of the highest score
/// * `f`, `full`, `p`, `perfect` → the highest score
/// * `x`, `ex`, `e`, `excused` → excused (left out of the grade)
/// * empty → clear
///
/// Scores above [highestScore] or below 0 are refused rather than
/// silently capped, so a typo like 180 for 18 is caught.
ScoreEntry parseScoreEntry(String input, double highestScore) {
  final text = input.trim().toLowerCase().replaceAll(',', '.');
  if (text.isEmpty) return const ClearEntry();
  if (_excusedWords.contains(text)) {
    return const MarkEntry(ExcusedMark());
  }
  if (_fullWords.contains(text)) {
    return MarkEntry(ScoredMark(highestScore));
  }
  final isPercent = text.endsWith('%');
  final number = double.tryParse(
    isPercent ? text.substring(0, text.length - 1).trim() : text,
  );
  if (number == null || !number.isFinite) {
    return const InvalidEntry('Type a number, or X for excused.');
  }
  if (number < 0) return const InvalidEntry('A score can’t be below 0.');
  if (isPercent) {
    if (number > 100) return const InvalidEntry('Use 100% or less.');
    return MarkEntry(ScoredMark(_twoDecimals(highestScore * number / 100)));
  }
  if (number > highestScore) {
    return InvalidEntry('The most is ${formatScore(highestScore)}.');
  }
  return MarkEntry(ScoredMark(_twoDecimals(number)));
}

/// The text a cell shows for [mark] when editing starts.
String entryText(TaskMark? mark) => switch (mark) {
  null => '',
  ScoredMark(:final score) => formatScore(score),
  ExcusedMark() => 'X',
};

double _twoDecimals(double v) => (v * 100).roundToDouble() / 100;

const _excusedWords = {'x', 'ex', 'e', 'exc', 'excused'};
const _fullWords = {'f', 'full', 'p', 'perfect'};
