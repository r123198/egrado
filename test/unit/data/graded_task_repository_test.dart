import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/graded_task_repository.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/domain/rubric.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';
import '../../support/seed.dart';

void main() {
  late AppDatabase db;
  late DriftGradedTaskRepository repo;
  const tag = GradeTag(period: 1, categoryId: 'quizzes');

  setUp(() async {
    db = memoryDatabase();
    await seedSchool(db);
    repo = DriftGradedTaskRepository(db);
  });
  tearDown(() => db.close());

  Future<String> add([String title = 'Oral recitation']) =>
      repo.createTask(classId: 'c1', title: title, highestScore: 20, tag: tag);

  test('creates, lists, renames and deletes a task', () async {
    final id = await add('  Oral recitation ');
    var tasks = await repo.watchTasks('c1').first;
    expect(tasks.single.title, 'Oral recitation');
    expect(tasks.single.highestScore, 20);
    expect(tasks.single.tag, tag);

    await repo.updateTask(
      tasks.single.copyWith(title: 'Oral 1', highestScore: 25),
    );
    tasks = await repo.watchTasks('c1').first;
    expect(tasks.single.title, 'Oral 1');
    expect(tasks.single.highestScore, 25);

    await repo.setMarks(id, {1: const ScoredMark(10)});
    await repo.deleteTask(id);
    expect(await repo.watchTasks('c1').first, isEmpty);
    expect(await repo.watchScores('c1').first, isEmpty);
  });

  test('saves scores, excused marks and clears them', () async {
    final id = await add();
    await repo.setMarks(id, {
      1: const ScoredMark(18.5),
      2: const ExcusedMark(),
      3: const ScoredMark(4),
    });
    var marks = {
      for (final s in await repo.watchScores('c1').first)
        s.studentNumber: s.mark,
    };
    expect(marks, {
      1: const ScoredMark(18.5),
      2: const ExcusedMark(),
      3: const ScoredMark(4),
    });

    await repo.setMarks(id, {1: const ScoredMark(20), 3: null});
    marks = {
      for (final s in await repo.watchScores('c1').first)
        s.studentNumber: s.mark,
    };
    expect(marks, {1: const ScoredMark(20), 2: const ExcusedMark()});
  });

  test('refuses a highest score of 0 or less', () async {
    expect(
      () => repo.createTask(
        classId: 'c1',
        title: 'Bad',
        highestScore: 0,
        tag: tag,
      ),
      throwsArgumentError,
    );
  });

  test('deleting the class deletes its tasks and marks', () async {
    final id = await add();
    await repo.setMarks(id, {1: const ScoredMark(5)});
    await db.delete(db.schoolClasses).go();
    expect(await db.select(db.gradedTasks).get(), isEmpty);
    expect(await db.select(db.taskScores).get(), isEmpty);
  });

  group('rubrics', () {
    Future<String> addRubric() => repo.createTask(
      classId: 'c1',
      title: 'Attitude',
      highestScore: 10,
      tag: tag,
      criteria: const ['Respect', 'Attends regularly'],
    );

    test('keeps the criteria, and edits them', () async {
      await addRubric();
      var task = (await repo.watchTasks('c1').first).single;
      expect(task.criteria, ['Respect', 'Attends regularly']);
      expect(() => task.criteria!.add('x'), throwsUnsupportedError);

      await repo.updateTask(task.copyWith(criteria: ['Respect', 'Honesty']));
      task = (await repo.watchTasks('c1').first).single;
      expect(task.criteria, ['Respect', 'Honesty']);
    });

    test('a task without criteria is not a rubric', () async {
      await add();
      expect((await repo.watchTasks('c1').first).single.criteria, isNull);
    });

    test('saves, changes and clears ratings', () async {
      final id = await addRubric();
      await repo.setRatings(id, {(1, 0): 10, (1, 1): 9.5, (2, 0): 8});
      await repo.setRatings(id, {(1, 1): 9, (2, 0): null});

      final ratings = await repo.watchRatings('c1').first;
      expect(ratingsByStudent(ratings, id), {
        1: {0: 10.0, 1: 9.0},
      });
    });

    test('refuses a rating above the highest score', () async {
      final id = await addRubric();
      expect(() => repo.setRatings(id, {(1, 0): 11}), throwsArgumentError);
    });

    test('deleting the rubric deletes its ratings', () async {
      final id = await addRubric();
      await repo.setRatings(id, {(1, 0): 10});
      await repo.deleteTask(id);
      expect(await repo.watchRatings('c1').first, isEmpty);
    });
  });
}
