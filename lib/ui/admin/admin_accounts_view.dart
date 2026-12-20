import 'package:egrado/data/accounts/account_repository.dart';
import 'package:egrado/domain/access_control.dart';
import 'package:egrado/domain/plan.dart';
import 'package:egrado/ui/admin/admin_accounts_view_model.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Admin → Accounts: every eGrado account, its roles, and on/off.
class AdminAccountsPage extends StatelessWidget {
  const AdminAccountsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AdminAccountsViewModel(
        context.read<AccountRepository>(),
        context.read<AccountProfile>(),
      ),
      child: const _AdminAccountsView(),
    );
  }
}

class _AdminAccountsView extends StatelessWidget {
  const _AdminAccountsView();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AdminAccountsViewModel>();
    final accounts = viewModel.visible;
    return Scaffold(
      appBar: PageAppBar(title: const Text('Accounts')),
      body: PageList(
        children: [
          TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              labelText: 'Search by name or email',
            ),
            onChanged: viewModel.search,
          ),
          const SizedBox(height: Gap.s),
          Wrap(
            spacing: Gap.xs,
            runSpacing: Gap.xs,
            children: [
              for (final filter in AccountFilter.values)
                ChoiceChip(
                  label: Text(filter.label),
                  selected: viewModel.filter == filter,
                  onSelected: (_) => viewModel.showOnly(filter),
                ),
            ],
          ),
          const SizedBox(height: Gap.m),
          if (viewModel.loadFailed)
            const EmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'Accounts could not be loaded',
              message:
                  'Check the internet connection, and that this account '
                  'is still an admin.',
            )
          else if (viewModel.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (accounts.isEmpty)
            const EmptyState(
              icon: Icons.person_search_outlined,
              title: 'No accounts match',
              message: 'Try another name, email or filter.',
            )
          else ...[
            SectionTitle(
              '${accounts.length} of ${viewModel.totalCount} accounts',
            ),
            ListGroup(
              children: [
                for (final account in accounts)
                  ListRow(
                    leading: _AccountAvatar(account),
                    title: viewModel.isSelf(account)
                        ? '${account.label} (you)'
                        : account.label,
                    subtitle: _summary(account),
                    status: account.disabled ? const _OffBadge() : null,
                    chevron: true,
                    onTap: () => _openAccount(context, account),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static String _summary(AccountProfile account) {
    final roles = [
      for (final role in Role.values)
        if (account.roles.contains(role)) role.label,
    ].join(' · ');
    final seen = account.lastActiveAt;
    return [
      if (account.email != null && account.email != account.label)
        account.email!,
      roles.isEmpty ? 'No roles' : roles,
      if (seen != null) 'Last active ${formatDay(seen)}',
    ].join('\n');
  }

  static Future<void> _openAccount(
    BuildContext context,
    AccountProfile account,
  ) {
    final viewModel = context.read<AdminAccountsViewModel>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: viewModel,
        child: _AccountSheet(account.uid),
      ),
    );
  }
}

/// "28 Nov 2026".
String formatDay(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final local = date.toLocal();
  return '${local.day} ${months[local.month - 1]} ${local.year}';
}

class _AccountSheet extends StatelessWidget {
  const _AccountSheet(this.uid);

  final String uid;

  Future<void> _report(BuildContext context, Future<String?> change) async {
    final problem = await change;
    if (problem != null && context.mounted) showMessage(context, problem);
  }

  Future<void> _setOff(
    BuildContext context,
    AccountProfile account, {
    required bool off,
  }) async {
    final viewModel = context.read<AdminAccountsViewModel>();
    if (off) {
      final ok = await confirmAction(
        context,
        title: 'Turn off ${account.label}?',
        message:
            'They will be stopped from using eGrado until an admin turns '
            'the account back on. Nothing is deleted.',
        confirmLabel: 'Turn off',
        destructive: true,
      );
      if (!ok || !context.mounted) return;
    }
    await _report(context, viewModel.setDisabled(account, off: off));
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AdminAccountsViewModel>();
    final account = viewModel.find(uid);
    if (account == null) return const SizedBox(height: 120);
    final text = Theme.of(context).textTheme;
    final self = viewModel.isSelf(account);
    final busy = viewModel.isBusy(account);
    final locked = self || busy;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Gap.m, 0, Gap.m, Gap.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(account.label, style: text.titleLarge),
            if (account.email case final email?)
              Text(
                email,
                style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
              ),
            if (self) ...[
              const SizedBox(height: Gap.s),
              const NoticeBanner(
                icon: Icons.info_outline,
                text:
                    'This is your own account. Another admin has to change '
                    'its roles or turn it off, so no one gets locked out.',
              ),
            ],
            const SizedBox(height: Gap.m),
            const SectionTitle('Roles'),
            for (final role in Role.values)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(role.label),
                subtitle: Text(role.description),
                value: account.roles.contains(role),
                onChanged: locked
                    ? null
                    : (granted) => _report(
                        context,
                        viewModel.setRole(account, role, granted),
                      ),
              ),
            const SizedBox(height: Gap.s),
            const SectionTitle('Access'),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Account turned on'),
              subtitle: Text(
                account.disabled
                    ? 'Turned off: this person cannot use eGrado.'
                    : 'This person can use eGrado.',
              ),
              value: !account.disabled,
              onChanged: locked
                  ? null
                  : (on) => _setOff(context, account, off: !on),
            ),
            if (viewModel.canManagePlans) ...[
              const SizedBox(height: Gap.s),
              const SectionTitle('Plan'),
              _ProControl(account: account, locked: locked),
            ],
            if (busy) const LinearProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

/// Gives or takes away admin-given Pro. Paid Pro is shown, not changed.
class _ProControl extends StatelessWidget {
  const _ProControl({required this.account, required this.locked});

  final AccountProfile account;
  final bool locked;

  Future<void> _give(BuildContext context) async {
    final viewModel = context.read<AdminAccountsViewModel>();
    final today = DateTime.now();
    final current = account.pro;
    final suggested = current != null && current.isActiveAt(today)
        ? current.until
        : kFoundingPriceEnds.isAfter(today)
        ? kFoundingPriceEnds
        : DateTime(today.year + 1, today.month, today.day);
    final lastDay = await showDatePicker(
      context: context,
      helpText: 'Pro lasts until the end of',
      initialDate: suggested,
      firstDate: today,
      lastDate: DateTime(today.year + 3, today.month, today.day),
    );
    if (lastDay == null || !context.mounted) return;
    final problem = await viewModel.setPro(account, lastDay: lastDay);
    if (problem != null && context.mounted) showMessage(context, problem);
  }

  Future<void> _takeAway(BuildContext context) async {
    final viewModel = context.read<AdminAccountsViewModel>();
    final ok = await confirmAction(
      context,
      title: 'Take away Pro from ${account.label}?',
      message:
          'They go back to the free plan. Nothing is deleted, and links '
          'they already made keep working until they expire.',
      confirmLabel: 'Take away Pro',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final problem = await viewModel.setPro(account, lastDay: null);
    if (problem != null && context.mounted) showMessage(context, problem);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final pro = account.pro;
    final active = pro != null && pro.isActiveAt(now);
    final paid = active && pro.isPaid;
    final subtitle = switch (pro) {
      _ when paid && pro.isLifetime =>
        'Bought for life. It can\'t be changed here.',
      _ when paid =>
        'Paid through their subscription until '
            '${formatDay(pro.until)}. Only the subscription can change it.',
      final p? when active => 'Given by an admin until ${formatDay(p.until)}.',
      final p? => 'Free plan. Pro ended ${formatDay(p.until)}.',
      null => 'Free plan: up to $kFreeClassLimit classes, no results links.',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('eGrado Pro'),
          subtitle: Text(subtitle),
          value: active,
          onChanged: locked || paid
              ? null
              : (on) => on ? _give(context) : _takeAway(context),
        ),
        if (active && !paid)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.event_outlined),
              label: const Text('Change end date'),
              onPressed: locked ? null : () => _give(context),
            ),
          ),
      ],
    );
  }
}

class _AccountAvatar extends StatelessWidget {
  const _AccountAvatar(this.account);

  final AccountProfile account;

  @override
  Widget build(BuildContext context) {
    final isAdmin = account.roles.contains(Role.admin);
    return CircleAvatar(
      backgroundColor: account.disabled
          ? AppColors.line
          : isAdmin
          ? AppColors.primary
          : AppColors.primarySoft,
      child: Icon(
        isAdmin ? Icons.admin_panel_settings_outlined : Icons.person_outline,
        color: isAdmin && !account.disabled ? Colors.white : AppColors.primary,
      ),
    );
  }
}

class _OffBadge extends StatelessWidget {
  const _OffBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.wrongSoft,
      borderRadius: BorderRadius.circular(8),
    ),
    child: const Text(
      'Off',
      style: TextStyle(color: AppColors.wrong, fontWeight: FontWeight.w700),
    ),
  );
}
