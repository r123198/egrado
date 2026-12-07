import 'package:egrado/domain/attendance.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/ui/score_sheet/attendance_grid.dart';
import 'package:egrado/ui/score_sheet/list_parts.dart';
import 'package:egrado/ui/score_sheet/score_cells.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// The Attendance tab as a simple list: pick a class day, then one button
/// per student for present, late, absent or excused.
class AttendanceList extends StatefulWidget {
  const AttendanceList({
    super.key,
    required this.top,
    required this.sessions,
    required this.students,
    required this.statusOf,
    required this.countsFor,
    required this.percents,
    required this.onSetStatus,
    required this.onRestPresent,
    required this.onDayTap,
  });

  final Widget top;
  final List<AttendanceSession> sessions;
  final List<Student> students;
  final AttendanceStatus? Function(String sessionId, int studentNumber)
  statusOf;
  final Map<AttendanceStatus, int> Function(String sessionId) countsFor;
  final Map<int, double> percents;
  final void Function(
    String sessionId,
    int studentNumber,
    AttendanceStatus? status,
  )
  onSetStatus;
  final void Function(AttendanceSession session) onRestPresent;
  final void Function(AttendanceSession session, int dayNumber) onDayTap;

  @override
  State<AttendanceList> createState() => _AttendanceListState();
}

class _AttendanceListState extends State<AttendanceList> {
  String? _selectedId;

  @override
  void didUpdateWidget(AttendanceList old) {
    super.didUpdateWidget(old);
    // A day was just added: show it.
    if (widget.sessions.length > old.sessions.length) {
      final known = {for (final s in old.sessions) s.id};
      final added = widget.sessions.where((s) => !known.contains(s.id));
      _selectedId = added.lastOrNull?.id ?? _selectedId;
    }
  }

  /// The chosen day; at first the latest.
  int get _index {
    final at = widget.sessions.indexWhere((s) => s.id == _selectedId);
    return at < 0 ? widget.sessions.length - 1 : at;
  }

  @override
  Widget build(BuildContext context) {
    final index = _index;
    final session = widget.sessions[index];
    final dayNumber = index + 1;
    final counts = widget.countsFor(session.id);
    final summary = daySummary(counts, widget.students.length);
    final hasUnmarked = widget.students.any(
      (s) => widget.statusOf(session.id, s.number) == null,
    );
    return SheetListPage(
      top: widget.top,
      children: [
        ChoiceStrip<AttendanceSession>(
          label: 'Pick a class day',
          values: widget.sessions,
          labelOf: (s) =>
              'Day ${widget.sessions.indexOf(s) + 1} · '
              '${formatClassDay(s.date)}',
          selected: session,
          onSelected: (s) => setState(() => _selectedId = s.id),
        ),
        ListSummaryCard(
          title: 'Day $dayNumber · ${formatClassDay(session.date)}',
          lines: [summary],
          actions: [
            if (hasUnmarked)
              FilledButton.icon(
                onPressed: () => widget.onRestPresent(session),
                icon: const Icon(Icons.done_all),
                label: const Text('Mark the rest present'),
              ),
            OutlinedButton.icon(
              onPressed: () => widget.onDayTap(session, dayNumber),
              icon: const Icon(Icons.edit_calendar_outlined),
              label: const Text('Change or delete day'),
            ),
          ],
        ),
        for (final s in widget.students)
          StudentEntryRow(
            number: s.number,
            name: s.name,
            detail: _percentLine(widget.percents[s.number]),
            detailColor: _isAtRisk(widget.percents[s.number])
                ? AppColors.wrong
                : AppColors.inkMuted,
            controls: _StatusButtons(
              name: s.name,
              status: widget.statusOf(session.id, s.number),
              onChanged: (status) =>
                  widget.onSetStatus(session.id, s.number, status),
            ),
          ),
      ],
    );
  }

  String? _percentLine(double? percent) =>
      percent == null ? null : 'Attendance this term: ${percent.round()}%';

  bool _isAtRisk(double? percent) =>
      percent != null && percent < kAtRiskPercent;
}

/// Widest the four attendance buttons grow.
const double _rowWidth = 380;

class _StatusButtons extends StatelessWidget {
  const _StatusButtons({
    required this.name,
    required this.status,
    required this.onChanged,
  });

  final String name;
  final AttendanceStatus? status;
  final ValueChanged<AttendanceStatus?> onChanged;

  @override
  Widget build(BuildContext context) {
    // One row of four, sharing the width (narrower if the screen is).
    return SizedBox(
      width: _rowWidth,
      child: Row(
        children: [
          for (final option in AttendanceStatus.values)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: Gap.xs),
                child: QuickMarkButton(
                  label: option.label,
                  tooltip: '${option.label}: $name',
                  isSelected: option == status,
                  color: _colors(option).$1,
                  fill: _colors(option).$2,
                  // Tapping the chosen one again unmarks the student.
                  onPressed: () => onChanged(option == status ? null : option),
                ),
              ),
            ),
        ],
      ),
    );
  }

  static (Color, Color) _colors(AttendanceStatus status) => switch (status) {
    AttendanceStatus.present => (AppColors.correct, AppColors.correctSoft),
    AttendanceStatus.late => (AppColors.check, AppColors.checkSoft),
    AttendanceStatus.absent => (AppColors.wrong, AppColors.wrongSoft),
    AttendanceStatus.excused => (AppColors.inkMuted, AppColors.paper),
  };
}
