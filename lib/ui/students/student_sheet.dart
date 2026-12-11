import 'package:egrado/domain/access_code.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';

enum StudentAction { rename, changeId, newCode, remove }

/// One student's details, and what the teacher can change. Pops the
/// chosen [StudentAction].
class StudentSheet extends StatelessWidget {
  const StudentSheet({super.key, required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    final id = student.studentId;
    final code = student.accessCode;
    final email = student.email;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Gap.m, 0, Gap.m, Gap.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${student.number}.  ${student.name}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: Gap.s),
            _Detail('Student ID', id ?? 'Not added yet', muted: id == null),
            if (code != null) _Detail('Personal code', formatAccessCode(code)),
            if (email != null) _Detail('Email', email),
            const SizedBox(height: Gap.m),
            _action(
              context,
              StudentAction.changeId,
              Icons.badge_outlined,
              id == null ? 'Add student ID' : 'Change student ID',
            ),
            _action(
              context,
              StudentAction.rename,
              Icons.edit_outlined,
              'Change name',
            ),
            _action(
              context,
              StudentAction.newCode,
              Icons.key_outlined,
              'Give a new code',
            ),
            _action(
              context,
              StudentAction.remove,
              Icons.person_remove_outlined,
              'Remove from class',
              destructive: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _action(
    BuildContext context,
    StudentAction action,
    IconData icon,
    String label, {
    bool destructive = false,
  }) => Padding(
    padding: const EdgeInsets.only(top: Gap.s),
    child: OutlinedButton.icon(
      icon: Icon(icon),
      label: Text(label),
      style: destructive
          ? OutlinedButton.styleFrom(
              foregroundColor: AppColors.wrong,
              side: const BorderSide(color: AppColors.wrong, width: 2),
            )
          : null,
      onPressed: () => Navigator.pop(context, action),
    ),
  );
}

class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value, {this.muted = false});

  final String label;
  final String value;

  /// For a value that isn't there yet.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final label = text.bodyLarge?.copyWith(color: AppColors.inkMuted);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.xs),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: Gap.s,
        children: [
          Text(this.label, style: label),
          SelectableText(value, style: muted ? label : text.titleMedium),
        ],
      ),
    );
  }
}
