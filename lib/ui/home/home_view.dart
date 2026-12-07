import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/domain/overviews.dart';
import 'package:egrado/ui/class_detail/class_view.dart';
import 'package:egrado/ui/core/loading_scaffold.dart';
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/core/navigation.dart';
import 'package:egrado/ui/home/home_view_model.dart';
import 'package:egrado/ui/widgets/class_details_dialog.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:egrado/ui/widgets/teaching_level_dialog.dart';
import 'package:egrado/ui/widgets/sync_badge.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// The Classes tab.
class ClassesPage extends StatelessWidget {
  const ClassesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => HomeViewModel(
        context.read<ClassRepository>(),
        context.read<WorkspaceRepository>(),
      ),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  Future<void> _addClass(BuildContext context) async {
    final viewModel = context.read<HomeViewModel>();
    // Asked once, before the first class; remembered when it is added.
    final chosenLevel = viewModel.needsLevel
        ? await askTeachingLevel(context)
        : null;
    if (!context.mounted) return;
    if (viewModel.needsLevel && chosenLevel == null) return;
    final level = chosenLevel ?? viewModel.level;
    final identity = await askClassIdentity(
      context,
      level: level,
      title: 'New class',
      confirmLabel: 'Add class',
    );
    if (identity == null || !context.mounted) return;
    final id = await viewModel.addClass(identity, chosenLevel: chosenLevel);
    if (!context.mounted) return;
    if (id == null) {
      showMessage(context, Messages.saveFailed);
      return;
    }
    await openInTab<void>(context, ClassPage(id));
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    if (viewModel.loadFailed) return const LoadErrorScaffold();
    if (viewModel.isLoading) return const LoadingScaffold();
    final classes = viewModel.classes;
    return Scaffold(
      appBar: PageAppBar(
        title: const Text('Classes'),
        actions: const [SyncBadge()],
      ),
      floatingActionButtonLocation: kContentFabLocation,
      floatingActionButton: MainActionButton(
        icon: Icons.add,
        label: 'Add a class',
        onPressed: () => _addClass(context),
      ),
      body: PageList(
        clearFab: true,
        children: [
          if (classes.isEmpty)
            const EmptyState(
              icon: Icons.groups_outlined,
              title: 'No classes yet',
              message: 'Add your first class to start checking papers.',
            )
          else
            ListGroup(
              children: [
                for (final c in classes)
                  ListRow(
                    title: c.name,
                    subtitle: _counts(c),
                    chevron: true,
                    onTap: () => openInTab<void>(context, ClassPage(c.id)),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  static String _counts(ClassOverview c) {
    final students = c.studentCount;
    final tests = c.testCount;
    return '$students ${students == 1 ? 'student' : 'students'}'
        '  ·  $tests ${tests == 1 ? 'test' : 'tests'}';
  }
}
