import 'dart:convert';

import 'package:egrado/domain/school_class.dart';
import 'package:egrado/sheet/access_cards_pdf.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;

void main() {
  List<Student> students(int count) => [
    for (var n = 1; n <= count; n++)
      Student(number: n, name: 'Student $n', accessCode: 'K7P4QM'),
  ];

  test('cards fill pages of ten, in class-list order', () {
    final pages = cardPages(students(23));
    expect(pages.map((p) => p.length), [10, 10, 3]);
    expect(pages.last.first.number, 21);
  });

  test('a student without a code yet gets no card', () {
    final pages = cardPages([
      ...students(2),
      const Student(number: 3, name: 'Not saved'),
    ]);
    expect(pages.single.map((s) => s.number), [1, 2]);
  });

  test('builds a printable PDF', () async {
    final bytes = await buildAccessCardsPdf(
      className: 'Grade 7 – Rizal',
      students: students(12),
      regular: pw.Font.helvetica(),
      bold: pw.Font.helveticaBold(),
    );
    expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
  });
}
