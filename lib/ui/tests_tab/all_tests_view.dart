import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/domain/overviews.dart';
import 'package:egrado/ui/core/loading_scaffold.dart';
import 'package:egrado/ui/core/navigation.dart';
import 'package:egrado/ui/exam/test_row.dart';
import 'package:egrado/ui/exam_form/exam_form_view.dart';
import 'package:egrado/ui/shell/shell_view_model.dart';
import 'package:egrado/ui/tests_tab/all_tests_view_model.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:egrado/ui/widgets/plan.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// The Tests tab — where a teacher lands after signing in.
class AllTestsPage extends StatelessWidget {
  const AllTestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AllTestsViewModel(
        context.read<ExamRepository>(),
        context.read<ClassRepository>(),
      ),
      child: const _AllTestsView(),
    );
  }
}

class _AllTestsView extends StatelessWidget {
  const _AllTestsView();

  Future<void> _newTest(BuildContext context) async {
    final viewModel = context.read<AllTestsViewModel>();
    final plan = planOf(context, listen: false);
    // Only classes that can be changed take new tests.
    final classes = [
      for (final c in viewModel.classes)
        if (plan.canEdit(c.id)) c,
    ];
    if (classes.isEmpty) {
      await showViewOnlyDialog(context);
      return;
    }
    final classId = classes.length == 1
        ? classes.single.id
        : await showModalBottomSheet<String>(
            context: context,
            isScrollControlled: true,
            builder: (_) => _ClassChooser(classes: classes),
          );
    if (classId == null || !context.mounted) return;
    await openFullScreen<void>(context, ExamFormPage(classId: classId));
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AllTestsViewModel>();
    if (viewModel.loadFailed) return const LoadErrorScaffold();
    if (viewModel.isLoading) return const LoadingScaffold();
    final tests = viewModel.tests;
    final hasClasses = viewModel.hasClasses;

    return Scaffold(
      appBar: PageAppBar(title: const Text('My tests')),
      floatingActionButtonLocation: kContentFabLocation,
      floatingActionButton: hasClasses
          ? MainActionButton(
              icon: Icons.add,
              label: 'New test',
              onPressed: () => _newTest(context),
            )
          : null,
      body: PageList(
        clearFab: hasClasses,
        children: [
          if (!hasClasses) ...[
            const EmptyState(
              icon: Icons.groups_outlined,
              title: 'Start with a class',
              message: 'Add a class and its students first.',
            ),
            FilledButton.icon(
              icon: const Icon(Icons.groups_outlined),
              label: const Text('Go to Classes'),
              onPressed: () =>
                  context.read<ShellViewModel>().select(AppTab.classes),
            ),
          ] else if (tests.isEmpty)
            const EmptyState(
              icon: Icons.assignment_outlined,
              title: 'No tests yet',
              message: 'Make a test, print the sheets, then scan the papers.',
            )
          else
            ListGroup(
              children: [
                for (final overview in tests)
                  TestRow(overview: overview, showClass: true),
              ],
            ),
        ],
      ),
    );
  }
}

class _ClassChooser extends StatelessWidget {
  const _ClassChooser({required this.classes});

  final List<ClassOverview> classes;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(Gap.m, 0, Gap.m, Gap.xl),
        children: [
          Text(
            'Which class is this test for?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: Gap.m),
          ListGroup(
            children: [
              for (final c in classes)
                ListRow(
                  title: c.name,
                  subtitle:
                      '${c.studentCount} '
                      '${c.studentCount == 1 ? 'student' : 'students'}',
                  onTap: () => Navigator.pop(context, c.id),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
