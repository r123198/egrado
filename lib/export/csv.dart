/// Byte-order mark so Excel opens names with ñ, é, etc. correctly.
const _utf8Bom = '\u{FEFF}';

/// [rows] as a file that opens directly in Excel or Google Sheets.
String buildCsv(List<List<String>> rows) =>
    _utf8Bom + rows.map((r) => r.map(_escape).join(',')).join('\r\n');

String _escape(String field) {
  // Leading = + - @ would run as a formula in Excel.
  final safe = RegExp(r'^[=+\-@]').hasMatch(field) ? "'$field" : field;
  if (!safe.contains(RegExp(r'[",\r\n]'))) return safe;
  return '"${safe.replaceAll('"', '""')}"';
}
