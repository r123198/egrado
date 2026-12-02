import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:flutter/material.dart';

/// Shown instead of the app when an admin has turned this account off.
/// Classes saved on this device stay where they are; they come back if
/// the account is turned on again.
class AccountDisabledPage extends StatelessWidget {
  const AccountDisabledPage({
    super.key,
    required this.email,
    required this.onSignOut,
  });

  final String? email;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: PageList(
          top: Gap.xl,
          children: [
            const EmptyState(
              icon: Icons.lock_outline,
              title: 'This account is turned off',
              message:
                  'An eGrado admin has turned this account off, so it '
                  'cannot be used for now. Your classes are not deleted. '
                  'Please contact your admin to turn it back on.',
            ),
            if (email case final email?) ...[
              const SizedBox(height: Gap.s),
              Text(
                'Signed in as $email',
                textAlign: TextAlign.center,
                style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
              ),
            ],
            const SizedBox(height: Gap.l),
            BigActionButton(
              icon: Icons.logout,
              label: 'Sign out',
              onPressed: onSignOut,
            ),
          ],
        ),
      ),
    );
  }
}
