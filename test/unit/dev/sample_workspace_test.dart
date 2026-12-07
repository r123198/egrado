import 'dart:convert';

import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/dev/sample_seeder.dart';
import 'package:egrado/dev/sample_workspace.dart';
import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/exam_result.dart';
import 'package:egrado/domain/teaching_level.dart';
import 'package:egrado/grading/scheme_presets.dart';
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
    late AppDatabase db;

    setUp(() {
      db = memoryDatabase();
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

    test(
      'adds college classes by subject and block, and a keyed quiz',
      () async {
        expect(await seed(), isTrue);

        expect(await workspace.watchLevel().first, TeachingLevel.college);
        final overviews = await classes.watchOverviews().first;
        expect(overviews.map((c) => c.name), [
          'NCM 107 · BSN 2G',
          'NCM 107 · BSN 2H',
          'NCM 109 · BSN 3A',
        ]);
        for (final o in overviews) {
          final c = await classes.watchClass(o.id).first;
          expect(c?.identity?.isCollege, isTrue);
          expect(c?.customScheme?.id, collegeScheme.id);
          expect(c?.students, hasLength(2));
          expect(c?.students.every((s) => s.accessCode != null), isTrue);
        }

        final quizClass = overviews.first;
        final schoolClass = await classes.watchClass(quizClass.id).first;
        expect(schoolClass?.name, SampleWorkspace.className);
        expect(schoolClass?.students.map((s) => s.name), [
          'Dela Cruz, Juan',
          'Santos, Maria',
        ]);
        final [test] = await exams.watchOverviews(quizClass.id).first;
        expect(test.exam.answerKey, SampleWorkspace.answerKey);
        expect(test.exam.gradeTag, SampleWorkspace.gradeTag);
        // The quiz counts toward a category the college scheme has.
        expect(
          schoolClass?.scheme.leaf(SampleWorkspace.gradeTag.categoryId),
          isNotNull,
        );
        for (final o in overviews.skip(1)) {
          expect(o.testCount, 0);
        }
      },
    );

    test('replaces the old DepEd sample with the college one', () async {
      // The old sample: a DepEd class saved by name only.
      await workspace.setLevel(TeachingLevel.depEd);
      await db
          .into(db.schoolClasses)
          .insert(
            SchoolClassesCompanion.insert(
              id: 'old',
              name: 'Grade 7 – Sampaguita',
              createdAt: DateTime(2026),
            ),
          );

      expect(await seed(), isTrue);
      expect(await workspace.watchLevel().first, TeachingLevel.college);
      final names = (await classes.watchOverviews().first).map((c) => c.name);
      expect(names, isNot(contains('Grade 7 – Sampaguita')));
      expect(names, hasLength(SampleWorkspace.classes.length));
    });

    test('leaves a workspace that already has a class alone', () async {
      await classes.createClass(
        const ClassIdentity.college(subject: 'My real class', block: 'A'),
      );

      expect(await seed(), isFalse);
      final overviews = await classes.watchOverviews().first;
      expect(overviews.map((c) => c.name), ['My real class · A']);
    });

    test('does not add the sample twice', () async {
      expect(await seed(), isTrue);
      expect(await seed(), isFalse);
      expect(
        await classes.watchOverviews().first,
        hasLength(SampleWorkspace.classes.length),
      );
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
