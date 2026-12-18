import 'package:egrado/domain/overviews.dart';
import 'package:egrado/services/roster_file_service.dart';
import 'package:egrado/ui/scan/photo_source_sheet.dart';
import 'package:egrado/ui/students/add_students_view_model.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// The other ways to fill the names box: a file, a photo, another class,
/// and the blank template. Needs an [AddStudentsViewModel] above it.
class StudentSources extends StatelessWidget {
  const StudentSources({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AddStudentsViewModel>();
    final busy = viewModel.isBusy || viewModel.isReadingPhoto;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Or add them from'),
        if (busy)
          _Working(
            viewModel.isReadingPhoto ? 'Reading names…' : 'Opening the list…',
          )
        else ...[
          BigActionButton(
            icon: Icons.upload_file_outlined,
            label: 'Open a class list file',
            detail: 'E-Class Record, SF1, Excel or CSV',
            primary: false,
            onPressed: () => _openFile(context),
          ),
          const SizedBox(height: Gap.s),
          BigActionButton(
            icon: Icons.document_scanner_outlined,
            label: 'Read names from a photo',
            detail: 'A printed or written class list',
            primary: false,
            onPressed: () => _readPhoto(context),
          ),
          if (viewModel.otherClasses.isNotEmpty) ...[
            const SizedBox(height: Gap.s),
            BigActionButton(
              icon: Icons.content_copy_outlined,
              label: 'Copy from another class',
              detail: 'The same students as one of your classes',
              primary: false,
              onPressed: () => _copyClass(context),
            ),
          ],
        ],
        const SizedBox(height: Gap.s),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            icon: const Icon(Icons.download_outlined),
            label: const Text('No list yet? Download a blank template'),
            onPressed: busy ? null : () => _downloadTemplate(context),
          ),
        ),
      ],
    );
  }
}

String _students(int n) => '$n ${n == 1 ? 'student' : 'students'}';

Future<void> _openFile(BuildContext context) async {
  final outcome = await context.read<AddStudentsViewModel>().importFile();
  if (!context.mounted) return;
  switch (outcome) {
    case RosterImported(:final count, :final kind):
      final where = switch (kind) {
        RosterFileKind.classRecord => 'your class record',
        RosterFileKind.table => 'the file',
      };
      showMessage(
        context,
        'Found ${_students(count)} in $where. '
        'Please check them, then tap Add.',
      );
    case RosterImportFailed(:final message):
      showMessage(context, message);
    case RosterImportCancelled():
      break;
  }
}

Future<void> _readPhoto(BuildContext context) async {
  final viewModel = context.read<AddStudentsViewModel>();
  final source = await askPhotoSource(
    context,
    title: 'Photo of the class list',
    savedDetail: 'Photos or screenshots already on this device',
  );
  if (source == null) return;
  final outcome = await viewModel.readNamesFromPhoto(source);
  if (!context.mounted) return;
  switch (outcome) {
    case NamesFound(:final count):
      showMessage(
        context,
        'Found $count ${count == 1 ? 'name' : 'names'}. '
        'Please check them, then tap Add.',
      );
    case NoNamesFound():
      showMessage(
        context,
        'No names were found. Try again in good light, '
        'with the list filling the photo.',
      );
    case NamePhotoFailed(:final message):
      showMessage(context, message);
    case NamePhotoCancelled():
      break;
  }
}

Future<void> _copyClass(BuildContext context) async {
  final viewModel = context.read<AddStudentsViewModel>();
  final picked = await showModalBottomSheet<ClassOverview>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ClassPicker(viewModel.otherClasses),
  );
  if (picked == null || !context.mounted) return;
  final count = await viewModel.copyFrom(picked.id);
  if (!context.mounted) return;
  showMessage(
    context,
    count == 0
        ? 'The students could not be copied. Please try again.'
        : 'Copied ${_students(count)} from ${picked.name}. '
              'Please check them, then tap Add.',
  );
}

Future<void> _downloadTemplate(BuildContext context) async {
  final result = await context.read<AddStudentsViewModel>().downloadTemplate();
  if (!context.mounted) return;
  switch (result) {
    case TemplateSave.saved:
      showMessage(
        context,
        'Template saved. Fill it in with Excel or Google Sheets, '
        'then open it here.',
      );
    case TemplateSave.failed:
      showMessage(
        context,
        'The template could not be saved. Please try again.',
      );
    case TemplateSave.cancelled:
      break;
  }
}

class _ClassPicker extends StatelessWidget {
  const _ClassPicker(this.classes);

  final List<ClassOverview> classes;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(Gap.m, 0, Gap.m, Gap.m),
          children: [
            Text(
              'Copy students from',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: Gap.xs),
            Text(
              'Their names, Student IDs and emails go into the list, '
              'where you can check them before adding.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: Gap.m),
            for (final c in classes) ...[
              BigActionButton(
                icon: Icons.groups_outlined,
                label: c.name,
                detail: _students(c.studentCount),
                primary: false,
                onPressed: () => Navigator.pop(context, c),
              ),
              const SizedBox(height: Gap.s),
            ],
          ],
        ),
      ),
    );
  }
}

class _Working extends StatelessWidget {
  const _Working(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(horizontal: Gap.m, vertical: Gap.s),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const SizedBox.square(
            dimension: 28,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          const SizedBox(width: Gap.m),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}
