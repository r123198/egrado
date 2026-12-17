import 'package:egrado/domain/results_link.dart';
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/core/navigation.dart';
import 'package:egrado/ui/share/link_qr.dart';
import 'package:egrado/ui/share/share_results_view_model.dart';
import 'package:egrado/ui/students/student_contacts_view.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Opens one link's actions: give it to students, update it or stop it.
Future<void> showLinkSheet(BuildContext context, ResultsLink link) {
  final viewModel = context.read<ShareResultsViewModel>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => ChangeNotifierProvider.value(
      value: viewModel,
      child: _LinkSheet(initial: link, page: context),
    ),
  );
}

class _LinkSheet extends StatelessWidget {
  const _LinkSheet({required this.initial, required this.page});

  /// The link as it was when opened; the live one replaces it.
  final ResultsLink initial;

  /// The screen under the sheet, where messages are shown.
  final BuildContext page;

  void _closeAndSay(BuildContext context, String message) {
    Navigator.pop(context);
    if (page.mounted) showMessage(page, message);
  }

  Future<void> _copy(BuildContext context, ResultsLink link) async {
    await context.read<ShareResultsViewModel>().copy(link);
    if (context.mounted) {
      _closeAndSay(context, 'Link copied. Paste it in your group chat.');
    }
  }

  Future<void> _share(BuildContext buttonContext, ResultsLink link) async {
    final box = buttonContext.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    await buttonContext.read<ShareResultsViewModel>().share(
      link,
      origin: origin,
    );
  }

  Future<void> _email(BuildContext context, ResultsLink link) async {
    final viewModel = context.read<ShareResultsViewModel>();
    if (viewModel.emails.isEmpty) {
      Navigator.pop(context);
      if (!page.mounted) return;
      showMessage(page, "Add your students' emails first.");
      await openStudentContacts(page, viewModel.classId);
      return;
    }
    if (!await viewModel.email(link) && context.mounted) {
      _closeAndSay(context, Messages.noEmailApp);
    }
  }

  Future<void> _update(
    BuildContext context,
    ResultsLink link, {
    bool? showsAnswers,
  }) async {
    final ok = await context.read<ShareResultsViewModel>().update(
      link,
      showsAnswers: showsAnswers,
    );
    if (!context.mounted) return;
    if (ok && showsAnswers != null) return;
    _closeAndSay(
      context,
      ok ? 'Students now see the latest scores.' : Messages.linkFailed,
    );
  }

  Future<void> _stop(BuildContext context, ResultsLink link) async {
    final confirmed = await confirmAction(
      context,
      title: 'Stop this link?',
      message:
          'Students will no longer be able to open ${link.title}, and '
          'their results are removed from the internet. Your own scores '
          'stay in the app.',
      confirmLabel: 'Stop link',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final ok = await context.read<ShareResultsViewModel>().stop(link);
    if (context.mounted) {
      _closeAndSay(context, ok ? 'Link stopped.' : Messages.linkFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ShareResultsViewModel>();
    final link = viewModel.linkById(initial.id) ?? initial;
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final expired = viewModel.isExpired(link);
    final busy = viewModel.isBusy;
    final hasScores = viewModel.canUpdate(link);
    final canUpdate = hasScores && viewModel.canPublish;
    final emailCount = viewModel.emails.length;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Gap.m, 0, Gap.m, Gap.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(link.title, style: text.titleLarge),
          const SizedBox(height: Gap.xs),
          SelectableText(link.url, style: muted),
          const SizedBox(height: Gap.m),
          if (busy)
            const Padding(
              padding: EdgeInsets.all(Gap.m),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            if (!expired) ...[
              FilledButton.icon(
                icon: const Icon(Icons.copy),
                label: const Text('Copy link'),
                onPressed: () => _copy(context, link),
              ),
              const SizedBox(height: Gap.s),
              OutlinedButton.icon(
                icon: const Icon(Icons.qr_code_2),
                label: const Text('Show QR code'),
                onPressed: () => openFullScreen<void>(
                  context,
                  LinkQrPage(link: link, viewModel: viewModel),
                ),
              ),
              const SizedBox(height: Gap.s),
              Builder(
                builder: (buttonContext) => OutlinedButton.icon(
                  icon: const Icon(Icons.ios_share),
                  label: const Text('Send to a chat or app'),
                  onPressed: () => _share(buttonContext, link),
                ),
              ),
              const SizedBox(height: Gap.s),
              OutlinedButton.icon(
                icon: const Icon(Icons.mail_outline),
                label: Text(switch (emailCount) {
                  0 => 'Email students',
                  1 => 'Email 1 student',
                  _ => 'Email $emailCount students',
                }),
                onPressed: () => _email(context, link),
              ),
              if (viewModel.hasAnswers(link))
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show the correct answers'),
                  subtitle: Text(
                    'Keep off while other sections still take this test.',
                    style: muted,
                  ),
                  value: link.showsAnswers,
                  onChanged: viewModel.canPublish
                      ? (on) => _update(context, link, showsAnswers: on)
                      : null,
                ),
              const Divider(height: Gap.l),
            ],
            Text(
              !viewModel.canPublish
                  ? (expired
                        ? 'This link has expired. Updating links is part '
                              'of eGrado Pro.'
                        : 'Students see the scores as of '
                              '${linkDate(link.updatedAt)}. Updating links '
                              'is part of eGrado Pro.')
                  : !hasScores
                  ? 'There are no scores for this any more, so it can only '
                        'be stopped.'
                  : expired
                  ? 'This link has expired. Update it to use it again.'
                  : 'Students see the scores as of '
                        '${linkDate(link.updatedAt)}. '
                        'Update after you change any.',
              style: muted,
            ),
            if (canUpdate) ...[
              const SizedBox(height: Gap.s),
              OutlinedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Update scores'),
                onPressed: () => _update(context, link),
              ),
            ],
            const SizedBox(height: Gap.s),
            OutlinedButton.icon(
              icon: const Icon(Icons.link_off),
              label: const Text('Stop link'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.wrong,
                side: const BorderSide(color: AppColors.wrong, width: 2),
              ),
              onPressed: () => _stop(context, link),
            ),
          ],
        ],
      ),
    );
  }
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "Dec 11, 2026".
String linkDate(DateTime date) =>
    '${_months[date.month - 1]} ${date.day}, ${date.year}';
