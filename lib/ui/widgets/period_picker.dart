import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:flutter/material.dart';

/// The grading periods the teacher has started, to move between them.
/// With one period there is nothing to switch, so nothing shows. Starting
/// the next period is [AddPeriodButton], in the app bar.
class PeriodPicker extends StatelessWidget {
  const PeriodPicker({
    super.key,
    required this.scheme,
    required this.shown,
    required this.selected,
    required this.onSelect,
  });

  final GradingScheme scheme;

  /// Periods 1 to [shown] can be picked.
  final int shown;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    if (shown <= 1) return const SizedBox.shrink();
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: _Dropdown(picker: this),
    );
  }
}

/// "Add Midterm", kept in the app bar apart from the period on screen. It
/// is locked until the latest period is done, that is, until every part of
/// its grade has a score; tapped while locked, it says what is missing.
class AddPeriodButton extends StatelessWidget {
  const AddPeriodButton({
    super.key,
    required this.nextLabel,
    required this.latestLabel,
    required this.missing,
    required this.onAdd,
  });

  /// The period it starts: "Midterm".
  final String nextLabel;

  /// The period that has to be done first: "Prelim".
  final String latestLabel;

  /// Parts of the grade [latestLabel] still has no score in.
  final List<String> missing;
  final VoidCallback onAdd;

  bool get isLocked => missing.isNotEmpty;

  /// Most of the app bar it may take, so the title keeps room; with
  /// large text the label is shortened ("Add Mid…") rather than overflow.
  static const double _maxShare = 0.4;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * _maxShare,
      ),
      child: _button(context),
    );
  }

  Widget _button(BuildContext context) {
    return TextButton.icon(
      style: isLocked
          ? TextButton.styleFrom(foregroundColor: AppColors.inkMuted)
          : null,
      icon: Icon(isLocked ? Icons.lock_outline : Icons.add),
      label: Text(
        'Add $nextLabel',
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
      ),
      onPressed: isLocked ? () => _explain(context) : onAdd,
    );
  }

  void _explain(BuildContext context) => showMessage(
    context,
    '$nextLabel opens once $latestLabel is done. $latestLabel still needs '
    'a score in ${missing.join(' and ')}.',
  );
}

class _Dropdown extends StatelessWidget {
  const _Dropdown({required this.picker});

  final PeriodPicker picker;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.only(left: 14, right: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary, width: 2),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: picker.selected.clamp(1, picker.shown),
          borderRadius: BorderRadius.circular(12),
          icon: const Icon(Icons.expand_more, color: AppColors.primary),
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
          items: [
            for (var p = 1; p <= picker.shown; p++)
              DropdownMenuItem(
                value: p,
                child: Text(picker.scheme.periodLabel(p)),
              ),
          ],
          onChanged: (p) {
            if (p != null) picker.onSelect(p);
          },
        ),
      ),
    );
  }
}
