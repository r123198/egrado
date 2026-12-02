import 'dart:async';

import 'package:egrado/data/sync/sync_engine.dart';
import 'package:egrado/data/sync/sync_models.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// What to tell the teacher about [status].
({String title, String message}) syncStatusText(SyncStatus status) {
  String changes(int n) => '$n ${n == 1 ? 'change' : 'changes'}';
  return switch (status) {
    SyncUpToDate() => (
      title: 'Saved online',
      message:
          'Everything is saved to your account, so it is safe even if '
          'this device is lost, and shows up when you sign in elsewhere.',
    ),
    SyncUploading(:final count) => (
      title: 'Saving ${changes(count)} online…',
      message: 'Your work is already saved on this device.',
    ),
    SyncWaiting(:final count) => (
      title: 'Saved on this device',
      message:
          'There is no internet right now. Keep working: scanning, scores '
          'and attendance all work offline. ${changes(count)} will be '
          'uploaded when you’re back online.',
    ),
    SyncFailed(:final count, :final reason) => (
      title: 'Couldn’t save online',
      message:
          '${changes(count)} ${count == 1 ? 'is' : 'are'} safe on this '
          'device but could not be '
          'saved to your account ($reason). eGrado keeps trying.',
    ),
  };
}

/// A cloud icon for the app bar: whether the teacher's work is saved
/// online yet. Tapping it explains, and offers to try again.
class SyncBadge extends StatelessWidget {
  const SyncBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final engine = context.read<SyncEngine?>();
    if (engine == null) return const SizedBox.shrink();
    return ValueListenableBuilder<SyncStatus>(
      valueListenable: engine.status,
      builder: (context, status, _) {
        final (icon, color) = switch (status) {
          SyncUpToDate() => (Icons.cloud_done_outlined, AppColors.correct),
          SyncUploading() => (Icons.cloud_upload_outlined, AppColors.primary),
          SyncWaiting() => (Icons.cloud_off_outlined, AppColors.check),
          SyncFailed() => (Icons.sync_problem, AppColors.wrong),
        };
        return IconButton(
          tooltip: syncStatusText(status).title,
          icon: Icon(icon, color: color),
          onPressed: () => _explain(context, engine),
        );
      },
    );
  }

  Future<void> _explain(BuildContext context, SyncEngine engine) {
    return showModalBottomSheet<void>(
      context: context,
      builder: (context) => ValueListenableBuilder<SyncStatus>(
        valueListenable: engine.status,
        builder: (context, status, _) {
          final text = syncStatusText(status);
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(Gap.m),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    text.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: Gap.s),
                  Text(text.message, style: const TextStyle(fontSize: 17)),
                  if (status is! SyncUpToDate) ...[
                    const SizedBox(height: Gap.m),
                    OutlinedButton.icon(
                      onPressed: () => unawaited(engine.pushNow()),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try again now'),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
