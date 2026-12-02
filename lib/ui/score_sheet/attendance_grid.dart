import 'package:egrado/domain/attendance.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/ui/score_sheet/score_cells.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:flutter/material.dart';

/// The attendance sheet: names on the left, each student's attendance on
/// the right, one column per class day between. Tapping a cell moves the
/// student along present → late → absent → excused.
class AttendanceGrid extends StatefulWidget {
  const AttendanceGrid({
    super.key,
    required this.sessions,
    required this.students,
    required this.statusOf,
    required this.countsFor,
    required this.percents,
    required this.onCellTap,
    required this.onDayTap,
    this.top,
  });

  /// Scrolls away above the pinned header, like the score sheet's.
  final Widget? top;
  final List<AttendanceSession> sessions;
  final List<Student> students;
  final AttendanceStatus? Function(String sessionId, int studentNumber)
  statusOf;
  final Map<AttendanceStatus, int> Function(String sessionId) countsFor;

  /// Each student's attendance this period, in percent.
  final Map<int, double> percents;
  final void Function(String sessionId, int studentNumber) onCellTap;
  final void Function(AttendanceSession session, int dayNumber) onDayTap;

  @override
  State<AttendanceGrid> createState() => _AttendanceGridState();
}

class _AttendanceGridState extends State<AttendanceGrid> {
  final _headerScroll = ScrollController();
  final _bodyScroll = ScrollController();
  final _verticalScroll = ScrollController();
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _headerScroll.addListener(() => _sync(_headerScroll, _bodyScroll));
    _bodyScroll.addListener(() => _sync(_bodyScroll, _headerScroll));
  }

  @override
  void didUpdateWidget(AttendanceGrid old) {
    super.didUpdateWidget(old);
    // A day was just added: bring the newest days into view.
    if (widget.sessions.length > old.sessions.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_bodyScroll.hasClients) return;
        _bodyScroll.jumpTo(_bodyScroll.position.maxScrollExtent);
      });
    }
  }

  @override
  void dispose() {
    _headerScroll.dispose();
    _bodyScroll.dispose();
    _verticalScroll.dispose();
    super.dispose();
  }

  void _sync(ScrollController from, ScrollController to) {
    if (_isSyncing || !to.hasClients) return;
    if ((to.offset - from.offset).abs() < 0.5) return;
    _isSyncing = true;
    to.jumpTo(from.offset.clamp(0, to.position.maxScrollExtent));
    _isSyncing = false;
  }

  static const _rule = Divider(height: 2, thickness: 2, color: AppColors.ink);

  @override
  Widget build(BuildContext context) {
    final size = SheetSize.of(context);
    final top = widget.top;
    return LayoutBuilder(
      builder: (context, constraints) {
        final stickyHeader =
            constraints.maxHeight >= size.headerHeight + size.rowHeight * 2;
        return Scrollbar(
          controller: _verticalScroll,
          child: CustomScrollView(
            controller: _verticalScroll,
            slivers: [
              if (top != null) SliverToBoxAdapter(child: top),
              SliverPersistentHeader(
                pinned: stickyHeader,
                delegate: SheetHeaderDelegate(
                  extent: size.headerHeight + _rule.height!,
                  child: Column(children: [_header(size), _rule]),
                ),
              ),
              SliverToBoxAdapter(child: _rows(size)),
              const SliverToBoxAdapter(child: SizedBox(height: kFabClearance)),
            ],
          ),
        );
      },
    );
  }

  Widget _header(SheetSize size) {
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
                  for (var i = 0; i < widget.sessions.length; i++)
                    _DayHeader(
                      session: widget.sessions[i],
                      dayNumber: i + 1,
                      counts: widget.countsFor(widget.sessions[i].id),
                      classSize: widget.students.length,
                      onTap: () => widget.onDayTap(widget.sessions[i], i + 1),
                    ),
                ],
              ),
            ),
          ),
          PlainHeaderCell(
            width: size.cellWidth,
            title: 'Average',
            detail: 'this term',
            border: const Border(
              left: BorderSide(color: AppColors.ink, width: 2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rows(SheetSize size) {
    final students = widget.students;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            for (final s in students)
              NameCell(
                number: s.number,
                name: s.name,
                width: size.nameWidth,
                missed: 0,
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
                  for (final s in students)
                    Row(
                      children: [
                        for (final day in widget.sessions)
                          _StatusCell(
                            status: widget.statusOf(day.id, s.number),
                            onTap: () => widget.onCellTap(day.id, s.number),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
        Column(
          children: [
            for (final s in students)
              _PercentCell(percent: widget.percents[s.number]),
          ],
        ),
      ],
    );
  }
}

/// Short date for a column header: "Thu, Jun 18".
String formatClassDay(DateTime date) {
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${days[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
}

/// "3 to mark", "2 absent · 1 late", "All present".
String daySummary(Map<AttendanceStatus, int> counts, int classSize) {
  final marked = counts.values.fold<int>(0, (a, b) => a + b);
  final unmarked = classSize - marked;
  if (unmarked > 0) return '$unmarked to mark';
  final parts = [
    for (final s in [
      AttendanceStatus.absent,
      AttendanceStatus.late,
      AttendanceStatus.excused,
    ])
      if (counts[s] case final n? when n > 0) '$n ${s.label.toLowerCase()}',
  ];
  return parts.isEmpty ? 'All present' : parts.join(' · ');
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.session,
    required this.dayNumber,
    required this.counts,
    required this.classSize,
    required this.onTap,
  });

  final AttendanceSession session;
  final int dayNumber;
  final Map<AttendanceStatus, int> counts;
  final int classSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = SheetSize.of(context);
    final summary = daySummary(counts, classSize);
    final needsMarking = summary.endsWith('to mark');
    final date = formatClassDay(session.date);
    return Semantics(
      button: true,
      label: 'Day $dayNumber, $date. $summary',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: size.cellWidth,
          height: size.headerHeight,
          padding: const EdgeInsets.fromLTRB(8, 8, 6, 6),
          decoration: const BoxDecoration(
            border: Border(right: BorderSide(color: AppColors.line)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Day $dayNumber',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Text(
                  date,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              Text(
                summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: needsMarking ? AppColors.check : AppColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusCell extends StatelessWidget {
  const _StatusCell({required this.status, required this.onTap});

  final AttendanceStatus? status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = SheetSize.of(context);
    final status = this.status;
    final (Color ink, Color fill) = switch (status) {
      null => (AppColors.inkMuted, AppColors.surface),
      AttendanceStatus.present => (AppColors.correct, AppColors.correctSoft),
      AttendanceStatus.late => (AppColors.check, AppColors.checkSoft),
      AttendanceStatus.absent => (AppColors.wrong, AppColors.wrongSoft),
      AttendanceStatus.excused => (AppColors.inkMuted, AppColors.paper),
    };
    return Semantics(
      button: true,
      label: status?.label ?? 'Not marked',
      hint: 'Tap for ${nextStatus(status).label.toLowerCase()}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: size.cellWidth,
          height: size.rowHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            border: const Border(
              right: BorderSide(color: AppColors.line),
              bottom: BorderSide(color: AppColors.line),
            ),
          ),
          child: Text(
            status?.letter ?? '—',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _PercentCell extends StatelessWidget {
  const _PercentCell({required this.percent});

  final double? percent;

  @override
  Widget build(BuildContext context) {
    final size = SheetSize.of(context);
    final percent = this.percent;
    final atRisk = percent != null && percent < kAtRiskPercent;
    return Container(
      width: size.cellWidth,
      height: size.rowHeight,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          left: BorderSide(color: AppColors.ink, width: 2),
          bottom: BorderSide(color: AppColors.line),
        ),
      ),
      child: Text(
        percent == null ? '—' : '${percent.round()}%',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: percent == null
              ? AppColors.inkMuted
              : atRisk
              ? AppColors.wrong
              : AppColors.ink,
        ),
      ),
    );
  }
}
