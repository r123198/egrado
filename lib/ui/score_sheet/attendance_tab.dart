import 'package:egrado/domain/attendance.dart';
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/score_sheet/attendance_grid.dart';
import 'package:egrado/ui/score_sheet/attendance_list.dart';
import 'package:egrado/ui/score_sheet/attendance_view_model.dart';
import 'package:egrado/ui/score_sheet/score_sheet_view_model.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Asks for a date (today by default) and adds that class day to the
/// selected period.
Future<void> addClassDay(BuildContext context) async {
  final sheet = context.read<ScoreSheetViewModel>();
  final attendance = context.read<AttendanceViewModel>();
  final now = DateTime.now();
  final date = await showDatePicker(
    context: context,
    initialDate: DateTime(now.year, now.month, now.day),
    firstDate: DateTime(now.year - 2),
    lastDate: DateTime(now.year + 2),
    helpText: 'Class day',
  );
  if (date == null || !context.mounted) return;
  final id = await attendance.addSession(period: sheet.period, date: date);
  if (id == null && context.mounted) showMessage(context, Messages.saveFailed);
}

/// The Attendance tab: one column per class day of the period.
class AttendanceTab extends StatelessWidget {
  const AttendanceTab({super.key, required this.top});

  final Widget top;

  @override
  Widget build(BuildContext context) {
    final sheet = context.watch<ScoreSheetViewModel>();
    final vm = context.watch<AttendanceViewModel>();
    final sessions = vm.sessionsIn(sheet.period);
    if (sessions.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          top,
          Expanded(
            child: PageList(
              children: [
                const EmptyState(
                  icon: Icons.event_available_outlined,
                  title: 'No class days yet',
                  message:
                      'Add a day for each meeting. Tap a student to mark '
                      'them late, absent or excused, then mark the rest '
                      'present in one step. Present counts 100, late 50, '
                      'absent 0.',
                ),
                Center(
                  child: FilledButton.icon(
                    onPressed: () => addClassDay(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Add class day'),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }
    if (sheet.layout == SheetLayout.list) {
      return AttendanceList(
        top: top,
        sessions: sessions,
        students: sheet.students,
        statusOf: vm.statusOf,
        countsFor: vm.countsFor,
        percents: vm.percents(sheet.period),
        onSetStatus: (day, number, status) async {
          if (!await vm.setStatus(day, number, status) && context.mounted) {
            showMessage(context, Messages.saveFailed);
          }
        },
        onRestPresent: (session) => _markRestPresent(context, session),
        onDayTap: (session, dayNumber) =>
            _onDayTap(context, session, dayNumber),
      );
    }
    return AttendanceGrid(
      top: top,
      sessions: sessions,
      students: sheet.students,
      statusOf: vm.statusOf,
      countsFor: vm.countsFor,
      percents: vm.percents(sheet.period),
      onCellTap: (day, number) async {
        if (!await vm.cycle(day, number) && context.mounted) {
          showMessage(context, Messages.saveFailed);
        }
      },
      onDayTap: (session, dayNumber) => _onDayTap(context, session, dayNumber),
    );
  }

  Future<void> _markRestPresent(
    BuildContext context,
    AttendanceSession session,
  ) async {
    final numbers = [
      for (final s in context.read<ScoreSheetViewModel>().students) s.number,
    ];
    final marked = await context.read<AttendanceViewModel>().markRestPresent(
      session.id,
      numbers,
    );
    if (!context.mounted) return;
    showMessage(
      context,
      marked == null
          ? Messages.saveFailed
          : '$marked ${marked == 1 ? 'student' : 'students'} marked present.',
    );
  }

  Future<void> _onDayTap(
    BuildContext context,
    AttendanceSession session,
    int dayNumber,
  ) async {
    final vm = context.read<AttendanceViewModel>();
    final numbers = [
      for (final s in context.read<ScoreSheetViewModel>().students) s.number,
    ];
    final unmarked = numbers
        .where((n) => vm.statusOf(session.id, n) == null)
        .length;
    final action = await showModalBottomSheet<_DayAction>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _DayActionsSheet(
        title: 'Day $dayNumber · ${formatClassDay(session.date)}',
        unmarked: unmarked,
      ),
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _DayAction.restPresent:
        await _markRestPresent(context, session);
      case _DayAction.changeDate:
        final date = await showDatePicker(
          context: context,
          initialDate: session.date,
          firstDate: DateTime(session.date.year - 2),
          lastDate: DateTime(session.date.year + 2),
          helpText: 'Class day',
        );
        if (date == null || !context.mounted) return;
        if (!await vm.moveSession(session.id, date) && context.mounted) {
          showMessage(context, Messages.saveFailed);
        }
      case _DayAction.delete:
        final ok = await confirmAction(
          context,
          title: 'Delete day $dayNumber?',
          message: 'Its attendance marks are removed too.',
          confirmLabel: 'Delete',
          destructive: true,
        );
        if (!ok || !context.mounted) return;
        if (!await vm.deleteSession(session.id) && context.mounted) {
          showMessage(context, Messages.saveFailed);
        }
    }
  }
}

enum _DayAction { restPresent, changeDate, delete }

class _DayActionsSheet extends StatelessWidget {
  const _DayActionsSheet({required this.title, required this.unmarked});

  final String title;
  final int unmarked;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Gap.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: text.headlineSmall),
            const SizedBox(height: Gap.m),
            ListGroup(
              children: [
                if (unmarked > 0)
                  ListRow(
                    leading: const Icon(
                      Icons.done_all,
                      color: AppColors.correct,
                    ),
                    title: 'Mark the rest present',
                    subtitle:
                        '$unmarked '
                        '${unmarked == 1 ? 'student' : 'students'} '
                        'not marked yet',
                    onTap: () => Navigator.pop(context, _DayAction.restPresent),
                  ),
                ListRow(
                  leading: const Icon(Icons.edit_calendar_outlined),
                  title: 'Change the date',
                  onTap: () => Navigator.pop(context, _DayAction.changeDate),
                ),
                ListRow(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: AppColors.wrong,
                  ),
                  title: 'Delete this day',
                  onTap: () => Navigator.pop(context, _DayAction.delete),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
