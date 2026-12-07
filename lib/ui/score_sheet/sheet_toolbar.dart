import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/grades/scheme_editor_view.dart';
import 'package:egrado/ui/score_sheet/attendance_view_model.dart';
import 'package:egrado/ui/score_sheet/score_sheet_view_model.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/period_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Pickers plus, while a category has nothing yet, why grades aren't
/// final.
class SheetTop extends StatelessWidget {
  const SheetTop({
    super.key,
    required this.scheme,
    required this.periodLabel,
    this.showCategories = true,
  });

  final GradingScheme scheme;
  final String periodLabel;

  /// Category tabs and the missing-category note: only on the Scores tab.
  final bool showCategories;

  @override
  Widget build(BuildContext context) {
    // A string, so the pickers only rebuild when the list really changes.
    final missing = context.select<ScoreSheetViewModel, String>(
      (vm) => showCategories
          ? vm.missingCategories.map((c) => c.label).join(' or ')
          : '',
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Toolbar(scheme: scheme, showCategories: showCategories),
        if (missing.isNotEmpty)
          _MissingNote(names: missing, periodLabel: periodLabel),
      ],
    );
  }
}

/// Period switcher and category tabs, like the sheets of the class
/// record, with how much of the grade each category is worth.
class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.scheme, required this.showCategories});

  final GradingScheme scheme;
  final bool showCategories;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ScoreSheetViewModel>();
    final hasPeriodPicker = vm.shownPeriods > 1 || vm.nextPeriodLabel != null;
    final hasViewSwitch = _hasSomethingToShow(context, vm);
    return Material(
      color: AppColors.paper,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Gap.m, Gap.s, 0, Gap.s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasPeriodPicker || hasViewSwitch)
              Padding(
                padding: const EdgeInsets.only(right: Gap.m, bottom: Gap.s),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: Gap.s,
                  runSpacing: Gap.s,
                  children: [
                    if (hasPeriodPicker)
                      PeriodPicker(
                        scheme: scheme,
                        shown: vm.shownPeriods,
                        selected: vm.period,
                        onSelect: vm.selectPeriod,
                        nextLabel: vm.nextPeriodLabel,
                        onAdd: () => _addPeriod(context, vm),
                      ),
                    if (hasViewSwitch) ViewSwitch(layout: vm.layout),
                  ],
                ),
              ),
            if (showCategories) _Categories(scheme: scheme),
          ],
        ),
      ),
    );
  }

  /// The view only matters once the tab has rows to show.
  bool _hasSomethingToShow(BuildContext context, ScoreSheetViewModel vm) =>
      switch (vm.mode) {
        SheetMode.scores => vm.allColumns.isNotEmpty,
        SheetMode.attendance =>
          context.watch<AttendanceViewModel>().sessionsIn(vm.period).isNotEmpty,
        SheetMode.attitude => vm.attitudeRubric != null,
      };
}

/// "List" or "Table", with the one on screen highlighted, so the teacher
/// can always see how the sheet is shown and change it.
class ViewSwitch extends StatelessWidget {
  const ViewSwitch({super.key, required this.layout});

  final SheetLayout layout;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<SheetLayout>(
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: AppColors.primary,
        selectedForegroundColor: Colors.white,
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary, width: 2),
        textStyle: const TextStyle(
          fontFamily: kFontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        iconSize: 18,
      ),
      segments: const [
        ButtonSegment(
          value: SheetLayout.list,
          icon: Icon(Icons.view_agenda_outlined),
          label: Text('List'),
          tooltip: 'One student at a time, with big buttons',
        ),
        ButtonSegment(
          value: SheetLayout.table,
          icon: Icon(Icons.grid_on),
          label: Text('Table'),
          tooltip: 'Everything side by side, like your Excel class record',
        ),
      ],
      selected: {layout},
      onSelectionChanged: (s) =>
          context.read<ScoreSheetViewModel>().selectLayout(s.first),
    );
  }
}

/// The parts of the grade as tabs, each with how many activities it has
/// and what it is worth, plus the way to change those weights.
class _Categories extends StatelessWidget {
  const _Categories({required this.scheme});

  final GradingScheme scheme;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ScoreSheetViewModel>();
    final counts = vm.columnCounts;
    final shares = vm.leafShares;
    final total = vm.allColumns.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: Gap.s),
          // Wraps rather than overflows with large text.
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Parts of the grade',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkMuted,
                ),
              ),
              if (vm.hasGradingSetup)
                TextButton.icon(
                  onPressed: () => _editWeights(context, vm, scheme),
                  icon: const Icon(Icons.tune),
                  label: const Text('Edit weights'),
                ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _CategoryTab(
                label: 'All',
                detail: _activities(total),
                selected: vm.categoryFilter == null,
                onTap: () => vm.selectCategory(null),
              ),
              for (final leaf in scheme.leaves)
                if ((shares[leaf.id] ?? 0) > 0 || counts[leaf.id] != null)
                  _CategoryTab(
                    label: leaf.label,
                    detail:
                        '${_activities(counts[leaf.id] ?? 0)} · '
                        '${formatGradeShare(shares[leaf.id] ?? 0)} of grade',
                    selected: vm.categoryFilter == leaf.id,
                    onTap: () => vm.selectCategory(leaf.id),
                  ),
              const SizedBox(width: Gap.m),
            ],
          ),
        ),
      ],
    );
  }

  static String _activities(int n) =>
      '$n ${n == 1 ? 'activity' : 'activities'}';
}

Future<void> _addPeriod(BuildContext context, ScoreSheetViewModel vm) async {
  final saved = await vm.addPeriod();
  if (!saved && context.mounted) showMessage(context, Messages.saveFailed);
}

/// Opens the weights (DepEd) or categories and weights (own rules), and
/// saves what the teacher sets.
Future<void> _editWeights(
  BuildContext context,
  ScoreSheetViewModel vm,
  GradingScheme scheme,
) async {
  final edited = await Navigator.of(context).push<GradingScheme>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => SchemeEditorPage(scheme),
    ),
  );
  if (edited == null) return;
  final saved = await vm.saveScheme(edited);
  if (!saved && context.mounted) showMessage(context, Messages.saveFailed);
}

class _CategoryTab extends StatelessWidget {
  const _CategoryTab({
    required this.label,
    required this.detail,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: Gap.xs),
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? AppColors.ink : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? AppColors.ink : AppColors.line,
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : AppColors.ink,
                  ),
                ),
                Text(
                  detail,
                  style: TextStyle(
                    fontSize: 13,
                    color: selected ? Colors.white : AppColors.inkMuted,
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

class _MissingNote extends StatelessWidget {
  const _MissingNote({required this.names, required this.periodLabel});

  /// "Assignments or Exam".
  final String names;
  final String periodLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primarySoft,
      padding: const EdgeInsets.symmetric(horizontal: Gap.m, vertical: Gap.s),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.primary),
          const SizedBox(width: Gap.s),
          Expanded(
            child: Text(
              'No $names yet in $periodLabel, so grades '
              'aren’t final.',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
