import 'package:egrado/domain/plan.dart';
import 'package:egrado/services/purchase_service.dart';
import 'package:egrado/ui/admin/admin_accounts_view.dart' show formatDay;
import 'package:egrado/ui/pro/pro_view_model.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:egrado/ui/widgets/plan.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the Pro screen.
Future<void> openProPage(BuildContext context) =>
    Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => const ProPage()));

/// What Pro adds, its prices, and buying or restoring it.
class ProPage extends StatelessWidget {
  const ProPage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => ProViewModel(context.read<PurchaseService>()),
    child: const _ProView(),
  );
}

class _ProView extends StatelessWidget {
  const _ProView();

  Future<void> _report(BuildContext context, PurchaseOutcome outcome) async {
    final message = switch (outcome) {
      PurchaseOutcome.done || PurchaseOutcome.cancelled => null,
      PurchaseOutcome.nothingFound =>
        'No eGrado Pro was found for this store account.',
      PurchaseOutcome.failed =>
        'The store could not finish this. Nothing was charged. Please try '
            'again.',
    };
    if (message != null && context.mounted) showMessage(context, message);
  }

  Future<void> _manage(BuildContext context) async {
    final url = await context.read<ProViewModel>().manageUrl();
    final opened =
        url != null &&
        await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      showMessage(
        context,
        'Open your App Store or Google Play subscriptions to change it.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ProViewModel>();
    final plan = planOf(context);
    final pro = plan.pro;
    final text = Theme.of(context).textTheme;
    final muted = text.bodyLarge?.copyWith(color: AppColors.inkMuted);

    return Scaffold(
      appBar: PageAppBar(title: const Text('eGrado Pro')),
      body: PageList(
        children: [
          if (plan.hasPro && pro != null) ...[
            ProOnlyNotice('You have eGrado Pro until ${formatDay(pro.until)}.'),
            if (pro.source == ProSource.store) ...[
              const SizedBox(height: Gap.s),
              OutlinedButton.icon(
                icon: const Icon(Icons.manage_accounts_outlined),
                label: const Text('Manage subscription'),
                onPressed: () => _manage(context),
              ),
            ],
            const SizedBox(height: Gap.l),
          ] else if (viewModel.step == ProStep.finishing) ...[
            const ProOnlyNotice(
              'Thank you! Setting up Pro on your account. This can take a '
              'minute.',
            ),
            const SizedBox(height: Gap.s),
            const LinearProgressIndicator(),
            const SizedBox(height: Gap.l),
          ],
          Text('What Pro adds', style: text.titleLarge),
          const SizedBox(height: Gap.s),
          const ListGroup(
            children: [
              _Feature(
                Icons.groups_outlined,
                'Unlimited classes',
                'The free plan has $kFreeClassLimit.',
              ),
              _Feature(
                Icons.table_view_outlined,
                'Fill my E-Class Record',
                'Scores go into your own Excel file.',
              ),
              _Feature(
                Icons.send_outlined,
                'Results links',
                'Each student sees only their own scores.',
              ),
              _Feature(
                Icons.language,
                'eGrado in the browser',
                'Edit your classes on a computer too.',
              ),
            ],
          ),
          const SizedBox(height: Gap.s),
          Text(
            'Scanning, answer keys, scores and backups stay free.',
            style: muted,
          ),
          if (!plan.hasPro) ...[
            const SizedBox(height: Gap.l),
            _Buy(onOutcome: (o) => _report(context, o)),
          ],
        ],
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature(this.icon, this.title, this.detail);

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => ListRow(
    leading: Icon(icon, size: 34, color: AppColors.primary),
    title: title,
    subtitle: detail,
  );
}

/// The prices and the buttons, or why there are none here.
class _Buy extends StatelessWidget {
  const _Buy({required this.onOutcome});

  final ValueChanged<PurchaseOutcome> onOutcome;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ProViewModel>();
    final muted = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: AppColors.inkMuted);
    if (!viewModel.canBuy) {
      return const ProOnlyNotice(
        'Buy eGrado Pro in the eGrado app on your phone. Once you have it, '
        'it works here too.',
      );
    }
    switch (viewModel.step) {
      case ProStep.loading:
      case ProStep.paying:
        return const Center(child: CircularProgressIndicator());
      case ProStep.finishing:
        return const SizedBox.shrink();
      case ProStep.choosing:
        break;
    }
    final offers = viewModel.offers;
    if (offers.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NoticeBanner(
            icon: Icons.cloud_off_outlined,
            text: "The store can't be reached. Check your internet.",
          ),
          const SizedBox(height: Gap.s),
          OutlinedButton(
            onPressed: viewModel.reload,
            child: const Text('Try again'),
          ),
        ],
      );
    }
    final founding = DateTime.now().isBefore(
      kFoundingPriceEnds.add(const Duration(days: 1)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (founding) ...[
          Text(
            'Founding price until ${formatDay(kFoundingPriceEnds)}: you keep '
            'it for as long as your subscription renews.',
            style: muted,
          ),
          const SizedBox(height: Gap.s),
        ],
        for (final (i, offer) in offers.indexed) ...[
          if (i > 0) const SizedBox(height: Gap.s),
          _OfferButton(
            offer: offer,
            main: i == 0,
            onPressed: () async => onOutcome(await viewModel.buy(offer)),
          ),
        ],
        const SizedBox(height: Gap.s),
        Text(
          'Renews by itself until you cancel it in your App Store or Google '
          'Play subscriptions.',
          style: muted,
        ),
        TextButton(
          onPressed: () async => onOutcome(await viewModel.restore()),
          child: const Text('Restore a purchase'),
        ),
      ],
    );
  }
}

class _OfferButton extends StatelessWidget {
  const _OfferButton({
    required this.offer,
    required this.main,
    required this.onPressed,
  });

  final ProOffer offer;
  final bool main;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final label = Text('${offer.label} · ${offer.price} ${offer.per}');
    return main
        ? FilledButton(onPressed: onPressed, child: label)
        : OutlinedButton(onPressed: onPressed, child: label);
  }
}
