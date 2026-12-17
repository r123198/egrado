import 'dart:async';

import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/domain/plan.dart';
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/grading_system/grading_system_view.dart';
import 'package:egrado/ui/setup_guide/setup_guide_parts.dart';
import 'package:egrado/ui/setup_guide/setup_guide_view_model.dart';
import 'package:egrado/ui/setup_guide/setup_students_step.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/plan.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Takes a teacher through making a class, one question per screen.
class SetupGuidePage extends StatelessWidget {
  const SetupGuidePage({super.key, required this.onDone, this.onStart});

  /// Runs when the guide is finished or left, with the class made if any.
  final ValueChanged<String?> onDone;

  /// Runs when the teacher leaves the welcome screen to begin.
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => SetupGuideViewModel(
        context.read<ClassRepository>(),
        plan: planOf(context, listen: false).state,
      ),
      child: _SetupGuideView(onDone: onDone, onStart: onStart),
    );
  }
}

class _SetupGuideView extends StatelessWidget {
  const _SetupGuideView({required this.onDone, this.onStart});

  final ValueChanged<String?> onDone;
  final VoidCallback? onStart;

  Future<void> _next(BuildContext context) async {
    final viewModel = context.read<SetupGuideViewModel>();
    if (await viewModel.next() || !context.mounted) return;
    if (viewModel.atClassLimit) {
      await showClassLimitDialog(context);
    } else {
      showMessage(context, Messages.saveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SetupGuideViewModel>();
    final step = viewModel.step;
    void leave() => onDone(viewModel.classId);
    void next() => unawaited(_next(context));

    final page = switch (step) {
      SetupStep.welcome when viewModel.atClassLimit => SetupStepPage(
        icon: Icons.workspace_premium_outlined,
        title: 'The free plan has $kFreeClassLimit classes',
        detail:
            'You already have $kFreeClassLimit classes, so this guide '
            "can't add another. eGrado Pro has no limit. "
            'For now, you can delete a class you no longer use.',
        primaryLabel: 'Go to my classes',
        onPrimary: leave,
      ),
      SetupStep.welcome => SetupStepPage(
        icon: Icons.waving_hand_outlined,
        title: 'Welcome to eGrado',
        detail:
            "Let's set up your first class together, one question at a time.",
        primaryLabel: 'Start',
        onPrimary: () {
          onStart?.call();
          next();
        },
        secondaryLabel: 'Explore on my own',
        onSecondary: leave,
      ),
      SetupStep.subject => SetupStepPage(
        icon: Icons.menu_book_outlined,
        title: 'What subject do you teach?',
        detail: 'Just one for now. You can add more later.',
        primaryLabel: 'Next',
        onPrimary: viewModel.canContinue ? next : null,
        child: SetupField(
          key: const Key('setup-subject'),
          label: 'Subject',
          hint: 'e.g. Mathematics',
          initial: viewModel.subject,
          onChanged: viewModel.setSubject,
          onSubmitted: next,
        ),
      ),
      SetupStep.section => SetupStepPage(
        icon: Icons.groups_outlined,
        title: 'Which section or block?',
        detail: 'The group of students who take ${viewModel.subject.trim()}.',
        primaryLabel: 'Next',
        onPrimary: viewModel.canContinue ? next : null,
        child: SetupField(
          key: const Key('setup-section'),
          label: 'Section or block',
          hint: 'e.g. Grade 7 – Sampaguita',
          initial: viewModel.section,
          onChanged: viewModel.setSection,
          onSubmitted: next,
        ),
      ),
      SetupStep.students => switch (viewModel.classId) {
        final id? => SetupStudentsStep(classId: id, onNext: next),
        null => const SizedBox.shrink(),
      },
      SetupStep.grading => SetupStepPage(
        icon: Icons.calculate_outlined,
        title: 'How does your school grade?',
        detail:
            'For now your class has Prelim, Midterm and Finals. You can '
            'change the weights in its Grades.',
        primaryLabel: 'Next',
        onPrimary: next,
        child: const GradingUploadPanel(),
      ),
      SetupStep.done => SetupStepPage(
        icon: Icons.check_circle_outline,
        title: 'Your class is ready',
        detail:
            '${viewModel.className} is in your Classes. Open it and tap '
            '"New test" to check your first papers.',
        primaryLabel: 'Go to my classes',
        onPrimary: leave,
      ),
    };

    return PopScope(
      canPop: step == SetupStep.welcome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) viewModel.back();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              if (step.number case final number?)
                SetupHeader(
                  number: number,
                  count: SetupStep.numbered.length,
                  onBack: viewModel.back,
                  onLeave: leave,
                )
              else
                const SizedBox(height: Gap.xl),
              // Keyed so each step starts with its own box and scroll.
              Expanded(
                child: KeyedSubtree(key: ValueKey(step), child: page),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
