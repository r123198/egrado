import 'dart:async';

import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/domain/score_entry.dart';
import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/grading/term_grade.dart';
import 'package:egrado/ui/score_sheet/score_cells.dart';
import 'package:egrado/ui/score_sheet/sheet_column.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Saves one mark; false when storage failed.
typedef SaveMark = Future<bool> Function(
  String taskId,
  int studentNumber,
  TaskMark? mark,
);

/// The score sheet: names pinned on the left, the grade pinned on the
/// right, activity columns (and each part's percentage) scrolling between.
///
/// Typing works like grading a stack of papers: tap a cell, type the
/// score, press Enter, and the next student's cell is ready. Tab moves
/// across, arrows move up and down, Esc cancels.
class ScoreGrid extends StatefulWidget {
  const ScoreGrid({
    super.key,
    required this.columns,
    required this.students,
    required this.grades,
    required this.scheme,
    required this.periodLabel,
    required this.headerLabel,
    required this.onSaveMark,
    required this.onColumnTap,
    required this.onReadOnlyCellTap,
    required this.onEditingChanged,
    this.top,
    this.allowExcused = true,
    this.entryHint = 'Enter saves and goes to the next student.',
  });

  /// Shown above the header (period and category pickers); scrolls away
  /// so the rows keep the screen, while the column header stays pinned.
  final Widget? top;

  final List<SheetColumn> columns;
  final List<Student> students;
  final Map<int, TermGrade> grades;
  final GradingScheme scheme;
  final String periodLabel;

  /// The small line above a column's title (its category, or what a
  /// rubric criterion is filled from).
  final String Function(SheetColumn column) headerLabel;
  final SaveMark onSaveMark;
  final void Function(SheetColumn column) onColumnTap;

  /// A scanned test or rubric total: scores aren't typed in here.
  final void Function(SheetColumn column) onReadOnlyCellTap;
  final ValueChanged<bool> onEditingChanged;

  /// False on a rubric, where a criterion is rated, never excused.
  final bool allowExcused;

  /// What the entry bar says while nothing is wrong.
  final String entryHint;

  @override
  State<ScoreGrid> createState() => _ScoreGridState();
}

/// Which cell is being typed into.
typedef _Cursor = ({String columnId, int row});

class _ScoreGridState extends State<ScoreGrid> {
  final _headerScroll = ScrollController();
  final _bodyScroll = ScrollController();
  final _verticalScroll = ScrollController();
  final _editor = TextEditingController();
  final _editorFocus = FocusNode();
  final _editingCellKey = GlobalKey();
  bool _isSyncing = false;
  _Cursor? _cursor;
  String? _error;

  @override
  void initState() {
    super.initState();
    _headerScroll.addListener(() => _sync(_headerScroll, _bodyScroll));
    _bodyScroll.addListener(() => _sync(_bodyScroll, _headerScroll));
  }

  @override
  void didUpdateWidget(ScoreGrid old) {
    super.didUpdateWidget(old);
    // The column being edited was deleted or filtered away.
    final cursor = _cursor;
    if (cursor != null && _taskColumn(cursor.columnId) == null) _close();
  }

  @override
  void dispose() {
    _headerScroll.dispose();
    _bodyScroll.dispose();
    _verticalScroll.dispose();
    _editor.dispose();
    _editorFocus.dispose();
    super.dispose();
  }

  /// Keeps the header row scrolled with the body.
  void _sync(ScrollController from, ScrollController to) {
    if (_isSyncing || !to.hasClients) return;
    if ((to.offset - from.offset).abs() < 0.5) return;
    _isSyncing = true;
    to.jumpTo(from.offset.clamp(0, to.position.maxScrollExtent));
    _isSyncing = false;
  }

  TaskColumn? _taskColumn(String id) {
    for (final c in widget.columns) {
      if (c is TaskColumn && c.id == id) return c;
    }
    return null;
  }

  void _open(String columnId, int row) {
    final column = _taskColumn(columnId);
    if (column == null) return;
    if (_cursor != null && !_commit()) return;
    final wasEditing = _cursor != null;
    final number = widget.students[row].number;
    setState(() {
      _cursor = (columnId: columnId, row: row);
      _error = null;
      _editor.text = entryText(column.marks[number]);
      _editor.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _editor.text.length,
      );
    });
    if (!wasEditing) widget.onEditingChanged(true);
    _editorFocus.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _editingCellKey.currentContext;
      if (context == null || !context.mounted) return;
      // Scroll only as far as needed, in whichever direction: the next
      // student's cell stays where the eye expects it.
      unawaited(
        Scrollable.ensureVisible(
          context,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ).then(
          (_) => context.mounted
              ? Scrollable.ensureVisible(
                  context,
                  alignmentPolicy:
                      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
                )
              : null,
        ),
      );
    });
  }

  void _close() {
    if (_cursor == null) return;
    setState(() {
      _cursor = null;
      _error = null;
    });
    widget.onEditingChanged(false);
  }

  /// Saves what was typed. False (and an explanation) when it can't be.
  bool _commit() {
    final cursor = _cursor;
    final column = cursor == null ? null : _taskColumn(cursor.columnId);
    if (cursor == null || column == null) return true;
    final number = widget.students[cursor.row].number;
    final entry = parseScoreEntry(_editor.text, column.task.highestScore);
    final TaskMark? mark;
    switch (entry) {
      case InvalidEntry(:final message):
        setState(() => _error = message);
        _editorFocus.requestFocus();
        return false;
      case ClearEntry():
        mark = null;
      case MarkEntry(mark: ExcusedMark()) when !widget.allowExcused:
        setState(() => _error = 'Type a rating, or leave it blank.');
        _editorFocus.requestFocus();
        return false;
      case MarkEntry(mark: final m):
        mark = m;
    }
    if (mark != column.marks[number]) {
      unawaited(_save(column.id, number, mark));
    }
    return true;
  }

  Future<void> _save(String taskId, int number, TaskMark? mark) async {
    final saved = await widget.onSaveMark(taskId, number, mark);
    if (!saved && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('That score could not be saved. Please try again.'),
          ),
        );
    }
  }

  /// Saves, then moves [rows] down (or up) the same column; past the last
  /// student, editing ends.
  void _moveRow(int rows) {
    final cursor = _cursor;
    if (cursor == null || !_commit()) return;
    final next = cursor.row + rows;
    if (next < 0 || next >= widget.students.length) {
      _close();
      return;
    }
    _open(cursor.columnId, next);
  }

  /// Saves, then moves to the next hand-scored column across.
  void _moveColumn(int step) {
    final cursor = _cursor;
    if (cursor == null) return;
    final editable = widget.columns.whereType<TaskColumn>().toList();
    final at = editable.indexWhere((c) => c.id == cursor.columnId);
    final next = at + step;
    if (at < 0 || next < 0 || next >= editable.length) return;
    if (!_commit()) return;
    _open(editable[next].id, cursor.row);
  }

  void _applyAndNext(String text) {
    _editor.text = text;
    _moveRow(1);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final shift = HardwareKeyboard.instance.isShiftPressed;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.tab:
        _moveColumn(shift ? -1 : 1);
      case LogicalKeyboardKey.arrowDown:
        _moveRow(1);
      case LogicalKeyboardKey.arrowUp:
        _moveRow(-1);
      case LogicalKeyboardKey.escape:
        _close();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final size = SheetSize.of(context);
    final numbers = [for (final s in widget.students) s.number];
    final topLevel = [
      for (final c in widget.scheme.categories)
        if (c.weight > 0) c,
    ];
    final totalWeight = topLevel.fold<double>(0, (s, c) => s + c.weight);
    return LayoutBuilder(
      builder: (context, constraints) {
        // Pin the grade on the right only when at least one score column
        // still fits beside it; otherwise it scrolls in at the end.
        final pinGrade =
            constraints.maxWidth - size.nameWidth - size.gradeWidth >=
            size.cellWidth * 1.5;
        // On a very short screen (large text, keyboard up) the header
        // scrolls away with the rows instead of crowding them out.
        final stickyHeader =
            constraints.maxHeight >=
            size.headerHeight + size.rowHeight * 2 + _entryBarAllowance;
        final top = widget.top;
        return Column(
          children: [
            Expanded(
              child: Scrollbar(
                controller: _verticalScroll,
                child: CustomScrollView(
                  controller: _verticalScroll,
                  slivers: [
                    if (top != null) SliverToBoxAdapter(child: top),
                    SliverPersistentHeader(
                      pinned: stickyHeader,
                      delegate: SheetHeaderDelegate(
                        extent: size.headerHeight + _headerRule.height!,
                        child: Column(
                          children: [
                            _headerRow(
                              size,
                              numbers,
                              topLevel,
                              totalWeight,
                              pinGrade,
                            ),
                            _headerRule,
                          ],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(child: _rows(size, topLevel, pinGrade)),
                    // Room under the last student so the Add button never
                    // covers a cell.
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: _cursor == null ? kFabClearance : Gap.m,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_cursor case final cursor?)
              // On a short screen the bar scrolls rather than crowding out
              // the row being typed into.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * _entryBarMaxShare,
                ),
                child: _entryBar(cursor),
              ),
          ],
        );
      },
    );
  }

  static const _entryBarAllowance = 140.0;
  static const _entryBarMaxShare = 0.6;
  static const _headerRule = Divider(
    height: 2,
    thickness: 2,
    color: AppColors.ink,
  );

  Widget _rows(SheetSize size, List<GradeCategory> topLevel, bool pinGrade) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            for (var i = 0; i < widget.students.length; i++)
              NameCell(
                number: widget.students[i].number,
                name: widget.students[i].name,
                width: size.nameWidth,
                missed:
                    widget
                        .grades[widget.students[i].number]
                        ?.missedActivities ??
                    0,
                isActive: _cursor?.row == i,
              ),
          ],
        ),
        Expanded(
          child: Scrollbar(
            controller: _bodyScroll,
            child: SingleChildScrollView(
              controller: _bodyScroll,
              scrollDirection: Axis.horizontal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < widget.students.length; i++)
                    _scoreRow(i, topLevel, withGrade: !pinGrade),
                ],
              ),
            ),
          ),
        ),
        if (pinGrade)
          Column(
            children: [
              for (final s in widget.students)
                GradeCell(
                  grade: widget.grades[s.number],
                  scale: widget.scheme.scale,
                ),
            ],
          ),
      ],
    );
  }

  Widget _headerRow(
    SheetSize size,
    List<int> numbers,
    List<GradeCategory> topLevel,
    double totalWeight,
    bool pinGrade,
  ) {
    final gradeHeader = PlainHeaderCell(
      width: size.gradeWidth,
      title: '${widget.periodLabel} grade',
      border: const Border(left: BorderSide(color: AppColors.ink, width: 2)),
    );
    return Material(
      color: AppColors.surface,
      child: Row(
        children: [
          PlainHeaderCell(
            width: size.nameWidth,
            title: 'Student',
            detail: '${widget.students.length} in class',
            border: const Border(
              right: BorderSide(color: AppColors.line, width: 2),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _headerScroll,
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final c in widget.columns)
                    ColumnHeaderCell(
                      column: c,
                      categoryLabel: widget.headerLabel(c),
                      studentNumbers: numbers,
                      onTap: () => widget.onColumnTap(c),
                    ),
                  for (final c in topLevel)
                    PlainHeaderCell(
                      width: size.summaryWidth,
                      title: c.label,
                      detail: formatShare(c.weight, totalWeight),
                      background: AppColors.primarySoft,
                    ),
                  if (!pinGrade) gradeHeader,
                ],
              ),
            ),
          ),
          if (pinGrade) gradeHeader,
        ],
      ),
    );
  }

  Widget _scoreRow(
    int row,
    List<GradeCategory> topLevel, {
    required bool withGrade,
  }) {
    final number = widget.students[row].number;
    final grade = widget.grades[number];
    final cursor = _cursor;
    return Row(
      children: [
        for (final c in widget.columns)
          if (cursor != null && cursor.columnId == c.id && cursor.row == row)
            _editorCell(c)
          else
            ScoreCell(
              column: c,
              studentNumber: number,
              onTap: c is TaskColumn
                  ? () => _open(c.id, row)
                  : () => widget.onReadOnlyCellTap(c),
            ),
        for (final c in topLevel) SummaryCell(score: grade?.components[c.id]),
        if (withGrade) GradeCell(grade: grade, scale: widget.scheme.scale),
      ],
    );
  }

  Widget _editorCell(SheetColumn column) {
    final hasError = _error != null;
    return Container(
      key: _editingCellKey,
      width: SheetSize.of(context).cellWidth,
      height: SheetSize.of(context).rowHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: hasError ? AppColors.wrongSoft : AppColors.primarySoft,
        border: Border.all(
          color: hasError ? AppColors.wrong : AppColors.primary,
          width: 2.5,
        ),
      ),
      child: Focus(
        onKeyEvent: _onKey,
        skipTraversal: true,
        child: TextField(
          controller: _editor,
          focusNode: _editorFocus,
          textAlign: TextAlign.center,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          decoration: const InputDecoration(
            isCollapsed: true,
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            hintText: '—',
            hintStyle: TextStyle(color: AppColors.inkMuted),
          ),
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          onSubmitted: (_) => _moveRow(1),
        ),
      ),
    );
  }

  Widget _entryBar(_Cursor cursor) {
    final column = _taskColumn(cursor.columnId);
    if (column == null) return const SizedBox.shrink();
    final student = widget.students[cursor.row];
    final total = formatScore(column.task.highestScore);
    final error = _error;
    return Material(
      color: AppColors.surface,
      shape: const Border(top: BorderSide(color: AppColors.ink, width: 2)),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Gap.m, Gap.s, Gap.m, Gap.s),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${student.name} · ${column.title} (of $total)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              Text(
                error ?? widget.entryHint,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: error == null ? FontWeight.w400 : FontWeight.w700,
                  color: error == null ? AppColors.inkMuted : AppColors.wrong,
                ),
              ),
              const SizedBox(height: Gap.xs),
              Wrap(
                spacing: Gap.xs,
                runSpacing: Gap.xs,
                children: [
                  FilledButton.icon(
                    onPressed: () => _moveRow(1),
                    icon: const Icon(Icons.arrow_downward),
                    label: const Text('Next'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _applyAndNext(total),
                    icon: const Icon(Icons.star_outline),
                    label: Text('Full $total'),
                  ),
                  if (widget.allowExcused)
                    OutlinedButton.icon(
                      onPressed: () => _applyAndNext('x'),
                      icon: const Icon(Icons.event_busy_outlined),
                      label: const Text('Excused'),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => _applyAndNext(''),
                    icon: const Icon(Icons.backspace_outlined),
                    label: const Text('Clear'),
                  ),
                  TextButton(
                    onPressed: () {
                      if (_commit()) _close();
                    },
                    child: const Text('Done'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
