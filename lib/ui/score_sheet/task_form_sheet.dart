import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/ui/score_sheet/score_sheet_view_model.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// What the teacher filled in for a hand-scored activity.
@immutable
class TaskDraft {
  const TaskDraft({
    required this.title,
    required this.highestScore,
    required this.categoryId,
  });

  final String title;
  final double highestScore;
  final String categoryId;
}

/// A ready-made start: tapping one fills in a numbered title, a usual
/// total and the category it most likely counts under.
@immutable
class _Starter {
  const _Starter(this.label, this.icon, this.total, this.keywords);

  final String label;
  final IconData icon;
  final double? total;

  /// Matched against category labels to guess where it counts.
  final List<String> keywords;
}

const _starters = [
  _Starter('Quiz', Icons.quiz_outlined, null, ['quiz', 'written']),
  _Starter('Activity', Icons.extension_outlined, null, [
    'activit',
    'perform',
    'quiz',
  ]),
  _Starter('Oral recitation', Icons.record_voice_over_outlined, null, [
    'activit',
    'perform',
    'quiz',
  ]),
  _Starter('Attitude', Icons.emoji_people_outlined, 10, [
    'activit',
    'perform',
    'quiz',
  ]),
  _Starter('Project', Icons.build_outlined, 100, ['perform', 'activit']),
  _Starter('Assignment', Icons.home_work_outlined, null, ['assign', 'written']),
  _Starter('Exam', Icons.school_outlined, 100, ['exam', 'assessment']),
];

/// The leaf whose label best fits [keywords], or [fallback].
String guessCategory(
  List<String> keywords,
  List<GradeCategory> leaves,
  String fallback,
) {
  for (final word in keywords) {
    for (final leaf in leaves) {
      if (leaf.label.toLowerCase().contains(word)) return leaf.id;
    }
  }
  return fallback;
}

/// Bottom sheet to add a hand-scored activity, or edit one ([editing]).
/// Pops a [TaskDraft], or null when cancelled.
class TaskFormSheet extends StatefulWidget {
  const TaskFormSheet({
    super.key,
    required this.leaves,
    required this.leafShares,
    required this.periodLabel,
    required this.suggestTitle,
    this.initialCategory,
    this.editing,
    this.highestEntered = 0,
  });

  final List<GradeCategory> leaves;
  final Map<String, double> leafShares;
  final String periodLabel;
  final String Function(String base) suggestTitle;
  final String? initialCategory;
  final GradedTask? editing;

  /// The highest score already typed in, so the total can't drop below it.
  final num highestEntered;

  @override
  State<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends State<TaskFormSheet> {
  late final TextEditingController _title;
  late final TextEditingController _total;
  late String _category;
  String? _titleError;
  String? _totalError;

  bool get _isEditing => widget.editing != null;

  @override
  void initState() {
    super.initState();
    final editing = widget.editing;
    _title = TextEditingController(text: editing?.title ?? '');
    _total = TextEditingController(
      text: editing == null ? '' : formatScore(editing.highestScore),
    );
    final first = widget.leaves.first.id;
    _category =
        editing?.tag.categoryId ??
        (widget.leaves.any((l) => l.id == widget.initialCategory)
            ? widget.initialCategory!
            : first);
  }

  @override
  void dispose() {
    _title.dispose();
    _total.dispose();
    super.dispose();
  }

  void _useStarter(_Starter starter) {
    setState(() {
      _title.text = widget.suggestTitle(starter.label);
      if (starter.total case final total?) _total.text = formatScore(total);
      _category = guessCategory(starter.keywords, widget.leaves, _category);
      _titleError = null;
    });
  }

  void _save() {
    final title = _title.text.trim();
    final total = double.tryParse(_total.text.trim().replaceAll(',', '.'));
    setState(() {
      _titleError = title.isEmpty ? 'Give it a name' : null;
      _totalError = switch (total) {
        null => 'Type the total points, e.g. 25',
        final t when !t.isFinite || t <= 0 => 'Must be more than 0',
        final t when t > _maxTotal => 'At most ${_maxTotal.toInt()}',
        final t when t < widget.highestEntered =>
          'A student already has ${formatScore(widget.highestEntered)}',
        _ => null,
      };
    });
    if (_titleError != null || _totalError != null || total == null) return;
    Navigator.pop(
      context,
      TaskDraft(title: title, highestScore: total, categoryId: _category),
    );
  }

  static const _maxTotal = 1000.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Gap.m, Gap.m, Gap.m, Gap.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _isEditing ? 'Edit activity' : 'New activity',
                style: text.headlineSmall,
              ),
              const SizedBox(height: Gap.xs),
              Text(
                _isEditing
                    ? 'Scores already typed in are kept.'
                    : 'Counts toward ${widget.periodLabel}. You type in '
                          'the scores yourself.',
                style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
              ),
              if (!_isEditing) ...[
                const SizedBox(height: Gap.m),
                Text('Start from', style: text.titleMedium),
                const SizedBox(height: Gap.s),
                Wrap(
                  spacing: Gap.s,
                  runSpacing: Gap.s,
                  children: [
                    for (final s in _starters)
                      ActionChip(
                        avatar: Icon(s.icon, color: AppColors.primary),
                        label: Text(s.label),
                        onPressed: () => _useStarter(s),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: Gap.m),
              TextField(
                controller: _title,
                autofocus: _isEditing,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Name',
                  hintText: 'e.g. Pregnancy Passport',
                  errorText: _titleError,
                ),
              ),
              const SizedBox(height: Gap.m),
              TextField(
                controller: _total,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _save(),
                decoration: InputDecoration(
                  labelText: 'Total points',
                  hintText: 'e.g. 25',
                  helperText: 'The highest score a student can get',
                  errorText: _totalError,
                ),
              ),
              const SizedBox(height: Gap.m),
              Text('Counts toward', style: text.titleMedium),
              const SizedBox(height: Gap.s),
              for (final leaf in widget.leaves)
                _CategoryOption(
                  leaf: leaf,
                  share: widget.leafShares[leaf.id],
                  selected: leaf.id == _category,
                  onTap: () => setState(() => _category = leaf.id),
                ),
              const SizedBox(height: Gap.m),
              FilledButton(
                onPressed: _save,
                child: Text(_isEditing ? 'Save changes' : 'Add activity'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryOption extends StatelessWidget {
  const _CategoryOption({
    required this.leaf,
    required this.share,
    required this.selected,
    required this.onTap,
  });

  final GradeCategory leaf;
  final double? share;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final share = this.share;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.xs),
      child: Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(
              horizontal: Gap.m,
              vertical: Gap.s,
            ),
            decoration: BoxDecoration(
              color: selected ? AppColors.primarySoft : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.line,
                width: selected ? 2 : 1.5,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? AppColors.primary : AppColors.inkMuted,
                ),
                const SizedBox(width: Gap.s),
                Expanded(
                  child: Text(
                    leaf.label,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (share != null)
                  Text(
                    '${formatGradeShare(share)} of grade',
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.inkMuted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
