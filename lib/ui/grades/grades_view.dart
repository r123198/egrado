import 'package:egrado/data/repositories/attendance_repository.dart';
import 'package:egrado/data/repositories/class_record_repository.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/data/repositories/graded_task_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/ui/core/loading_scaffold.dart';
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/core/navigation.dart';
import 'package:egrado/ui/core/notice_ids.dart';
import 'package:egrado/ui/grades/fill_record_view.dart';
import 'package:egrado/ui/grades/grade_summary_view.dart';
import 'package:egrado/ui/grades/grades_view_model.dart';
import 'package:egrado/ui/grades/grading_setup_sheet.dart';
import 'package:egrado/ui/score_sheet/score_sheet_view.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:egrado/ui/widgets/period_picker.dart';
import 'package:egrado/ui/widgets/plan.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// A class's grades per grading period under its grading scheme, and
/// (for a class on DepEd's rules) the way into filling the teacher's E-Class Record.
class GradesPage extends StatelessWidget {
  const GradesPage(this.classId, {super.key});

  final String classId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => GradesViewModel(
        classId: classId,
        classes: context.read<ClassRepository>(),
        exams: context.read<ExamRepository>(),
        records: context.read<ClassRecordRepository>(),
        tasks: context.read<GradedTaskRepository>(),
        attendance: context.read<AttendanceRepository>(),
        workspace: context.read<WorkspaceRepository>(),
      ),
      child: const _GradesView(),
    );
  }
}

class _GradesView extends StatelessWidget {
  const _GradesView();

  Future<void> _setup(BuildContext context) async {
    final viewModel = context.read<GradesViewModel>();
    final chosen = await showModalBottomSheet<GradingScheme>(
      context: context,
      isScrollControlled: true,
      builder: (_) => GradingSetupSheet(viewModel.scheme),
    );
    if (chosen == null || !context.mounted) return;
    final saved = await viewModel.setCustomScheme(chosen);
    if (!saved && context.mounted) showMessage(context, Messages.saveFailed);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<GradesViewModel>();
    if (viewModel.loadFailed) return const LoadErrorScaffold();
    if (viewModel.isLoading) return const LoadingScaffold();
    final schoolClass = viewModel.schoolClass;
    if (schoolClass == null) return const Scaffold();
    final scheme = viewModel.scheme;
    final isSetUp = viewModel.hasGradingSetup;
    final periodLabel = scheme.periodLabel(viewModel.period);

    final notCounted = viewModel.untaggedCount + viewModel.outOfRangeCount;
    final classId = viewModel.classId;
    final period = viewModel.period;
    final missing = viewModel.missingComponents;
    // Ids of the cards that may show, so each can be closed for good.
    final uncountedId = NoticeIds.uncounted(classId, notCounted);
    final unkeyedId = NoticeIds.unkeyed(
      classId,
      period,
      viewModel.unkeyedCount,
    );
    final missingId = NoticeIds.missingParts(classId, period, missing);
    final previousId = NoticeIds.needsPrevious(classId, period);
    final nextLabel = viewModel.nextPeriodLabel;
    final canEdit = canEditClass(context, classId);
    final hasPro = hasProNow(context);

    return Scaffold(
      appBar: PageAppBar(
        title: const Text('Grades'),
        actions: [
          if (isSetUp && nextLabel != null && canEdit)
            AddPeriodButton(
              nextLabel: nextLabel,
              latestLabel: viewModel.latestPeriodLabel,
              missing: [for (final c in viewModel.latestPeriodGaps) c.label],
              onAdd: () => _addPeriod(context, viewModel),
            ),
        ],
      ),
      body: PageList(
        children: [
          ViewOnlyBanner(viewModel.classId),
          ListGroup(
            children: [
              ListRow(
                leading: const Icon(
                  Icons.rule,
                  size: 34,
                  color: AppColors.primary,
                ),
                title: !isSetUp
                    ? 'Set grading rules'
                    : viewModel.customScheme?.label ??
                          viewModel.subject?.label ??
                          scheme.label,
                subtitle: !isSetUp
                    ? 'Needed before grades can show'
                    : viewModel.customScheme != null
                    ? scheme.weightSummary
                    : '${scheme.weightSummary}\n${scheme.label}',
                trailing: canEdit
                    ? const Icon(Icons.edit_outlined, color: AppColors.inkMuted)
                    : null,
                onTap: canEdit
                    ? () => _setup(context)
                    : () => showViewOnlyDialog(context),
              ),
              if (isSetUp)
                ListRow(
                  leading: const Icon(
                    Icons.edit_note,
                    size: 34,
                    color: AppColors.primary,
                  ),
                  title: 'Score sheet',
                  subtitle: viewModel.periodTaskCount == 0
                      ? 'Scores, attendance and attitude'
                      : '${viewModel.periodTaskCount} '
                            '${viewModel.periodTaskCount == 1 ? 'activity' : 'activities'} '
                            '· $periodLabel',
                  chevron: true,
                  onTap: canEdit
                      ? () => openFullScreen<void>(
                          context,
                          ScoreSheetPage(
                            viewModel.classId,
                            initialPeriod: viewModel.period,
                          ),
                        )
                      : () => showViewOnlyDialog(context),
                ),
              if (isSetUp)
                ListRow(
                  leading: const Icon(
                    Icons.summarize_outlined,
                    size: 34,
                    color: AppColors.primary,
                  ),
                  title: 'Grades summary',
                  subtitle: 'Final grades for the class',
                  chevron: true,
                  onTap: () => openInTab<void>(
                    context,
                    GradeSummaryPage(viewModel.classId),
                  ),
                ),
              if (scheme.isDepEd)
                ListRow(
                  leading: const Icon(
                    Icons.table_view_outlined,
                    size: 34,
                    color: AppColors.primary,
                  ),
                  title: 'Fill my E-Class Record',
                  subtitle: hasPro
                      ? 'Copy scores into your Excel file'
                      : 'Copy scores into your Excel file. Part of '
                            'eGrado Pro.',
                  chevron: true,
                  onTap: hasPro
                      ? () => openInTab<void>(
                          context,
                          FillRecordPage(viewModel.classId),
                        )
                      : () => showProOnlyDialog(
                          context,
                          feature: 'Filling your E-Class Record',
                        ),
                ),
            ],
          ),
          if (notCounted > 0 && !viewModel.isClosed(uncountedId)) ...[
            const SizedBox(height: Gap.m),
            NoticeBanner(
              onClose: () => viewModel.closeNotice(uncountedId),
              icon: Icons.label_off_outlined,
              text:
                  '$notCounted '
                  '${notCounted == 1 ? "test isn't" : "tests aren't"} '
                  'counted. Set "Counts toward" in Test settings.',
            ),
          ],
          SectionTitle(periodLabel),
          const _PeriodPicker(),
          const SizedBox(height: Gap.m),
          if (!isSetUp)
            const EmptyState(
              icon: Icons.rule,
              title: 'No grading rules yet',
              message: 'Tap Set grading rules above.',
            )
          else ...[
            if (viewModel.unkeyedCount > 0 &&
                !viewModel.isClosed(unkeyedId)) ...[
              NoticeBanner(
                onClose: () => viewModel.closeNotice(unkeyedId),
                icon: Icons.vpn_key_outlined,
                text:
                    'Finish the answer key of ${viewModel.unkeyedCount} '
                    '${viewModel.unkeyedCount == 1 ? 'test' : 'tests'} '
                    'to count ${viewModel.unkeyedCount == 1 ? 'it' : 'them'}.',
              ),
              const SizedBox(height: Gap.m),
            ],
            if (missing.isNotEmpty) ...[
              if (!viewModel.isClosed(missingId)) ...[
                NoticeBanner(
                  onClose: () => viewModel.closeNotice(missingId),
                  icon: Icons.info_outline,
                  color: AppColors.primary,
                  background: AppColors.primarySoft,
                  text:
                      'No ${missing.map((c) => c.label).join(' or ')} '
                      "yet in $periodLabel. Grades aren't final.",
                ),
                const SizedBox(height: Gap.m),
              ],
            ] else if (viewModel.needsPreviousPeriod &&
                !viewModel.isClosed(previousId)) ...[
              NoticeBanner(
                onClose: () => viewModel.closeNotice(previousId),
                icon: Icons.info_outline,
                color: AppColors.primary,
                background: AppColors.primarySoft,
                text:
                    'Finish ${scheme.periodLabel(viewModel.period - 1)} '
                    'first. $periodLabel needs its grade.',
              ),
              const SizedBox(height: Gap.m),
            ],
            if (viewModel.lines.isNotEmpty)
              ListGroup(
                children: [
                  for (final line in viewModel.lines)
                    _GradeRow(line: line, scheme: scheme),
                ],
              ),
          ],
        ],
      ),
    );
  }
}

class _PeriodPicker extends StatelessWidget {
  const _PeriodPicker();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<GradesViewModel>();
    return PeriodPicker(
      scheme: viewModel.scheme,
      shown: viewModel.shownPeriods,
      selected: viewModel.period,
      onSelect: viewModel.selectPeriod,
    );
  }
}

Future<void> _addPeriod(BuildContext context, GradesViewModel viewModel) async {
  final saved = await viewModel.addPeriod();
  if (!saved && context.mounted) showMessage(context, Messages.saveFailed);
}

class _GradeRow extends StatelessWidget {
  const _GradeRow({required this.line, required this.scheme});

  final GradeLine line;
  final GradingScheme scheme;

  @override
  Widget build(BuildContext context) {
    final grade = line.grade;
    final parts = [
      for (final c in scheme.categories)
        if (grade.components[c.id] case final score?)
          '${c.shortLabel} ${score.percentage.toStringAsFixed(0)}%',
    ];
    final value = grade.grade;
    return ListRow(
      leading: NumberBadge(line.student.number),
      title: line.student.name,
      subtitle: parts.isEmpty ? 'No scores yet' : parts.join(' · '),
      status: grade.missedActivities > 0
          ? Text(
              '${grade.missedActivities} missing (counted as 0)',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.check,
              ),
            )
          : null,
      trailing: value != null
          ? _GradeFigure(grade: value, scale: scheme.scale)
          : const Text(
              '—',
              style: TextStyle(fontSize: 30, color: AppColors.inkMuted),
            ),
    );
  }
}

/// The grade and its mark, whichever the scale reports first on top:
/// "88 / Benchmarking" for DepEd, "2.25 / 84" for a college scale.
class _GradeFigure extends StatelessWidget {
  const _GradeFigure({required this.grade, required this.scale});

  final int grade;
  final GradeScale scale;

  @override
  Widget build(BuildContext context) {
    final mark = scale.mark(grade);
    final (big, small) = scale.marksFirst ? (mark, '$grade') : ('$grade', mark);
    return Semantics(
      label: 'Grade $big, $small',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            big,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: scale.passes(grade) ? AppColors.ink : AppColors.wrong,
            ),
          ),
          Text(
            small,
            style: const TextStyle(fontSize: 15, color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }
}
