import 'dart:convert';

import 'package:egrado/grading/grading_scheme.dart';
import 'package:egrado/grading/scheme_presets.dart';
import 'package:egrado/ui/grades/scheme_editor_view.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// A class's grading rules, which the teacher can change. Pops the
/// [GradingScheme] once they save, or null on cancel.
class GradingSetupSheet extends StatefulWidget {
  const GradingSetupSheet(this.scheme, {super.key});

  final GradingScheme scheme;

  @override
  State<GradingSetupSheet> createState() => _GradingSetupSheetState();
}

class _GradingSetupSheetState extends State<GradingSetupSheet> {
  late GradingScheme _scheme = widget.scheme;

  Future<void> _edit() async {
    final edited = await Navigator.of(context).push<GradingScheme>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => SchemeEditorPage(_scheme),
      ),
    );
    if (edited != null && mounted) setState(() => _scheme = edited);
  }

  bool get _isDefault =>
      jsonEncode(_scheme.toJson()) == jsonEncode(defaultScheme.toJson());

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      builder: (context, scroll) => SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(Gap.m, 0, Gap.m, Gap.m),
                children: [
                  Text('Grading rules', style: text.titleLarge),
                  Text(
                    _scheme.label,
                    style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
                  ),
                  const SizedBox(height: Gap.l),
                  Text('Categories and weights', style: text.titleLarge),
                  const SizedBox(height: Gap.s),
                  _SchemeOutline(_scheme),
                  const SizedBox(height: Gap.s),
                  OutlinedButton.icon(
                    onPressed: _edit,
                    icon: const Icon(Icons.tune),
                    label: Text(
                      _scheme.isDepEd
                          ? 'Change the weights'
                          : 'Change categories and weights',
                    ),
                  ),
                  if (!_isDefault) ...[
                    const SizedBox(height: Gap.s),
                    OutlinedButton.icon(
                      onPressed: () => setState(() => _scheme = defaultScheme),
                      icon: const Icon(Icons.restart_alt),
                      label: const Text('Use the default rules'),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Gap.m),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, _scheme),
                  child: const Text('Save'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A scheme's categories with their shares, sub-categories indented, and
/// how a term builds on the one before.
class _SchemeOutline extends StatelessWidget {
  const _SchemeOutline(this.scheme);

  final GradingScheme scheme;

  List<Widget> _rows(List<GradeCategory> siblings, int depth) {
    final total = siblings.fold<double>(0, (sum, c) => sum + c.weight);
    return [
      for (final c in siblings) ...[
        Padding(
          padding: EdgeInsets.only(left: depth * Gap.m, bottom: Gap.xs),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  c.label,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: depth == 0 ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ),
              Text(
                formatShare(c.weight, total),
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        ..._rows(c.children, depth + 1),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final carried = scheme.previousWeight + scheme.currentWeight;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ..._rows(scheme.categories, 0),
        if (scheme.carriesPrevious && scheme.periodCount > 1)
          Text(
            'From ${scheme.periodLabel(2)} on: '
            '${formatShare(scheme.previousWeight, carried)} the grade '
            'before + ${formatShare(scheme.currentWeight, carried)} this '
            "term's score.",
            style: const TextStyle(fontSize: 17, color: AppColors.inkMuted),
          ),
      ],
    );
  }
}
