import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/domain/teaching_level.dart';

/// One class of the sample workspace: a subject, a block, its students.
typedef SampleClass = ({ClassIdentity identity, List<Student> students});

/// A small ready-made college workspace for trying the app out: one
/// subject taught to two blocks, a second subject in another block, and a
/// 20-question Prelim quiz with its answer key in the first. The
/// printable sample papers in `answer_sheets/samples/` are made from the
/// same data, so scanning them gives the scores listed here. Plain Dart,
/// so the sheet script in `tool/` can use it.
abstract final class SampleWorkspace {
  /// The test account that gets these classes (debug builds only).
  static const accountEmail = 'engpa@email.com';

  static const level = TeachingLevel.college;

  /// Classes an earlier sample gave this account. A workspace holding
  /// only these is replaced by the current sample.
  static const retiredClassNames = {'Grade 7 – Sampaguita'};

  static const students = [
    Student(number: 1, name: 'Dela Cruz, Juan'),
    Student(number: 2, name: 'Santos, Maria'),
  ];

  /// The class the sample quiz and papers belong to.
  static const quizClass = ClassIdentity.college(
    subject: 'NCM 107',
    block: 'BSN 2G',
  );

  static const SampleClass _quizClass = (
    identity: quizClass,
    students: students,
  );

  static const List<SampleClass> classes = [
    _quizClass,
    (
      identity: ClassIdentity.college(subject: 'NCM 107', block: 'BSN 2H'),
      students: [
        Student(number: 1, name: 'Garcia, Jose'),
        Student(number: 2, name: 'Reyes, Ana'),
      ],
    ),
    (
      identity: ClassIdentity.college(subject: 'NCM 109', block: 'BSN 3A'),
      students: [
        Student(number: 1, name: 'Bautista, Carlo'),
        Student(number: 2, name: 'Mendoza, Liza'),
      ],
    ),
  ];

  static String get className => quizClass.name;

  static const examTitle = 'Sample Quiz 1';
  static const questionCount = 20;
  static const choiceCount = 4;

  /// Prelim, Quizzes & Activities (see `collegeScheme`).
  static const gradeTag = GradeTag(period: 1, categoryId: 'quizzes');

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

  /// Whether [email] is the account that gets the sample classes.
  static bool isSampleAccount(String? email) =>
      email?.trim().toLowerCase() == accountEmail;
}
