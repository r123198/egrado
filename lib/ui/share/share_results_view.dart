import 'package:egrado/data/links/results_publisher.dart';
import 'package:egrado/domain/results_link.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/services/sheet_print_service.dart';
import 'package:egrado/services/link_share_service.dart';
import 'package:egrado/ui/core/loading_scaffold.dart';
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/share/link_sheet.dart';
import 'package:egrado/ui/share/share_results_view_model.dart';
import 'package:egrado/ui/students/student_contacts_view.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:egrado/ui/widgets/plan.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Where a teacher makes the links students open to see their results.
class ShareResultsPage extends StatelessWidget {
  const ShareResultsPage(this.classId, {super.key, this.scope});

  final String classId;

  /// What to share, when opened from one test.
  final LinkScope? scope;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => ShareResultsViewModel(
      classId: classId,
      publisher: context.read<ResultsPublisher>(),
      sharer: context.read<LinkShareService>(),
      wanted: scope,
      canPublish: hasProNow(context, listen: false),
    ),
    child: const _ShareView(),
  );
}

class _ShareView extends StatelessWidget {
  const _ShareView();

  Future<void> _create(BuildContext context) async {
    final viewModel = context.read<ShareResultsViewModel>();
    final link = await viewModel.create();
    if (!context.mounted) return;
    if (link == null) {
      showMessage(context, Messages.linkFailed);
    } else {
      await showLinkSheet(context, link);
    }
  }

  Future<void> _printCodes(BuildContext context, SchoolClass c) async {
    try {
      await context.read<SheetPrintService>().printAccessCards(c);
    } on PrintUnavailableException {
      if (context.mounted) showMessage(context, Messages.printUnavailable);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ShareResultsViewModel>();
    if (viewModel.loadFailed) return const LoadErrorScaffold();
    if (viewModel.isLoading) return const LoadingScaffold();
    final schoolClass = viewModel.schoolClass;
    if (schoolClass == null) return const Scaffold();
    final muted = Theme.of(context).textTheme.bodyLarge
        ?.copyWith(color: AppColors.inkMuted);

    return Scaffold(
      appBar: PageAppBar(title: const Text('Share results')),
      body: PageList(
        children: [
          Text(schoolClass.name, style: muted),
          const SizedBox(height: Gap.m),
          if (viewModel.students.isEmpty)
            const EmptyState(
              icon: Icons.groups_outlined,
              title: 'No students yet',
              message: 'Add your class list first.',
            )
          else if (viewModel.choices.isEmpty)
            const EmptyState(
              icon: Icons.assignment_outlined,
              title: 'No scores yet',
              message: 'Once a test or activity has scores, share it here.',
            )
          else ...[
            if (viewModel.wantedHasNoScores) ...[
              const NoticeBanner(
                icon: Icons.info_outline,
                text: 'That test has no checked papers to share yet.',
              ),
              const SizedBox(height: Gap.m),
            ],
            const _ScopePicker(),
            const SizedBox(height: Gap.s),
            Text(
              'Each student types their Student ID and personal code, and '
              'sees only their own results.',
              style: muted,
            ),
            const SizedBox(height: Gap.m),
            _MainButton(onCreate: () => _create(context)),
          ],
          if (viewModel.linksFailed) ...[
            const SizedBox(height: Gap.m),
            const NoticeBanner(
              icon: Icons.cloud_off_outlined,
              text:
                  "Your links can't be loaded. "
                  'Check your internet connection.',
            ),
          ],
          if (viewModel.links.isNotEmpty) ...[
            const SectionTitle('Your links'),
            ListGroup(
              children: [
                for (final link in viewModel.links) _LinkRow(link: link),
              ],
            ),
          ],
          if (viewModel.students.isNotEmpty) ...[
            const SectionTitle('What students need'),
            ListGroup(
              children: [
                ListRow(
                  leading: const Icon(
                    Icons.badge_outlined,
                    size: 34,
                    color: AppColors.primary,
                  ),
                  title: 'Student IDs and emails',
                  subtitle: viewModel.withoutId == 0
                      ? 'Every student has an ID'
                      : '${viewModel.withoutId} without an ID: they type '
                            'their class number instead',
                  chevron: true,
                  onTap: canEditClass(context, viewModel.classId)
                      ? () => openStudentContacts(context, viewModel.classId)
                      : () => showViewOnlyDialog(context),
                ),
                ListRow(
                  leading: const Icon(
                    Icons.key_outlined,
                    size: 34,
                    color: AppColors.primary,
                  ),
                  title: 'Personal codes',
                  subtitle: 'Print code cards to hand out',
                  chevron: true,
                  onTap: () => _printCodes(context, schoolClass),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ScopePicker extends StatelessWidget {
  const _ScopePicker();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ShareResultsViewModel>();
    return DropdownButtonFormField<LinkScope>(
      // Start over when the choices change under it.
      key: ValueKey((viewModel.choices.length, viewModel.scope)),
      initialValue: viewModel.scope,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'What students will see'),
      items: [
        for (final c in viewModel.choices)
          DropdownMenuItem(
            value: c.scope,
            child: Text(c.label, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: viewModel.isBusy
          ? null
          : (scope) {
              if (scope != null) viewModel.pick(scope);
            },
    );
  }
}

/// "Create link", or "Open this link" once there is one.
class _MainButton extends StatelessWidget {
  const _MainButton({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ShareResultsViewModel>();
    if (viewModel.isBusy) {
      return const Center(child: CircularProgressIndicator());
    }
    final existing = viewModel.linkFor(viewModel.scope);
    if (existing != null) {
      return FilledButton.icon(
        icon: const Icon(Icons.link),
        label: const Text('Open this link'),
        onPressed: () => showLinkSheet(context, existing),
      );
    }
    if (!viewModel.canPublish) {
      return const ProOnlyNotice(
        'Results links are part of eGrado Pro. Links you already made keep '
        'working until they expire.',
        offerPro: true,
      );
    }
    return FilledButton.icon(
      icon: const Icon(Icons.add_link),
      label: const Text('Create link'),
      onPressed: onCreate,
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.link});

  final ResultsLink link;

  @override
  Widget build(BuildContext context) {
    final expired = context.read<ShareResultsViewModel>().isExpired(link);
    return ListRow(
      leading: Icon(
        expired ? Icons.link_off : Icons.link,
        size: 34,
        color: expired ? AppColors.inkMuted : AppColors.primary,
      ),
      title: link.title,
      subtitle: expired
          ? 'Expired ${linkDate(link.expiresAt)}'
          : 'Scores from ${linkDate(link.updatedAt)}\n'
                'Works until ${linkDate(link.expiresAt)}',
      muted: expired,
      chevron: true,
      onTap: () => showLinkSheet(context, link),
    );
  }
}
