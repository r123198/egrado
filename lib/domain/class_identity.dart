import 'package:meta/meta.dart';

/// Grade levels saved by earlier versions of the app, which kept them apart
/// from the section. New classes put both in [ClassIdentity.section].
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
}

/// What is taught and to whom: a subject and a section or block
/// ("Mathematics · Grade 7 – Sampaguita", "NCM 107 · BSN 2G"). A teacher
/// teaching one subject to several sections has one class for each.
@immutable
class ClassIdentity {
  const ClassIdentity({
    required this.subject,
    required this.section,
    this.gradeLevel,
  });

  /// The learning area or course ("Mathematics", "NCM 107").
  final String subject;

  /// The section or block ("Grade 7 – Sampaguita", "BSN 2G").
  final String section;

  /// Only on a class saved by an earlier version of the app.
  final GradeLevel? gradeLevel;

  /// [section], with the separately saved grade level in front if any.
  String get fullSection => switch (gradeLevel) {
    final level? => '${level.label} – $section',
    null => section,
  };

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
