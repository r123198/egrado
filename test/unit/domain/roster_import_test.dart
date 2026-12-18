import 'package:egrado/domain/roster_import.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseRosterText', () {
    test('one name per line, as before', () {
      expect(parseRosterText('Dela Cruz, Juan\n\n  Santos,   Maria  \n'), [
        const RosterEntry('Dela Cruz, Juan'),
        const RosterEntry('Santos, Maria'),
      ]);
    });

    test('name | ID | email on one line', () {
      expect(
        parseRosterText(
          'Dela Cruz, Juan | 2024-0001 | juan@school.edu\n'
          'Santos, Maria |  | maria@school.edu\n'
          'Reyes, Ana | 2024-0003',
        ),
        [
          const RosterEntry(
            'Dela Cruz, Juan',
            studentId: '2024-0001',
            email: 'juan@school.edu',
          ),
          const RosterEntry('Santos, Maria', email: 'maria@school.edu'),
          const RosterEntry('Reyes, Ana', studentId: '2024-0003'),
        ],
      );
    });

    test('rows copied from a spreadsheet, with a header and row numbers', () {
      expect(
        parseRosterText(
          'No.\tName\tLRN\tSex\n'
          '1\tDela Cruz, Juan\t136512340001\tM\n'
          '2\tSantos, Maria\t136512340002\tF\n',
        ),
        [
          const RosterEntry('Dela Cruz, Juan', studentId: '136512340001'),
          const RosterEntry('Santos, Maria', studentId: '136512340002'),
        ],
      );
    });

    test('without a header, cells are told apart by what they hold', () {
      expect(parseRosterText('3\tReyes, Ana\tF\tana@x.com\t2024-0003'), [
        const RosterEntry(
          'Reyes, Ana',
          studentId: '2024-0003',
          email: 'ana@x.com',
        ),
      ]);
    });

    test('separate last, first and middle name columns are joined', () {
      expect(
        parseRosterText(
          'Last name\tFirst name\tMiddle name\tEmail\n'
          'Dela Cruz\tJuan\tSantos\tjuan@x.com\n'
          'Reyes\tAna\t\t\n',
        ),
        [
          const RosterEntry('Dela Cruz, Juan Santos', email: 'juan@x.com'),
          const RosterEntry('Reyes, Ana'),
        ],
      );
    });

    test('headings and total rows are not students', () {
      expect(parseRosterText('BOYS\nDela Cruz, Juan\nTOTAL MALE\nGirls'), [
        const RosterEntry('Dela Cruz, Juan'),
      ]);
    });
  });

  group('rosterFromRows', () {
    test('a header lower down wins over school details above it', () {
      final rows = <List<String>>[
        ['School Name', 'Rizal National High School'],
        ['School ID', '301234'],
        [],
        ['LRN', 'NAME (Last Name, First Name, Middle Name)', 'SEX'],
        ['136512340001', 'DELA CRUZ, JUAN SANTOS', 'M'],
        ['136512340002', 'SANTOS, PEDRO', 'M'],
        ['', '<=== TOTAL MALE ===>', '2'],
        ['136512340003', 'REYES, MARIA CLARA', 'F'],
      ];
      expect(rosterFromRows(rows), [
        const RosterEntry('DELA CRUZ, JUAN SANTOS', studentId: '136512340001'),
        const RosterEntry('SANTOS, PEDRO', studentId: '136512340002'),
        const RosterEntry('REYES, MARIA CLARA', studentId: '136512340003'),
      ]);
    });

    test('numbers saved by Excel lose their ".0" and exponent', () {
      final rows = <List<String>>[
        ['Name', 'Student ID'],
        ['Cruz, Leo', '136512340001.0'],
        ['Abad, Ben', '1.36512340002E11'],
      ];
      expect(rosterFromRows(rows).map((e) => e.studentId), [
        '136512340001',
        '136512340002',
      ]);
    });
  });

  group('parseDelimited', () {
    test('reads quoted commas and doubled quotes', () {
      expect(
        parseDelimited(
          '\uFEFFName,Email\r\n"Dela Cruz, Juan",j@x.com\r\n'
          '"O""Neil, Sam",\r\n',
        ),
        [
          ['Name', 'Email'],
          ['Dela Cruz, Juan', 'j@x.com'],
          ['O"Neil, Sam', ''],
        ],
      );
    });

    test('semicolons, as some Excel versions save CSV', () {
      expect(parseDelimited('Name;ID\nCruz, Leo;123'), [
        ['Name', 'ID'],
        ['Cruz, Leo', '123'],
      ]);
    });
  });

  group('formatRosterLine', () {
    test('round-trips through parseRosterText', () {
      const entries = [
        RosterEntry('Cruz, Leo', studentId: '2024-1', email: 'leo@x.com'),
        RosterEntry('Abad, Ben', email: 'ben@x.com'),
        RosterEntry('Reyes, Ana', studentId: '2024-3'),
        RosterEntry('Lim, Joy'),
      ];
      final text = entries.map(formatRosterLine).join('\n');
      expect(text.split('\n').last, 'Lim, Joy');
      expect(parseRosterText(text), entries);
    });
  });

  test('rosterNameKey ignores case, spacing and punctuation', () {
    expect(rosterNameKey('DELA CRUZ,  Juan'), rosterNameKey('dela cruz juan'));
    expect(rosterNameKey('Cruz, Leo'), isNot(rosterNameKey('Cruz, Lea')));
  });

  test('the template has the columns the reader looks for', () {
    final rows = parseDelimited(
      '${rosterTemplateCsv}Dela Cruz,Juan,S,2024-1,j@x.com\n',
    );
    expect(rosterFromRows(rows), [
      const RosterEntry(
        'Dela Cruz, Juan S',
        studentId: '2024-1',
        email: 'j@x.com',
      ),
    ]);
  });
}
