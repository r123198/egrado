import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/domain/teaching_level.dart';
import 'package:egrado/grading/grading_policy.dart';
import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/omr/sheet_layout.dart';
import 'package:meta/meta.dart';

@immutable
class Student {
  const Student({required this.number, required this.name, this.accessCode});

  /// The number the student shades on the answer sheet (1–99).
  final int number;
  final String name;

  /// Opens the student's results on the share page, together with their
  /// name (see `access_code.dart`). Given out when the student is saved,
  /// so it is only null on a student that hasn't been saved yet.
  final String? accessCode;
}

@immutable
class SchoolClass {
  SchoolClass({
    required this.id,
    required this.name,
    this.identity,
    List<Student> students = const [],
    this.gradingPolicyId,
    this.subjectGroupId,
    this.customScheme,
    this.openPeriods = 1,
  }) : students = List.unmodifiable(
         [...students]..sort((a, b) => a.number.compareTo(b.number)),
       );

  final String id;

  /// How the class is listed: built from [identity] when it has one.
  final String name;

  /// The subject and the section or block; null on a class saved before
  /// classes had parts, which only has its [name].
  final ClassIdentity? identity;

  /// Saved DepEd policy id; null means the current DepEd policy.
  final String? gradingPolicyId;

  /// Saved subject group id; null until the teacher picks the subject.
  final String? subjectGroupId;

  GradingPolicy get gradingPolicy => policyById(gradingPolicyId);

  /// The subject's weights, or null until a subject is chosen.
  SubjectGroup? get subjectGroup => switch (subjectGroupId) {
    final id? => gradingPolicy.subject(id),
    null => null,
  };

  /// The teacher's own rules (college, or any edited scheme). When set
  /// it replaces the DepEd policy and subject.
  final GradingScheme? customScheme;

  /// Grading periods the teacher has started; see `shownPeriodCount`.
  final int openPeriods;

  /// False until the teacher has picked a subject or their own scheme, so
  /// the weights aren't known yet.
  bool get hasGradingSetup => customScheme != null || subjectGroup != null;

  /// The rules this class is graded by. Before the subject is picked the
  /// DepEd weights are a stand-in: good for naming periods and categories,
  /// not for grades (see [hasGradingSetup]).
  GradingScheme get scheme {
    final policy = gradingPolicy;
    final deped = depEdScheme(
      policy,
      (subjectGroup ?? policy.subjects.first).weights,
    );
    return switch (customScheme) {
      // DepEd's categories with the teacher's weights: only the weights
      // are taken from what was saved.
      final custom? when custom.isDepEd => deped.withWeightsOf(custom),
      final custom? => custom,
      null => deped,
    };
  }

  /// Whether this is a DepEd or a college class. A class saved before
  /// classes had parts is college when it follows its own rules.
  TeachingLevel get level => switch (identity) {
    final i? => i.isCollege ? TeachingLevel.college : TeachingLevel.depEd,
    null => hasOwnRules ? TeachingLevel.college : TeachingLevel.depEd,
  };

  /// Whether the class's DepEd grading is still what [depEdStartFor] gave
  /// it, i.e. the teacher hasn't chosen anything else in Grades since.
  bool get hasStartingDepEdGrading {
    if (customScheme != null) return false;
    final grade = identity?.gradeLevel;
    if (grade == null) return identity == null && subjectGroupId == null;
    final start = depEdStartFor(grade, identity?.subject ?? '');
    return gradingPolicy.id == start.policyId &&
        subjectGroupId == start.subjectGroupId;
  }

  /// True when the class follows its own rules rather than DepEd's
  /// (college). DepEd rules with changed weights are still DepEd's.
  bool get hasOwnRules => customScheme?.isDepEd == false;

  /// Always sorted by student number.
  final List<Student> students;

  Student? studentByNumber(int number) {
    for (final s in students) {
      if (s.number == number) return s;
    }
    return null;
  }

  /// Smallest unused student number, or null when the class is full.
  int? get nextFreeNumber {
    final taken = {for (final s in students) s.number};
    for (var n = 1; n <= kMaxStudentNumber; n++) {
      if (!taken.contains(n)) return n;
    }
    return null;
  }

  /// Pairs each new name with the next unused number, filling gaps first.
  /// Names beyond the last free number are left out.
  List<Student> numberNewStudents(List<String> names) {
    final taken = {for (final s in students) s.number};
    final out = <Student>[];
    var n = 1;
    for (final name in names) {
      while (taken.contains(n)) {
        n++;
      }
      if (n > kMaxStudentNumber) break;
      out.add(Student(number: n, name: name));
      taken.add(n);
    }
    return out;
  }
}
