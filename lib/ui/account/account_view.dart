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
      appBar: PageAppBar(title: const Text('Account')),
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
                leading: const _RowIcon(Icons.logout),
                title: 'Sign out',
                onTap: () => _signOut(context),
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
