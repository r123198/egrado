import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:egrado/domain/roster_import.dart';
import 'package:egrado/services/roster_file_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'class_record_test.dart' as ecr;

/// A one-sheet .xlsx whose cells hold [rows] as inline text.
Uint8List xlsxOf(List<List<String>> rows) {
  String col(int i) => String.fromCharCode(65 + i);
  final sheetXml = StringBuffer('<worksheet><sheetData>');
  for (final (r, row) in rows.indexed) {
    sheetXml.write('<row r="${r + 1}">');
    for (final (c, text) in row.indexed) {
      if (text.isEmpty) continue;
      sheetXml.write(
        '<c r="${col(c)}${r + 1}" t="inlineStr"><is><t>'
        '${const HtmlEscape().convert(text)}</t></is></c>',
      );
    }
    sheetXml.write('</row>');
  }
  sheetXml.write('</sheetData></worksheet>');
  final archive = Archive()
    ..addFile(
      ArchiveFile.string(
        'xl/workbook.xml',
        '<workbook><sheets><sheet name="SF1" r:id="rId1" '
            'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"/>'
            '</sheets></workbook>',
      ),
    )
    ..addFile(
      ArchiveFile.string(
        'xl/_rels/workbook.xml.rels',
        '<Relationships><Relationship Id="rId1" '
            'Target="worksheets/sheet1.xml"/></Relationships>',
      ),
    )
    ..addFile(
      ArchiveFile.string('xl/worksheets/sheet1.xml', sheetXml.toString()),
    );
  return Uint8List.fromList(ZipEncoder().encodeBytes(archive));
}

void main() {
  test('an E-Class Record gives its learner list', () {
    final bytes = ecr.withLearners(ecr.g2to10).encode();
    final file = readRosterFile('record.xlsx', bytes);
    expect(file.kind, RosterFileKind.classRecord);
    expect(file.entries.map((e) => e.name), [
      'DELA CRUZ, JUAN A.',
      'SANTOS, PEDRO',
      'REYES, MARIA CLARA B.',
    ]);
  });

  test('an SF1-like sheet gives names with their LRN', () {
    final bytes = xlsxOf([
      ['School Form 1 (SF 1) School Register'],
      ['School Name', 'Rizal NHS'],
      ['LRN', 'NAME (Last Name, First Name, Middle Name)', 'SEX'],
      ['136512340001', 'DELA CRUZ, JUAN', 'M'],
      ['136512340002', 'REYES, ANA', 'F'],
    ]);
    final file = readRosterFile('sf1.xlsx', bytes);
    expect(file.kind, RosterFileKind.table);
    expect(file.entries, [
      const RosterEntry('DELA CRUZ, JUAN', studentId: '136512340001'),
      const RosterEntry('REYES, ANA', studentId: '136512340002'),
    ]);
  });

  test('the blank template, filled in and saved as CSV, reads back', () {
    final filled =
        '${utf8.decode(rosterTemplateBytes())}'
        'Dela Cruz,Juan,,2024-0001,juan@x.com\n';
    final file = readRosterFile(
      'eGrado students template.csv',
      Uint8List.fromList(utf8.encode(filled)),
    );
    expect(file.entries, [
      const RosterEntry(
        'Dela Cruz, Juan',
        studentId: '2024-0001',
        email: 'juan@x.com',
      ),
    ]);
  });

  test('a file with no names says so', () {
    expect(
      () => readRosterFile(
        'empty.csv',
        Uint8List.fromList(utf8.encode('Name,Email\n')),
      ),
      throwsA(
        isA<RosterFileException>().having(
          (e) => e.problem,
          'problem',
          RosterFileProblem.noNames,
        ),
      ),
    );
  });

  test('a damaged workbook or a binary file is not a spreadsheet', () {
    for (final (name, bytes) in [
      ('bad.xlsx', Uint8List.fromList([0x50, 0x4B, 1, 2, 3])),
      ('photo.csv', Uint8List.fromList([0xFF, 0xD8, 0, 0, 1])),
    ]) {
      expect(
        () => readRosterFile(name, bytes),
        throwsA(
          isA<RosterFileException>().having(
            (e) => e.problem,
            'problem',
            RosterFileProblem.notASpreadsheet,
          ),
        ),
        reason: name,
      );
    }
  });
}
