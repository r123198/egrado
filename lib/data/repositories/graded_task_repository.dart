import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/id_generator.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/domain/rubric.dart';

/// Work the teacher scores by hand, and the marks typed in for it.
abstract interface class GradedTaskRepository {
  /// A class's hand-scored tasks, oldest first; updates live.
  Stream<List<GradedTask>> watchTasks(String classId);

  /// Every mark on every task in the class; updates live.
  Stream<List<TaskScore>> watchScores(String classId);

  /// Returns the new task's id. With [criteria] it is a rubric: students
  /// are rated on each criterion out of [highestScore].
  Future<String> createTask({
    required String classId,
    required String title,
    required double highestScore,
    required GradeTag tag,
    List<String>? criteria,
  });

  /// Saves title, highest score, what it counts toward and its criteria.
  Future<void> updateTask(GradedTask task);

  /// Also deletes its marks.
  Future<void> deleteTask(String taskId);

  /// Saves several marks in one step. A null mark clears the student's
  /// entry (they then count as 0, like a blank cell).
  Future<void> setMarks(String taskId, Map<int, TaskMark?> marks);

  /// Every rubric rating in the class; updates live.
  Stream<List<RubricRating>> watchRatings(String classId);

  /// Saves ratings keyed by (student number, criterion). A null rating
  /// clears it.
  Future<void> setRatings(String taskId, Map<(int, int), double?> ratings);
}

class DriftGradedTaskRepository implements GradedTaskRepository {
  DriftGradedTaskRepository(this._db, [IdGenerator? ids])
    : _ids = ids ?? IdGenerator();

  final AppDatabase _db;
  final IdGenerator _ids;

  @override
  Stream<List<GradedTask>> watchTasks(String classId) =>
      (_db.select(_db.gradedTasks)
            ..where((t) => t.classId.equals(classId))
            ..orderBy([
              (t) => OrderingTerm.asc(t.createdAt),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .watch()
          .map((rows) => [for (final r in rows) _toTask(r)]);

  @override
  Stream<List<TaskScore>> watchScores(String classId) {
    final query = _db.select(_db.taskScores).join([
      innerJoin(
        _db.gradedTasks,
        _db.gradedTasks.id.equalsExp(_db.taskScores.taskId),
      ),
    ])..where(_db.gradedTasks.classId.equals(classId));
    return query.watch().map(
      (rows) => [
        for (final row in rows) _toScore(row.readTable(_db.taskScores)),
      ],
    );
  }

  @override
  Future<String> createTask({
    required String classId,
    required String title,
    required double highestScore,
    required GradeTag tag,
    List<String>? criteria,
  }) async {
    _checkHighest(highestScore);
    final id = _ids.next();
    await _db
        .into(_db.gradedTasks)
        .insert(
          GradedTasksCompanion.insert(
            id: id,
            classId: classId,
            title: title.trim(),
            highestScore: highestScore,
            gradingPeriod: tag.period,
            gradeCategory: tag.categoryId,
            createdAt: DateTime.now(),
            criteria: Value(_encodeCriteria(criteria)),
          ),
        );
    return id;
  }

  @override
  Future<void> updateTask(GradedTask task) {
    _checkHighest(task.highestScore);
    return (_db.update(
      _db.gradedTasks,
    )..where((t) => t.id.equals(task.id))).write(
      GradedTasksCompanion(
        title: Value(task.title.trim()),
        highestScore: Value(task.highestScore),
        gradingPeriod: Value(task.tag.period),
        gradeCategory: Value(task.tag.categoryId),
        criteria: Value(_encodeCriteria(task.criteria)),
      ),
    );
  }

  @override
  Future<void> deleteTask(String taskId) =>
      (_db.delete(_db.gradedTasks)..where((t) => t.id.equals(taskId))).go();

  @override
  Future<void> setMarks(String taskId, Map<int, TaskMark?> marks) =>
      _db.batch((b) {
        for (final MapEntry(key: number, value: mark) in marks.entries) {
          switch (mark) {
            case null:
              b.deleteWhere(
                _db.taskScores,
                (s) => s.taskId.equals(taskId) & s.studentNumber.equals(number),
              );
            case ScoredMark(:final score):
              b.insert(
                _db.taskScores,
                TaskScoresCompanion.insert(
                  taskId: taskId,
                  studentNumber: number,
                  score: Value(score),
                ),
                mode: InsertMode.insertOrReplace,
              );
            case ExcusedMark():
              b.insert(
                _db.taskScores,
                TaskScoresCompanion.insert(
                  taskId: taskId,
                  studentNumber: number,
                  score: const Value(null),
                ),
                mode: InsertMode.insertOrReplace,
              );
          }
        }
      });

  @override
  Stream<List<RubricRating>> watchRatings(String classId) {
    final query = _db.select(_db.rubricRatings).join([
      innerJoin(
        _db.gradedTasks,
        _db.gradedTasks.id.equalsExp(_db.rubricRatings.taskId),
      ),
    ])..where(_db.gradedTasks.classId.equals(classId));
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          if (row.readTable(_db.rubricRatings) case final r)
            RubricRating(
              taskId: r.taskId,
              studentNumber: r.studentNumber,
              criterion: r.criterion,
              rating: r.rating,
            ),
      ],
    );
  }

  @override
  Future<void> setRatings(
    String taskId,
    Map<(int, int), double?> ratings,
  ) async {
    final task = await (_db.select(
      _db.gradedTasks,
    )..where((t) => t.id.equals(taskId))).getSingleOrNull();
    if (task == null) return;
    for (final rating in ratings.values.nonNulls) {
      if (!rating.isFinite || rating < 0 || rating > task.highestScore) {
        throw ArgumentError.value(
          rating,
          'rating',
          'must be 0 to ${task.highestScore}',
        );
      }
    }
    await _db.batch((b) {
      for (final MapEntry(key: (number, criterion), value: rating)
          in ratings.entries) {
        if (rating == null) {
          b.deleteWhere(
            _db.rubricRatings,
            (r) =>
                r.taskId.equals(taskId) &
                r.studentNumber.equals(number) &
                r.criterion.equals(criterion),
          );
        } else {
          b.insert(
            _db.rubricRatings,
            RubricRatingsCompanion.insert(
              taskId: taskId,
              studentNumber: number,
              criterion: criterion,
              rating: rating,
            ),
            mode: InsertMode.insertOrReplace,
          );
        }
      }
    });
  }

  static String? _encodeCriteria(List<String>? criteria) => criteria == null
      ? null
      : jsonEncode([for (final c in criteria) c.trim()]);

  static List<String>? _decodeCriteria(String? json) {
    if (json == null) return null;
    final decoded = jsonDecode(json);
    if (decoded is! List) return null;
    return List.unmodifiable([for (final c in decoded) '$c']);
  }

  static void _checkHighest(double value) {
    if (!value.isFinite || value <= 0) {
      throw ArgumentError.value(value, 'highestScore', 'must be above 0');
    }
  }

  static GradedTask _toTask(GradedTaskRow row) => GradedTask(
    id: row.id,
    classId: row.classId,
    title: row.title,
    highestScore: row.highestScore,
    tag: GradeTag(
      period: row.gradingPeriod < 1 ? 1 : row.gradingPeriod,
      categoryId: row.gradeCategory,
    ),
    createdAt: row.createdAt,
    criteria: _decodeCriteria(row.criteria),
  );

  static TaskScore _toScore(TaskScoreRow row) => TaskScore(
    taskId: row.taskId,
    studentNumber: row.studentNumber,
    mark: switch (row.score) {
      final s? => ScoredMark(s),
      null => const ExcusedMark(),
    },
  );
}
