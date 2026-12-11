import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Asks how many points to add to every score on [task]. Null on cancel.
Future<double?> askBonusPoints(BuildContext context, GradedTask task) =>
    showDialog<double>(
      context: context,
      builder: (_) => _BonusPointsDialog(task),
    );

class _BonusPointsDialog extends StatefulWidget {
  const _BonusPointsDialog(this.task);

  final GradedTask task;

  @override
  State<_BonusPointsDialog> createState() => _BonusPointsDialogState();
}

class _BonusPointsDialogState extends State<_BonusPointsDialog> {
  String _typed = '';

  /// What was typed, or null when it can't be added.
  double? get _points {
    final value = double.tryParse(_typed.trim());
    if (value == null || !value.isFinite) return null;
    return value > 0 && value <= widget.task.highestScore ? value : null;
  }

  @override
  Widget build(BuildContext context) {
    final points = _points;
    final total = formatScore(widget.task.highestScore);
    return AlertDialog(
      scrollable: true,
      title: const Text('Add bonus points'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Every student with a score in "${widget.task.title}" gets these '
            'points, up to $total. Students without a score get none.',
          ),
          const SizedBox(height: Gap.m),
          TextField(
            key: const Key('bonus-points'),
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Points to add'),
            onChanged: (value) => setState(() => _typed = value),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: points == null
              ? null
              : () => Navigator.pop(context, points),
          child: const Text('Add'),
        ),
      ],
    );
  }
}
