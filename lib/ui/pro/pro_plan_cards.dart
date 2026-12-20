import 'package:egrado/services/purchase_service.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// The plans to pick from: two side by side so their prices compare at a
/// glance, or stacked when there are more or the text is large.
class ProPlanCards extends StatelessWidget {
  const ProPlanCards({
    super.key,
    required this.offers,
    required this.selected,
    required this.onSelect,
  });

  final List<ProOffer> offers;
  final ProOffer selected;

  /// Null while the plan can't be changed.
  final ValueChanged<ProOffer>? onSelect;

  /// Text larger than this no longer fits in half a phone's width.
  static const double _maxSideBySideScale = 1.3;

  @override
  Widget build(BuildContext context) {
    final onSelect = this.onSelect;
    final saving = yearlySavingPercent(offers);
    final cards = [
      for (final offer in offers)
        _PlanCard(
          offer: offer,
          selected: offer.id == selected.id,
          saving: offer.period == ProPeriod.yearly ? saving : null,
          onTap: onSelect == null ? null : () => onSelect(offer),
        ),
    ];
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    if (cards.length == 2 && scale <= _maxSideBySideScale) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Gap.s,
          children: [for (final card in cards) Expanded(child: card)],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.s,
      children: cards,
    );
  }
}

/// One plan to pick: how often it is paid, its price, and what it saves.
class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.offer,
    required this.selected,
    required this.saving,
    required this.onTap,
  });

  final ProOffer offer;
  final bool selected;

  /// Percent saved compared with paying monthly.
  final int? saving;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tint = selected ? AppColors.primary : AppColors.inkMuted;
    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: Material(
          color: selected ? AppColors.primarySoft : AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: tint, width: selected ? 3 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(Gap.s),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        size: 24,
                        color: tint,
                      ),
                      const SizedBox(width: Gap.xs),
                      Expanded(
                        child: Text(
                          offer.period.label,
                          style: text.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Gap.xs),
                  // Shrinks a long foreign price instead of breaking it.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(offer.price, style: text.titleLarge),
                  ),
                  Text(
                    offer.period.per,
                    style: text.bodyMedium?.copyWith(height: 1.2),
                  ),
                  if (saving case final saving?)
                    Padding(
                      padding: const EdgeInsets.only(top: Gap.xs),
                      child: Text(
                        'Save $saving%',
                        style: text.labelMedium?.copyWith(
                          color: AppColors.correct,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
