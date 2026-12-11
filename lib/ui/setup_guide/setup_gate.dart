import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/ui/setup_guide/setup_gate_view_model.dart';
import 'package:egrado/ui/setup_guide/setup_guide_view.dart';
import 'package:egrado/ui/shell/shell_view.dart';
import 'package:egrado/ui/shell/shell_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// What a signed-in teacher sees first: the setup guide when they are new,
/// otherwise the app.
class SetupGate extends StatelessWidget {
  const SetupGate({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => SetupGateViewModel(
        context.read<ClassRepository>(),
        context.read<WorkspaceRepository>(),
      ),
      child: Consumer<SetupGateViewModel>(
        builder: (context, viewModel, _) => switch (viewModel.state) {
          SetupGateState.loading => const Scaffold(),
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
