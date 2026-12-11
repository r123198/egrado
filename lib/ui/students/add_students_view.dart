import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/services/name_list_reader.dart';
import 'package:egrado/services/photo_service.dart';
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/students/add_students_view_model.dart';
import 'package:egrado/ui/students/student_names_editor.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Adds many students at once: typed, pasted from a spreadsheet column, or
/// read from a photo of the class list.
class AddStudentsPage extends StatelessWidget {
  const AddStudentsPage(this.classId, {super.key});

  final String classId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AddStudentsViewModel(
        classId,
        context.read<ClassRepository>(),
        photos: context.read<PhotoService>(),
        nameReader: context.read<NameListReader>(),
      ),
      child: const _AddStudentsView(),
    );
  }
}

class _AddStudentsView extends StatelessWidget {
  const _AddStudentsView();

  Future<void> _save(BuildContext context) async {
    final navigator = Navigator.of(context);
    if (await context.read<AddStudentsViewModel>().save()) {
      navigator.pop();
    } else if (context.mounted) {
      showMessage(context, Messages.saveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AddStudentsViewModel>();
    final added = viewModel.preview;
    return Scaffold(
      appBar: PageAppBar(title: const Text('Add students')),
      body: const PageList(children: [StudentNamesEditor()]),
      bottomNavigationBar: PinnedFooter(
        child: FilledButton(
          onPressed: added.isEmpty ? null : () => _save(context),
          child: Text(
            added.isEmpty
                ? 'Add names above'
                : 'Add ${added.length} '
                      '${added.length == 1 ? 'student' : 'students'}',
          ),
        ),
      ),
    );
  }
}
