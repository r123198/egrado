import 'package:egrado/data/links/results_publisher.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/domain/access_code.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/services/sheet_print_service.dart';
import 'package:egrado/ui/core/action_outcome.dart';
import 'package:egrado/ui/core/loading_scaffold.dart';
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/core/navigation.dart';
import 'package:egrado/ui/students/add_students_view.dart';
import 'package:egrado/ui/students/student_contacts_view.dart';
import 'package:egrado/ui/students/students_view_model.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class StudentsPage extends StatelessWidget {
  const StudentsPage(this.classId, {super.key});

  final String classId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => StudentsViewModel(
        classId,
        context.read<ClassRepository>(),
        context.read<SheetPrintService>(),
        publisher: context.read<ResultsPublisher>(),
      ),
      child: const _StudentsView(),
    );
  }
}

enum _StudentAction { rename, newCode, remove }

class _StudentsView extends StatelessWidget {
  const _StudentsView();

  Future<void> _edit(BuildContext context, Student s) async {
    final viewModel = context.read<StudentsViewModel>();
    final action = await showModalBottomSheet<_StudentAction>(
      context: context,
      builder: (_) => _StudentActions(student: s),
    );
    if (action == null || !context.mounted) return;
    final bool ok;
    switch (action) {
      case _StudentAction.rename:
        final name = await askForText(
          context,
          title: 'Student ${s.number}',
          label: 'Full name',
          initial: s.name,
        );
        if (name == null) return;
        ok = await viewModel.rename(s.number, name);
      case _StudentAction.newCode:
        final confirmed = await confirmAction(
          context,
          title: 'Give ${s.name} a new code?',
          message: switch (s.accessCode) {
            final old? =>
              'The old code ${formatAccessCode(old)} will stop working. '
                  'Hand the student their new code.',
            null => 'Hand the student their new code.',
          },
          confirmLabel: 'Give new code',
        );
        if (!confirmed) return;
        ok = await viewModel.replaceCode(s.number);
      case _StudentAction.remove:
        final confirmed = await confirmAction(
          context,
          title: 'Remove ${s.name}?',
          message:
              'Scores already saved for number ${s.number} are kept, '
              'but will show without a name.',
          confirmLabel: 'Remove',
          destructive: true,
        );
        if (!confirmed) return;
        ok = await viewModel.remove(s.number);
    }
    if (!context.mounted) return;
    if (!ok) {
      showMessage(context, Messages.saveFailed);
    } else if (viewModel.linksOutOfDate && action != _StudentAction.rename) {
      showMessage(context, Messages.linksOutOfDate);
    }
  }

  Future<void> _printCards(BuildContext context) async {
    final outcome = await context.read<StudentsViewModel>().printCodeCards();
    if (outcome == ActionOutcome.unavailable && context.mounted) {
      showMessage(context, Messages.printUnavailable);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<StudentsViewModel>();
    if (viewModel.loadFailed) return const LoadErrorScaffold();
    if (viewModel.isLoading) return const LoadingScaffold();
    final students = viewModel.students;
    final canAdd = !viewModel.isFull;
    return Scaffold(
      appBar: PageAppBar(
        title: const Text('Students'),
        actions: [
          if (students.isNotEmpty)
            MoreMenu(
              items: [
                MoreMenuItem(
                  icon: Icons.key_outlined,
                  label: 'Print code cards',
                  onTap: () => _printCards(context),
                ),
                MoreMenuItem(
                  icon: Icons.badge_outlined,
                  label: 'Student IDs and emails',
                  onTap: () => openStudentContacts(context, viewModel.classId),
                ),
              ],
            ),
        ],
      ),
      floatingActionButtonLocation: kContentFabLocation,
      floatingActionButton: canAdd
          ? MainActionButton(
              icon: Icons.person_add_alt_1_outlined,
              label: 'Add students',
              onPressed: () =>
                  openInTab<void>(context, AddStudentsPage(viewModel.classId)),
            )
          : null,
      body: PageList(
        clearFab: canAdd,
        children: [
          if (students.isEmpty)
            const EmptyState(
              icon: Icons.groups_outlined,
              title: 'No students yet',
              message:
                  'Add your class list once. Each student shades their '
                  'number on the answer sheet, so scores land under their '
                  'name by themselves.',
            )
          else
            ListGroup(
              children: [
                for (final s in students)
                  ListRow(
                    leading: NumberBadge(s.number),
                    title: s.name,
                    subtitle: switch (s.accessCode) {
                      final code? => 'Code  ${formatAccessCode(code)}',
                      null => null,
                    },
                    onTap: () => _edit(context, s),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _StudentActions extends StatelessWidget {
  const _StudentActions({required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Gap.m, 0, Gap.m, Gap.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${student.number}.  ${student.name}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: Gap.m),
            OutlinedButton.icon(
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Change name'),
              onPressed: () => Navigator.pop(context, _StudentAction.rename),
            ),
            const SizedBox(height: Gap.s),
            OutlinedButton.icon(
              icon: const Icon(Icons.key_outlined),
              label: const Text('Give a new code'),
              onPressed: () => Navigator.pop(context, _StudentAction.newCode),
            ),
            const SizedBox(height: Gap.s),
            OutlinedButton.icon(
              icon: const Icon(Icons.person_remove_outlined),
              label: const Text('Remove from class'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.wrong,
                side: const BorderSide(color: AppColors.wrong, width: 2),
              ),
              onPressed: () => Navigator.pop(context, _StudentAction.remove),
            ),
          ],
        ),
      ),
    );
  }
}
