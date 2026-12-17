import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/data/sync/sync_engine.dart';
import 'package:egrado/ui/setup_guide/setup_gate_view_model.dart';
import 'package:egrado/ui/setup_guide/setup_guide_view.dart';
import 'package:egrado/ui/shell/shell_view.dart';
import 'package:egrado/ui/shell/shell_view_model.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/brand_mark.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// The synced tables that tell a returning teacher from a new one.
const _gateTables = ['settings', 'school_classes', 'exams'];

/// What a signed-in teacher sees first: the setup guide when they are new,
/// otherwise the app. While their data is still coming from the cloud it
/// says so, rather than guessing.
class SetupGate extends StatelessWidget {
  const SetupGate({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => SetupGateViewModel(
        context.read<ClassRepository>(),
        context.read<ExamRepository>(),
        context.read<WorkspaceRepository>(),
        downloaded: context.read<SyncEngine?>()?.caughtUp(_gateTables),
      ),
      child: Consumer<SetupGateViewModel>(
        builder: (context, viewModel, _) => switch (viewModel.state) {
          SetupGateState.loading => const _LoadingView(),
          SetupGateState.guide => SetupGuidePage(
            onStart: viewModel.start,
            onDone: viewModel.finish,
          ),
          SetupGateState.app => ShellPage(
            initialTab: viewModel.madeClass ? AppTab.classes : AppTab.tests,
          ),
        },
      ),
    );
  }
}

/// Shown while the teacher's classes and tests are being fetched.
class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(Gap.l),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandMark(size: 96, showName: false),
                const SizedBox(height: Gap.l),
                const CircularProgressIndicator(),
                const SizedBox(height: Gap.m),
                Text(
                  'Getting your classes and tests…',
                  textAlign: TextAlign.center,
                  style: text.titleMedium,
                ),
                const SizedBox(height: Gap.xs),
                Text(
                  'Only slow the first time on this phone.',
                  textAlign: TextAlign.center,
                  style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
