import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egrado/data/links/firestore_results_links.dart';
import 'package:egrado/domain/results_link.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/domain/student_contacts.dart';
import 'package:egrado/services/link_share_service.dart';
import 'package:flutter_test/flutter_test.dart';

final _link = ResultsLink(
  id: 'A' * 24,
  classId: 'c1',
  className: 'Class',
  scope: const TermScope(2),
  title: 'Midterm',
  updatedAt: DateTime(2026, 12, 11),
  expiresAt: DateTime(2027, 3, 11),
);

void main() {
  test('every scope can be saved and read back', () {
    for (final scope in const [
      SemesterScope(),
      TermScope(3),
      TestScope('a:b'),
    ]) {
      expect(LinkScope.parse(scope.key), scope);
    }
    for (final bad in ['', 'term:0', 'term:x', 'other', null, 5]) {
      expect(LinkScope.parse(bad), isNull);
    }
  });

  test('link ids are long, plain and different every time', () {
    final ids = {for (var i = 0; i < 200; i++) newLinkId()};
    expect(ids, hasLength(200));
    expect(ids.every(RegExp(r'^[A-Za-z0-9]{24}$').hasMatch), isTrue);
  });

  test('a link stops after its last day', () {
    expect(_link.isExpired(DateTime(2027, 3, 10)), isFalse);
    expect(_link.isExpired(DateTime(2027, 3, 11)), isTrue);
  });

  // The results page works out the same value: test/web/lib.test.mjs.
  test('the results key ignores how the ID and code are typed', () {
    String key(String id, String code) =>
        resultsKey(linkId: 'A' * 24, studentId: id, accessCode: code);
    expect(
      key('20-1234', 'K7P4QM'),
      'a70e01c713c0651db1543b29ec97af990992265f1e0ab43ff3e57d8caa50c53a',
    );
    expect(key(' 20 1234', 'k7p-4qm'), key('20-1234', 'K7P4QM'));
    expect(key('20-1235', 'K7P4QM'), isNot(key('20-1234', 'K7P4QM')));
    expect(key('20-1234', 'K7P4QN'), isNot(key('20-1234', 'K7P4QM')));
  });

  test('a student without an ID signs in with their class number', () {
    expect(signInId(const Student(number: 7, name: 'A')), '7');
    expect(signInId(const Student(number: 7, name: 'A', studentId: ' ')), '7');
    expect(
      signInId(const Student(number: 7, name: 'A', studentId: '20-1')),
      '20-1',
    );
  });

  test('a link survives being stored', () {
    final doc = {
      ...linkDocument('ana', _link),
      LinkFields.updatedAt: Timestamp.fromDate(_link.updatedAt),
    };
    final read = linkFrom(_link.id, doc);
    expect(read?.scope, _link.scope);
    expect(read?.title, 'Midterm');
    expect(read?.expiresAt, _link.expiresAt);
    expect(read?.showsAnswers, isFalse);
    expect(linkFrom('x', const {}), isNull);
    expect(linkFrom('x', {...doc, LinkFields.scope: 'new-kind'}), isNull);
  });

  test('IDs and emails are checked before saving', () {
    expect(
      contactsProblem([
        (studentId: '20-1', email: 'a@b.com'),
        (studentId: '', email: ''),
        (studentId: '', email: ' '),
      ]),
      isNull,
    );
    expect(
      contactsProblem([
        (studentId: '20-1', email: ''),
        (studentId: '201', email: ''),
      ]),
      contains('201'),
    );
    expect(
      contactsProblem([(studentId: '', email: 'a@b')]),
      contains('not a complete email'),
    );
  });

  test('a pasted column keeps blanks in the middle only', () {
    expect(pastedColumn('1\r\n\n 3 \n\n'), ['1', '', '3']);
    expect(pastedColumn('  '), isEmpty);
  });

  test('the email keeps spaces, lines and hides students', () {
    final uri = mailtoUri(
      bcc: ['a@b.com', 'c&d@e.com'],
      subject: 'Quiz & more',
      body: 'One\n\nTwo',
    ).toString();
    expect(
      uri,
      'mailto:?bcc=a%40b.com,c%26d%40e.com'
      '&subject=Quiz%20%26%20more&body=One%0A%0ATwo',
    );
  });
}
