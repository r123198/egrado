/// The kind of school a teacher's workspace is set up for. DepEd and
/// college grade so differently that the app shows one or the other.
enum TeachingLevel {
  depEd(
    'DepEd',
    'DepEd · Kinder to Grade 12',
    'Terms or quarters, Written Work / Performance Task / Exam, and '
        'your E-Class Record',
  ),
  college(
    'College',
    'College',
    'Prelim, Midterm and Finals, your own categories and weights, and '
        'the 1.00–5.00 scale',
  );

  const TeachingLevel(this.shortLabel, this.label, this.detail);

  /// "DepEd" or "College", for sentences.
  final String shortLabel;
  final String label;
  final String detail;
}
