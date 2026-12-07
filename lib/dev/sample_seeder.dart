import 'dart:async';

import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/dev/sample_workspace.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/grading/scheme_presets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

/// In debug builds, gives the sample account ([SampleWorkspace]) its
/// sample classes the first time it signs in on a device or browser.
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
      if (added) debugPrint('eGrado: added the sample classes.');
    } on Exception catch (e) {
      debugPrint('eGrado: could not add the sample classes: $e');
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Adds the sample classes, students and test when the teacher has no
/// class yet, or only the classes of a retired sample (those are wiped
/// first, workspace and all). Never touches real work. Returns whether it
/// added them.
Future<bool> seedSampleWorkspace({
  required ClassRepository classes,
  required ExamRepository exams,
  required WorkspaceRepository workspace,
}) async {
  final existing = await classes.watchOverviews().first;
  final isOldSample =
      existing.isNotEmpty &&
      existing.every((c) => SampleWorkspace.retiredClassNames.contains(c.name));
  if (existing.isNotEmpty && !isOldSample) return false;

  if (isOldSample) {
    await workspace.resetTo(SampleWorkspace.level);
  } else {
    await workspace.setLevel(SampleWorkspace.level);
  }
  String? quizClassId;
  for (final sample in SampleWorkspace.classes) {
    final id = await classes.createClass(
      sample.identity,
      customScheme: collegeScheme,
    );
    await classes.addStudents(id, sample.students);
    if (sample.identity == SampleWorkspace.quizClass) quizClassId = id;
  }
  if (quizClassId != null) await _addSampleQuiz(exams, quizClassId);
  return true;
}

Future<void> _addSampleQuiz(ExamRepository exams, String classId) async {
  final examId = await exams.createExam(
    classId: classId,
    title: SampleWorkspace.examTitle,
    questionCount: SampleWorkspace.questionCount,
    choiceCount: SampleWorkspace.choiceCount,
    gradeTag: SampleWorkspace.gradeTag,
  );
  final exam = await exams.watchExam(examId).first;
  if (exam == null) return;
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
}
