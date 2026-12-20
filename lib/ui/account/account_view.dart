import 'package:egrado/data/accounts/account_deletion.dart';
import 'package:egrado/data/accounts/account_repository.dart';
import 'package:egrado/data/links/results_link_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/data/sync/sync_engine.dart';
import 'package:egrado/services/error_reporter.dart';
import 'package:egrado/services/support_service.dart';
import 'package:egrado/services/link_share_service.dart';
import 'package:flutter/foundation.dart';
import 'package:egrado/ui/shell/shell_view_model.dart';
import 'package:egrado/data/auth/auth_repository.dart';
import 'package:egrado/domain/access_control.dart';
import 'package:egrado/ui/admin/admin_accounts_view.dart';
import 'package:egrado/ui/account/account_view_model.dart';
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/core/navigation.dart';
import 'package:egrado/ui/grading_system/grading_system_view.dart';
import 'package:egrado/ui/onboarding/onboarding_view.dart';
import 'package:egrado/ui/setup_guide/setup_guide_view.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:egrado/domain/plan.dart';
import 'package:egrado/ui/pro/pro_view.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

/// The Account tab.
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AccountViewModel(
        context.read<AuthRepository>(),
        loadVersion: () async {
          final info = await PackageInfo.fromPlatform();
          return '${info.version} (${info.buildNumber})';
        },
        deletion: AccountDeletion(
          auth: context.read<AuthRepository>(),
          accounts: context.read<AccountRepository>(),
          links: context.read<ResultsLinkRepository>(),
          workspace: context.read<WorkspaceRepository>(),
          stopSync: () => context.read<SyncEngine?>()?.stop(),
        ),
        platformName: kIsWeb ? 'web' : defaultTargetPlatform.name,
      ),
      child: const _AccountView(),
    );
  }
}

class _AccountView extends StatelessWidget {
  const _AccountView();

  Future<void> _signOut(BuildContext context) async {
    final viewModel = context.read<AccountViewModel>();
    final ok = await confirmAction(
      context,
      title: 'Sign out?',
      message:
          'Your classes and scores stay safely on this phone. '
          'Sign in again to see them.',
      confirmLabel: 'Sign out',
    );
    if (!ok || !context.mounted) return;
    if (!await viewModel.signOut() && context.mounted) {
      showMessage(context, Messages.signOutFailed);
    }
  }

  Future<void> _sendFeedback(BuildContext context) async {
    final body = context.read<AccountViewModel>().feedbackBody;
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    try {
      await _support(context).sendFeedback(body, origin: origin);
    } on Exception catch (e, s) {
      ErrorReporter.report(e, s, reason: 'Feedback could not open');
      if (context.mounted) showMessage(context, Messages.feedbackFailed);
    }
  }

  static SupportService _support(BuildContext context) =>
      DeviceSupportService(context.read<LinkShareService>());

  Future<void> _openPrivacyPolicy(BuildContext context) async {
    if (!await _support(context).openPrivacyPolicy() && context.mounted) {
      showMessage(context, Messages.privacyPolicyFailed);
    }
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final viewModel = context.read<AccountViewModel>();
    final ok = await confirmAction(
      context,
      title: 'Delete your account?',
      message:
          'This deletes every class, student, test and score, on this '
          'phone and online, and stops every results link you shared. '
          'You will not be able to sign in with this account again.\n\n'
          'This cannot be undone.',
      confirmLabel: 'Delete my account',
      destructive: true,
    );
    if (!ok || !context.mounted) return;

    String? password;
    if (viewModel.deleteNeedsPassword) {
      password = await askForText(
        context,
        title: 'Type your password',
        message:
            'To make sure it is you, type the password you sign in '
            'with.',
        label: 'Password',
        confirmLabel: 'Delete my account',
        secret: true,
        destructive: true,
      );
      if (password == null || !context.mounted) return;
    }

    final outcome = await viewModel.deleteAccount(password: password);
    if (!context.mounted) return;
    switch (outcome) {
      case DeleteFailed(:final message):
        showMessage(context, message);
      case DeleteDone() || DeleteCancelled():
        break;
    }
  }

  void _openGuide(BuildContext context) {
    final shell = context.read<ShellViewModel>();
    openFullScreen<void>(
      context,
      Builder(
        builder: (guideContext) => SetupGuidePage(
          onDone: (classId) {
            Navigator.pop(guideContext);
            if (classId != null) shell.select(AppTab.classes);
          },
        ),
      ),
    );
  }

  void _showTour(BuildContext context) {
    openFullScreen<void>(
      context,
      Builder(
        builder: (tourContext) =>
            OnboardingPage(onDone: () => Navigator.pop(tourContext)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AccountViewModel>();
    final user = viewModel.user;
    final text = Theme.of(context).textTheme;
    final version = viewModel.version;
    // Null where no profile is provided (some tests): no admin tools then.
    final profile = context.watch<AccountProfile?>();
    final isAdmin = profile?.can(Permission.manageAccounts) ?? false;

    return Scaffold(
      appBar: PageAppBar(
        title: const Text('Account'),
        bottom: viewModel.isDeleting
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: PageList(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: AppColors.primary,
                child: Text(
                  viewModel.initials,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: Gap.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.displayName ?? user?.greetingName ?? 'Teacher',
                      style: text.titleLarge,
                    ),
                    if (user?.email case final email?)
                      Text(
                        email,
                        style: text.bodyLarge?.copyWith(
                          color: AppColors.inkMuted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.l),
          const SectionTitle('Plan'),
          ListGroup(children: [_PlanRow(profile)]),
          if (isAdmin) ...[
            const SizedBox(height: Gap.l),
            const SectionTitle('Admin'),
            ListGroup(
              children: [
                ListRow(
                  leading: const _RowIcon(Icons.manage_accounts_outlined),
                  title: 'Accounts and roles',
                  subtitle: 'Turn accounts off or on, give or remove roles',
                  chevron: true,
                  onTap: () =>
                      openInTab<void>(context, const AdminAccountsPage()),
                ),
              ],
            ),
          ],
          const SectionTitle('Settings'),
          ListGroup(
            children: [
              ListRow(
                leading: const _RowIcon(Icons.upload_file_outlined),
                title: 'Grading system',
                subtitle: "Upload your school's Excel grading sheet",
                chevron: true,
                onTap: () =>
                    openInTab<void>(context, const GradingSystemPage()),
              ),
              ListRow(
                leading: const _RowIcon(Icons.checklist),
                title: 'Setup guide',
                subtitle: 'Add a class step by step',
                chevron: true,
                onTap: () => _openGuide(context),
              ),
              ListRow(
                leading: const _RowIcon(Icons.help_outline),
                title: 'How eGrado works',
                subtitle: 'See the short tour',
                chevron: true,
                onTap: () => _showTour(context),
              ),
              ListRow(
                leading: const _RowIcon(Icons.chat_bubble_outline),
                title: 'Send feedback',
                subtitle: 'Tell us what went wrong or what would help',
                chevron: true,
                onTap: () => _sendFeedback(context),
              ),
              ListRow(
                leading: const _RowIcon(Icons.logout),
                title: 'Sign out',
                onTap: () => _signOut(context),
              ),
            ],
          ),
          const SectionTitle('Your account'),
          ListGroup(
            children: [
              ListRow(
                leading: const _RowIcon(Icons.privacy_tip_outlined),
                title: 'Privacy policy',
                subtitle: 'What eGrado keeps, and where',
                chevron: true,
                onTap: () => _openPrivacyPolicy(context),
              ),
              if (viewModel.canDeleteAccount)
                ListRow(
                  leading: const Icon(
                    Icons.delete_forever_outlined,
                    size: 30,
                    color: AppColors.wrong,
                  ),
                  title: viewModel.isDeleting
                      ? 'Deleting your account…'
                      : 'Delete my account',
                  subtitle: 'Removes your account and all its classes',
                  onTap: viewModel.isDeleting
                      ? null
                      : () => _deleteAccount(context),
                ),
            ],
          ),
          if (version != null) ...[
            const SizedBox(height: Gap.l),
            Text(
              'eGrado $version',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
            ),
          ],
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
      Icon(icon, size: 30, color: AppColors.primary);
}

/// Which plan the teacher is on, in plain words.
class _PlanRow extends StatelessWidget {
  const _PlanRow(this.profile);

  final AccountProfile? profile;

  @override
  Widget build(BuildContext context) {
    final pro = profile?.pro;
    final active = pro != null && pro.isActiveAt(DateTime.now());
    return ListRow(
      leading: const _RowIcon(Icons.workspace_premium_outlined),
      title: active ? 'eGrado Pro' : 'Free plan',
      subtitle: active
          ? (pro.isLifetime ? 'For life' : 'Until ${formatDay(pro.until)}')
          : 'Up to $kFreeClassLimit classes. See what Pro adds.',
      chevron: true,
      onTap: () => openProPage(context),
    );
  }
}
