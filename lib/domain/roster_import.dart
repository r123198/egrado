import 'package:egrado/domain/name_list.dart';
import 'package:egrado/domain/student_contacts.dart';
import 'package:meta/meta.dart';

/// One student read from a pasted list or a file, before numbering.
@immutable
class RosterEntry {
  const RosterEntry(this.name, {this.studentId, this.email});

  final String name;
  final String? studentId;
  final String? email;

  @override
  bool operator ==(Object other) =>
      other is RosterEntry &&
      other.name == name &&
      other.studentId == studentId &&
      other.email == email;

  @override
  int get hashCode => Object.hash(name, studentId, email);

  @override
  String toString() => 'RosterEntry($name, $studentId, $email)';
}

/// What goes between the name, ID and email in the names box.
const rosterSeparator = ' | ';

/// A blank CSV template whose columns [rosterFromRows] recognises.
const rosterTemplateCsv = 'Last name,First name,Middle name,Student ID,Email\n';

/// The names box line for [entry]: "Name | ID | email", leaving out what
/// it doesn't have (an empty ID is kept when there is an email after it).
String formatRosterLine(RosterEntry entry) => [
  entry.name,
  if (entry.studentId != null || entry.email != null) entry.studentId ?? '',
  ?entry.email,
].join(rosterSeparator);

/// Lines from the names box: one student per line, typed, pasted from a
/// spreadsheet (cells come in separated by tabs) or written as
/// "Name | ID | email".
List<RosterEntry> parseRosterText(String text) => rosterFromRows([
  for (final line in text.split(RegExp(r'\r?\n'))) line.split(RegExp(r'\t|\|')),
]);

/// Students in a table (a CSV file, a spreadsheet sheet or pasted cells).
///
/// When a header row names the columns (Name, Last name, LRN, Student ID,
/// Email…) they are read by name; the header that gives the most students
/// wins, so school details above the list (e.g. "School Name" on SF1)
/// don't get in the way. Without one, each row's cells are told apart by
/// what they hold: an email, an ID (mostly digits), a row number or M/F
/// (left out), and the rest is the name.
List<RosterEntry> rosterFromRows(List<List<String>> rows) {
  final table = [
    for (final row in rows) [for (final cell in row) _tidyCell(cell)],
  ];
  List<RosterEntry> best = const [];
  final headerSearch = table.length < _headerSearchRows
      ? table.length
      : _headerSearchRows;
  for (var r = 0; r < headerSearch; r++) {
    final roles = _headerRoles(table[r]);
    if (roles == null) continue;
    final found = [
      for (final row in table.skip(r + 1)) ?_entryByHeader(row, roles),
    ];
    if (found.length > best.length) best = found;
  }
  if (best.isNotEmpty) return best;
  return [
    for (final row in table)
      if (_headerRoles(row) == null) ?_entryByContent(row),
  ];
}

/// Rows of a CSV or tab-separated file. The separator is the first of tab,
/// semicolon or comma found on the first line (Excel saves CSV with
/// semicolons in some countries). Quoted cells may hold separators,
/// line breaks and doubled quotes.
List<List<String>> parseDelimited(String text) {
  final source = text.startsWith('\uFEFF') ? text.substring(1) : text;
  final separator = _separatorOf(source);
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var inQuotes = false;
  void endCell() {
    row.add(cell.toString());
    cell.clear();
  }

  void endRow() {
    endCell();
    rows.add(row);
    row = <String>[];
  }

  for (var i = 0; i < source.length; i++) {
    final ch = source[i];
    if (inQuotes) {
      if (ch != '"') {
        cell.write(ch);
      } else if (i + 1 < source.length && source[i + 1] == '"') {
        cell.write('"');
        i++;
      } else {
        inQuotes = false;
      }
    } else if (ch == '"' && cell.isEmpty) {
      inQuotes = true;
    } else if (ch == separator) {
      endCell();
    } else if (ch == '\n') {
      endRow();
    } else if (ch != '\r') {
      cell.write(ch);
    }
  }
  if (cell.isNotEmpty || row.isNotEmpty) endRow();
  return rows;
}

/// Two names that differ only in case, spacing or punctuation are the
/// same student.
String rosterNameKey(String name) =>
    name.toLowerCase().replaceAll(RegExp(r'[^\p{L}]', unicode: true), '');

const _headerSearchRows = 30;

enum _Role { name, last, first, middle, id, email }

String _tidyCell(String cell) {
  final text = cell.replaceAll(RegExp(r'\s+'), ' ').trim();
  // Excel keeps long numbers (LRNs, ID numbers) as 1.2E11 or 123.0.
  if (RegExp(r'^\d+\.0+$').hasMatch(text)) {
    return text.substring(0, text.indexOf('.'));
  }
  if (RegExp(r'^\d(\.\d+)?[eE]\+?\d+$').hasMatch(text)) {
    final value = num.tryParse(text);
    if (value != null && value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
  }
  return text;
}

String _separatorOf(String text) {
  final firstLine = text.split('\n').first;
  if (firstLine.contains('\t')) return '\t';
  final semicolons = ';'.allMatches(firstLine).length;
  final commas = ','.allMatches(firstLine).length;
  return semicolons > commas ? ';' : ',';
}

/// Column → role, when [row] reads like a header with a name column.
Map<int, _Role>? _headerRoles(List<String> row) {
  final roles = <int, _Role>{};
  for (final (i, cell) in row.indexed) {
    final role = _roleOf(cell);
    if (role != null && !roles.containsValue(role)) roles[i] = role;
  }
  final hasName = roles.values.any(
    (r) => r == _Role.name || r == _Role.last || r == _Role.first,
  );
  return hasName ? roles : null;
}

_Role? _roleOf(String header) {
  final h = header.toLowerCase().replaceAll(RegExp('[^a-z]+'), ' ').trim();
  if (h.isEmpty || h.split(' ').length > 8) return null;
  if (h.contains('email') || h.startsWith('e mail')) return _Role.email;
  if (h.startsWith('lrn') ||
      h.contains('learner reference') ||
      const {
        'id',
        'id no',
        'id number',
        'student id',
        'student id no',
        'student id number',
        'student no',
        'student number',
        'school id no',
      }.contains(h)) {
    return _Role.id;
  }
  if (const {'last name', 'surname', 'family name', 'last'}.contains(h)) {
    return _Role.last;
  }
  if (const {'first name', 'given name', 'first'}.contains(h)) {
    return _Role.first;
  }
  if (const {'middle name', 'middle initial', 'mi', 'middle'}.contains(h)) {
    return _Role.middle;
  }
  final words = h.split(' ');
  if (words.contains('name') ||
      words.contains('names') ||
      const {'student', 'students', 'learner', 'learners'}.contains(h)) {
    return _Role.name;
  }
  return null;
}

RosterEntry? _entryByHeader(List<String> row, Map<int, _Role> roles) {
  String cellFor(_Role role) {
    for (final MapEntry(key: i, value: r) in roles.entries) {
      if (r == role && i < row.length) return row[i];
    }
    return '';
  }

  final last = cellFor(_Role.last);
  final given = [
    cellFor(_Role.first),
    cellFor(_Role.middle),
  ].where((p) => p.isNotEmpty).join(' ');
  final full = cellFor(_Role.name);
  final name = full.isNotEmpty
      ? full
      : [last, given].where((p) => p.isNotEmpty).join(', ');
  if (!_isStudentName(name)) return null;
  final email = cellFor(_Role.email);
  return RosterEntry(
    name,
    studentId: _orNull(cellFor(_Role.id)),
    email: _orNull(email),
  );
}

RosterEntry? _entryByContent(List<String> row) {
  String? email;
  String? id;
  final nameParts = <String>[];
  for (final cell in row) {
    if (cell.isEmpty || _isRowNumber(cell) || _isSexMark(cell)) continue;
    if (cell.contains('@') && isEmailOrBlank(cell)) {
      email ??= cell;
    } else if (_looksLikeId(cell)) {
      id ??= cell;
    } else {
      nameParts.add(cell);
    }
  }
  final name = nameParts.join(' ');
  if (!_isStudentName(name)) return null;
  return RosterEntry(name, studentId: id, email: email);
}

bool _isRowNumber(String cell) => RegExp(r'^\d{1,3}[.)]?$').hasMatch(cell);

bool _isSexMark(String cell) =>
    RegExp(r'^(m|f|male|female)$', caseSensitive: false).hasMatch(cell);

/// Mostly digits, at least four: an LRN, "2024-00123", "S2024-001".
bool _looksLikeId(String cell) {
  final digits = RegExp(r'\d').allMatches(cell).length;
  final letters = RegExp(r'\p{L}', unicode: true).allMatches(cell).length;
  return digits >= 4 && letters * 2 <= digits && !cell.contains(' ');
}

/// Not blank, a heading ("Name", "Boys") or a total row.
bool _isStudentName(String name) =>
    name.isNotEmpty &&
    cleanName(name) != null &&
    !RegExp(r'\btotal\b', caseSensitive: false).hasMatch(name);

String? _orNull(String text) => text.isEmpty ? null : text;
