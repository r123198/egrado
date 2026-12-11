import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:egrado/domain/access_code.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:meta/meta.dart';

/// Where the student results page lives.
const String kResultsSite = 'https://egrado-dddb4.web.app/r/';

/// How long a link works before it stops by itself.
const Duration kLinkLifetime = Duration(days: 90);

/// What a results link shows.
@immutable
sealed class LinkScope {
  const LinkScope();

  /// How the scope is saved; [parse] reads it back.
  String get key;

  static LinkScope? parse(Object? key) {
    if (key is! String) return null;
    if (key == 'all') return const SemesterScope();
    if (key.startsWith('test:')) return TestScope(key.substring(5));
    if (key.startsWith('term:')) {
      final period = int.tryParse(key.substring(5));
      if (period != null && period >= 1) return TermScope(period);
    }
    return null;
  }

  @override
  bool operator ==(Object other) => other is LinkScope && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

/// One scanned test or hand-scored activity.
final class TestScope extends LinkScope {
  const TestScope(this.id);

  final String id;

  @override
  String get key => 'test:$id';
}

/// One grading period: its grade, scores and attendance.
final class TermScope extends LinkScope {
  const TermScope(this.period);

  final int period;

  @override
  String get key => 'term:$period';
}

/// Every grading period and the final grade.
final class SemesterScope extends LinkScope {
  const SemesterScope();

  @override
  String get key => 'all';
}

/// A link the teacher gives a class. Each student opens the same link and
/// sees only their own results.
@immutable
class ResultsLink {
  const ResultsLink({
    required this.id,
    required this.classId,
    required this.className,
    required this.scope,
    required this.title,
    required this.updatedAt,
    required this.expiresAt,
    this.showsAnswers = false,
  });

  /// Long and random, so a link can't be guessed.
  final String id;
  final String classId;
  final String className;
  final LinkScope scope;

  /// "Quiz 1", "Prelim", "Whole semester".
  final String title;

  /// When the scores were last sent.
  final DateTime updatedAt;
  final DateTime expiresAt;

  /// Whether a test's correct answers are shown next to wrong ones.
  final bool showsAnswers;

  String get url => '$kResultsSite$id';

  bool isExpired(DateTime now) => !expiresAt.isAfter(now);

  ResultsLink copyWith({
    String? className,
    String? title,
    DateTime? updatedAt,
    DateTime? expiresAt,
    bool? showsAnswers,
  }) => ResultsLink(
    id: id,
    classId: classId,
    className: className ?? this.className,
    scope: scope,
    title: title ?? this.title,
    updatedAt: updatedAt ?? this.updatedAt,
    expiresAt: expiresAt ?? this.expiresAt,
    showsAnswers: showsAnswers ?? this.showsAnswers,
  );
}

/// A new link id: 24 letters and digits from the secure random source.
String newLinkId([Random? random]) {
  const alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZabcdefghjkmnpqrstuvwxyz23456789';
  final source = random ?? Random.secure();
  return String.fromCharCodes([
    for (var i = 0; i < 24; i++)
      alphabet.codeUnitAt(source.nextInt(alphabet.length)),
  ]);
}

/// What [student] types to say who they are: their Student ID, or their
/// class number until the teacher saves one.
String signInId(Student student) => switch (student.studentId?.trim()) {
  final id? when id.isNotEmpty => id,
  _ => '${student.number}',
};

/// Capitals, without spaces or dashes, so "20-1234" and "201234" match.
/// The results page (`web/r/results.js`) does the same.
String normalizeStudentId(String id) =>
    id.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');

/// Where one student's results are stored under a link. It can only be
/// worked out by someone who knows both the Student ID and the code, and
/// the server never lists these, so one student can't find another's. The
/// results page (`web/r/results.js`) works out the same value.
String resultsKey({
  required String linkId,
  required String studentId,
  required String accessCode,
}) => sha256
    .convert(
      utf8.encode(
        '$linkId|${normalizeStudentId(studentId)}|'
        '${normalizeAccessCode(accessCode)}',
      ),
    )
    .toString();
