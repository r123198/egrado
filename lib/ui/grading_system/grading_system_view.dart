import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:flutter/material.dart';

/// Settings screen for the school's grading system.
class GradingSystemPage extends StatelessWidget {
  const GradingSystemPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: PageAppBar(title: const Text('Grading system')),
    body: const PageList(children: [GradingUploadPanel()]),
  );
}

/// Where a teacher will upload the Excel sheet their school grades with.
/// Only the interface for now: tapping says the feature is coming.
class GradingUploadPanel extends StatelessWidget {
  const GradingUploadPanel({super.key});

  /// A dialog, not a snack bar, which would cover the guide's button.
  Future<void> _comingSoon(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Feature coming soon'),
      content: const Text(
        "Uploading your school's grading sheet isn't ready yet.",
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Upload the Excel file (.xlsx) your school uses, and eGrado '
            'will grade the same way.',
            style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Gap.m),
          OutlinedButton(
            onPressed: () => _comingSoon(context),
            child: const Text('Upload Excel file'),
          ),
        ],
      ),
    );
  }
}
