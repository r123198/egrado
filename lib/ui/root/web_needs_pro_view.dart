import 'package:egrado/ui/core/app_stores.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shown in the browser to a signed-in teacher without Pro. eGrado is a
/// phone app; the web app is part of Pro, which is bought in the app.
class WebNeedsProPage extends StatelessWidget {
  const WebNeedsProPage({
    super.key,
    required this.email,
    required this.onSignOut,
  });

  final String? email;
  final Future<void> Function() onSignOut;

  Future<void> _open(BuildContext context, Uri url) async {
    final opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      showMessage(
        context,
        'The store could not be opened. Search for '
        'eGrado in the App Store or Google Play.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: PageList(
          top: Gap.xl,
          children: [
            const EmptyState(
              icon: Icons.smartphone,
              title: 'Use eGrado on your phone',
              message:
                  'eGrado is an app for iPhone and Android. The web app is '
                  'part of Pro. Get the app for free, buy Pro inside it, '
                  'then sign in here again with the same account.',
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
              icon: Icons.apple,
              label: 'Download on the App Store',
              detail: 'iPhone and iPad',
              onPressed: () => _open(context, AppStores.appStore),
            ),
            const SizedBox(height: Gap.s),
            BigActionButton(
              icon: Icons.shop,
              label: 'Get it on Google Play',
              detail: 'Android phones and tablets',
              onPressed: () => _open(context, AppStores.googlePlay),
            ),
            const SizedBox(height: Gap.l),
            BigActionButton(
              icon: Icons.logout,
              label: 'Sign out',
              primary: false,
              onPressed: onSignOut,
            ),
          ],
        ),
      ),
    );
  }
}
