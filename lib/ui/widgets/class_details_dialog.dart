import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Asks what a class is: its subject and its section or block. Returns
/// null when the teacher cancels.
Future<ClassIdentity?> askClassIdentity(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  ClassIdentity? initial,
}) => showDialog<ClassIdentity>(
  context: context,
  builder: (_) => _ClassDetailsDialog(
    title: title,
    confirmLabel: confirmLabel,
    initial: initial,
  ),
);

class _ClassDetailsDialog extends StatefulWidget {
  const _ClassDetailsDialog({
    required this.title,
    required this.confirmLabel,
    this.initial,
  });

  final String title;
  final String confirmLabel;
  final ClassIdentity? initial;

  @override
  State<_ClassDetailsDialog> createState() => _ClassDetailsDialogState();
}

class _ClassDetailsDialogState extends State<_ClassDetailsDialog> {
  late final _subject = TextEditingController(
    text: widget.initial?.subject ?? '',
  );
  late final _section = TextEditingController(
    text: widget.initial?.fullSection ?? '',
  );

  @override
  void dispose() {
    _subject.dispose();
    _section.dispose();
    super.dispose();
  }

  /// The class as filled in so far, or null while something is missing.
  ClassIdentity? get _identity {
    final subject = _subject.text.trim();
    final section = _section.text.trim();
    if (subject.isEmpty || section.isEmpty) return null;
    return ClassIdentity(subject: subject, section: section);
  }

  void _submit() {
    final identity = _identity;
    if (identity != null) Navigator.pop(context, identity);
  }

  @override
  Widget build(BuildContext context) {
    final identity = _identity;
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final field in [_subjectField(), _sectionField()]) ...[
              field,
              const SizedBox(height: Gap.s),
            ],
            Text(
              identity == null
                  ? 'Fill in every box to add the class.'
                  : 'Listed as: ${identity.name}',
              key: const Key('class-preview'),
              style: const TextStyle(fontSize: 17, color: AppColors.inkMuted),
            ),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(Gap.m, 0, Gap.m, Gap.m),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: identity == null ? null : _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }

  Widget _sectionField() => TextField(
    key: const Key('class-section'),
    controller: _section,
    style: const TextStyle(fontSize: 22),
    textCapitalization: TextCapitalization.words,
    decoration: InputDecoration(
      labelText: 'Section or block',
      hintText: 'e.g. Grade 7 – Sampaguita or BSN 2G',
    ),
    onChanged: (_) => setState(() {}),
    onSubmitted: (_) => _submit(),
  );

  Widget _subjectField() => TextField(
    key: const Key('class-subject'),
    controller: _subject,
    autofocus: true,
    style: const TextStyle(fontSize: 22),
    textCapitalization: TextCapitalization.words,
    textInputAction: TextInputAction.next,
    decoration: const InputDecoration(
      labelText: 'Subject',
      hintText: 'e.g. Mathematics',
    ),
    onChanged: (_) => setState(() {}),
  );
}
