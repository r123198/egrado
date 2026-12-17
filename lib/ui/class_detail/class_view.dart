import 'package:egrado/data/links/results_link_repository.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/ui/class_detail/class_view_model.dart';
import 'package:egrado/ui/core/loading_scaffold.dart';
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/core/navigation.dart';
import 'package:egrado/ui/exam/test_row.dart';
import 'package:egrado/ui/exam_form/exam_form_view.dart';
import 'package:egrado/ui/grades/grades_view.dart';
import 'package:egrado/ui/share/share_results_view.dart';
import 'package:egrado/ui/students/students_view.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/class_details_dialog.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:egrado/ui/widgets/plan.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ClassPage extends StatelessWidget {
  const ClassPage(this.classId, {super.key});

  final String classId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ClassViewModel(
        classId,
        context.read<ClassRepository>(),
        context.read<ExamRepository>(),
        linkRepository: context.read<ResultsLinkRepository>(),
      ),
      child: const _ClassView(),
    );
  }
}

class _ClassView extends StatelessWidget {
  const _ClassView();

  Future<void> _edit(BuildContext context, SchoolClass c) async {
    final viewModel = context.read<ClassViewModel>();
    final identity = await askClassIdentity(
      context,
      title: 'Edit class',
      confirmLabel: 'Save',
      initial: c.identity,
    );
    if (identity == null || !context.mounted) return;
    if (!await viewModel.updateIdentity(identity) && context.mounted) {
      showMessage(context, Messages.saveFailed);
    }
  }

  Future<void> _delete(BuildContext context, SchoolClass c) async {
    final viewModel = context.read<ClassViewModel>();
    final ok = await confirmAction(
      context,
      title: 'Delete ${c.name}?',
      message:
          'This removes the class, its students, and all test scores. '
          '${viewModel.hasLinks ? 'Its results links stop working. ' : ''}'
          'This cannot be undone.',
      confirmLabel: 'Delete class',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final navigator = Navigator.of(context);
    if (await viewModel.delete()) {
      navigator.pop();
    } else if (context.mounted) {
      showMessage(
        context,
        viewModel.hasLinks ? Messages.linkFailed : Messages.saveFailed,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ClassViewModel>();
    if (viewModel.loadFailed) return const LoadErrorScaffold();
    if (viewModel.isLoading) return const LoadingScaffold();
    final schoolClass = viewModel.schoolClass;
    if (schoolClass == null) return const Scaffold();
    final students = viewModel.studentCount;
    final canEdit = canEditClass(context, viewModel.classId);

    return Scaffold(
      appBar: PageAppBar(
        title: Text(schoolClass.name),
        actions: [
          MoreMenu(
            items: [
              if (canEdit)
                MoreMenuItem(
                  icon: Icons.edit_outlined,
                  label: 'Edit class',
                  onTap: () => _edit(context, schoolClass),
                ),
              MoreMenuItem(
                icon: Icons.delete_outline,
                label: 'Delete class',
                destructive: true,
                onTap: () => _delete(context, schoolClass),
              ),
            ],
          ),
        ],
      ),
      floatingActionButtonLocation: kContentFabLocation,
      floatingActionButton: canEdit
          ? MainActionButton(
              icon: Icons.add,
              label: 'New test',
              onPressed: () => openFullScreen<void>(
                context,
                ExamFormPage(classId: viewModel.classId),
              ),
            )
          : null,
      body: PageList(
        clearFab: canEdit,
        children: [
          ViewOnlyBanner(viewModel.classId),
          ListGroup(
            children: [
              ListRow(
                leading: const _RowIcon(Icons.groups_outlined),
                title: 'Students',
                subtitle: students == 0
                    ? 'Add your class list first'
                    : '$students in this class',
                chevron: true,
                onTap: () =>
                    openInTab<void>(context, StudentsPage(viewModel.classId)),
              ),
              ListRow(
                leading: const _RowIcon(Icons.table_view_outlined),
                title: 'Grades',
                subtitle: 'Scores and grades for each period',
                chevron: true,
                onTap: () =>
                    openInTab<void>(context, GradesPage(viewModel.classId)),
              ),
              ListRow(
                leading: const _RowIcon(Icons.send_outlined),
                title: 'Share results',
                subtitle: 'Send students a link to their scores',
                chevron: true,
                onTap: () => openInTab<void>(
                  context,
                  ShareResultsPage(viewModel.classId),
                ),
              ),
            ],
          ),
          const SectionTitle('Tests'),
          if (viewModel.exams.isEmpty)
            const EmptyState(
              icon: Icons.assignment_outlined,
              title: 'No tests yet',
              message: 'Make a test, print the sheets, then scan the papers.',
            )
          else
            ListGroup(
              children: [
                for (final overview in viewModel.exams)
                  TestRow(overview: overview, classSize: students),
              ],
            ),
        ],
      ),
    );
  }
}

class _RowIcon extends StatelessWidget {
  const _RowIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) =>
      Icon(icon, size: 34, color: AppColors.primary);
}
