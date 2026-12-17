import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/scan/camera_scan_view_model.dart';
import 'package:egrado/ui/scan/paper_check_banner.dart';
import 'package:egrado/ui/scan/student_picker.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// What the teacher chose on the sheet, besides saving and continuing.
enum PaperChoice { saved, review, discard }

/// Shows the paper the camera just read: who, and the score. "Continue"
/// saves it and goes back to the camera for the next paper.
Future<PaperChoice?> showScannedPaper(
  BuildContext context,
  CameraScanViewModel viewModel,
) => showModalBottomSheet<PaperChoice>(
  context: context,
  isDismissible: false,
  enableDrag: false,
  isScrollControlled: true,
  builder: (_) => ChangeNotifierProvider.value(
    value: viewModel,
    child: const _ScannedPaperSheet(),
  ),
);

class _ScannedPaperSheet extends StatefulWidget {
  const _ScannedPaperSheet();

  @override
  State<_ScannedPaperSheet> createState() => _ScannedPaperSheetState();
}

class _ScannedPaperSheetState extends State<_ScannedPaperSheet> {
  bool _isSaving = false;

  Future<void> _continue() async {
    final viewModel = context.read<CameraScanViewModel>();
    if (viewModel.paper?.studentNumber == null) return _chooseStudent();
    setState(() => _isSaving = true);
    final navigator = Navigator.of(context);
    final saved = await viewModel.saveAndContinue();
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (saved) {
      navigator.pop(PaperChoice.saved);
    } else {
      showMessage(context, Messages.saveFailed);
    }
  }

  Future<void> _chooseStudent() async {
    final viewModel = context.read<CameraScanViewModel>();
    final schoolClass = viewModel.schoolClass;
    if (schoolClass == null) return;
    final number = await pickStudent(
      context,
      schoolClass: schoolClass,
      alreadyChecked: viewModel.checkedNumbers,
    );
    if (number != null) viewModel.chooseStudent(number);
  }

  @override
  Widget build(BuildContext context) {
    final paper = context.watch<CameraScanViewModel>().paper;
    if (paper == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    final hasStudent = paper.studentNumber != null;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Gap.m, 0, Gap.m, Gap.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _StudentLine(paper: paper, onChoose: _chooseStudent),
            if (PaperCheckBanner.hasNotice(paper.check)) ...[
              const SizedBox(height: Gap.s),
              PaperCheckBanner(
                check: paper.check,
                shadedNumber: paper.shadedNumber,
              ),
            ],
            const SizedBox(height: Gap.m),
            _Score(paper: paper),
            if (paper.replacedScore case final earlier?) ...[
              const SizedBox(height: Gap.s),
              NoticeBanner(
                icon: Icons.info_outline,
                color: AppColors.primary,
                background: AppColors.primarySoft,
                text:
                    'Checked before ($earlier/${paper.total}). '
                    'Continuing replaces it.',
              ),
            ],
            if (paper.needsCheck > 0) ...[
              const SizedBox(height: Gap.s),
              NoticeBanner(
                icon: Icons.help_outline_rounded,
                text:
                    '${paper.needsCheck} '
                    '${paper.needsCheck == 1 ? 'answer was' : 'answers were'}'
                    ' hard to read. Tap "Check answers" to look.',
              ),
            ],
            const SizedBox(height: Gap.l),
            FilledButton.icon(
              icon: Icon(
                hasStudent ? Icons.arrow_forward_rounded : Icons.person_search,
                size: 28,
              ),
              label: Text(switch ((hasStudent, paper.check.isOtherTest)) {
                (false, _) => 'Choose student',
                (true, true) => 'Save anyway',
                (true, false) => 'Continue',
              }),
              onPressed: _isSaving ? null : _continue,
            ),
            if (hasStudent)
              Padding(
                padding: const EdgeInsets.only(top: Gap.xs),
                child: Text(
                  'Saves this score and scans the next paper.',
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
                ),
              ),
            const SizedBox(height: Gap.s),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: _isSaving
                        ? null
                        : () => Navigator.pop(context, PaperChoice.review),
                    child: const Text('Check answers'),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: _isSaving
                        ? null
                        : () => Navigator.pop(context, PaperChoice.discard),
                    child: const Text("Don't save"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StudentLine extends StatelessWidget {
  const _StudentLine({required this.paper, required this.onChoose});

  final ScannedPaper paper;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final number = paper.studentNumber;
    final student = paper.student;
    final (title, detail, color) = switch ((number, student)) {
      (null, _) => (
        'Student number not read',
        'Choose the student to save this score.',
        AppColors.wrong,
      ),
      (final n?, null) => (
        'No. $n',
        'This number is not on the class list.',
        AppColors.check,
      ),
      (final n?, final s?) => (
        s.name,
        [
          'No. $n',
          if (s.studentId case final id? when id.isNotEmpty) 'ID $id',
        ].join('  ·  '),
        AppColors.ink,
      ),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: text.headlineSmall?.copyWith(color: color)),
              const SizedBox(height: 2),
              Text(
                detail,
                style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
              ),
            ],
          ),
        ),
        if (number != null)
          TextButton(onPressed: onChoose, child: const Text('Change')),
      ],
    );
  }
}

class _Score extends StatelessWidget {
  const _Score({required this.paper});

  final ScannedPaper paper;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SurfaceCard(
      color: AppColors.primarySoft,
      borderColor: AppColors.primary,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${paper.score}',
            style: text.displayMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: Gap.xs, bottom: 8),
            child: Text(
              '/ ${paper.total}',
              style: text.headlineSmall?.copyWith(color: AppColors.primary),
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '${paper.percent}%',
              style: text.headlineSmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
