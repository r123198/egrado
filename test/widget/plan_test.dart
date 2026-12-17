import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/ui/class_detail/class_view.dart';
import 'package:egrado/ui/grades/grades_view.dart';
import 'package:egrado/ui/home/home_view.dart';
import 'package:egrado/ui/share/share_results_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_links.dart';
import '../support/fixtures.dart';
import '../support/seed.dart';

Future<void> _threeClasses(AppDatabase db) => _classes(db, 3);

Future<void> _classes(AppDatabase db, int count) async {
  final classes = DriftClassRepository(db);
  for (var i = 1; i <= count; i++) {
    await classes.createClass(
      ClassIdentity(subject: 'Math', section: 'Block $i'),
    );
  }
}

void main() {
  testAppWidgets('a free teacher sees the limit and why', (tester) async {
    await pumpPage(
      tester,
      const ClassesPage(),
      seed: _threeClasses,
      hasPro: false,
    );
    expect(find.text('Free plan · 3 of 3 classes'), findsOneWidget);

    await tester.tap(find.text('Add a class'));
    await tester.pumpAndSettle();
    expect(find.text('The free plan has 3 classes'), findsOneWidget);
    expect(find.text('New class'), findsNothing);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text('The free plan has 3 classes'), findsNothing);
  });

  testAppWidgets('a Pro teacher sees no limit', (tester) async {
    await pumpPage(tester, const ClassesPage(), seed: _threeClasses);
    expect(find.textContaining('Free plan'), findsNothing);
    await tester.tap(find.text('Add a class'));
    await tester.pumpAndSettle();
    expect(find.text('New class'), findsOneWidget);
  });

  testAppWidgets('a free teacher cannot make a results link', (tester) async {
    await pumpPage(
      tester,
      const ShareResultsPage('c1'),
      seed: (db) => seedSchool(
        db,
        results: [
          testResult(1, const [0, 1, 2, 3, 0]),
        ],
      ),
      links: FakeResultsLinks(),
      linkSharer: FakeLinkShare(),
      hasPro: false,
    );
    expect(find.text('Create link'), findsNothing);
    expect(
      find.textContaining('Results links are part of eGrado Pro'),
      findsOneWidget,
    );
  });

  testAppWidgets('after Pro ends, the teacher chooses classes to edit', (
    tester,
  ) async {
    await pumpPage(
      tester,
      const ClassesPage(),
      seed: (db) => _classes(db, 4),
      hasPro: false,
    );
    expect(find.text('View-only'), findsNWidgets(4));
    await tester.tap(find.text('Choose classes to edit'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 3 chosen'), findsOneWidget);
    for (var i = 1; i <= 3; i++) {
      await tester.tap(find.text('Math · Block $i'));
      await tester.pumpAndSettle();
    }
    expect(find.text('3 of 3 chosen'), findsOneWidget);
    // A fourth can't be ticked.
    final fourth = tester.widget<CheckboxListTile>(
      find.widgetWithText(CheckboxListTile, 'Math · Block 4'),
    );
    expect(fourth.onChanged, isNull);
    await tester.tap(find.text('Save · 3 of 3'));
    await tester.pumpAndSettle();
    expect(find.text('View-only'), findsOneWidget);
    expect(find.text('Free plan · 3 classes can be edited'), findsOneWidget);
  });

  testAppWidgets('a view-only class can be looked at, not changed', (
    tester,
  ) async {
    await pumpPage(
      tester,
      const ClassPage('c1'),
      seed: (db) async {
        await seedSchool(db);
        await _classes(db, 3);
      },
      hasPro: false,
    );
    expect(find.textContaining('View-only.'), findsOneWidget);
    expect(find.text('New test'), findsNothing);
    expect(find.text('Choose classes to edit'), findsOneWidget);

    await tester.tap(find.text('Grades'));
    await tester.pumpAndSettle();
    // Its grading rules can't be changed: it says why instead.
    await tester.tap(find.text('Set grading rules'));
    await tester.pumpAndSettle();
    expect(find.text('This class is view-only'), findsOneWidget);
  });

  testAppWidgets('in the browser, a free teacher can only look', (
    tester,
  ) async {
    await pumpPage(
      tester,
      const ClassesPage(),
      seed: (db) => _classes(db, 1),
      hasPro: false,
      onWeb: true,
    );
    expect(find.textContaining('View-only in the browser'), findsOneWidget);
    await tester.tap(find.text('Add a class'));
    await tester.pumpAndSettle();
    expect(
      find.text('Adding classes in the browser is part of Pro'),
      findsOneWidget,
    );
  });

  testAppWidgets('filling the E-Class Record is part of Pro', (tester) async {
    await pumpPage(
      tester,
      const GradesPage('c1'),
      seed: (db) => seedSchool(db),
      hasPro: false,
    );
    final row = find.text('Fill my E-Class Record');
    expect(row, findsOneWidget);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(
      find.text('Filling your E-Class Record is part of eGrado Pro'),
      findsOneWidget,
    );
  });
}
