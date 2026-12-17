import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/core/notice_ids.dart';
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
    // Strings, so the pickers only rebuild when the note really changes.
    final (missing, noticeId) = context
        .select<ScoreSheetViewModel, (String, String)>((vm) {
          final parts = vm.missingCategories;
          final id = NoticeIds.missingParts(vm.classId, vm.period, parts);
          return showCategories && parts.isNotEmpty && !vm.isClosed(id)
              ? (parts.map((c) => c.label).join(' or '), id)
              : ('', id);
        });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Toolbar(scheme: scheme, showCategories: showCategories),
        if (missing.isNotEmpty)
          _MissingNote(
            names: missing,
            periodLabel: periodLabel,
            onClose: () =>
                context.read<ScoreSheetViewModel>().closeNotice(noticeId),
          ),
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
    final hasPeriodPicker = vm.shownPeriods > 1;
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
          tooltip: 'One student at a time',
        ),
        ButtonSegment(
          value: SheetLayout.table,
          icon: Icon(Icons.grid_on),
          label: Text('Table'),
          tooltip: 'All scores side by side',
        ),
      ],
      selected: {layout},
      onSelectionChanged: (s) =>
          context.read<ScoreSheetViewModel>().selectLayout(s.first),
    );
  }
}

/// Which part of the grade the sheet shows, picked from a dropdown that
/// says how many activities each part has and what it is worth, plus the
/// way to change those weights.
class _Categories extends StatelessWidget {
  const _Categories({required this.scheme});

  final GradingScheme scheme;

  /// Dropdown value for "All"; category ids are never empty.
  static const _allId = '';

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ScoreSheetViewModel>();
    final counts = vm.columnCounts;
    final shares = vm.leafShares;
    final selectedId = vm.categoryFilter ?? _allId;
    final choices = [
      (id: _allId, label: 'All', detail: _activities(vm.allColumns.length)),
      for (final leaf in scheme.leaves)
        if ((shares[leaf.id] ?? 0) > 0 || counts[leaf.id] != null)
          (
            id: leaf.id,
            label: leaf.label,
            detail:
                '${_activities(counts[leaf.id] ?? 0)} · '
                '${formatGradeShare(shares[leaf.id] ?? 0)} of grade',
          ),
    ];
    return Padding(
      padding: const EdgeInsets.only(right: Gap.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            // Starts over when the filter is changed from outside.
            key: ValueKey('part-$selectedId-${choices.length}'),
            initialValue: choices.any((c) => c.id == selectedId)
                ? selectedId
                : _allId,
            isExpanded: true,
            itemHeight: null,
            decoration: const InputDecoration(labelText: 'Part of the grade'),
            // Closed, one line; open, each part with its detail under it.
            selectedItemBuilder: (_) => [
              for (final c in choices)
                Text(
                  '${c.label} · ${c.detail}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
            ],
            items: [
              for (final c in choices)
                DropdownMenuItem(
                  value: c.id,
                  child: _Choice(label: c.label, detail: c.detail),
                ),
            ],
            onChanged: (id) {
              if (id != null) vm.selectCategory(id == _allId ? null : id);
            },
          ),
          if (vm.hasGradingSetup)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: () => _editWeights(context, vm, scheme),
                icon: const Icon(Icons.tune),
                label: const Text('Edit weights'),
              ),
            ),
        ],
      ),
    );
  }

  static String _activities(int n) =>
      '$n ${n == 1 ? 'activity' : 'activities'}';
}

/// A part of the grade, with its activity count and weight under it.
class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.detail});

  final String label;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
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

/// "Add Midterm" for the score sheet's app bar; nothing once every period
/// is started.
class AddSheetPeriodButton extends StatelessWidget {
  const AddSheetPeriodButton({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ScoreSheetViewModel>();
    final next = vm.nextPeriodLabel;
    if (next == null) return const SizedBox.shrink();
    return AddPeriodButton(
      nextLabel: next,
      latestLabel: vm.latestPeriodLabel,
      missing: [for (final c in vm.latestPeriodGaps) c.label],
      onAdd: () => _addPeriod(context, vm),
    );
  }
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

class _MissingNote extends StatelessWidget {
  const _MissingNote({
    required this.names,
    required this.periodLabel,
    required this.onClose,
  });

  /// "Assignments or Exam".
  final String names;
  final String periodLabel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primarySoft,
      padding: const EdgeInsets.fromLTRB(Gap.m, Gap.xs, Gap.xs, Gap.xs),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.primary),
          const SizedBox(width: Gap.s),
          Expanded(
            child: Text(
              'No $names yet in $periodLabel. Grades aren’t final.',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Close this note',
            icon: const Icon(Icons.close_rounded, color: AppColors.primary),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}
