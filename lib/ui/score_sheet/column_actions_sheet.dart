import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/ui/score_sheet/sheet_column.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:flutter/material.dart';

/// What the teacher chose to do with a hand-scored column.
enum ColumnAction {
  edit,
  fillFull,
  fillExcused,
  addPoints,
  clear,
  delete,
  openRubric,
}

/// Actions for one column. A scanned test only explains where its scores
/// come from. Pops a [ColumnAction], or null.
class ColumnActionsSheet extends StatelessWidget {
  const ColumnActionsSheet({
    super.key,
    required this.column,
    required this.blankCount,
    required this.categoryLabel,
  });

  final SheetColumn column;
  final int blankCount;
  final String categoryLabel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final column = this.column;
    final total = formatScore(column.highestScore);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Gap.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(column.title, style: text.headlineSmall),
            const SizedBox(height: Gap.xs),
            Text(
              '$categoryLabel · out of $total',
              style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
            ),
            const SizedBox(height: Gap.m),
            switch (column) {
              ScannedColumn(:final isCounted) => Text(
                'This test is scanned, so its scores come from the answer '
                'sheets. Open the test from the Tests tab to scan or fix '
                'a paper.'
                '${isCounted ? '' : '\n\nIts answer key isn’t finished, so '
                          'it doesn’t count yet.'}',
                style: text.bodyLarge,
              ),
              RubricColumn() => ListGroup(
                children: [
                  ListRow(
                    leading: const Icon(Icons.checklist),
                    title: 'Rate students on the rubric',
                    subtitle: 'The score is the average of the criteria',
                    onTap: () =>
                        Navigator.pop(context, ColumnAction.openRubric),
                  ),
                  ListRow(
                    leading: const Icon(Icons.edit_outlined),
                    title: 'Edit name, total or category',
                    onTap: () => Navigator.pop(context, ColumnAction.edit),
                  ),
                  ListRow(
                    leading: const Icon(
                      Icons.delete_outline,
                      color: AppColors.wrong,
                    ),
                    title: 'Delete this rubric',
                    onTap: () => Navigator.pop(context, ColumnAction.delete),
                  ),
                ],
              ),
              TaskColumn() => ListGroup(
                children: [
                  ListRow(
                    leading: const Icon(Icons.edit_outlined),
                    title: 'Edit name, total or category',
                    onTap: () => Navigator.pop(context, ColumnAction.edit),
                  ),
                  if (blankCount > 0) ...[
                    ListRow(
                      leading: const Icon(Icons.star_outline),
                      title: 'Give full marks to the blanks',
                      subtitle:
                          '$blankCount '
                          '${blankCount == 1 ? 'student gets' : 'students get'} '
                          '$total',
                      onTap: () =>
                          Navigator.pop(context, ColumnAction.fillFull),
                    ),
                    ListRow(
                      leading: const Icon(Icons.event_busy_outlined),
                      title: 'Mark the blanks excused',
                      subtitle: 'Left out of their grade instead of 0',
                      onTap: () =>
                          Navigator.pop(context, ColumnAction.fillExcused),
                    ),
                  ],
                  if (column.marks.values.any((m) => m is ScoredMark))
                    ListRow(
                      leading: const Icon(Icons.exposure_plus_1),
                      title: 'Add bonus points',
                      subtitle: 'For every student with a score',
                      onTap: () =>
                          Navigator.pop(context, ColumnAction.addPoints),
                    ),
                  ListRow(
                    leading: const Icon(Icons.backspace_outlined),
                    title: 'Clear all scores',
                    onTap: () => Navigator.pop(context, ColumnAction.clear),
                  ),
                  ListRow(
                    leading: const Icon(
                      Icons.delete_outline,
                      color: AppColors.wrong,
                    ),
                    title: 'Delete this activity',
                    onTap: () => Navigator.pop(context, ColumnAction.delete),
                  ),
                ],
              ),
            },
          ],
        ),
      ),
    );
  }
}
