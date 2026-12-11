import 'package:egrado/data/links/results_publisher.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/domain/student_contacts.dart';
import 'package:egrado/services/sheet_print_service.dart';
import 'package:egrado/ui/core/loading_scaffold.dart';
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/core/navigation.dart';
import 'package:egrado/ui/students/students_view_model.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

Future<void> openStudentContacts(BuildContext context, String classId) =>
    openInTab<void>(context, StudentContactsPage(classId));

/// Every student's ID and email, to type in or paste from a spreadsheet.
class StudentContactsPage extends StatelessWidget {
  const StudentContactsPage(this.classId, {super.key});

  final String classId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => StudentsViewModel(
      classId,
      context.read<ClassRepository>(),
      context.read<SheetPrintService>(),
      publisher: context.read<ResultsPublisher>(),
    ),
    child: const _ContactsView(),
  );
}

class _ContactsView extends StatelessWidget {
  const _ContactsView();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<StudentsViewModel>();
    if (viewModel.loadFailed) return const LoadErrorScaffold();
    if (viewModel.isLoading) return const LoadingScaffold();
    final students = viewModel.students;
    return _ContactsForm(
      // A changed class list starts the form over.
      key: ValueKey(students.map((s) => s.number).join(',')),
      students: students,
    );
  }
}

class _ContactsForm extends StatefulWidget {
  const _ContactsForm({super.key, required this.students});

  final List<Student> students;

  @override
  State<_ContactsForm> createState() => _ContactsFormState();
}

class _ContactsFormState extends State<_ContactsForm> {
  late final _ids = [
    for (final s in widget.students)
      TextEditingController(text: s.studentId ?? ''),
  ];
  late final _emails = [
    for (final s in widget.students) TextEditingController(text: s.email ?? ''),
  ];

  bool _isSaving = false;

  @override
  void dispose() {
    for (final c in [..._ids, ..._emails]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _paste(String what, List<TextEditingController> fields) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _PasteDialog(what: what, count: fields.length),
    );
    if (text == null || !mounted) return;
    final lines = pastedColumn(text);
    if (lines.length != fields.length) {
      showMessage(
        context,
        'You pasted ${lines.length} lines for ${fields.length} students. '
        'Paste one line per student, in class-list order.',
      );
      return;
    }
    for (var i = 0; i < fields.length; i++) {
      fields[i].text = lines[i];
    }
    showMessage(context, 'Check that each $what is next to the right name.');
  }

  Future<void> _save() async {
    final problem = contactsProblem([
      for (var i = 0; i < _ids.length; i++)
        (studentId: _ids[i].text, email: _emails[i].text),
    ]);
    if (problem != null) {
      showMessage(context, problem);
      return;
    }
    final viewModel = context.read<StudentsViewModel>();
    setState(() => _isSaving = true);
    final saved = await viewModel.saveContacts({
      for (var i = 0; i < _ids.length; i++)
        widget.students[i].number: (
          studentId: _ids[i].text,
          email: _emails[i].text,
        ),
    });
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (saved) {
      final page = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      if (viewModel.linksOutOfDate) {
        page.showSnackBar(
          const SnackBar(content: Text(Messages.linksOutOfDate)),
        );
      }
    } else {
      showMessage(context, Messages.saveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final students = widget.students;
    return Scaffold(
      appBar: PageAppBar(title: const Text('Student IDs and emails')),
      body: PageList(
        children: [
          Text(
            'Students type their ID to open their results. Emails are only '
            'for sending them the link. Both can be left blank.',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: Gap.m),
          OutlinedButton.icon(
            icon: const Icon(Icons.content_paste),
            label: const Text('Paste a list of IDs'),
            onPressed: () => _paste('Student ID', _ids),
          ),
          const SizedBox(height: Gap.s),
          OutlinedButton.icon(
            icon: const Icon(Icons.content_paste),
            label: const Text('Paste a list of emails'),
            onPressed: () => _paste('email', _emails),
          ),
          const SizedBox(height: Gap.m),
          ListGroup(
            children: [
              for (var i = 0; i < students.length; i++)
                Padding(
                  padding: const EdgeInsets.all(Gap.m),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${students[i].number}. ${students[i].name}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: Gap.s),
                      TextField(
                        controller: _ids[i],
                        decoration: const InputDecoration(
                          labelText: 'Student ID',
                        ),
                        autocorrect: false,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: Gap.s),
                      TextField(
                        controller: _emails[i],
                        decoration: const InputDecoration(labelText: 'Email'),
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        textInputAction: TextInputAction.next,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: PinnedFooter(
        divider: true,
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _isSaving ? null : _save,
            child: Text(_isSaving ? 'Saving…' : 'Save'),
          ),
        ),
      ),
    );
  }
}

class _PasteDialog extends StatefulWidget {
  const _PasteDialog({required this.what, required this.count});

  final String what;
  final int count;

  @override
  State<_PasteDialog> createState() => _PasteDialogState();
}

class _PasteDialogState extends State<_PasteDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Paste a list of ${widget.what}s'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Copy the column from Excel: one line for each of your '
            '${widget.count} students, in class-list order.',
          ),
          const SizedBox(height: Gap.m),
          TextField(controller: _text, minLines: 4, maxLines: 8),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _text.text),
        child: const Text('Fill in'),
      ),
    ],
  );
}
