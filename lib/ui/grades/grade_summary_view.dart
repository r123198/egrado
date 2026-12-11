import 'package:egrado/data/repositories/attendance_repository.dart';
import 'package:egrado/data/repositories/class_record_repository.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/data/repositories/graded_task_repository.dart';
import 'package:egrado/grading/grade_summary.dart';
import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/services/results_export_service.dart';
import 'package:egrado/ui/core/loading_scaffold.dart';
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/grades/grades_view_model.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Every student's grade in each period with the final grade, for the
/// whole class: what goes on the school's grade sheet.
class GradeSummaryPage extends StatelessWidget {
  const GradeSummaryPage(this.classId, {super.key});

  final String classId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => GradesViewModel(
      classId: classId,
      classes: context.read<ClassRepository>(),
      exams: context.read<ExamRepository>(),
      records: context.read<ClassRecordRepository>(),
      tasks: context.read<GradedTaskRepository>(),
      attendance: context.read<AttendanceRepository>(),
    ),
    child: const _SummaryView(),
  );
}

class _SummaryView extends StatelessWidget {
  const _SummaryView();

  Future<void> _export(BuildContext buttonContext) async {
    final viewModel = buttonContext.read<GradesViewModel>();
    final schoolClass = viewModel.schoolClass;
    if (schoolClass == null) return;
    // iPad needs to know where the share popover should point.
    final box = buttonContext.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    try {
      await buttonContext.read<ResultsExportService>().exportGrades(
        schoolClass: schoolClass,
        scheme: viewModel.scheme,
        grades: viewModel.summary,
        origin: origin,
      );
    } on ExportFailedException {
      if (buttonContext.mounted) {
        showMessage(buttonContext, Messages.exportFailed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<GradesViewModel>();
    if (viewModel.loadFailed) return const LoadErrorScaffold();
    if (viewModel.isLoading) return const LoadingScaffold();
    final schoolClass = viewModel.schoolClass;
    if (schoolClass == null) return const Scaffold();
    final scheme = viewModel.scheme;
    final summary = viewModel.summary;
    return Scaffold(
      appBar: PageAppBar(title: const Text('Grades summary')),
      body: PageList(
        children: [
          if (summary.isEmpty)
            const EmptyState(
              icon: Icons.group_add_outlined,
              title: 'No grades yet',
              message: 'Add students and scores to the class first.',
            )
          else ...[
            Text(
              _counts(summary, scheme.scale),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: Gap.m),
            Builder(
              builder: (buttonContext) => OutlinedButton.icon(
                onPressed: () => _export(buttonContext),
                icon: const Icon(Icons.ios_share),
                label: const Text('Export for Excel'),
              ),
            ),
            const SizedBox(height: Gap.m),
            ListGroup(
              children: [
                for (final g in summary)
                  _SummaryRow(
                    name: schoolClass.studentByNumber(g.studentNumber)?.name,
                    grades: g,
                    scheme: scheme,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static String _counts(List<StudentGrades> summary, GradeScale scale) {
    final done = [for (final g in summary) ?g.finalGrade];
    final passed = done.where(scale.passes).length;
    return [
      if (done.isNotEmpty) ...[
        '$passed passed',
        '${done.length - passed} failed',
      ],
      if (done.length < summary.length)
        '${summary.length - done.length} not final yet',
    ].join(' · ');
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.name,
    required this.grades,
    required this.scheme,
  });

  final String? name;
  final StudentGrades grades;
  final GradingScheme scheme;

  /// "2.50 (81)", or "88 (Advancing)" when the number is reported first.
  String _figure(int grade) {
    final mark = scheme.scale.mark(grade);
    return scheme.scale.marksFirst ? '$mark ($grade)' : '$grade ($mark)';
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final value = grades.finalGrade;
    final passes = value != null && scheme.scale.passes(value);
    final name = this.name ?? 'Student';
    return Padding(
      padding: const EdgeInsets.all(Gap.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${grades.studentNumber}. $name', style: text.titleMedium),
          for (var i = 0; i < grades.periods.length; i++)
            _line(scheme.periodLabel(i + 1), switch (grades.periods[i]) {
              final g? => _figure(g),
              null => 'not final yet',
            }, text.bodyMedium?.copyWith(color: AppColors.inkMuted)),
          _line(
            'Final grade',
            value == null ? 'not final yet' : _figure(value),
            text.titleMedium?.copyWith(
              color: value == null || passes ? AppColors.ink : AppColors.wrong,
            ),
          ),
          if (value != null)
            StatusLine(
              icon: passes ? Icons.check_circle_outline : Icons.cancel_outlined,
              text: passes ? 'Passed' : 'Failed',
              color: passes ? AppColors.correct : AppColors.wrong,
            ),
        ],
      ),
    );
  }

  /// "Prelim" on the left, its grade on the right; the grade drops to the
  /// next line when both don't fit.
  Widget _line(String label, String value, TextStyle? style) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    spacing: Gap.s,
    children: [
      Text(label, style: style),
      Text(value, style: style),
    ],
  );
}
