import 'package:egrado/domain/overviews.dart';
import 'package:egrado/ui/core/navigation.dart';
import 'package:egrado/ui/exam/exam_view.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:flutter/material.dart';

/// One test in a list: its name, how far checking has got, and a warning
/// when the answer key still needs finishing. Opens the test on tap.
class TestRow extends StatelessWidget {
  const TestRow({
    super.key,
    required this.overview,
    this.classSize,
    this.showClass = false,
  });

  final ExamOverview overview;

  /// Overrides [ExamOverview.classSize] when the caller knows it better.
  final int? classSize;

  /// Names the class, for lists that mix tests from several classes.
  final bool showClass;

  @override
  Widget build(BuildContext context) {
    final exam = overview.exam;
    final checked = overview.checkedCount;
    final size = classSize ?? overview.classSize;
    final done = size > 0 && checked >= size;
    final progress = size > 0
        ? '$checked of $size checked'
        : '$checked checked';
    final subtitle = [
      if (showClass) overview.className,
      if (exam.hasCompleteKey && !done) progress,
    ].join('  ·  ');
    return ListRow(
      title: exam.title,
      subtitle: subtitle.isEmpty ? null : subtitle,
      status: !exam.hasCompleteKey
          ? const StatusLine(
              icon: Icons.vpn_key_outlined,
              text: 'Answer key not finished',
              color: AppColors.check,
            )
          : done
          ? const StatusLine(
              icon: Icons.check_circle_outline,
              text: 'All papers checked',
              color: AppColors.correct,
            )
          : null,
      chevron: true,
      onTap: () => openFullScreen<void>(context, ExamPage(exam.id)),
    );
  }
}
