import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/domain/teaching_level.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Asks what a class is: grade level, section and subject (DepEd), or
/// subject and block (college). Returns null when the teacher cancels.
Future<ClassIdentity?> askClassIdentity(
  BuildContext context, {
  required TeachingLevel level,
  required String title,
  required String confirmLabel,
  ClassIdentity? initial,
}) => showDialog<ClassIdentity>(
  context: context,
  builder: (_) => _ClassDetailsDialog(
    level: level,
    title: title,
    confirmLabel: confirmLabel,
    initial: initial,
  ),
);

class _ClassDetailsDialog extends StatefulWidget {
  const _ClassDetailsDialog({
    required this.level,
    required this.title,
    required this.confirmLabel,
    this.initial,
  });

  final TeachingLevel level;
  final String title;
  final String confirmLabel;
  final ClassIdentity? initial;

  @override
  State<_ClassDetailsDialog> createState() => _ClassDetailsDialogState();
}

class _ClassDetailsDialogState extends State<_ClassDetailsDialog> {
  late GradeLevel? _gradeLevel = widget.initial?.gradeLevel;
  late String _subject = widget.initial?.subject ?? '';
  late final _section = TextEditingController(
    text: widget.initial?.section ?? '',
  );

  bool get _isCollege => widget.level == TeachingLevel.college;

  @override
  void dispose() {
    _section.dispose();
    super.dispose();
  }

  /// The class as filled in so far, or null while something is missing.
  ClassIdentity? get _identity {
    final subject = _subject.trim();
    final section = _section.text.trim();
    if (subject.isEmpty || section.isEmpty) return null;
    if (_isCollege) {
      return ClassIdentity.college(subject: subject, block: section);
    }
    final grade = _gradeLevel;
    if (grade == null) return null;
    return ClassIdentity.depEd(
      gradeLevel: grade,
      section: section,
      subject: subject,
    );
  }

  void _submit() {
    final identity = _identity;
    if (identity != null) Navigator.pop(context, identity);
  }

  @override
  Widget build(BuildContext context) {
    final identity = _identity;
    final fields = _isCollege
        ? [_subjectField(), _sectionField()]
        : [_gradeField(), _sectionField(), _subjectField()];
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final field in fields) ...[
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

  Widget _gradeField() => DropdownButtonFormField<GradeLevel>(
    key: const Key('class-grade-level'),
    initialValue: _gradeLevel,
    isExpanded: true,
    decoration: const InputDecoration(labelText: 'Grade level'),
    hint: const Text('Choose'),
    items: [
      for (final g in GradeLevel.values)
        DropdownMenuItem(value: g, child: Text(g.label)),
    ],
    onChanged: (g) => setState(() => _gradeLevel = g),
  );

  Widget _sectionField() => TextField(
    key: const Key('class-section'),
    controller: _section,
    style: const TextStyle(fontSize: 22),
    textCapitalization: TextCapitalization.words,
    decoration: InputDecoration(
      labelText: _isCollege ? 'Block' : 'Section',
      hintText: _isCollege ? 'e.g. BSN 2G' : 'e.g. Sampaguita',
    ),
    onChanged: (_) => setState(() {}),
    onSubmitted: (_) => _submit(),
  );

  /// Free text; DepEd teachers also get the learning areas as suggestions,
  /// which is how the subject's DepEd weights are picked for them.
  Widget _subjectField() => Autocomplete<String>(
    initialValue: TextEditingValue(text: _subject),
    optionsBuilder: (value) {
      if (_isCollege) return const [];
      final typed = value.text.trim().toLowerCase();
      return kDepEdLearningAreas.where(
        (a) => a.toLowerCase().contains(typed) && a.toLowerCase() != typed,
      );
    },
    onSelected: (area) => setState(() => _subject = area),
    fieldViewBuilder: (context, controller, focusNode, onSubmit) => TextField(
      key: const Key('class-subject'),
      controller: controller,
      focusNode: focusNode,
      autofocus: _isCollege,
      style: const TextStyle(fontSize: 22),
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(
        labelText: 'Subject',
        hintText: _isCollege ? 'e.g. NCM 107' : 'e.g. Mathematics',
      ),
      onChanged: (text) => setState(() => _subject = text),
      onSubmitted: (_) => onSubmit(),
    ),
  );
}
