import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/grading/term_grade.dart';
import 'package:egrado/ui/score_sheet/sheet_column.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Sizes of the score sheet, shared by headers and rows so they line up.
/// They grow with the reader's text size, so large text never spills out
/// of a cell.
@immutable
class SheetSize {
  const SheetSize._(this._factor, this._isWide);

  factory SheetSize.of(BuildContext context) {
    final scaled = MediaQuery.textScalerOf(context).scale(16) / 16;
    return SheetSize._(
      scaled.clamp(1.0, 2.5),
      MediaQuery.sizeOf(context).width >= Breakpoints.expanded,
    );
  }

  final double _factor;
  final bool _isWide;

  double get rowHeight => 64 * _factor;
  double get headerHeight => 128 * _factor;
  double get cellWidth => (_isWide ? 100 : 90) * _factor;
  double get summaryWidth => 88 * _factor;
  double get gradeWidth => (_isWide ? 104 : 80) * _factor;
  double get nameWidth => (_isWide ? 260 : 132) * _factor.clamp(1.0, 1.4);
}

/// Grades below this percentage are shown as at risk.
const double kAtRiskPercent = 75;

/// The top of one activity column: what it is, out of how much, and how
/// the class did. Tapping it opens the column's actions.
class ColumnHeaderCell extends StatelessWidget {
  const ColumnHeaderCell({
    super.key,
    required this.column,
    required this.categoryLabel,
    required this.studentNumbers,
    required this.onTap,
  });

  final SheetColumn column;
  final String categoryLabel;
  final List<int> studentNumbers;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = SheetSize.of(context);
    final column = this.column;
    final isScanned = column is ScannedColumn;
    final icon = switch (column) {
      ScannedColumn() => Icons.document_scanner_outlined,
      RubricColumn() => Icons.checklist,
      TaskColumn() => Icons.edit_note,
    };
    final blanks = column.blankCount(studentNumbers);
    final average = column.averagePercent(studentNumbers);
    final status = !column.isCounted
        ? ('Key unfinished', AppColors.check)
        : blanks > 0
        ? ('$blanks blank', AppColors.check)
        : average != null
        ? ('Avg ${average.round()}%', AppColors.inkMuted)
        : ('No scores', AppColors.inkMuted);
    return Semantics(
      button: true,
      label:
          '${column.title}, out of ${formatScore(column.highestScore)}, '
          '$categoryLabel${isScanned ? ', scanned' : ''}. ${status.$1}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: size.cellWidth,
          height: size.headerHeight,
          padding: const EdgeInsets.fromLTRB(8, 8, 6, 6),
          decoration: const BoxDecoration(
            border: Border(right: BorderSide(color: AppColors.line)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 16, color: AppColors.primary),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(
                      categoryLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Text(
                  column.title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              Text(
                'of ${formatScore(column.highestScore)}',
                style: const TextStyle(fontSize: 14, color: AppColors.ink),
              ),
              Text(
                status.$1,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: status.$2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One student's score in one column, when not being edited.
class ScoreCell extends StatelessWidget {
  const ScoreCell({
    super.key,
    required this.column,
    required this.studentNumber,
    required this.onTap,
  });

  final SheetColumn column;
  final int studentNumber;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = SheetSize.of(context);
    final score = column.scoreOf(studentNumber);
    final excused = column.isExcused(studentNumber);
    final isScanned = column is ScannedColumn;
    final isReadOnly = column is! TaskColumn;
    final percent = score == null || column.highestScore <= 0
        ? null
        : score * 100 / column.highestScore;
    final atRisk = percent != null && percent < kAtRiskPercent;
    final String label;
    final String spoken;
    if (excused) {
      label = 'EX';
      spoken = 'excused';
    } else if (score == null) {
      label = '—';
      spoken = isScanned ? 'not scanned' : 'blank';
    } else {
      label = formatScore(score);
      spoken = '$label of ${formatScore(column.highestScore)}';
    }
    return Semantics(
      button: !isReadOnly,
      label: '${column.title}: $spoken',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: size.cellWidth,
          height: size.rowHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isReadOnly ? AppColors.paper : AppColors.surface,
            border: const Border(
              right: BorderSide(color: AppColors.line),
              bottom: BorderSide(color: AppColors.line),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: excused ? 16 : 20,
                  fontWeight: FontWeight.w700,
                  color: score == null ? AppColors.inkMuted : AppColors.ink,
                ),
              ),
              if (percent != null)
                Text(
                  '${percent.round()}%',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: atRisk ? FontWeight.w700 : FontWeight.w400,
                    color: atRisk ? AppColors.wrong : AppColors.inkMuted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A student's name at the start of their row, with a flag when some of
/// their work is still blank.
class NameCell extends StatelessWidget {
  const NameCell({
    super.key,
    required this.number,
    required this.name,
    required this.width,
    required this.missed,
    this.isActive = false,
  });

  final int number;
  final String name;
  final double width;
  final int missed;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final size = SheetSize.of(context);
    return Container(
      width: width,
      height: size.rowHeight,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: isActive ? AppColors.primarySoft : AppColors.surface,
        border: const Border(
          right: BorderSide(color: AppColors.line, width: 2),
          bottom: BorderSide(color: AppColors.line),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 26,
            child: Text(
              '$number',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: missed > 0 ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                if (missed > 0)
                  Text(
                    '$missed blank',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.check,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A top-level category's percentage for one student ("CS 86.4%").
class SummaryCell extends StatelessWidget {
  const SummaryCell({super.key, required this.score});

  final ComponentScore? score;

  @override
  Widget build(BuildContext context) {
    final size = SheetSize.of(context);
    final percentage = score?.percentage;
    return Container(
      width: size.summaryWidth,
      height: size.rowHeight,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.primarySoft,
        border: Border(
          right: BorderSide(color: AppColors.line),
          bottom: BorderSide(color: AppColors.line),
        ),
      ),
      child: Text(
        percentage == null ? '—' : '${percentage.toStringAsFixed(1)}%',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: percentage != null && percentage < kAtRiskPercent
              ? AppColors.wrong
              : AppColors.ink,
        ),
      ),
    );
  }
}

/// The period grade, pinned at the end of every row: "2.25" over "84"
/// for college, "88" over "Benchmarking" for DepEd.
class GradeCell extends StatelessWidget {
  const GradeCell({super.key, required this.grade, required this.scale});

  final TermGrade? grade;
  final GradeScale scale;

  @override
  Widget build(BuildContext context) {
    final size = SheetSize.of(context);
    final value = grade?.grade;
    final passes = value == null || scale.passes(value);
    final (String big, String small) = switch (value) {
      null => ('—', 'not final'),
      final v when scale.marksFirst => (scale.mark(v), '$v'),
      final v => ('$v', scale.mark(v)),
    };
    return Semantics(
      label: value == null ? 'No grade yet' : 'Grade $big, $small',
      excludeSemantics: true,
      child: Container(
        width: size.gradeWidth,
        height: size.rowHeight,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: passes ? AppColors.surface : AppColors.wrongSoft,
          border: const Border(
            left: BorderSide(color: AppColors.ink, width: 2),
            bottom: BorderSide(color: AppColors.line),
          ),
        ),
        // Shrinks rather than overflows at large text sizes.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                big,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: passes ? AppColors.ink : AppColors.wrong,
                ),
              ),
              Text(
                small,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: passes ? AppColors.inkMuted : AppColors.wrong,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A plain header box for the name, summary and grade columns.
class PlainHeaderCell extends StatelessWidget {
  const PlainHeaderCell({
    super.key,
    required this.width,
    required this.title,
    this.detail,
    this.background = AppColors.surface,
    this.border = const Border(right: BorderSide(color: AppColors.line)),
  });

  final double width;
  final String title;
  final String? detail;
  final Color background;
  final Border border;

  @override
  Widget build(BuildContext context) {
    final size = SheetSize.of(context);
    final detail = this.detail;
    return Container(
      width: width,
      height: size.headerHeight,
      padding: const EdgeInsets.all(8),
      alignment: Alignment.bottomLeft,
      decoration: BoxDecoration(color: background, border: border),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Text(
              title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                height: 1.15,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
          if (detail != null)
            Text(
              detail,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: AppColors.inkMuted),
            ),
        ],
      ),
    );
  }
}

/// A category name short enough for a column header: "Quizzes &
/// Activities" → "Q&A", "Assignments" → "Assign.", "Exam" → "Exam".
String shortCategoryLabel(GradeCategory category) {
  if (category.code case final code?) return code;
  final label = category.label.trim();
  if (label.length <= 9) return label;
  final words = label.split(RegExp(r'\s+'));
  if (words.length > 1) {
    return words
        .map((w) => w == '&' || w.toLowerCase() == 'and' ? '&' : w[0])
        .join()
        .toUpperCase();
  }
  return '${label.substring(0, 6)}.';
}

/// Keeps a sheet's column titles on screen while the rows scroll under
/// them.
class SheetHeaderDelegate extends SliverPersistentHeaderDelegate {
  const SheetHeaderDelegate({required this.extent, required this.child});

  final double extent;
  final Widget child;

  @override
  double get minExtent => extent;
  @override
  double get maxExtent => extent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      SizedBox(height: extent, child: child);

  @override
  bool shouldRebuild(SheetHeaderDelegate old) =>
      old.extent != extent || old.child != child;
}
