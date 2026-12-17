import 'package:egrado/grading/grading_scheme.dart';

/// Ids for the info cards a teacher can close. Each says what the card is
/// about and what it says, so a card that has something new to say (two
/// uncounted tests now, not one) shows again after being closed.
abstract final class NoticeIds {
  static String uncounted(String classId, int count) =>
      'uncounted-$classId-$count';

  static String unkeyed(String classId, int period, int count) =>
      'unkeyed-$classId-p$period-$count';

  /// Shared by the Grades screen and the score sheet, which say the same.
  static String missingParts(
    String classId,
    int period,
    List<GradeCategory> parts,
  ) => 'missing-$classId-p$period-${parts.map((c) => c.id).join('+')}';

  static String needsPrevious(String classId, int period) =>
      'previous-$classId-p$period';
}
