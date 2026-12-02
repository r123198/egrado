import 'package:egrado/ui/exam/exam_view_model.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:flutter/material.dart';

/// How checking is going, in one plain sentence instead of a stats panel:
/// "12 of 30 checked · average 32.4 · highest 45".
class ScoreSummaryLine extends StatelessWidget {
  const ScoreSummaryLine({super.key, required this.summary});

  final ScoreSummary summary;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    const strong = TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink);
    final average = s.average;
    final highest = s.highest;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '${s.checked}', style: strong),
          TextSpan(
            text: s.classSize > 0 ? ' of ${s.classSize} checked' : ' checked',
          ),
          if (average != null) ...[
            const TextSpan(text: '  ·  average '),
            TextSpan(text: average.toStringAsFixed(1), style: strong),
          ],
          if (highest != null) ...[
            const TextSpan(text: '  ·  highest '),
            TextSpan(text: '$highest', style: strong),
          ],
        ],
      ),
      style: Theme.of(context).textTheme.bodyLarge
          ?.copyWith(color: AppColors.inkMuted),
    );
  }
}

/// One student's line in a test: number, name, and score or "Not checked".
class ScoreRow extends StatelessWidget {
  const ScoreRow({
    super.key,
    required this.line,
    required this.total,
    required this.onTap,
  });

  final ScoreLine line;
  final int total;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final score = line.score;
    return ListRow(
      leading: NumberBadge(line.number, muted: score == null),
      title: line.name ?? 'Not in class list',
      muted: score == null,
      onTap: onTap,
      trailing: score == null
          ? const Text(
              'Not checked',
              style: TextStyle(fontSize: 17, color: AppColors.inkMuted),
            )
          : Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$score',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(
                    text: ' / $total',
                    style: const TextStyle(
                      fontSize: 18,
                      color: AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
