import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/services/purchase_service.dart';
import 'package:egrado/ui/home/home_view.dart';
import 'package:egrado/ui/pro/pro_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_purchases.dart';

const _tall = Size(400, 1400);

void main() {
  testAppWidgets('shows what Pro adds and the store prices', (tester) async {
    final store = FakePurchases();
    await pumpPage(
      tester,
      const ProPage(),
      size: _tall,
      hasPro: false,
      purchases: store,
    );
    expect(find.text('Unlimited classes'), findsOneWidget);
    expect(find.text('Fill my E-Class Record'), findsOneWidget);
    expect(find.text('Yearly · ₱499.00 a year'), findsOneWidget);
    expect(find.text('Monthly · ₱79.00 a month'), findsOneWidget);
  });

  testAppWidgets('after paying, it waits for Pro to reach the account', (
    tester,
  ) async {
    final store = FakePurchases();
    await pumpPage(
      tester,
      const ProPage(),
      size: _tall,
      hasPro: false,
      purchases: store,
    );
    await tester.tap(find.text('Yearly · ₱499.00 a year'));
    await tester.pump();
    await tester.pump();
    expect(store.bought, [r'$rc_annual']);
    expect(find.textContaining('Setting up Pro'), findsOneWidget);
    expect(find.text('Monthly · ₱79.00 a month'), findsNothing);
  });

  testAppWidgets('a cancelled purchase goes back to the prices quietly', (
    tester,
  ) async {
    final store = FakePurchases(outcome: PurchaseOutcome.cancelled);
    await pumpPage(
      tester,
      const ProPage(),
      size: _tall,
      hasPro: false,
      purchases: store,
    );
    await tester.tap(find.text('Monthly · ₱79.00 a month'));
    await tester.pumpAndSettle();
    expect(find.text('Monthly · ₱79.00 a month'), findsOneWidget);
    expect(find.textContaining('could not finish'), findsNothing);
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
    await tester.ensureVisible(find.text('Restore a purchase'));
    await tester.tap(find.text('Restore a purchase'));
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
    expect(find.text('Yearly · ₱499.00 a year'), findsOneWidget);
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
    expect(find.text('What Pro adds'), findsOneWidget);
    expect(find.text('Yearly · ₱499.00 a year'), findsOneWidget);
  });
}
