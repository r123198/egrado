import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/domain/plan.dart';
import 'package:egrado/services/purchase_service.dart';
import 'package:egrado/ui/home/home_view.dart';
import 'package:egrado/ui/pro/pro_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../support/app_harness.dart';
import '../support/fake_purchases.dart';

const _tall = Size(400, 1900);

/// Notes what would open in the browser.
class _Browser extends UrlLauncherPlatform {
  final opened = <String>[];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    opened.add(url);
    return true;
  }
}

/// The app's real font: the test font is much wider, so it can't tell
/// whether the page fits.
Future<void> _loadFont() async {
  final font = FontLoader('Montserrat');
  for (final weight in ['Regular', 'SemiBold', 'Bold', 'ExtraBold']) {
    font.addFont(rootBundle.load('assets/fonts/Montserrat-$weight.ttf'));
  }
  await font.load();
}

void main() {
  Future<void> pumpForSale(WidgetTester tester, FakePurchases store) =>
      pumpPage(
        tester,
        const ProPage(),
        size: _tall,
        hasPro: false,
        purchases: store,
      );

  testAppWidgets('shows what Pro adds and the store prices', (tester) async {
    await pumpForSale(tester, FakePurchases());
    expect(find.text('Unlimited classes'), findsOneWidget);
    expect(find.text('Fill my E-Class Record'), findsOneWidget);
    expect(find.text('₱499.00'), findsOneWidget);
    expect(find.text('₱79.00'), findsOneWidget);
    expect(find.text('a year'), findsOneWidget);
    expect(find.text('Save 47%'), findsOneWidget);
    expect(find.text('Restore purchase'), findsOneWidget);
  });

  for (final (name, size) in const [
    ('a small Android phone', Size(360, 616)),
    ('an iPhone SE', Size(375, 647)),
    ('a narrow phone just tall enough for details', Size(360, 742)),
    ('a tall phone', Size(390, 763)),
    ('a tablet', Size(768, 980)),
    ('a tablet on its side', Size(1024, 724)),
  ]) {
    testAppWidgets('the whole offer fits without scrolling on $name', (
      tester,
    ) async {
      await _loadFont();
      await pumpPage(
        tester,
        const ProPage(),
        size: size,
        hasPro: false,
        purchases: FakePurchases(),
      );
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      expect(position.maxScrollExtent, 0);
      expect(find.text('Unlimited classes').hitTestable(), findsOneWidget);
      expect(find.text('₱499.00').hitTestable(), findsOneWidget);
      expect(find.text('Start 14 days free').hitTestable(), findsOneWidget);
      expect(find.text('Terms').hitTestable(), findsOneWidget);
    });
  }

  testAppWidgets('very large text still reaches the buy button', (
    tester,
  ) async {
    final store = FakePurchases();
    await pumpPage(
      tester,
      const ProPage(),
      size: const Size(360, 616),
      textScale: 1.6,
      hasPro: false,
      purchases: store,
    );
    await tester.ensureVisible(find.text('Start 14 days free'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start 14 days free'));
    await tester.pump();
    await tester.pump();
    expect(store.bought, [r'$rc_annual']);
  });

  testAppWidgets('yearly is picked at first and says what it will cost', (
    tester,
  ) async {
    final store = FakePurchases();
    await pumpForSale(tester, store);
    expect(
      find.textContaining('Free for 14 days, then ₱499.00 a year'),
      findsOneWidget,
    );
    await tester.tap(find.text('Start 14 days free'));
    await tester.pump();
    await tester.pump();
    expect(store.bought, [r'$rc_annual']);
    expect(find.textContaining('Setting up Pro'), findsOneWidget);
    expect(find.text('₱79.00'), findsNothing);
  });

  testAppWidgets('picking monthly changes the button and what is bought', (
    tester,
  ) async {
    final store = FakePurchases();
    await pumpForSale(tester, store);
    await tester.tap(find.text('₱79.00'));
    await tester.pump();
    expect(
      find.textContaining('₱79.00 a month. Renews until you cancel'),
      findsOneWidget,
    );
    expect(find.textContaining('Free for'), findsNothing);
    await tester.tap(find.text('Get Pro monthly'));
    await tester.pump();
    await tester.pump();
    expect(store.bought, [r'$rc_monthly']);
  });

  testAppWidgets('without a free trial, none is promised', (tester) async {
    await pumpForSale(
      tester,
      FakePurchases(
        available: const [
          ProOffer(
            id: 'y',
            period: ProPeriod.yearly,
            price: '₱499.00',
            amount: 499,
          ),
        ],
      ),
    );
    expect(find.text('Get Pro yearly'), findsOneWidget);
    expect(find.textContaining('Free for'), findsNothing);
    expect(find.textContaining('Save'), findsNothing);
  });

  testAppWidgets('a cancelled purchase goes back to the same plan quietly', (
    tester,
  ) async {
    await pumpForSale(
      tester,
      FakePurchases(outcome: PurchaseOutcome.cancelled),
    );
    await tester.tap(find.text('₱79.00'));
    await tester.pump();
    await tester.tap(find.text('Get Pro monthly'));
    await tester.pumpAndSettle();
    expect(find.text('Get Pro monthly'), findsOneWidget);
    expect(find.textContaining('could not finish'), findsNothing);
  });

  testAppWidgets('a failed purchase says so and can be tried again', (
    tester,
  ) async {
    await pumpForSale(tester, FakePurchases(outcome: PurchaseOutcome.failed));
    await tester.tap(find.text('Start 14 days free'));
    await tester.pumpAndSettle();
    expect(find.textContaining('could not finish'), findsOneWidget);
    expect(find.text('Start 14 days free'), findsOneWidget);
  });

  testAppWidgets('a payment still being confirmed is not asked for again', (
    tester,
  ) async {
    await pumpForSale(tester, FakePurchases(outcome: PurchaseOutcome.pending));
    await tester.tap(find.text('Start 14 days free'));
    await tester.pumpAndSettle();
    expect(find.textContaining('no need to pay again'), findsOneWidget);
  });

  testAppWidgets('the terms and privacy policy open from here', (tester) async {
    final before = UrlLauncherPlatform.instance;
    final browser = _Browser();
    UrlLauncherPlatform.instance = browser;
    addTearDown(() => UrlLauncherPlatform.instance = before);
    await pumpForSale(tester, FakePurchases());
    for (final link in ['Terms', 'Privacy']) {
      await tester.ensureVisible(find.text(link));
      await tester.pumpAndSettle();
      await tester.tap(find.text(link));
      await tester.pumpAndSettle();
    }
    expect(browser.opened, [
      endsWith('/legal/terms.html'),
      endsWith('/legal/privacy.html'),
    ]);
  });

  testAppWidgets('a lifetime buyer sees no end date and can manage it', (
    tester,
  ) async {
    final store = FakePurchases();
    await pumpPage(
      tester,
      const ProPage(),
      size: _tall,
      pro: ProGrant(until: DateTime.utc(2100), source: ProSource.store),
      purchases: store,
    );
    expect(find.text('You have eGrado Pro for life.'), findsOneWidget);
    await tester.tap(find.text('Manage my purchase'));
    await tester.pumpAndSettle();
    expect(store.customerCenters, 1);
    expect(store.manageUrls, 0);
  });

  testAppWidgets('without Customer Center, it points to the store', (
    tester,
  ) async {
    final store = FakePurchases(hasCustomerCenter: false);
    await pumpPage(
      tester,
      const ProPage(),
      size: _tall,
      pro: ProGrant(
        until: DateTime.now().add(const Duration(days: 30)),
        source: ProSource.store,
      ),
      purchases: store,
    );
    await tester.tap(find.text('Manage my purchase'));
    await tester.pumpAndSettle();
    expect(store.manageUrls, 1);
    expect(find.textContaining('Google Play subscriptions'), findsOneWidget);
  });

  testAppWidgets('restoring with nothing to restore says so', (tester) async {
    final store = FakePurchases(outcome: PurchaseOutcome.nothingFound);
    await pumpPage(
      tester,
      const ProPage(),
      size: _tall,
      hasPro: false,
      purchases: store,
    );
    await tester.ensureVisible(find.text('Restore purchase'));
    await tester.tap(find.text('Restore purchase'));
    await tester.pumpAndSettle();
    expect(store.restores, 1);
    expect(find.textContaining('No eGrado Pro was found'), findsOneWidget);
  });

  testAppWidgets('an unreachable store offers to try again', (tester) async {
    final store = FakePurchases()..available = const [];
    await pumpPage(
      tester,
      const ProPage(),
      size: _tall,
      hasPro: false,
      purchases: store,
    );
    expect(find.textContaining("can't be reached"), findsOneWidget);
    store.available = FakePurchases().available;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('₱499.00'), findsOneWidget);
  });

  testAppWidgets('in the browser, Pro is bought on the phone', (tester) async {
    await pumpPage(
      tester,
      const ProPage(),
      size: _tall,
      hasPro: false,
      onWeb: true,
    );
    expect(
      find.textContaining('in the eGrado app on your phone'),
      findsOneWidget,
    );
    expect(find.textContaining('Yearly'), findsNothing);
  });

  testAppWidgets('a Pro teacher sees until when, not prices', (tester) async {
    await pumpPage(
      tester,
      const ProPage(),
      size: _tall,
      purchases: FakePurchases(),
    );
    expect(find.textContaining('You have eGrado Pro until'), findsOneWidget);
    expect(find.textContaining('Yearly'), findsNothing);
  });

  testAppWidgets('Pro-only notes open the Pro screen', (tester) async {
    await pumpPage(
      tester,
      const ClassesPage(),
      seed: (db) async {
        final classes = DriftClassRepository(db);
        for (var i = 1; i <= 3; i++) {
          await classes.createClass(
            ClassIdentity(subject: 'Math', section: 'Block $i'),
          );
        }
      },
      hasPro: false,
      purchases: FakePurchases(),
      size: _tall,
    );
    await tester.tap(find.text('Add a class'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('See eGrado Pro'));
    await tester.pumpAndSettle();
    expect(find.text('Everything in Free, plus:'), findsOneWidget);
    expect(find.text('₱499.00'), findsOneWidget);
  });
}
