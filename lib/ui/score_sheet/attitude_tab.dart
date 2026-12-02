import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/domain/rubric.dart';
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/score_sheet/attitude_list.dart';
import 'package:egrado/ui/score_sheet/score_grid.dart';
import 'package:egrado/ui/score_sheet/score_sheet_view_model.dart';
import 'package:egrado/ui/score_sheet/sheet_column.dart';
import 'package:egrado/ui/score_sheet/task_form_sheet.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Starts the selected period's attitude rubric, counted under the
/// category that looks like activities.
Future<void> startAttitudeRubric(BuildContext context) async {
  final vm = context.read<ScoreSheetViewModel>();
  final leaves = vm.scheme?.leaves ?? const [];
  if (leaves.isEmpty) return;
  final categoryId = guessCategory(
    const ['activit', 'perform', 'quiz'],
    leaves,
    leaves.first.id,
  );
  final id = await vm.startAttitudeRubric(categoryId: categoryId);
  if (id == null && context.mounted) {
    showMessage(context, Messages.saveFailed);
  }
}

/// The Attitude tab: the period's rubric, a column per criterion, each
/// student rated out of 10. Their attitude score is the average, and it
/// counts as one activity in the grade.
class AttitudeTab extends StatelessWidget {
  const AttitudeTab({
    super.key,
    required this.top,
    required this.onTotalTap,
    required this.onEditingChanged,
  });

  final Widget top;

  /// The rubric's total column: edit or delete the rubric.
  final void Function(SheetColumn column) onTotalTap;
  final ValueChanged<bool> onEditingChanged;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ScoreSheetViewModel>();
    final rubric = vm.attitudeRubric;
    final scheme = vm.scheme;
    if (rubric == null || scheme == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          top,
          Expanded(
            child: _StartRubric(onStart: () => startAttitudeRubric(context)),
          ),
        ],
      );
    }
    final total = formatScore(rubric.highestScore);
    final criteria = rubric.criteria ?? const <String>[];
    final autoLabel = switch (attendanceCriterion(criteria)) {
      final i? => criteria[i],
      null => null,
    };
    final categoryLabel = scheme.leaf(rubric.tag.categoryId)?.label;
    final note = _RubricNote(
      text:
          'Rate each criterion out of $total. The attitude score is '
          'the average'
          '${categoryLabel == null ? '' : ' and counts in $categoryLabel'}.'
          '${autoLabel == null ? '' : ' “$autoLabel” (Auto) fills itself from the Attendance tab until you type a rating.'}',
    );
    if (vm.layout == SheetLayout.list) {
      final columns = vm.rubricColumns;
      return AttitudeList(
        top: top,
        note: note,
        criteria: columns.whereType<TaskColumn>().toList(),
        total: columns.whereType<RubricColumn>().firstOrNull,
        students: vm.students,
        isAuto: vm.isAttendanceCriterion,
        onSaveMark: vm.setCriterionMark,
        onCriterionTap: (c) => _onCriterionTap(context, c, rubric),
      );
    }
    return ScoreGrid(
      top: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [top, note],
      ),
      columns: vm.rubricColumns,
      students: vm.students,
      grades: vm.grades,
      scheme: scheme,
      periodLabel: scheme.periodLabel(vm.period),
      headerLabel: (c) => switch (c) {
        RubricColumn() => 'Attitude score',
        _ when vm.isAttendanceCriterion(c) => 'Auto',
        _ => '#${(parseCriterionColumnId(c.id)?.$2 ?? 0) + 1}',
      },
      allowExcused: false,
      entryHint: 'Enter saves and goes to the next student.',
      onSaveMark: vm.setCriterionMark,
      onColumnTap: (c) =>
          c is TaskColumn ? _onCriterionTap(context, c, rubric) : onTotalTap(c),
      onReadOnlyCellTap: (_) => showMessage(
        context,
        'The attitude score is the average of the criteria. Type ratings '
        'in the criteria columns.',
      ),
      onEditingChanged: onEditingChanged,
    );
  }

  Future<void> _onCriterionTap(
    BuildContext context,
    TaskColumn column,
    GradedTask rubric,
  ) async {
    final vm = context.read<ScoreSheetViewModel>();
    final numbers = [for (final s in vm.students) s.number];
    final blanks = column.blankCount(numbers);
    final full = formatScore(rubric.highestScore);
    final action = await showModalBottomSheet<_CriterionAction>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _CriterionActionsSheet(
        title: column.title,
        blanks: blanks,
        full: full,
      ),
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _CriterionAction.fillFull:
        final filled = await vm.fillCriterion(column.id, rubric.highestScore);
        if (!context.mounted) return;
        showMessage(
          context,
          filled == null
              ? Messages.saveFailed
              : '$filled ${filled == 1 ? 'student' : 'students'} got $full.',
        );
      case _CriterionAction.rename:
        final name = await _askName(context, column.title);
        final index = parseCriterionColumnId(column.id)?.$2;
        if (name == null || index == null || !context.mounted) return;
        if (!await vm.renameCriterion(rubric.id, index, name) &&
            context.mounted) {
          showMessage(context, Messages.saveFailed);
        }
      case _CriterionAction.clear:
        final ok = await confirmAction(
          context,
          title: 'Clear these ratings?',
          message: 'Every rating typed in for "${column.title}" is removed.',
          confirmLabel: 'Clear',
          destructive: true,
        );
        if (!ok || !context.mounted) return;
        if (!await vm.clearCriterion(column.id) && context.mounted) {
          showMessage(context, Messages.saveFailed);
        }
    }
  }

  Future<String?> _askName(BuildContext context, String current) {
    final controller = TextEditingController(text: current);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename criterion'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Criterion'),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
  }
}

class _StartRubric extends StatelessWidget {
  const _StartRubric({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: [
        const EmptyState(
          icon: Icons.emoji_people_outlined,
          title: 'No attitude rubric this term yet',
          message:
              'Rate each student on ten criteria (respect, punctuality, '
              'participation, honesty and more), each out of 10. Their '
              'average becomes the attitude score and counts in the grade. '
              'You can rename the criteria.',
        ),
        Center(
          child: FilledButton.icon(
            onPressed: onStart,
            icon: const Icon(Icons.checklist),
            label: const Text('Start attitude rubric'),
          ),
        ),
      ],
    );
  }
}

class _RubricNote extends StatelessWidget {
  const _RubricNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primarySoft,
      padding: const EdgeInsets.symmetric(horizontal: Gap.m, vertical: Gap.s),
      child: Text(
        text,
        style: const TextStyle(fontSize: 15, color: AppColors.primary),
      ),
    );
  }
}

enum _CriterionAction { fillFull, rename, clear }

class _CriterionActionsSheet extends StatelessWidget {
  const _CriterionActionsSheet({
    required this.title,
    required this.blanks,
    required this.full,
  });

  final String title;
  final int blanks;
  final String full;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Gap.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: text.headlineSmall),
            const SizedBox(height: Gap.m),
            ListGroup(
              children: [
                if (blanks > 0)
                  ListRow(
                    leading: const Icon(Icons.star_outline),
                    title: 'Give $full to the blanks',
                    subtitle:
                        '$blanks ${blanks == 1 ? 'student' : 'students'} '
                        'not rated yet',
                    onTap: () =>
                        Navigator.pop(context, _CriterionAction.fillFull),
                  ),
                ListRow(
                  leading: const Icon(Icons.edit_outlined),
                  title: 'Rename this criterion',
                  onTap: () => Navigator.pop(context, _CriterionAction.rename),
                ),
                ListRow(
                  leading: const Icon(Icons.backspace_outlined),
                  title: 'Clear its ratings',
                  onTap: () => Navigator.pop(context, _CriterionAction.clear),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
