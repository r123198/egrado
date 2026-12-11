import 'package:egrado/omr/sheet_layout.dart';
import 'package:egrado/ui/scan/photo_source_sheet.dart';
import 'package:egrado/ui/students/add_students_view_model.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// The box for typing, pasting or photographing a list of names, and the
/// students it makes. Needs an [AddStudentsViewModel] above it.
class StudentNamesEditor extends StatefulWidget {
  const StudentNamesEditor({super.key});

  @override
  State<StudentNamesEditor> createState() => _StudentNamesEditorState();
}

class _StudentNamesEditorState extends State<StudentNamesEditor> {
  final _names = TextEditingController();

  @override
  void dispose() {
    _names.dispose();
    super.dispose();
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

  /// Keeps the text box in step when the ViewModel changes the names
  /// (after reading a photo).
  void _mirror(String text) {
    if (_names.text == text) return;
    _names.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AddStudentsViewModel>();
    _mirror(viewModel.text);
    final added = viewModel.preview;
    final dropped = viewModel.droppedCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'One name per line. Numbers are given in order.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: Gap.m),
        TextField(
          controller: _names,
          minLines: 6,
          maxLines: 14,
          style: const TextStyle(fontSize: 22, height: 1.5),
          textCapitalization: TextCapitalization.words,
          onChanged: viewModel.updateNames,
          decoration: const InputDecoration(
            hintText: 'Dela Cruz, Juan\nSantos, Maria\n…',
          ),
        ),
        const SizedBox(height: Gap.s),
        if (viewModel.isReadingPhoto)
          const _ReadingNames()
        else
          OutlinedButton.icon(
            icon: const Icon(Icons.document_scanner_outlined),
            label: const Text('Read names from a photo'),
            onPressed: () => _readPhoto(context),
          ),
        if (added.isNotEmpty) ...[
          SectionTitle('Will be added (${added.length})'),
          for (final s in added)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.xs),
              child: Row(
                children: [
                  NumberBadge(s.number),
                  const SizedBox(width: Gap.m),
                  Expanded(
                    child: Text(
                      s.name,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
        ],
        if (dropped > 0) ...[
          const SizedBox(height: Gap.m),
          NoticeBanner(
            icon: Icons.warning_amber_rounded,
            text:
                '$dropped ${dropped == 1 ? 'name' : 'names'} left out: '
                'a class can have up to $kMaxStudentNumber students.',
          ),
        ],
      ],
    );
  }
}

class _ReadingNames extends StatelessWidget {
  const _ReadingNames();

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
            child: Text(
              'Reading names…',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}
