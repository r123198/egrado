import 'dart:typed_data';

import 'package:egrado/domain/access_code.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

const _ink = PdfColor.fromInt(0xFF111111);
const _muted = PdfColor.fromInt(0xFF555555);
const _cutLine = PdfColor.fromInt(0xFF999999);

/// Cards per A4 page: 2 across, 5 down, each about 95 × 55 mm.
const int _columns = 2;
const int _rows = 5;
const int kCardsPerPage = _columns * _rows;

/// The students who get a card, in class-list order, split into pages.
/// A student without a code yet (not saved) is left out.
List<List<Student>> cardPages(List<Student> students) {
  final withCode = [
    for (final s in students)
      if (s.accessCode case final code? when code.isNotEmpty) s,
  ];
  return [
    for (var i = 0; i < withCode.length; i += kCardsPerPage)
      withCode.sublist(
        i,
        i + kCardsPerPage > withCode.length
            ? withCode.length
            : i + kCardsPerPage,
      ),
  ];
}

/// Printable cards, one per student, to cut out and hand out. Each shows
/// the student's name and their code for the results page.
Future<Uint8List> buildAccessCardsPdf({
  required String className,
  required List<Student> students,
  required pw.Font regular,
  required pw.Font bold,
}) {
  final doc = pw.Document(
    title: '$className – results codes',
    theme: pw.ThemeData.withFont(base: regular, bold: bold),
  );
  for (final page in cardPages(students)) {
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(10 * PdfPageFormat.mm),
        build: (_) => _grid(className, page),
      ),
    );
  }
  return doc.save();
}

pw.Widget _grid(String className, List<Student> page) {
  return pw.Column(
    children: [
      for (var r = 0; r < _rows; r++)
        pw.Expanded(
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              for (var c = 0; c < _columns; c++)
                pw.Expanded(
                  child: switch (r * _columns + c) {
                    final i when i < page.length => _card(className, page[i]),
                    _ => pw.SizedBox(),
                  },
                ),
            ],
          ),
        ),
    ],
  );
}

pw.Widget _card(String className, Student student) {
  return pw.Container(
    padding: const pw.EdgeInsets.all(5 * PdfPageFormat.mm),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(
        color: _cutLine,
        width: 0.6,
        style: pw.BorderStyle.dashed,
      ),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          className,
          maxLines: 1,
          style: const pw.TextStyle(fontSize: 9, color: _muted),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          '${student.number}.  ${student.name}',
          maxLines: 1,
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
            color: _ink,
          ),
        ),
        pw.Spacer(),
        pw.Text(
          'Your results code',
          style: const pw.TextStyle(fontSize: 9, color: _muted),
        ),
        pw.Text(
          formatAccessCode(student.accessCode ?? ''),
          style: pw.TextStyle(
            fontSize: 26,
            fontWeight: pw.FontWeight.bold,
            letterSpacing: 2,
            color: _ink,
          ),
        ),
        pw.Spacer(),
        pw.Text(
          'Open the results link from your teacher, then type your '
          'Student ID and this code. Keep it to yourself.',
          style: const pw.TextStyle(fontSize: 8, color: _muted),
        ),
      ],
    ),
  );
}
