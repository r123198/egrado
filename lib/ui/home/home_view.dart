import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/domain/overviews.dart';
import 'package:egrado/domain/plan.dart';
import 'package:egrado/ui/class_detail/class_view.dart';
import 'package:egrado/ui/core/loading_scaffold.dart';
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/core/navigation.dart';
import 'package:egrado/ui/home/home_view_model.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/class_details_dialog.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:egrado/ui/widgets/plan.dart';
import 'package:egrado/ui/widgets/sync_badge.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// The Classes tab.
class ClassesPage extends StatelessWidget {
  const ClassesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => HomeViewModel(context.read<ClassRepository>()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  Future<void> _addClass(BuildContext context) async {
    final viewModel = context.read<HomeViewModel>();
    final plan = planOf(context, listen: false).state;
    if (!viewModel.canAddClass(plan)) {
      await showClassLimitDialog(context);
      return;
    }
    final identity = await askClassIdentity(
      context,
      title: 'New class',
      confirmLabel: 'Add class',
    );
    if (identity == null || !context.mounted) return;
    final id = await viewModel.addClass(identity, plan: plan);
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
    final plan = planOf(context);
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
          if (plan.mustChoose) ...[
            const ProOnlyNotice(
              'You have more classes than the free plan allows. Choose the '
              '$kFreeClassLimit you want to keep editing; the rest stay '
              'view-only.',
            ),
            const SizedBox(height: Gap.s),
            FilledButton.icon(
              icon: const Icon(Icons.checklist),
              label: const Text('Choose classes to edit'),
              onPressed: () => openKeepClasses(context),
            ),
            const SizedBox(height: Gap.m),
          ] else if (plan.onWeb && !plan.hasPro && classes.isNotEmpty) ...[
            const ProOnlyNotice(
              'View-only in the browser. Editing here is part of eGrado '
              'Pro; edit in the eGrado app on your phone.',
              offerPro: true,
            ),
            const SizedBox(height: Gap.m),
          ] else if (!plan.hasPro && classes.isNotEmpty) ...[
            Text(
              plan.hasViewOnly
                  ? 'Free plan · $kFreeClassLimit classes can be edited'
                  : freeClassesLabel(classes.length),
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: AppColors.inkMuted),
            ),
            if (plan.hasViewOnly)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  icon: const Icon(Icons.checklist),
                  label: const Text('Change which ones'),
                  onPressed: () => openKeepClasses(context),
                ),
              ),
            const SizedBox(height: Gap.s),
          ],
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
                    status: plan.canEdit(c.id) ? null : const _ViewOnlyBadge(),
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

class _ViewOnlyBadge extends StatelessWidget {
  const _ViewOnlyBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.primarySoft,
      borderRadius: BorderRadius.circular(8),
    ),
    child: const Text(
      'View-only',
      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
    ),
  );
}
