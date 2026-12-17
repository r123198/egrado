import 'package:egrado/data/repositories/attendance_repository.dart';
import 'package:egrado/data/repositories/class_record_repository.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/data/repositories/graded_task_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/ui/core/loading_scaffold.dart';
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/score_sheet/attendance_tab.dart';
import 'package:egrado/ui/score_sheet/attendance_view_model.dart';
import 'package:egrado/ui/score_sheet/attitude_tab.dart';
import 'package:egrado/ui/score_sheet/bonus_points_dialog.dart';
import 'package:egrado/ui/score_sheet/column_actions_sheet.dart';
import 'package:egrado/ui/score_sheet/score_cells.dart';
import 'package:egrado/ui/score_sheet/score_grid.dart';
import 'package:egrado/ui/score_sheet/score_list.dart';
import 'package:egrado/ui/score_sheet/score_sheet_view_model.dart';
import 'package:egrado/ui/score_sheet/sheet_column.dart';
import 'package:egrado/ui/score_sheet/sheet_toolbar.dart';
import 'package:egrado/ui/score_sheet/task_form_sheet.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// The class record, sheet by sheet: type in scores for work that isn't
/// scanned (performance tasks, orals, projects) next to the scanned tests,
/// check attendance, rate attitude, and watch each student's grade update
/// as you go.
class ScoreSheetPage extends StatelessWidget {
  const ScoreSheetPage(
    this.classId, {
    super.key,
    this.initialPeriod = 1,
    this.initialMode = SheetMode.scores,
  });

  final String classId;
  final int initialPeriod;
  final SheetMode initialMode;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => ScoreSheetViewModel(
            classId: classId,
            classes: context.read<ClassRepository>(),
            exams: context.read<ExamRepository>(),
            records: context.read<ClassRecordRepository>(),
            tasks: context.read<GradedTaskRepository>(),
            attendance: context.read<AttendanceRepository>(),
            workspace: context.read<WorkspaceRepository>(),
            initialPeriod: initialPeriod,
            initialMode: initialMode,
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => AttendanceViewModel(
            classId: classId,
            attendance: context.read<AttendanceRepository>(),
          ),
        ),
      ],
      child: const _ScoreSheetView(),
    );
  }
}

class _ScoreSheetView extends StatefulWidget {
  const _ScoreSheetView();

  @override
  State<_ScoreSheetView> createState() => _ScoreSheetViewState();
}

class _ScoreSheetViewState extends State<_ScoreSheetView>
    with SingleTickerProviderStateMixin {
  bool _isEditing = false;
  // Made up front: made lazily, a sheet that never showed its tabs (no
  // grading rules yet) would first make it while being closed.
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(
      length: SheetMode.values.length,
      vsync: this,
      initialIndex: context.read<ScoreSheetViewModel>().mode.index,
    )..addListener(_onTabChanged);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    final mode = SheetMode.values[_tabs.index];
    if (_vm.mode != mode) _vm.selectMode(mode);
  }

  void _showMode(SheetMode mode) {
    _vm.selectMode(mode);
    _tabs.animateTo(mode.index);
  }

  ScoreSheetViewModel get _vm => context.read<ScoreSheetViewModel>();

  String _categoryLabel(String leafId) =>
      _vm.scheme?.leaf(leafId)?.label ?? 'Not counted';

  String _shortCategoryLabel(SheetColumn column) =>
      switch (_vm.scheme?.leaf(column.categoryId)) {
        final leaf? => shortCategoryLabel(leaf),
        null => 'Not counted',
      };

  /// The highest score typed in, so an edited total can't drop below it.
  num _highestEntered(SheetColumn column) {
    final numbers = [for (final s in _vm.students) s.number];
    final Iterable<SheetColumn> columns = column is RubricColumn
        ? _vm.rubricColumns.whereType<TaskColumn>()
        : [column];
    return [for (final c in columns) ...numbers.map(c.scoreOf)]
        .whereType<num>()
        .fold<num>(0, (a, b) => a > b ? a : b);
  }

  Future<TaskDraft?> _askForTask({GradedTask? editing, num highest = 0}) {
    final vm = _vm;
    final scheme = vm.scheme;
    if (scheme == null) return Future.value();
    return showModalBottomSheet<TaskDraft>(
      context: context,
      isScrollControlled: true,
      builder: (_) => TaskFormSheet(
        leaves: scheme.leaves,
        leafShares: vm.leafShares,
        periodLabel: scheme.periodLabel(vm.period),
        suggestTitle: vm.suggestTitle,
        initialCategory: vm.categoryFilter,
        editing: editing,
        highestEntered: highest,
      ),
    );
  }

  Future<void> _addTask() async {
    final draft = await _askForTask();
    if (draft == null || !mounted) return;
    final id = await _vm.addTask(
      title: draft.title,
      highestScore: draft.highestScore,
      categoryId: draft.categoryId,
    );
    if (!mounted) return;
    if (id == null) {
      showMessage(context, Messages.saveFailed);
    } else if (_vm.categoryFilter case final f? when f != draft.categoryId) {
      // Show the new column even if another category was on screen.
      _vm.selectCategory(null);
    }
  }

  Future<void> _onColumnTap(SheetColumn column) async {
    final vm = _vm;
    final numbers = [for (final s in vm.students) s.number];
    final action = await showModalBottomSheet<ColumnAction>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ColumnActionsSheet(
        column: column,
        blankCount: column.blankCount(numbers),
        categoryLabel: _categoryLabel(column.categoryId),
      ),
    );
    if (action == null || !mounted) return;
    final task = switch (column) {
      TaskColumn(:final task) || RubricColumn(:final task) => task,
      ScannedColumn() => null,
    };
    if (task == null) return;
    switch (action) {
      case ColumnAction.openRubric:
        _showMode(SheetMode.attitude);
      case ColumnAction.edit:
        final highest = _highestEntered(column);
        final draft = await _askForTask(editing: task, highest: highest);
        if (draft == null || !mounted) return;
        final saved = await vm.updateTask(
          task.copyWith(
            title: draft.title,
            highestScore: draft.highestScore,
            tag: task.tag.copyWith(categoryId: draft.categoryId),
          ),
        );
        if (!saved && mounted) showMessage(context, Messages.saveFailed);
      case ColumnAction.fillFull:
        await _fill(task, ScoredMark(task.highestScore), 'full marks');
      case ColumnAction.fillExcused:
        await _fill(task, const ExcusedMark(), 'excused');
      case ColumnAction.addPoints:
        final points = await askBonusPoints(context, task);
        if (points == null || !mounted) return;
        final raised = await vm.addBonus(task.id, points);
        if (!mounted) return;
        showMessage(
          context,
          raised == null
              ? Messages.saveFailed
              : '$raised ${raised == 1 ? 'score' : 'scores'} went up.',
        );
      case ColumnAction.clear:
        final ok = await confirmAction(
          context,
          title: 'Clear all scores?',
          message: 'Every score typed in for "${task.title}" is removed.',
          confirmLabel: 'Clear',
          destructive: true,
        );
        if (!ok || !mounted) return;
        if (!await vm.clearColumn(task.id) && mounted) {
          showMessage(context, Messages.saveFailed);
        }
      case ColumnAction.delete:
        final ok = await confirmAction(
          context,
          title: 'Delete "${task.title}"?',
          message: task.isRubric
              ? 'The rubric and all its ratings are removed.'
              : 'The activity and all its scores are removed.',
          confirmLabel: 'Delete',
          destructive: true,
        );
        if (!ok || !mounted) return;
        if (!await vm.deleteTask(task.id) && mounted) {
          showMessage(context, Messages.saveFailed);
        }
    }
  }

  Future<void> _fill(GradedTask task, TaskMark mark, String what) async {
    final filled = await _vm.fillBlanks(task.id, mark);
    if (!mounted) return;
    showMessage(
      context,
      filled == null
          ? Messages.saveFailed
          : '$filled ${filled == 1 ? 'student' : 'students'} marked $what.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ScoreSheetViewModel>();
    final attendance = context.watch<AttendanceViewModel>();
    if (vm.loadFailed || attendance.loadFailed) {
      return const LoadErrorScaffold();
    }
    if (vm.isLoading || attendance.isLoading) return const LoadingScaffold();
    final scheme = vm.scheme;
    if (vm.schoolClass == null || scheme == null) return const Scaffold();
    final periodLabel = scheme.periodLabel(vm.period);
    final canType = vm.hasGradingSetup && vm.students.isNotEmpty;
    return Scaffold(
      appBar: PageAppBar(
        title: Text('Score sheet · $periodLabel'),
        actions: const [AddSheetPeriodButton()],
        bottom: canType
            ? TabBar(
                controller: _tabs,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: const [
                  _SheetTab(icon: Icons.edit_note, label: 'Scores'),
                  _SheetTab(
                    icon: Icons.event_available_outlined,
                    label: 'Attendance',
                  ),
                  _SheetTab(
                    icon: Icons.emoji_people_outlined,
                    label: 'Attitude',
                  ),
                ],
              )
            : null,
      ),
      // The one way to add to each tab, always in the same place.
      floatingActionButton: canType && !_isEditing
          ? switch (vm.mode) {
              SheetMode.scores => FloatingActionButton.extended(
                onPressed: _addTask,
                icon: const Icon(Icons.add),
                label: const Text('Add activity'),
              ),
              SheetMode.attendance => FloatingActionButton.extended(
                onPressed: () => addClassDay(context),
                icon: const Icon(Icons.add),
                label: const Text('Add class day'),
              ),
              SheetMode.attitude when vm.attitudeRubric == null =>
                FloatingActionButton.extended(
                  onPressed: () => startAttitudeRubric(context),
                  icon: const Icon(Icons.checklist),
                  label: const Text('Start attitude rubric'),
                ),
              SheetMode.attitude => null,
            }
          : null,
      body: !vm.hasGradingSetup
          ? const _Centered(
              icon: Icons.rule,
              title: 'Set grading rules first',
              message: 'Go back to Grades and tap Set grading rules.',
            )
          : vm.students.isEmpty
          ? const _Centered(
              icon: Icons.group_add_outlined,
              title: 'Add students first',
              message: 'Each student gets a row.',
            )
          : switch (vm.mode) {
              SheetMode.scores => _scores(vm, scheme, periodLabel),
              SheetMode.attendance => AttendanceTab(
                top: SheetTop(
                  scheme: scheme,
                  periodLabel: periodLabel,
                  showCategories: false,
                ),
              ),
              SheetMode.attitude => AttitudeTab(
                top: SheetTop(
                  scheme: scheme,
                  periodLabel: periodLabel,
                  showCategories: false,
                ),
                onTotalTap: _onColumnTap,
                onEditingChanged: (editing) =>
                    setState(() => _isEditing = editing),
              ),
            },
    );
  }

  Widget _scores(
    ScoreSheetViewModel vm,
    GradingScheme scheme,
    String periodLabel,
  ) {
    final top = SheetTop(scheme: scheme, periodLabel: periodLabel);
    if (vm.columns.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          top,
          Expanded(child: _NoColumns(filtered: vm.categoryFilter != null)),
        ],
      );
    }
    if (vm.layout == SheetLayout.list) {
      return ScoreList(
        top: top,
        columns: vm.columns,
        students: vm.students,
        grades: vm.grades,
        scale: scheme.scale,
        categoryLabel: (c) => _categoryLabel(c.categoryId),
        onSaveMark: vm.setMark,
        onColumnTap: _onColumnTap,
        onReadOnlyTap: (_) => _showMode(SheetMode.attitude),
      );
    }
    return ScoreGrid(
      top: top,
      columns: vm.columns,
      students: vm.students,
      grades: vm.grades,
      scheme: scheme,
      periodLabel: periodLabel,
      headerLabel: _shortCategoryLabel,
      onSaveMark: vm.setMark,
      onColumnTap: _onColumnTap,
      onReadOnlyCellTap: (column) => column is RubricColumn
          ? _showMode(SheetMode.attitude)
          : showMessage(context, 'Scanned score. Open the test to rescan.'),
      onEditingChanged: (editing) => setState(() => _isEditing = editing),
    );
  }
}

/// A sheet tab with an icon, so the three sheets are told apart at a
/// glance.
class _SheetTab extends StatelessWidget {
  const _SheetTab({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Tab(
      height: 52,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 22),
          const SizedBox(width: Gap.xs),
          Text(
            label,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _NoColumns extends StatelessWidget {
  const _NoColumns({required this.filtered});

  final bool filtered;

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: [
        EmptyState(
          icon: Icons.edit_note,
          title: filtered
              ? 'Nothing in this category yet'
              : 'Nothing to score yet',
          message:
              'Tap Add activity for a quiz, project or recitation. '
              'Scanned tests show up here too.',
        ),
      ],
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => PageList(
    children: [EmptyState(icon: icon, title: title, message: message)],
  );
}
