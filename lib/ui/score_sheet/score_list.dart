import 'dart:async';

import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/grading/term_grade.dart';
import 'package:egrado/ui/score_sheet/list_parts.dart';
import 'package:egrado/ui/score_sheet/score_grid.dart';
import 'package:egrado/ui/score_sheet/sheet_column.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:flutter/material.dart';

/// The Scores tab as a simple list: pick one activity, then go down the
/// class typing each student's score, no table to find your way around.
class ScoreList extends StatefulWidget {
  const ScoreList({
    super.key,
    required this.top,
    required this.columns,
    required this.students,
    required this.grades,
    required this.scale,
    required this.categoryLabel,
    required this.onSaveMark,
    required this.onColumnTap,
    required this.onReadOnlyTap,
  });

  final Widget top;
  final List<SheetColumn> columns;
  final List<Student> students;
  final Map<int, TermGrade> grades;
  final GradeScale scale;
  final String Function(SheetColumn column) categoryLabel;
  final SaveMark onSaveMark;
  final void Function(SheetColumn column) onColumnTap;
  final void Function(SheetColumn column) onReadOnlyTap;

  @override
  State<ScoreList> createState() => _ScoreListState();
}

class _ScoreListState extends State<ScoreList> {
  String? _selectedId;

  /// The chosen activity; at first the newest one scored by hand.
  SheetColumn get _selected {
    final columns = widget.columns;
    for (final c in columns) {
      if (c.id == _selectedId) return c;
    }
    return columns.whereType<TaskColumn>().lastOrNull ?? columns.last;
  }

  Future<void> _save(String taskId, int number, TaskMark? mark) async {
    final saved = await widget.onSaveMark(taskId, number, mark);
    if (!saved && mounted) {
      showMessage(context, 'That score could not be saved. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final column = _selected;
    final numbers = [for (final s in widget.students) s.number];
    final blanks = column.blankCount(numbers);
    final average = column.averagePercent(numbers);
    return SheetListPage(
      top: widget.top,
      children: [
        ChoiceStrip<SheetColumn>(
          label: 'Pick an activity',
          values: widget.columns,
          labelOf: (c) => c.title,
          selected: column,
          onSelected: (c) => setState(() => _selectedId = c.id),
        ),
        ListSummaryCard(
          title: column.title,
          lines: [
            [
              'Out of ${formatScore(column.highestScore)}',
              widget.categoryLabel(column),
              if (blanks > 0) '$blanks to score',
              if (average != null) 'class average ${average.round()}%',
            ].join(' · '),
          ],
          actions: [
            OutlinedButton.icon(
              onPressed: () => widget.onColumnTap(column),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit or fill in'),
            ),
          ],
        ),
        for (final s in widget.students)
          StudentEntryRow(
            number: s.number,
            name: s.name,
            detail: _gradeLine(widget.grades[s.number]),
            detailColor: _passes(widget.grades[s.number])
                ? AppColors.inkMuted
                : AppColors.wrong,
            controls: _controls(column, s),
          ),
      ],
    );
  }

  String? _gradeLine(TermGrade? grade) {
    final value = grade?.grade;
    if (value == null) return null;
    final scale = widget.scale;
    return scale.marksFirst
        ? 'Grade ${scale.mark(value)} ($value)'
        : 'Grade $value (${scale.mark(value)})';
  }

  bool _passes(TermGrade? grade) => switch (grade?.grade) {
    final value? => widget.scale.passes(value),
    null => true,
  };

  Widget _controls(SheetColumn column, Student student) {
    final number = student.number;
    final outOf = formatScore(column.highestScore);
    return switch (column) {
      // One row: the box, then the two shortcuts sharing what is left.
      TaskColumn(:final task, :final marks) => SizedBox(
        width: _controlsWidth,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MarkField(
              key: ValueKey('${task.id}/$number'),
              mark: marks[number],
              highestScore: task.highestScore,
              semanticLabel: '${task.title} score for ${student.name}',
              onSave: (mark) => widget.onSaveMark(task.id, number, mark),
            ),
            const SizedBox(width: Gap.xs),
            Expanded(
              child: QuickMarkButton(
                label: 'Full marks',
                tooltip: 'Full marks: ${student.name}',
                isSelected: marks[number] == ScoredMark(task.highestScore),
                color: AppColors.correct,
                fill: AppColors.correctSoft,
                onPressed: () =>
                    _save(task.id, number, ScoredMark(task.highestScore)),
              ),
            ),
            const SizedBox(width: Gap.xs),
            Expanded(
              child: QuickMarkButton(
                label: 'Excused',
                tooltip: 'Excused: ${student.name}',
                isSelected: marks[number] is ExcusedMark,
                onPressed: () => _save(
                  task.id,
                  number,
                  marks[number] is ExcusedMark ? null : const ExcusedMark(),
                ),
              ),
            ),
          ],
        ),
      ),
      ScannedColumn() => _ReadOnlyScore(
        text: '${_scoreText(column, number)} / $outOf',
        note: 'from the scanned sheet',
      ),
      RubricColumn() => Wrap(
        spacing: Gap.s,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _ReadOnlyScore(
            text: '${_scoreText(column, number)} / $outOf',
            note: 'from the rubric',
          ),
          TextButton(
            onPressed: () => widget.onReadOnlyTap(column),
            child: const Text('Rate'),
          ),
        ],
      ),
    };
  }

  String _scoreText(SheetColumn column, int number) {
    if (column.isExcused(number)) return 'Excused';
    final score = column.scoreOf(number);
    return score == null ? '—' : formatScore(score);
  }
}

/// Widest a student's score box and buttons grow.
const double _controlsWidth = 380;

class _ReadOnlyScore extends StatelessWidget {
  const _ReadOnlyScore({required this.text, required this.note});

  final String text;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          text,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        Text(
          note,
          style: const TextStyle(fontSize: 13, color: AppColors.inkMuted),
        ),
      ],
    );
  }
}
