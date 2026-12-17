import 'package:egrado/domain/school_class.dart';
import 'package:egrado/omr/sheet_code.dart';
import 'package:meta/meta.dart';

/// What a sheet's printed code says about a scanned paper, next to the
/// student number shaded on it.
@immutable
class PaperCheck {
  const PaperCheck({
    this.isOtherTest = false,
    this.printedFor,
    this.isPrintedForSomeoneElse = false,
  });

  /// Nothing to say: no code, or the code agrees with the paper.
  static const fine = PaperCheck();

  /// The sheet was printed for a different test (or a different class).
  final bool isOtherTest;

  /// The student on this class list the sheet was printed for, when that
  /// isn't the shaded number: the list was renumbered after printing, or
  /// the number couldn't be read. The score goes to them.
  final Student? printedFor;

  /// The sheet was printed with a name that doesn't match the shaded
  /// number, and no one on the class list has that name.
  final bool isPrintedForSomeoneElse;

  /// Who the score belongs to: the student the sheet was printed for when
  /// known, otherwise the shaded number.
  int? studentNumber(int? shaded) => printedFor?.number ?? shaded;
}

/// Checks a paper's [code] against the test it is being scanned for and
/// the student [shaded] on it.
PaperCheck checkPaper({
  required SheetCode? code,
  required String examId,
  required SchoolClass? schoolClass,
  required int? shaded,
}) {
  if (code == null) return PaperCheck.fine;
  if (!code.isForExam(examId)) return const PaperCheck(isOtherTest: true);
  if (!code.isNamed || schoolClass == null) return PaperCheck.fine;

  final shadedStudent = shaded == null
      ? null
      : schoolClass.studentByNumber(shaded);
  if (shadedStudent != null && code.isForName(shadedStudent.name)) {
    return PaperCheck.fine;
  }
  final matches = [
    for (final s in schoolClass.students)
      if (code.isForName(s.name)) s,
  ];
  // Codes are short, so two names may share one: only a single match is
  // trusted to move the score.
  if (matches.length == 1) return PaperCheck(printedFor: matches.single);
  return const PaperCheck(isPrintedForSomeoneElse: true);
}
