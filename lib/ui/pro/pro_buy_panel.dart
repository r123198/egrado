import 'package:egrado/domain/plan.dart';
import 'package:egrado/services/link_share_service.dart';
import 'package:egrado/services/purchase_service.dart';
import 'package:egrado/services/support_service.dart';
import 'package:egrado/ui/admin/admin_accounts_view.dart' show formatDay;
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/pro/pro_plan_cards.dart';
import 'package:egrado/ui/pro/pro_view_model.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/plan.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// The plans and the buy button, or why there are none here.
class ProBuyPanel extends StatelessWidget {
  const ProBuyPanel({super.key, required this.onOutcome});

  final ValueChanged<PurchaseOutcome> onOutcome;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ProViewModel>();
    if (!viewModel.canBuy) {
      return const ProOnlyNotice(
        'Buy eGrado Pro in the eGrado app on your phone. Once you have it, '
        'it works here too.',
      );
    }
    if (viewModel.step == ProStep.loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: Gap.xl),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final selected = viewModel.selected;
    if (selected == null) return _StoreUnreachable(viewModel.reload);
    return _Plans(
      viewModel: viewModel,
      selected: selected,
      onOutcome: onOutcome,
    );
  }
}

class _StoreUnreachable extends StatelessWidget {
  const _StoreUnreachable(this.onRetry);

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.m),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const NoticeBanner(
          icon: Icons.cloud_off_outlined,
          text: "The store can't be reached. Check your internet.",
        ),
        const SizedBox(height: Gap.s),
        OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    ),
  );
}

class _Plans extends StatelessWidget {
  const _Plans({
    required this.viewModel,
    required this.selected,
    required this.onOutcome,
  });

  final ProViewModel viewModel;
  final ProOffer selected;
  final ValueChanged<PurchaseOutcome> onOutcome;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final offers = viewModel.offers;
    final paying = viewModel.step == ProStep.paying;
    final founding =
        offers.any((o) => o.period != ProPeriod.lifetime) &&
        DateTime.now().isBefore(
          kFoundingPriceEnds.add(const Duration(days: 1)),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (founding) ...[
          Text(
            'Founding price until ${formatDay(kFoundingPriceEnds)}',
            style: text.labelMedium?.copyWith(
              color: AppColors.correct,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: Gap.xs),
        ],
        ProPlanCards(
          offers: offers,
          selected: selected,
          // The store's sheet is open: the plan can't change under it.
          onSelect: paying ? null : viewModel.select,
        ),
        const SizedBox(height: Gap.s),
        FilledButton(
          onPressed: paying
              ? null
              : () async => onOutcome(await viewModel.buy()),
          child: paying
              ? const SizedBox.square(
                  dimension: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    semanticsLabel: 'Waiting for the store',
                  ),
                )
              : Text(switch (selected) {
                  ProOffer(:final freeTrial?) => 'Start $freeTrial free',
                  _ => 'Get Pro ${selected.period.label.toLowerCase()}',
                }),
        ),
        const SizedBox(height: Gap.xs),
        Text(
          _paymentNote(selected),
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(
            fontSize: 17,
            height: 1.3,
            color: AppColors.inkMuted,
          ),
        ),
        _FinePrint(
          onRestore: paying
              ? null
              : () async => onOutcome(await viewModel.restore()),
        ),
      ],
    );
  }
}

/// What will be charged and when, for the plan about to be bought. The full
/// renewal and trial rules are in the Terms, linked right below it.
String _paymentNote(ProOffer offer) {
  if (offer.period == ProPeriod.lifetime) {
    return '${offer.price} once. It never renews.';
  }
  final trial = offer.freeTrial;
  return trial == null
      ? '${offer.priceText}. Renews until you cancel.'
      : 'Free for $trial, then ${offer.priceText}. Renews until you cancel.';
}

/// Restore, Terms and Privacy on one line. The stores want these next to
/// anything that renews.
class _FinePrint extends StatelessWidget {
  const _FinePrint({required this.onRestore});

  final VoidCallback? onRestore;

  static final _style = TextButton.styleFrom(
    minimumSize: const Size(48, 48),
    padding: const EdgeInsets.symmetric(horizontal: Gap.xs),
    textStyle: const TextStyle(
      fontFamily: kFontFamily,
      fontSize: 17,
      fontWeight: FontWeight.w600,
    ),
  );

  Future<void> _open(
    BuildContext context,
    Future<bool> Function(SupportService support) open,
  ) async {
    final support = DeviceSupportService(context.read<LinkShareService>());
    if (!await open(support) && context.mounted) {
      showMessage(context, Messages.legalPageFailed);
    }
  }

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceEvenly,
    children: [
      TextButton(
        style: _style,
        onPressed: onRestore,
        child: const Text('Restore purchase'),
      ),
      TextButton(
        style: _style,
        onPressed: () => _open(context, (s) => s.openTerms()),
        child: const Text('Terms'),
      ),
      TextButton(
        style: _style,
        onPressed: () => _open(context, (s) => s.openPrivacyPolicy()),
        child: const Text('Privacy'),
      ),
    ],
  );
}
