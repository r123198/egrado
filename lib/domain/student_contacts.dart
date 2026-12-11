import 'package:egrado/domain/results_link.dart';

final _email = RegExp(r'^[^@\s,;]+@[^@\s,;]+\.[^@\s,;]+$');

/// Blank is fine: the student just has no email saved.
bool isEmailOrBlank(String text) {
  final trimmed = text.trim();
  return trimmed.isEmpty || _email.hasMatch(trimmed);
}

/// What is wrong with the IDs and emails as typed, in class-list order;
/// null when they can be saved.
String? contactsProblem(List<({String studentId, String email})> entries) {
  final seen = <String>{};
  for (final e in entries) {
    final id = normalizeStudentId(e.studentId);
    if (id.isNotEmpty && !seen.add(id)) {
      return 'Two students have the ID ${e.studentId.trim()}.';
    }
    if (!isEmailOrBlank(e.email)) {
      return '"${e.email.trim()}" is not a complete email address.';
    }
  }
  return null;
}

/// A pasted column, one line per student, e.g. copied from Excel. Blank
/// lines in the middle count (a student without one); those after the
/// last don't.
List<String> pastedColumn(String text) {
  final lines = [for (final l in text.split(RegExp(r'\r?\n'))) l.trim()];
  final last = lines.lastIndexWhere((l) => l.isNotEmpty);
  return lines.sublist(0, last + 1);
}
