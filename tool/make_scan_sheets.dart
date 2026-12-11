// Writes the filled-in papers of the "SCAN TEST" class as PDFs, one per
// student and test:
//   dart run tool/make_scan_sheets.dart <output folder>
import 'dart:io';

import 'package:egrado/dev/scan_sheets.dart';
import 'package:egrado/domain/exam_result.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/sheet/answer_sheet_pdf.dart';
import 'package:pdf/widgets.dart' as pw;

Future<void> main(List<String> args) async {
  final out = Directory(args.first)..createSync(recursive: true);
  pw.Font font(String weight) => pw.Font.ttf(
    File('assets/fonts/AtkinsonHyperlegible-$weight.ttf')
        .readAsBytesSync()
        .buffer
        .asByteData(),
  );
  final regular = font('Regular');
  final bold = font('Bold');

  for (final test in ScanClass.tests) {
    final exam = test.exam();
    for (final (i, name) in ScanClass.students.indexed) {
      final answers = test.answersOf(i);
      final bytes = await buildAnswerSheetPdf(
        exam: exam,
        className: ScanClass.name,
        students: [Student(number: i + 1, name: name)],
        shaded: [answers],
        regular: regular,
        bold: bold,
      );
      final last = name.split(',').first.toLowerCase().replaceAll(' ', '_');
      final file = '${test.file}_${i + 1}_$last';
      File('${out.path}/$file.pdf').writeAsBytesSync(bytes);
      stdout.writeln(
        '$file: ${scoreAnswers(exam, answers)} / ${exam.questionCount}',
      );
    }
  }
}
