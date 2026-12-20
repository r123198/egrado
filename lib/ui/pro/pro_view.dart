import 'dart:math' as math;

import 'package:egrado/domain/plan.dart';
import 'package:egrado/services/purchase_service.dart';
import 'package:egrado/ui/admin/admin_accounts_view.dart' show formatDay;
import 'package:egrado/ui/pro/pro_buy_panel.dart';
import 'package:egrado/ui/pro/pro_features.dart';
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
      PurchaseOutcome.pending =>
        'The store is still confirming your payment. Pro turns on by itself '
            'when it is done, so there is no need to pay again.',
      PurchaseOutcome.failed =>
        'The store could not finish this. If you were charged, tap Restore '
            'purchase. Otherwise, please try again.',
    };
    if (message != null && context.mounted) showMessage(context, message);
  }

  Future<void> _manage(BuildContext context) async {
    final viewModel = context.read<ProViewModel>();
    if (await viewModel.showCustomerCenter()) return;
    final url = await viewModel.manageUrl();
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
    final Widget? status;
    if (plan.hasPro && pro != null) {
      status = _Owned(pro, onManage: () => _manage(context));
    } else if (viewModel.step == ProStep.finishing) {
      status = const _Finishing();
    } else {
      status = null;
    }
    return Scaffold(
      appBar: PageAppBar(title: const Text('eGrado Pro')),
      body: status == null
          ? _OfferLayout(
              buy: ProBuyPanel(onOutcome: (o) => _report(context, o)),
            )
          : PageList(
              children: [
                status,
                const SizedBox(height: Gap.l),
                const ProFeatures(showDetails: true),
              ],
            ),
    );
  }
}

/// What Pro gives and what it costs, together on one screen: stacked on a
/// phone with the button near the thumb, side by side from tablet width up.
/// It only scrolls when the text is very large or the window very short.
class _OfferLayout extends StatelessWidget {
  const _OfferLayout({required this.buy});

  final Widget buy;

  /// Body height, at normal text size, from which a phone has room to
  /// explain each feature and still show the prices and button.
  static const double _detailsHeight = 670;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final side = math.max(
          pageGutter(width),
          (width - kContentMaxWidth) / 2,
        );
        if (width >= Breakpoints.medium) {
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(side, Gap.s, side, Gap.s),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(child: ProFeatures(showDetails: true)),
                const SizedBox(width: Gap.l),
                Expanded(child: buy),
              ],
            ),
          );
        }
        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProFeatures(
                  showDetails:
                      constraints.maxHeight / textScale >= _detailsHeight,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: Gap.s),
                  child: buy,
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// Until when the teacher has Pro, and the way to change a purchase.
class _Owned extends StatelessWidget {
  const _Owned(this.pro, {required this.onManage});

  final ProGrant pro;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ProOnlyNotice(
        pro.isLifetime
            ? 'You have eGrado Pro for life.'
            : 'You have eGrado Pro until ${formatDay(pro.until)}.',
      ),
      if (pro.source == ProSource.store) ...[
        const SizedBox(height: Gap.s),
        OutlinedButton.icon(
          icon: const Icon(Icons.manage_accounts_outlined),
          label: const Text('Manage my purchase'),
          onPressed: onManage,
        ),
      ],
    ],
  );
}

/// Paid, and waiting for Pro to reach the account.
class _Finishing extends StatelessWidget {
  const _Finishing();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ProOnlyNotice(
        'Thank you! Setting up Pro on your account. This can take a minute.',
      ),
      SizedBox(height: Gap.s),
      LinearProgressIndicator(),
    ],
  );
}
