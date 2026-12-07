import 'package:egrado/grading/grading_policy.dart';
import 'package:meta/meta.dart';

/// The DepEd grade levels a class can be in.
enum GradeLevel {
  kinder('Kinder'),
  grade1('Grade 1'),
  grade2('Grade 2'),
  grade3('Grade 3'),
  grade4('Grade 4'),
  grade5('Grade 5'),
  grade6('Grade 6'),
  grade7('Grade 7'),
  grade8('Grade 8'),
  grade9('Grade 9'),
  grade10('Grade 10'),
  grade11('Grade 11'),
  grade12('Grade 12');

  const GradeLevel(this.label);

  final String label;

  /// Senior High School (Grades 11 and 12).
  bool get isSeniorHigh => this == grade11 || this == grade12;
}

/// Who a class is and what is taught to them: a DepEd grade level,
/// section and subject ("Grade 7 – Sampaguita · Mathematics"), or a
/// college subject and block ("NCM 107 · BSN 2G"). A teacher teaching one
/// subject to several sections or blocks has one class for each.
@immutable
class ClassIdentity {
  const ClassIdentity({
    required this.subject,
    required this.section,
    this.gradeLevel,
  });

  /// A DepEd class: [gradeLevel], [section] and [subject].
  const ClassIdentity.depEd({
    required GradeLevel this.gradeLevel,
    required this.section,
    required this.subject,
  });

  /// A college class: [subject] taught to [block].
  const ClassIdentity.college({required this.subject, required String block})
    : section = block,
      gradeLevel = null;

  /// The learning area or course ("Mathematics", "NCM 107").
  final String subject;

  /// The DepEd section ("Sampaguita") or the college block ("BSN 2G").
  final String section;

  /// The DepEd grade level; null for a college class.
  final GradeLevel? gradeLevel;

  bool get isCollege => gradeLevel == null;

  /// Every part is filled in.
  bool get isComplete => subject.trim().isNotEmpty && section.trim().isNotEmpty;

  /// How the class is listed and printed on answer sheets.
  String get name => switch (gradeLevel) {
    final level? => '${level.label} – ${section.trim()} · ${subject.trim()}',
    null => '${subject.trim()} · ${section.trim()}',
  };

  ClassIdentity trimmed() => ClassIdentity(
    subject: subject.trim(),
    section: section.trim(),
    gradeLevel: gradeLevel,
  );

  @override
  bool operator ==(Object other) =>
      other is ClassIdentity &&
      other.subject == subject &&
      other.section == section &&
      other.gradeLevel == gradeLevel;

  @override
  int get hashCode => Object.hash(subject, section, gradeLevel);
}

/// The learning areas offered as suggestions for a DepEd class. A teacher
/// may type any other subject.
const kDepEdLearningAreas = [
  'Araling Panlipunan',
  'English',
  'EPP',
  'Filipino',
  'GMRC',
  'Makabansa',
  'MAPEH',
  'Mathematics',
  'Science',
  'TLE',
  'Values Education',
];

/// Learning areas DO 015 s. 2026 Table 9 weights 20/50/30 ("core").
const _coreAreas = {
  'araling panlipunan',
  'ap',
  'english',
  'filipino',
  'math',
  'mathematics',
  'science',
  'gmrc',
  'values education',
  've',
  'esp',
  'edukasyon sa pagpapakatao',
  'makabansa',
};

/// Learning areas DO 015 s. 2026 Table 9 weights 20/60/20.
const _mapehTleAreas = {
  'mapeh',
  'music',
  'arts',
  'music and arts',
  'pe',
  'physical education',
  'health',
  'pe and health',
  'epp',
  'tle',
  'epp/tle',
};

/// The DepEd grading a new class starts with, from its grade level and
/// subject. [subjectGroupId] is null when the subject alone doesn't say
/// which weights apply (Senior High strands, Kinder, Grade 1, a subject
/// not in Table 9): the teacher then picks it in Grades.
typedef DepEdStart = ({String policyId, String? subjectGroupId});

DepEdStart depEdStartFor(GradeLevel level, String subject) {
  // Grade 12 keeps DO 8's weights in SY 2026-2027 (DO 015 s. 2026 para 49).
  if (level == GradeLevel.grade12) {
    return (policyId: grade12Sy2026.id, subjectGroupId: null);
  }
  final inTable9 =
      level.index >= GradeLevel.grade2.index &&
      level.index <= GradeLevel.grade10.index;
  final area = subject.trim().toLowerCase();
  final group = !inTable9
      ? null
      : _coreAreas.contains(area)
      ? 'core'
      : _mapehTleAreas.contains(area)
      ? 'mapeh_tle'
      : null;
  return (policyId: do015Sy2026.id, subjectGroupId: group);
}
