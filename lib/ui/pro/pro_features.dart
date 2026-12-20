import 'package:egrado/domain/plan.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// What Pro adds to the free plan, one plain line each.
class ProFeatures extends StatelessWidget {
  const ProFeatures({super.key, this.showDetails = false});

  /// Adds a short explanation under each line, where there is room for it.
  final bool showDetails;

  static const _features = [
    (
      icon: Icons.groups_outlined,
      title: 'Unlimited classes',
      detail: 'The free plan has $kFreeClassLimit.',
    ),
    (
      icon: Icons.table_view_outlined,
      title: 'Fill my E-Class Record',
      detail: 'Scores go in your Excel file.',
    ),
    (
      icon: Icons.send_outlined,
      title: 'Send students their scores',
      detail: 'Each one sees only their own.',
    ),
    (
      icon: Icons.computer_outlined,
      title: 'Use eGrado on a computer',
      detail: 'Edit classes in the browser.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final rowGap = showDetails ? Gap.s : Gap.xs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text('Everything in Free, plus:', style: text.titleMedium),
        ),
        SizedBox(height: rowGap),
        for (final feature in _features)
          Padding(
            padding: EdgeInsets.symmetric(vertical: rowGap / 2),
            child: MergeSemantics(
              child: Row(
                children: [
                  Icon(feature.icon, size: 28, color: AppColors.primary),
                  const SizedBox(width: Gap.s),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          feature.title,
                          style: text.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (showDetails)
                          Text(
                            feature.detail,
                            style: text.bodyMedium?.copyWith(
                              color: AppColors.inkMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
