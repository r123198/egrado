import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/grading/grading_policy.dart';

/// A small ready-made class for trying the app out: one DepEd class, two
/// students and one 20-question test with its answer key. The printable
/// sample papers in `answer_sheets/samples/` are made from the same data,
/// so scanning them gives the scores listed here. Plain Dart, so the
/// sheet script in `tool/` can use it.
abstract final class SampleWorkspace {
  /// The test account that gets this class (debug builds only).
  static const accountEmail = 'engpa@email.com';

  static const className = 'Grade 7 – Sampaguita';
  static const subjectGroupId = 'core';

  static const students = [
    Student(number: 1, name: 'Dela Cruz, Juan'),
    Student(number: 2, name: 'Santos, Maria'),
  ];

  static const examTitle = 'Sample Quiz 1';
  static const questionCount = 20;
  static const choiceCount = 4;
  static const gradeTag = GradeTag(
    period: 1,
    categoryId: DepEdCategory.writtenWork,
  );

  // A=0 B=1 C=2 D=3.
  static const answerKey = <int?>[
    0, 2, 1, 3, 0, 1, 2, 3, 0, 2, //
    1, 3, 0, 1, 2, 3, 1, 0, 2, 3, //
  ];

  /// Juan's paper: 17 of 20 (wrong on 4, 9 and 15).
  static final juanAnswers = _withChanges({3: 0, 8: 1, 14: 0});

  /// Maria's paper: 14 of 20 (wrong on 2, 6, 11, 13 and 18; 20 blank).
  static final mariaAnswers = _withChanges({
    1: 3,
    5: 0,
    10: 2,
    12: 3,
    17: 1,
    19: null,
  });

  static List<int?> _withChanges(Map<int, int?> changes) => List.unmodifiable([
    for (var q = 0; q < answerKey.length; q++)
      changes.containsKey(q) ? changes[q] : answerKey[q],
  ]);

  /// Whether [email] is the account that gets the sample class.
  static bool isSampleAccount(String? email) =>
      email?.trim().toLowerCase() == accountEmail;
}
