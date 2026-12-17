import 'package:drift/drift.dart' show Value;

import 'dart:convert';
import 'dart:io';

import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/graded_task_repository.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/domain/results_link.dart';
import 'package:egrado/grading/grading_policy.dart';
import 'package:egrado/ui/exam/exam_view.dart';
import 'package:egrado/ui/class_detail/class_view.dart';
import 'package:egrado/ui/share/share_results_view.dart';
import 'package:egrado/ui/students/student_contacts_view.dart';
import 'package:egrado/ui/students/students_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../support/app_harness.dart';
import '../support/fake_links.dart';
import '../support/fixtures.dart';
import '../support/seed.dart';

Future<void> _seed(AppDatabase db) => seedSchool(
  db,
  results: [
    testResult(1, const [0, 1, 2, 3, 0]),
    testResult(2, const [0, 2, 2, 3, 0]),
  ],
);

Future<void> _tap(WidgetTester tester, String label) async {
  final target = find.text(label).last;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  late FakeResultsLinks links;
  late FakeLinkShare share;

  setUp(() {
    links = FakeResultsLinks();
    share = FakeLinkShare();
  });

  Future<AppDatabase> open(
    WidgetTester tester, {
    Widget page = const ShareResultsPage('c1'),
    Size size = const Size(400, 860),
    double textScale = 1,
    Future<void> Function(AppDatabase)? seed,
  }) => pumpPage(
    tester,
    page,
    seed: seed ?? _seed,
    links: links,
    linkSharer: share,
    size: size,
    textScale: textScale,
  );

  testAppWidgets('from a class to a copied link', (tester) async {
    await open(tester, page: const ClassPage('c1'));
    await _tap(tester, 'Share results');
    expect(find.text('Science Quiz – one test'), findsOneWidget);
    await _tap(tester, 'Create link');
    await _tap(tester, 'Copy link');

    final link = links.links.values.single;
    expect(share.copied, 'https://egrado-dddb4.web.app/r/${link.id}');
    expect(link.title, 'Science Quiz');
    // One result per student, found only with their own ID and code.
    final reports = links.reports[link.id] ?? const {};
    expect(reports, hasLength(3));
    final own =
        reports[resultsKey(
          linkId: link.id,
          studentId: '1',
          accessCode: 'K7P4QM',
        )];
    expect((jsonDecode(own ?? '{}') as Map)['name'], 'Dela Cruz, Juan');
    // The same scope keeps its link.
    expect(find.text('Open this link'), findsOneWidget);
    expect(find.text('Create link'), findsNothing);
  });

  testAppWidgets('updating keeps the address and picks up a new ID', (
    tester,
  ) async {
    final db = await open(tester);
    await _tap(tester, 'Create link');
    final before = links.links.values.single;
    await tester.runAsync(
      () => DriftClassRepository(db).setContacts('c1', {
        1: (studentId: '20-1234', email: 'juan@example.com'),
      }),
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'Update scores');
    expect(links.links.keys.single, before.id);
    expect(
      links.reports[before.id]?.keys,
      contains(
        resultsKey(
          linkId: before.id,
          studentId: '201234',
          accessCode: 'K7P4QM',
        ),
      ),
    );
    await _tap(tester, 'Open this link');
    await _tap(tester, 'Email 1 student');
    expect(share.bcc, ['juan@example.com']);
  });

  testAppWidgets('correct answers stay hidden until switched on', (
    tester,
  ) async {
    await open(tester);
    await _tap(tester, 'Create link');
    expect(links.links.values.single.showsAnswers, isFalse);
    expect(links.reports.values.single.values.join(), isNot(contains('"key"')));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(links.links.values.single.showsAnswers, isTrue);
    expect(links.reports.values.single.values.join(), contains('"key"'));
  });

  testAppWidgets('a whole-semester link holds each test, and can show '
      'the answers too', (tester) async {
    await open(
      tester,
      seed: (db) async {
        await _seed(db);
        await DriftClassRepository(db).setGrading(
          'c1',
          policyId: do015Sy2026.id,
          subjectGroupId: do015Sy2026.subjects.first.id,
        );
        await (db.update(db.exams)..where((e) => e.id.equals('e1'))).write(
          const ExamsCompanion(
            gradingPeriod: Value(1),
            gradeCategory: Value(DepEdCategory.writtenWork),
          ),
        );
      },
    );
    await tester.tap(find.byType(DropdownButtonFormField<LinkScope>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Whole semester – all grades').last);
    await tester.pumpAndSettle();
    await _tap(tester, 'Create link');
    final report = links.reports.values.single.values.join();
    expect(report, contains('"questions"'));
    expect(report, isNot(contains('"key"')));

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(links.reports.values.single.values.join(), contains('"key"'));
  });

  testAppWidgets('stopping a link asks first, then removes it', (tester) async {
    await open(tester);
    await _tap(tester, 'Create link');
    await _tap(tester, 'Stop link');
    expect(find.text('Stop this link?'), findsOneWidget);
    await _tap(tester, 'Stop link');
    expect(links.links, isEmpty);
    expect(find.text('Create link'), findsOneWidget);
  });

  testAppWidgets('no connection is said plainly', (tester) async {
    links.offline = true;
    await open(tester);
    await _tap(tester, 'Create link');
    expect(find.textContaining('Check your internet'), findsOneWidget);
    expect(links.links, isEmpty);
  });

  testAppWidgets('emailing without emails leads to adding them', (
    tester,
  ) async {
    await open(tester);
    await _tap(tester, 'Create link');
    await _tap(tester, 'Email students');
    expect(find.byType(StudentContactsPage), findsOneWidget);
  });

  testAppWidgets('no email app is said plainly', (tester) async {
    share.hasEmailApp = false;
    await open(
      tester,
      seed: (db) async {
        await _seed(db);
        await DriftClassRepository(db)
            .setContacts('c1', {2: (studentId: null, email: 'm@example.com')});
      },
    );
    await _tap(tester, 'Create link');
    await _tap(tester, 'Email 1 student');
    expect(find.textContaining('No email app'), findsOneWidget);
  });

  testAppWidgets('nothing scored yet offers nothing', (tester) async {
    await open(tester, seed: seedSchool);
    expect(find.text('No scores yet'), findsOneWidget);
    expect(find.text('Create link'), findsNothing);
  });

  testAppWidgets('deleting a class stops its links', (tester) async {
    await open(tester, page: const ClassPage('c1'));
    await _tap(tester, 'Share results');
    await _tap(tester, 'Create link');
    await _tap(tester, 'Copy link');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await _tap(tester, 'Delete class');
    expect(find.textContaining('links stop working'), findsOneWidget);
    await _tap(tester, 'Delete class');
    expect(links.links, isEmpty);
  });

  testAppWidgets('IDs are pasted, checked and saved', (tester) async {
    final db = await open(tester, page: const StudentContactsPage('c1'));
    Future<void> paste(String text) async {
      await _tap(tester, 'Paste a list of IDs');
      await tester.enterText(find.byType(TextField).last, text);
      await _tap(tester, 'Fill in');
    }

    await paste('20-1\n20-2');
    expect(find.textContaining('2 lines for 3 students'), findsOneWidget);
    await paste('20-1\n20-1\n20-3');
    await _tap(tester, 'Save');
    expect(find.textContaining('Two students have the ID'), findsOneWidget);
    await paste('20-1\n\n20-3');
    await _tap(tester, 'Save');
    final saved = await tester.runAsync(
      () => DriftClassRepository(db).watchClass('c1').first,
    );
    expect(saved?.students.map((s) => s.studentId), ['20-1', null, '20-3']);
  });

  testAppWidgets('everything fits a small phone at large text', (tester) async {
    const small = Size(360, 740);
    await open(tester, size: small, textScale: 1.6);
    await tester.scrollUntilVisible(find.text('Create link'), 200);
    await _tap(tester, 'Create link');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await open(
      tester,
      page: const StudentContactsPage('c1'),
      size: small,
      textScale: 1.6,
    );
    expect(tester.takeException(), isNull);
  });

  testAppWidgets('a new ID works on a shared link at once', (tester) async {
    await open(tester);
    await _tap(tester, 'Create link');
    await _tap(tester, 'Copy link');
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    final link = links.links.values.single;
    String? report(String id) =>
        links.reports[link.id]?[resultsKey(
          linkId: link.id,
          studentId: id,
          accessCode: 'K7P4QM',
        )];
    final before = report('1');
    expect(before, isNotNull);

    await _tap(tester, 'Student IDs and emails');
    await tester.enterText(find.byType(TextField).first, '20-1234');
    await _tap(tester, 'Save');
    expect(report('20-1234'), before);
    expect(report('1'), isNull);
    expect(links.reports[link.id], hasLength(3));

    // Offline: the ID is saved, and the teacher is told what to do.
    links.offline = true;
    await _tap(tester, 'Student IDs and emails');
    await tester.enterText(find.byType(TextField).first, '20-9999');
    await _tap(tester, 'Save');
    expect(find.textContaining('tap Update scores'), findsOneWidget);
  });

  testAppWidgets('a new code replaces the old one, a removed student is gone', (
    tester,
  ) async {
    final link = ResultsLink(
      id: 'A' * 24,
      classId: 'c1',
      className: 'Class',
      scope: const SemesterScope(),
      title: 'All',
      updatedAt: DateTime(2026),
      expiresAt: DateTime(2099),
    );
    String key(int n, String code) =>
        resultsKey(linkId: link.id, studentId: '$n', accessCode: code);
    await links.publish(link, {
      key(1, 'K7P4QM'): 'one',
      key(2, 'B3XH9R'): 'two',
    });
    final db = await open(tester, page: const StudentsPage('c1'));
    await _tap(tester, 'Dela Cruz, Juan');
    await _tap(tester, 'Give a new code');
    await _tap(tester, 'Give new code');
    final saved = await tester.runAsync(
      () => DriftClassRepository(db).watchClass('c1').first,
    );
    final code = saved?.studentByNumber(1)?.accessCode ?? '';
    expect(links.reports[link.id]?[key(1, code)], 'one');
    expect(links.reports[link.id]?[key(1, 'K7P4QM')], isNull);

    await _tap(tester, 'Santos, María');
    await _tap(tester, 'Remove from class');
    await _tap(tester, 'Remove');
    expect(links.reports[link.id]?.values, ['one']);
  });

  testAppWidgets('a link is shown and sent as a QR code', (tester) async {
    await open(tester, size: const Size(360, 740), textScale: 1.6);
    await tester.scrollUntilVisible(find.text('Create link'), 200);
    await _tap(tester, 'Create link');
    await _tap(tester, 'Show QR code');
    expect(find.byType(QrImageView), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('Send QR picture'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Send QR picture'));
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    expect(share.picture?.sublist(1, 4), 'PNG'.codeUnits);
    final out = Platform.environment['QR_OUT'];
    if (out != null) {
      File(out).writeAsBytesSync(share.picture ?? const []);
      File('$out.txt').writeAsStringSync(links.links.values.single.url);
    }
  });

  testAppWidgets("a test's own page shares that test", (tester) async {
    await open(tester, page: const ExamPage('e1'));
    await _tap(tester, 'Share results');
    expect(find.text('Science Quiz – one test'), findsOneWidget);
    await _tap(tester, 'Create link');
    expect(links.links.values.single.scope, const TestScope('e1'));
  });

  testAppWidgets('a test without checked papers has nothing to share', (
    tester,
  ) async {
    await open(tester, page: const ExamPage('e1'), seed: seedSchool);
    expect(find.text('Share results'), findsNothing);
  });

  testAppWidgets('a student shows their ID, and it can be changed', (
    tester,
  ) async {
    final db = await open(
      tester,
      page: const StudentsPage('c1'),
      seed: (db) async {
        await _seed(db);
        await DriftClassRepository(
          db,
        ).setContacts('c1', {2: (studentId: '20-2', email: 'm@example.com')});
      },
      size: const Size(360, 740),
      textScale: 1.6,
    );
    expect(find.textContaining('20-2'), findsOneWidget);
    await _tap(tester, 'Santos, María');
    expect(find.text('20-2'), findsOneWidget);
    expect(find.text('m@example.com'), findsOneWidget);
    await _tap(tester, 'Change student ID');
    await tester.enterText(find.byType(TextField), '20-5');
    await _tap(tester, 'Save');

    // A classmate can't get the same one.
    await _tap(tester, 'Dela Cruz, Juan');
    await _tap(tester, 'Add student ID');
    await tester.enterText(find.byType(TextField), '205');
    await _tap(tester, 'Save');
    expect(find.textContaining('Two students have the ID'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final saved = await tester.runAsync(
      () => DriftClassRepository(db).watchClass('c1').first,
    );
    expect(saved?.students.map((s) => s.studentId), [null, '20-5', null]);
    expect(saved?.studentByNumber(2)?.email, 'm@example.com');
  });

  testAppWidgets('a test that counts in a term says which', (tester) async {
    await open(
      tester,
      seed: (db) async {
        await _seed(db);
        final tasks = DriftGradedTaskRepository(db);
        for (final period in [1, 2]) {
          final id = await tasks.createTask(
            classId: 'c1',
            title: 'Oral',
            highestScore: 10,
            tag: GradeTag(period: period, categoryId: 'ww'),
          );
          await tasks.setMarks(id, {1: const ScoredMark(9)});
        }
      },
    );
    await tester.tap(find.text('Science Quiz – one test'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(RegExp(r'^Oral \(.+\) – one')),
      findsNWidgets(2),
    );
  });
}
