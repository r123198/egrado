import 'dart:convert';

import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/dev/sample_seeder.dart';
import 'package:egrado/dev/sample_workspace.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/exam_result.dart';
import 'package:egrado/domain/teaching_level.dart';
import 'package:egrado/sheet/answer_sheet_pdf.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../support/fixtures.dart';

void main() {
  final sampleExam = Exam(
    id: 'e',
    classId: 'c',
    title: SampleWorkspace.examTitle,
    questionCount: SampleWorkspace.questionCount,
    choiceCount: SampleWorkspace.choiceCount,
    answerKey: SampleWorkspace.answerKey,
    createdAt: DateTime(2026),
  );

  test('sample papers score 17 and 14 against the sample key', () {
    expect(scoreAnswers(sampleExam, SampleWorkspace.juanAnswers), 17);
    expect(scoreAnswers(sampleExam, SampleWorkspace.mariaAnswers), 14);
  });

  test('only the sample email counts as the sample account', () {
    expect(SampleWorkspace.isSampleAccount(' EngPA@email.com '), isTrue);
    expect(SampleWorkspace.isSampleAccount('teacher@email.com'), isFalse);
    expect(SampleWorkspace.isSampleAccount(null), isFalse);
  });

  group('seedSampleWorkspace', () {
    late ClassRepository classes;
    late ExamRepository exams;
    late WorkspaceRepository workspace;

    setUp(() {
      final db = memoryDatabase();
      addTearDown(db.close);
      classes = DriftClassRepository(db);
      exams = DriftExamRepository(db);
      workspace = DriftWorkspaceRepository(db);
    });

    Future<bool> seed() => seedSampleWorkspace(
      classes: classes,
      exams: exams,
      workspace: workspace,
    );

    test('adds one DepEd class, two students and a keyed test', () async {
      expect(await seed(), isTrue);

      expect(await workspace.watchLevel().first, TeachingLevel.depEd);
      final [overview] = await classes.watchOverviews().first;
      final schoolClass = await classes.watchClass(overview.id).first;
      expect(schoolClass?.name, SampleWorkspace.className);
      expect(schoolClass?.subjectGroupId, SampleWorkspace.subjectGroupId);
      expect(schoolClass?.students.map((s) => s.name), [
        'Dela Cruz, Juan',
        'Santos, Maria',
      ]);
      expect(schoolClass?.students.every((s) => s.accessCode != null), isTrue);

      final [test] = await exams.watchOverviews(overview.id).first;
      expect(test.exam.answerKey, SampleWorkspace.answerKey);
      expect(test.exam.gradeTag, SampleWorkspace.gradeTag);
    });

    test('leaves a workspace that already has a class alone', () async {
      await classes.createClass('My real class');

      expect(await seed(), isFalse);
      final overviews = await classes.watchOverviews().first;
      expect(overviews.map((c) => c.name), ['My real class']);
    });
  });

  group('buildAnswerSheetPdf with shaded answers', () {
    Future<List<int>> build({List<List<int?>?>? shaded}) => buildAnswerSheetPdf(
      exam: sampleExam,
      className: SampleWorkspace.className,
      students: [null, SampleWorkspace.students.first],
      shaded: shaded,
      regular: pw.Font.helvetica(),
      bold: pw.Font.helveticaBold(),
    );

    test('builds a PDF with pre-shaded pages', () async {
      final bytes = await build(
        shaded: [SampleWorkspace.answerKey, SampleWorkspace.juanAnswers],
      );
      expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
    });

    test('rejects a shaded list that does not match the pages', () {
      expect(
        () => build(shaded: [SampleWorkspace.answerKey]),
        throwsArgumentError,
      );
    });
  });
}
