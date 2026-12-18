import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/services/name_list_reader.dart';
import 'package:egrado/services/photo_service.dart';
import 'package:egrado/services/roster_file_service.dart';
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/setup_guide/setup_guide_parts.dart';
import 'package:egrado/ui/students/add_students_view_model.dart';
import 'package:egrado/ui/students/student_names_editor.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// The guide's "Who are your students?" step.
class SetupStudentsStep extends StatelessWidget {
  const SetupStudentsStep({
    super.key,
    required this.classId,
    required this.onNext,
  });

  final String classId;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AddStudentsViewModel(
        classId,
        context.read<ClassRepository>(),
        photos: context.read<PhotoService>(),
        nameReader: context.read<NameListReader>(),
        rosterFiles: context.read<RosterFileService>(),
      ),
      child: _StudentsStep(onNext),
    );
  }
}

class _StudentsStep extends StatefulWidget {
  const _StudentsStep(this.onNext);

  final VoidCallback onNext;

  @override
  State<_StudentsStep> createState() => _StudentsStepState();
}

class _StudentsStepState extends State<_StudentsStep> {
  bool _isSaving = false;

  Future<void> _save() async {
    setState(() => _isSaving = true);
    final saved = await context.read<AddStudentsViewModel>().save();
    if (!mounted) return;
    if (saved) {
      widget.onNext();
      return;
    }
    setState(() => _isSaving = false);
    showMessage(context, Messages.saveFailed);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AddStudentsViewModel>();
    final count = viewModel.preview.length;
    final existing = viewModel.existingCount;
    String students(int n) => '$n ${n == 1 ? 'student' : 'students'}';

    // Nothing typed: going on is a skip, unless students were added before.
    final hasNames = count > 0;
    return SetupStepPage(
      icon: Icons.person_add_alt_outlined,
      title: 'Who are your students?',
      detail: existing == 0
          ? 'Type or paste their names, open your class list file, '
                'or take a photo of it.'
          : '${students(existing)} added. Add more below, or go on.',
      primaryLabel: hasNames ? 'Add ${students(count)}' : 'Next',
      onPrimary: hasNames
          ? (_isSaving || viewModel.problem != null ? null : _save)
          : (existing > 0 ? widget.onNext : null),
      secondaryLabel: existing == 0 ? 'Skip this step' : null,
      onSecondary: widget.onNext,
      child: const StudentNamesEditor(),
    );
  }
}
