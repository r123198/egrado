import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/ui/score_sheet/list_parts.dart';
import 'package:egrado/ui/score_sheet/score_grid.dart';
import 'package:egrado/ui/score_sheet/sheet_column.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:flutter/material.dart';

/// Ratings this high or lower get a button each; above it, a box to type.
const int _mostButtons = 10;

/// The Attitude tab as a simple form: one student at a time, a row of
/// rating buttons for each criterion, then on to the next student.
class AttitudeList extends StatefulWidget {
  const AttitudeList({
    super.key,
    required this.top,
    required this.note,
    required this.criteria,
    required this.total,
    required this.students,
    required this.isAuto,
    required this.onSaveMark,
    required this.onCriterionTap,
  });

  final Widget top;
  final Widget note;

  /// One column per criterion.
  final List<TaskColumn> criteria;

  /// The attitude score worked out from the ratings.
  final RubricColumn? total;
  final List<Student> students;
  final bool Function(SheetColumn column) isAuto;
  final SaveMark onSaveMark;
  final void Function(TaskColumn column) onCriterionTap;

  @override
  State<AttitudeList> createState() => _AttitudeListState();
}

class _AttitudeListState extends State<AttitudeList> {
  int _index = 0;

  int get _clampedIndex => _index.clamp(0, widget.students.length - 1);

  void _go(int index) => setState(() => _index = index);

  Future<void> _save(String columnId, int number, TaskMark? mark) async {
    final saved = await widget.onSaveMark(columnId, number, mark);
    if (!saved && mounted) {
      showMessage(context, 'That rating could not be saved. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final index = _clampedIndex;
    final student = widget.students[index];
    final isLast = index == widget.students.length - 1;
    return SheetListPage(
      top: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [widget.top, widget.note],
      ),
      children: [
        _StudentHeader(
          student: student,
          position: index + 1,
          count: widget.students.length,
          score: _scoreText(student.number),
          students: widget.students,
          onPrevious: index > 0 ? () => _go(index - 1) : null,
          onNext: isLast ? null : () => _go(index + 1),
          onChoose: _go,
        ),
        for (var i = 0; i < widget.criteria.length; i++)
          _CriterionRow(
            key: ValueKey('${widget.criteria[i].id}/${student.number}'),
            position: i + 1,
            column: widget.criteria[i],
            student: student,
            isAuto: widget.isAuto(widget.criteria[i]),
            onSave: (mark) =>
                _save(widget.criteria[i].id, student.number, mark),
            onTitleTap: () => widget.onCriterionTap(widget.criteria[i]),
          ),
        const SizedBox(height: Gap.m),
        if (!isLast)
          FilledButton.icon(
            onPressed: () => _go(index + 1),
            icon: const Icon(Icons.arrow_forward),
            label: Text('Next: ${widget.students[index + 1].name}'),
          ),
      ],
    );
  }

  String _scoreText(int number) {
    final total = widget.total;
    final score = total?.scoreOf(number);
    if (total == null || score == null) return 'Not rated yet';
    return 'Attitude score ${formatScore(score)} / '
        '${formatScore(total.highestScore)}';
  }
}

class _StudentHeader extends StatelessWidget {
  const _StudentHeader({
    required this.student,
    required this.position,
    required this.count,
    required this.score,
    required this.students,
    required this.onPrevious,
    required this.onNext,
    required this.onChoose,
  });

  final Student student;
  final int position;
  final int count;
  final String score;
  final List<Student> students;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final ValueChanged<int> onChoose;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: Gap.s),
      padding: const EdgeInsets.symmetric(vertical: Gap.s),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Previous student',
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: PopupMenuButton<int>(
              tooltip: 'Choose a student',
              onSelected: onChoose,
              itemBuilder: (_) => [
                for (var i = 0; i < students.length; i++)
                  PopupMenuItem(
                    value: i,
                    child: Text('${students[i].number}. ${students[i].name}'),
                  ),
              ],
              child: Column(
                children: [
                  // The arrow says the name opens a list of students.
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          student.name,
                          textAlign: TextAlign.center,
                          style: text.titleLarge,
                        ),
                      ),
                      const Icon(
                        Icons.arrow_drop_down,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                  Text(
                    'Student $position of $count · $score',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Next student',
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

class _CriterionRow extends StatelessWidget {
  const _CriterionRow({
    super.key,
    required this.position,
    required this.column,
    required this.student,
    required this.isAuto,
    required this.onSave,
    required this.onTitleTap,
  });

  final int position;
  final TaskColumn column;
  final Student student;
  final bool isAuto;
  final Future<void> Function(TaskMark? mark) onSave;
  final VoidCallback onTitleTap;

  @override
  Widget build(BuildContext context) {
    final highest = column.highestScore;
    final rating = column.scoreOf(student.number);
    final useButtons =
        highest == highest.roundToDouble() && highest <= _mostButtons;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: Gap.s),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onTitleTap,
            child: Text(
              '$position. ${column.title}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
          if (isAuto)
            const Text(
              'Filled from attendance until you pick a rating.',
              style: TextStyle(fontSize: 14, color: AppColors.inkMuted),
            ),
          const SizedBox(height: Gap.xs),
          if (useButtons)
            Wrap(
              spacing: Gap.xs,
              runSpacing: Gap.xs,
              children: [
                for (var r = 1; r <= highest; r++)
                  QuickMarkButton(
                    label: '$r',
                    tooltip: '${column.title}: $r',
                    isSelected: rating == r,
                    // Tapping the chosen rating again clears it.
                    onPressed: () =>
                        onSave(rating == r ? null : ScoredMark(r.toDouble())),
                  ),
                if (rating != null && rating != rating.roundToDouble())
                  Padding(
                    padding: const EdgeInsets.only(top: Gap.s),
                    child: Text('Now ${formatScore(rating)}'),
                  ),
              ],
            )
          else
            MarkField(
              mark: column.marks[student.number],
              highestScore: highest.toDouble(),
              semanticLabel: '${column.title} rating for ${student.name}',
              allowExcused: false,
              onSave: (mark) async {
                await onSave(mark);
                return true;
              },
            ),
        ],
      ),
    );
  }
}
