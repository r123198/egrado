import 'package:egrado/domain/paper_check.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:flutter/material.dart';

/// Says what the code printed on the sheet found, if anything: a paper
/// for another test, a name that doesn't match the shaded number, or a
/// score moved to the student the sheet was printed for.
class PaperCheckBanner extends StatelessWidget {
  const PaperCheckBanner({
    super.key,
    required this.check,
    required this.shadedNumber,
  });

  final PaperCheck check;

  /// The number shaded on the sheet; null when it couldn't be read.
  final int? shadedNumber;

  /// True when [check] has something to say.
  static bool hasNotice(PaperCheck check) =>
      check.isOtherTest ||
      check.printedFor != null ||
      check.isPrintedForSomeoneElse;

  @override
  Widget build(BuildContext context) {
    final shaded = shadedNumber;
    if (check.isOtherTest) {
      return const NoticeBanner(
        icon: Icons.report_outlined,
        color: AppColors.wrong,
        background: AppColors.wrongSoft,
        text: 'This paper is for a different test. Check it before saving.',
      );
    }
    if (check.printedFor case final student?) {
      return NoticeBanner(
        icon: Icons.badge_outlined,
        color: AppColors.primary,
        background: AppColors.primarySoft,
        text: shaded == null
            ? 'Student number not read. Found from the name printed on '
                  'the sheet: ${student.name}.'
            : 'Printed for ${student.name}, now No. ${student.number}. '
                  'The shaded No. $shaded is out of date, so the score '
                  'goes to ${student.name}.',
      );
    }
    if (check.isPrintedForSomeoneElse) {
      return NoticeBanner(
        icon: Icons.person_off_outlined,
        text: shaded == null
            ? 'The name printed on this sheet is not on the class list. '
                  'Check the paper and choose the student.'
            : 'The name printed on this sheet is not No. $shaded or '
                  'anyone else on the class list. Check the paper.',
      );
    }
    return const SizedBox.shrink();
  }
}
