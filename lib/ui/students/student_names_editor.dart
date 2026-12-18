import 'package:egrado/domain/school_class.dart';
import 'package:egrado/omr/sheet_layout.dart';
import 'package:egrado/ui/students/add_students_view_model.dart';
import 'package:egrado/ui/students/student_sources.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// The box for typing or pasting a list of students, the other ways to
/// fill it, and the students it makes. Needs an [AddStudentsViewModel]
/// above it.
class StudentNamesEditor extends StatefulWidget {
  const StudentNamesEditor({super.key});

  @override
  State<StudentNamesEditor> createState() => _StudentNamesEditorState();
}

class _StudentNamesEditorState extends State<StudentNamesEditor> {
  final _names = TextEditingController();

  @override
  void dispose() {
    _names.dispose();
    super.dispose();
  }

  /// Keeps the text box in step when the ViewModel changes the names
  /// (after a photo, a file, a copied class or pasted spreadsheet cells).
  void _mirror(String text) {
    if (_names.text == text) return;
    _names.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AddStudentsViewModel>();
    _mirror(viewModel.text);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'One student per line. Numbers are given in order.',
          style: textTheme.bodyLarge,
        ),
        const SizedBox(height: Gap.xs),
        Text(
          'To add a Student ID or email, put | between them, '
          'or paste the columns straight from Excel.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: Gap.m),
        TextField(
          controller: _names,
          minLines: 6,
          maxLines: 14,
          style: const TextStyle(fontSize: 22, height: 1.5),
          textCapitalization: TextCapitalization.words,
          onChanged: viewModel.updateNames,
          decoration: const InputDecoration(
            hintText:
                'Dela Cruz, Juan\n'
                'Santos, Maria | 2024-0002\n'
                'Reyes, Ana | 2024-0003 | ana@email.com',
          ),
        ),
        const SizedBox(height: Gap.s),
        const StudentSources(),
        ..._notices(viewModel),
        if (viewModel.preview case final added when added.isNotEmpty) ...[
          SectionTitle('Will be added (${added.length})'),
          for (final s in added) _PreviewRow(s),
        ],
      ],
    );
  }

  List<Widget> _notices(AddStudentsViewModel viewModel) {
    String lines(int n) => '$n ${n == 1 ? 'name' : 'names'}';
    final skipped = viewModel.skippedCount;
    final dropped = viewModel.droppedCount;
    return [
      if (viewModel.problem case final problem?)
        _notice(Icons.error_outline, '$problem Please fix it in the list.'),
      if (skipped > 0)
        _notice(
          Icons.info_outline,
          '${lines(skipped)} left out: already in this class or '
          'written twice.',
        ),
      if (dropped > 0)
        _notice(
          Icons.warning_amber_rounded,
          '${lines(dropped)} left out: a class can have up to '
          '$kMaxStudentNumber students.',
        ),
    ];
  }

  Widget _notice(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(top: Gap.m),
    child: NoticeBanner(icon: icon, text: text),
  );
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow(this.student);

  final Student student;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final contact = [
      if (student.studentId case final id?) 'ID $id',
      ?student.email,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.xs),
      child: Row(
        children: [
          NumberBadge(student.number),
          const SizedBox(width: Gap.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(student.name, style: textTheme.bodyLarge),
                if (contact.isNotEmpty)
                  Text(contact, style: textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
