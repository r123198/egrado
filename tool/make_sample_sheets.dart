// Writes printable sample papers for trying the scanner:
//   dart run tool/make_sample_sheets.dart
// Output goes to answer_sheets/samples/. The class, students and answer
// key are the ones the sample account gets (lib/dev/sample_workspace.dart).
import 'dart:io';

import 'package:egrado/dev/sample_workspace.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/exam_result.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/sheet/answer_sheet_pdf.dart';
import 'package:pdf/widgets.dart' as pw;

Future<void> main() async {
  final regular = pw.Font.ttf(
    File('assets/fonts/AtkinsonHyperlegible-Regular.ttf')
        .readAsBytesSync()
        .buffer
        .asByteData(),
  );
  final bold = pw.Font.ttf(
    File('assets/fonts/AtkinsonHyperlegible-Bold.ttf')
        .readAsBytesSync()
        .buffer
        .asByteData(),
  );
  final exam = Exam(
    id: 'sample',
    classId: 'sample',
    title: SampleWorkspace.examTitle,
    questionCount: SampleWorkspace.questionCount,
    choiceCount: SampleWorkspace.choiceCount,
    answerKey: SampleWorkspace.answerKey,
    createdAt: DateTime(2026),
  );
  final [juan, maria] = SampleWorkspace.students;
  final out = Directory('answer_sheets/samples')..createSync(recursive: true);

  Future<void> write(String file, List<(Student?, List<int?>?)> pages) async {
    final bytes = await buildAnswerSheetPdf(
      exam: exam,
      className: SampleWorkspace.className,
      students: [for (final (student, _) in pages) student],
      shaded: [for (final (_, answers) in pages) answers],
      regular: regular,
      bold: bold,
    );
    File('${out.path}/$file').writeAsBytesSync(bytes);
    stdout.writeln('wrote ${out.path}/$file');
  }

  await write('01_answer_key.pdf', [(null, SampleWorkspace.answerKey)]);
  await write('02_juan_shaded.pdf', [(juan, SampleWorkspace.juanAnswers)]);
  await write('03_maria_shaded.pdf', [(maria, SampleWorkspace.mariaAnswers)]);
  await write('04_named_blank.pdf', [(juan, null), (maria, null)]);
  await write('05_all_in_one.pdf', [
    (null, SampleWorkspace.answerKey),
    (juan, SampleWorkspace.juanAnswers),
    (maria, SampleWorkspace.mariaAnswers),
    (juan, null),
    (maria, null),
  ]);

  stdout
    ..writeln('Expected scores:')
    ..writeln(
      '  ${juan.name}: ${scoreAnswers(exam, SampleWorkspace.juanAnswers)}/20',
    )
    ..writeln(
      '  ${maria.name}: ${scoreAnswers(exam, SampleWorkspace.mariaAnswers)}/20',
    );
}
