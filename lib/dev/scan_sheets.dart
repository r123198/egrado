import 'package:egrado/domain/exam.dart';

/// A made-up test for trying the scanner: its key, and how many answers
/// each student gets wrong.
class ScanTest {
  const ScanTest({
    required this.title,
    required this.file,
    required this.categoryId,
    required this.key,
    required this.wrong,
  });

  static const choices = 4;

  final String title;

  /// Start of the pictures' file names.
  final String file;
  final String categoryId;

  /// The right answers as letters.
  final String key;

  /// By student: how many are wrong. The last wrong one is left blank.
  final List<int> wrong;

  List<int?> get answerKey => [
    for (final letter in key.codeUnits) letter - 'A'.codeUnitAt(0),
  ];

  /// What student [index] (from 0) shades. The questions they miss are
  /// spread over the whole test, at a different place per student.
  List<int?> answersOf(int index) {
    final answers = answerKey;
    final count = wrong[index];
    for (var w = 0; w < count; w++) {
      final q = (index + w * key.length ~/ count) % key.length;
      final right = answers[q] ?? 0;
      answers[q] = count > 1 && w == count - 1 ? null : (right + 1) % choices;
    }
    return answers;
  }

  Exam exam({String id = 'scan', String classId = 'scan'}) => Exam(
    id: id,
    classId: classId,
    title: title,
    questionCount: key.length,
    choiceCount: choices,
    answerKey: answerKey,
    createdAt: DateTime(2026),
  );
}

/// The class those tests belong to. Pictures of its papers come from
/// `dart run tool/make_scan_sheets.dart`.
abstract final class ScanClass {
  static const subject = 'SCAN TEST';
  static const section = 'Block A';
  static const name = '$subject · $section';

  static const students = [
    'Aquino, Bianca',
    'Bautista, Carlo',
    'Cruz, Diana',
    'Delos Reyes, Ethan',
    'Enriquez, Faith',
  ];

  static String studentId(int number) =>
      '2026-${number.toString().padLeft(3, '0')}';

  static const tests = [
    ScanTest(
      title: 'Quiz 1',
      file: 'quiz1',
      categoryId: 'quizzes',
      key: 'BDACCABDADBCBACDDBAC',
      wrong: [0, 2, 4, 7, 11],
    ),
    ScanTest(
      title: 'Prelim Exam',
      file: 'prelim_exam',
      categoryId: 'term_exam',
      key: 'CABDDBACADCBBCADACDBDABCCBDAADCBBDCA',
      wrong: [1, 4, 8, 12, 19],
    ),
  ];
}
