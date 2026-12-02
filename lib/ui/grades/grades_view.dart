import 'package:egrado/data/repositories/attendance_repository.dart';
import 'package:egrado/data/repositories/class_record_repository.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/data/repositories/graded_task_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/domain/teaching_level.dart';
import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/ui/core/loading_scaffold.dart';
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/core/navigation.dart';
import 'package:egrado/ui/grades/fill_record_view.dart';
import 'package:egrado/ui/grades/grades_view_model.dart';
import 'package:egrado/ui/grades/grading_setup_sheet.dart';
import 'package:egrado/ui/score_sheet/score_sheet_view.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:egrado/ui/widgets/period_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// A class's grades per grading period under its grading scheme, and
/// (for DepEd) the way into filling the teacher's E-Class Record.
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
        workspace: context.read<WorkspaceRepository>(),
        tasks: context.read<GradedTaskRepository>(),
        attendance: context.read<AttendanceRepository>(),
      ),
      child: const _GradesView(),
    );
  }
}

class _GradesView extends StatelessWidget {
  const _GradesView();

  Future<void> _setup(BuildContext context) async {
    final viewModel = context.read<GradesViewModel>();
    final chosen = await showModalBottomSheet<GradingChoice>(
      context: context,
      isScrollControlled: true,
      builder: (_) => GradingSetupSheet(
        level: viewModel.level,
        policy: viewModel.policy,
        subject: viewModel.subject,
        customScheme: viewModel.customScheme,
        depEdWeights: viewModel.changedDepEdWeights,
      ),
    );
    if (chosen == null || !context.mounted) return;
    final saved = await switch (chosen) {
      DepEdChoice(:final policy, :final subject) => viewModel.setGrading(
        policy,
        subject,
      ),
      CustomChoice(:final scheme) => viewModel.setCustomScheme(scheme),
    };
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

    return Scaffold(
      appBar: PageAppBar(title: const Text('Grades')),
      body: PageList(
        children: [
          ListGroup(
            children: [
              ListRow(
                leading: const Icon(
                  Icons.rule,
                  size: 34,
                  color: AppColors.primary,
                ),
                title: !isSetUp
                    ? viewModel.level == TeachingLevel.college
                          ? 'Choose the grading rules'
                          : 'Choose the subject'
                    : viewModel.customScheme?.label ??
                          viewModel.subject?.label ??
                          scheme.label,
                subtitle: !isSetUp
                    ? 'Needed to know the grade weights'
                    : viewModel.customScheme != null
                    ? scheme.weightSummary
                    : '${scheme.weightSummary}\n${scheme.label}',
                trailing: const Icon(
                  Icons.edit_outlined,
                  color: AppColors.inkMuted,
                ),
                onTap: () => _setup(context),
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
                      : '${viewModel.periodTaskCount} hand-scored '
                            '${viewModel.periodTaskCount == 1 ? 'activity' : 'activities'} '
                            'in $periodLabel',
                  chevron: true,
                  onTap: () => openFullScreen<void>(
                    context,
                    ScoreSheetPage(
                      viewModel.classId,
                      initialPeriod: viewModel.period,
                    ),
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
                  subtitle: 'Put every scanned score into your Excel file',
                  chevron: true,
                  onTap: () => openInTab<void>(
                    context,
                    FillRecordPage(viewModel.classId),
                  ),
                ),
            ],
          ),
          if (notCounted > 0) ...[
            const SizedBox(height: Gap.m),
            NoticeBanner(
              icon: Icons.label_off_outlined,
              text:
                  '$notCounted '
                  '${notCounted == 1 ? "test doesn't" : "tests don't"} '
                  'count toward grades yet. Open the test, choose Test '
                  'settings in its More menu, and set "Counts toward".',
            ),
          ],
          SectionTitle(periodLabel),
          const _PeriodPicker(),
          const SizedBox(height: Gap.m),
          if (!isSetUp)
            const EmptyState(
              icon: Icons.rule,
              title: 'Choose the subject first',
              message: 'Tap the row above so the app knows the weights.',
            )
          else ...[
            if (viewModel.unkeyedCount > 0) ...[
              NoticeBanner(
                icon: Icons.vpn_key_outlined,
                text:
                    '${viewModel.unkeyedCount} '
                    '${viewModel.unkeyedCount == 1 ? 'test here has' : 'tests here have'} '
                    "an unfinished answer key and isn't counted yet.",
              ),
              const SizedBox(height: Gap.m),
            ],
            if (viewModel.missingComponents.isNotEmpty) ...[
              NoticeBanner(
                icon: Icons.info_outline,
                color: AppColors.primary,
                background: AppColors.primarySoft,
                text:
                    'No ${viewModel.missingComponents.map((c) => c.label).join(' or ')} '
                    "yet in $periodLabel, so the grade isn't final."
                    '${scheme.isDepEd ? ' Your class record will compute '
                              'it once those scores are in.' : ''}',
              ),
              const SizedBox(height: Gap.m),
            ] else if (viewModel.needsPreviousPeriod) ...[
              NoticeBanner(
                icon: Icons.info_outline,
                color: AppColors.primary,
                background: AppColors.primarySoft,
                text:
                    '$periodLabel builds on '
                    '${scheme.periodLabel(viewModel.period - 1)}, which '
                    "isn't complete yet, so there is no grade here.",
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
      nextLabel: viewModel.nextPeriodLabel,
      onAdd: () async {
        final saved = await viewModel.addPeriod();
        if (!saved && context.mounted) {
          showMessage(context, Messages.saveFailed);
        }
      },
    );
  }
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
              '${grade.missedActivities} not scanned (counts as 0)',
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
