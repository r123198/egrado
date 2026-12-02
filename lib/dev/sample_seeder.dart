import 'dart:async';

import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/dev/sample_workspace.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/teaching_level.dart';
import 'package:egrado/grading/grading_policy.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

/// In debug builds, gives the sample account ([SampleWorkspace]) its
/// sample class the first time it signs in on a device or browser.
/// Release builds and every other account are left alone.
class SampleSeeder extends StatefulWidget {
  const SampleSeeder({super.key, required this.email, required this.child});

  final String? email;
  final Widget child;

  @override
  State<SampleSeeder> createState() => _SampleSeederState();
}

class _SampleSeederState extends State<SampleSeeder> {
  @override
  void initState() {
    super.initState();
    if (kDebugMode && SampleWorkspace.isSampleAccount(widget.email)) {
      unawaited(_seed());
    }
  }

  Future<void> _seed() async {
    try {
      final added = await seedSampleWorkspace(
        classes: context.read<ClassRepository>(),
        exams: context.read<ExamRepository>(),
        workspace: context.read<WorkspaceRepository>(),
      );
      if (added) debugPrint('eGrado: added the sample class.');
    } on Exception catch (e) {
      debugPrint('eGrado: could not add the sample class: $e');
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Adds the sample class, students and test, unless the teacher already
/// has a class (so it never touches real work). Returns whether it did.
Future<bool> seedSampleWorkspace({
  required ClassRepository classes,
  required ExamRepository exams,
  required WorkspaceRepository workspace,
}) async {
  final existing = await classes.watchOverviews().first;
  if (existing.isNotEmpty) return false;

  await workspace.setLevel(TeachingLevel.depEd);
  final classId = await classes.createClass(SampleWorkspace.className);
  await classes.setGrading(
    classId,
    policyId: do015Sy2026.id,
    subjectGroupId: SampleWorkspace.subjectGroupId,
  );
  await classes.addStudents(classId, SampleWorkspace.students);

  final examId = await exams.createExam(
    classId: classId,
    title: SampleWorkspace.examTitle,
    questionCount: SampleWorkspace.questionCount,
    choiceCount: SampleWorkspace.choiceCount,
    gradeTag: SampleWorkspace.gradeTag,
  );
  final exam = await exams.watchExam(examId).first;
  if (exam == null) return true;
  await exams.updateExam(
    Exam(
      id: exam.id,
      classId: exam.classId,
      title: exam.title,
      questionCount: exam.questionCount,
      choiceCount: exam.choiceCount,
      answerKey: SampleWorkspace.answerKey,
      createdAt: exam.createdAt,
      gradeTag: exam.gradeTag,
    ),
  );
  return true;
}
