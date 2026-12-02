import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// The grading periods the teacher has started, and a button to start the
/// next. With one period there is nothing to switch, so only the button
/// shows; with more, a dropdown moves between them.
class PeriodPicker extends StatelessWidget {
  const PeriodPicker({
    super.key,
    required this.scheme,
    required this.shown,
    required this.selected,
    required this.onSelect,
    required this.nextLabel,
    required this.onAdd,
  });

  final GradingScheme scheme;

  /// Periods 1 to [shown] can be picked.
  final int shown;
  final int selected;
  final ValueChanged<int> onSelect;

  /// The period that can be started next, or null when all are shown.
  final String? nextLabel;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final next = nextLabel;
    if (shown <= 1 && next == null) return const SizedBox.shrink();
    return Wrap(
      spacing: Gap.s,
      runSpacing: Gap.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (shown > 1) _Dropdown(picker: this),
        if (next != null)
          TextButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: Text('Add $next'),
          ),
      ],
    );
  }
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
