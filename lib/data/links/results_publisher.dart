import 'dart:async';
import 'dart:convert';

import 'package:egrado/data/links/results_link_repository.dart';
import 'package:egrado/data/repositories/attendance_repository.dart';
import 'package:egrado/data/repositories/class_record_repository.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/data/repositories/graded_task_repository.dart';
import 'package:egrado/domain/class_results.dart';
import 'package:egrado/domain/results_link.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/domain/student_report.dart';

/// Turns a class's saved scores into results students can open.
class ResultsPublisher {
  const ResultsPublisher({
    required this.links,
    required this.classes,
    required this.exams,
    required this.records,
    required this.tasks,
    required this.attendance,
  });

  final ResultsLinkRepository links;
  final ClassRepository classes;
  final ExamRepository exams;
  final ClassRecordRepository records;
  final GradedTaskRepository tasks;
  final AttendanceRepository attendance;

  /// Everything saved for the class right now; null once it is deleted.
  Future<ClassResults?> read(String classId) async {
    final schoolClass = await _current(classes.watchClass(classId));
    if (schoolClass == null) return null;
    final overviews = await _current(exams.watchOverviews(classId));
    return ClassResults(
      schoolClass: schoolClass,
      exams: [for (final o in overviews) o.exam],
      papers: await _current(records.watchClassResults(classId)),
      tasks: await _current(tasks.watchTasks(classId)),
      savedScores: await _current(tasks.watchScores(classId)),
      ratings: await _current(tasks.watchRatings(classId)),
      sessions: await _current(attendance.watchSessions(classId)),
      marks: await _current(attendance.watchMarks(classId)),
    );
  }

  /// Sends the class's current scores to its link for [scope], making the
  /// link first when there is none. [existing] keeps its address, so
  /// students never need a new one. Throws [ResultsLinkException].
  Future<ResultsLink> publish({
    required String classId,
    required LinkScope scope,
    required DateTime now,
    ResultsLink? existing,
    bool? showsAnswers,
  }) async {
    final results = await read(classId);
    if (results == null) throw const ResultsLinkException('class deleted');
    final shows = showsAnswers ?? existing?.showsAnswers ?? false;
    final reports = StudentReports(results, scope, showsAnswers: shows);
    final title = reports.title;
    if (title == null) throw const ResultsLinkException('nothing to share');
    final link = ResultsLink(
      id: existing?.id ?? newLinkId(),
      classId: classId,
      className: results.schoolClass.name,
      scope: scope,
      title: title,
      updatedAt: now,
      expiresAt: now.add(kLinkLifetime),
      showsAnswers: shows,
    );
    await links.publish(link, {
      for (final s in results.schoolClass.students)
        ?_keyFor(link, s): jsonEncode(reports.reportFor(s)),
    });
    return link;
  }

  /// Students as saved right now.
  Future<List<Student>> studentsOf(String classId) async =>
      (await _current(classes.watchClass(classId)))?.students ?? const [];

  /// Makes the class's links accept the IDs and codes students have now
  /// instead of those they had [before]. The scores shown don't change:
  /// the teacher decides when to send new ones. Throws
  /// [ResultsLinkException].
  Future<void> followStudents(String classId, List<Student> before) async {
    final now = {for (final s in await studentsOf(classId)) s.number: s};
    for (final link in await links.fetchLinks(classId)) {
      final moves = <String, String?>{};
      for (final old in before) {
        final oldKey = _keyFor(link, old);
        final student = now[old.number];
        final newKey = student == null ? null : _keyFor(link, student);
        if (oldKey != null && oldKey != newKey) moves[oldKey] = newKey;
      }
      if (moves.isNotEmpty) await links.moveReports(link.id, moves);
    }
  }

  static String? _keyFor(ResultsLink link, Student student) =>
      switch (student.accessCode) {
        final code? => resultsKey(
          linkId: link.id,
          studentId: signInId(student),
          accessCode: code,
        ),
        null => null,
      };

  /// What [stream] holds now. Unlike [Stream.first] this doesn't wait for
  /// the subscription to close, which a database stream is slow to do.
  static Future<T> _current<T>(Stream<T> stream) {
    final value = Completer<T>();
    late final StreamSubscription<T> subscription;
    subscription = stream.listen(
      (v) {
        if (value.isCompleted) return;
        value.complete(v);
        unawaited(subscription.cancel());
      },
      onError: (Object e, StackTrace s) {
        if (!value.isCompleted) value.completeError(e, s);
      },
    );
    return value.future;
  }
}
