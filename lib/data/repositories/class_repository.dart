import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/id_generator.dart';
import 'package:egrado/domain/access_code.dart';
import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/domain/overviews.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/grading/grading_scheme.dart';

/// Classes and their student lists.
abstract interface class ClassRepository {
  /// Every class with its counts, sorted by name; updates live.
  Stream<List<ClassOverview>> watchOverviews();

  /// One class with its students, or null once deleted; updates live.
  Stream<SchoolClass?> watchClass(String classId);

  /// Returns the new class's id. Its name is built from [identity]. A
  /// class created with [customScheme] is graded by it from the start;
  /// otherwise it can start with its [policyId] and
  /// [subjectGroupId] already chosen.
  Future<String> createClass(
    ClassIdentity identity, {
    GradingScheme? customScheme,
    String? policyId,
    String? subjectGroupId,
  });

  /// Changes the class's subject, section or block, and so its name.
  /// Grading is left as it is.
  Future<void> updateIdentity(String classId, ClassIdentity identity);

  /// Saves the class's DepEd grading policy and subject group, or the
  /// teacher's own [customScheme], which replaces them while set.
  Future<void> setGrading(
    String classId, {
    required String policyId,
    required String? subjectGroupId,
    GradingScheme? customScheme,
  });

  /// Remembers that the teacher has started [count] grading periods.
  Future<void> setOpenPeriods(String classId, int count);

  /// Also deletes the class's students, tests and scores.
  Future<void> deleteClass(String classId);

  /// Saves new students, each with a fresh access code that no one else in
  /// the class has. Any code already on [students] is ignored; their
  /// Student IDs and emails are kept.
  Future<void> addStudents(String classId, List<Student> students);
  Future<void> renameStudent(String classId, int number, String name);

  /// Gives the student a new access code, for when theirs was lost or
  /// someone else learned it. The old code stops working.
  Future<void> replaceAccessCode(String classId, int number);
  Future<void> removeStudent(String classId, int number);

  /// Saves several students' IDs and emails in one step, by student
  /// number. A null or blank value clears it.
  Future<void> setContacts(String classId, Map<int, StudentContact> contacts);
}

class DriftClassRepository implements ClassRepository {
  DriftClassRepository(this._db, [IdGenerator? ids, AccessCodeGenerator? codes])
    : _ids = ids ?? IdGenerator(),
      _codes = codes ?? AccessCodeGenerator();

  final AppDatabase _db;
  final IdGenerator _ids;
  final AccessCodeGenerator _codes;

  @override
  Stream<List<ClassOverview>> watchOverviews() {
    return _db
        .customSelect(
          'SELECT c.id, c.name, '
          '(SELECT COUNT(*) FROM students s WHERE s.class_id = c.id) '
          'AS student_count, '
          '(SELECT COUNT(*) FROM exams e WHERE e.class_id = c.id) '
          'AS test_count '
          'FROM school_classes c ORDER BY c.name COLLATE NOCASE',
          readsFrom: {_db.schoolClasses, _db.students, _db.exams},
        )
        .watch()
        .map(
          (rows) => [
            for (final row in rows)
              ClassOverview(
                id: row.read<String>('id'),
                name: row.read<String>('name'),
                studentCount: row.read<int>('student_count'),
                testCount: row.read<int>('test_count'),
              ),
          ],
        );
  }

  @override
  Stream<SchoolClass?> watchClass(String classId) {
    final classQuery = _db.select(_db.schoolClasses)
      ..where((c) => c.id.equals(classId));
    final studentQuery = _db.select(_db.students)
      ..where((s) => s.classId.equals(classId));
    // Re-read both whenever either table changes.
    return _db
        .customSelect('SELECT 1', readsFrom: {_db.schoolClasses, _db.students})
        .watch()
        .asyncMap((_) async {
          final row = await classQuery.getSingleOrNull();
          if (row == null) return null;
          final students = await studentQuery.get();
          return SchoolClass(
            id: row.id,
            name: row.name,
            identity: _readIdentity(row),
            gradingPolicyId: row.gradingPolicy,
            subjectGroupId: row.subjectGroup,
            customScheme: _readScheme(row.customScheme),
            openPeriods: row.openPeriods,
            students: [
              for (final s in students)
                Student(
                  number: s.number,
                  name: s.name,
                  // Empty only on a row saved before codes existed.
                  accessCode: s.accessCode.isEmpty ? null : s.accessCode,
                  studentId: s.studentId,
                  email: s.email,
                ),
            ],
          );
        });
  }

  @override
  Future<String> createClass(
    ClassIdentity identity, {
    GradingScheme? customScheme,
    String? policyId,
    String? subjectGroupId,
  }) async {
    final id = _ids.next();
    final parts = identity.trimmed();
    await _db
        .into(_db.schoolClasses)
        .insert(
          SchoolClassesCompanion.insert(
            id: id,
            name: parts.name,
            createdAt: DateTime.now(),
            subject: Value(parts.subject),
            section: Value(parts.section),
            gradeLevel: Value(parts.gradeLevel?.name),
            gradingPolicy: Value(policyId),
            subjectGroup: Value(subjectGroupId),
            customScheme: Value(_writeScheme(customScheme)),
          ),
        );
    return id;
  }

  @override
  Future<void> updateIdentity(String classId, ClassIdentity identity) {
    final parts = identity.trimmed();
    return (_db.update(
      _db.schoolClasses,
    )..where((c) => c.id.equals(classId))).write(
      SchoolClassesCompanion(
        name: Value(parts.name),
        subject: Value(parts.subject),
        section: Value(parts.section),
        gradeLevel: Value(parts.gradeLevel?.name),
      ),
    );
  }

  /// Null for a class saved before classes had parts. A grade level this
  /// version doesn't know reads as none, never as a wrong grade.
  static ClassIdentity? _readIdentity(ClassRow row) {
    final subject = row.subject;
    final section = row.section;
    if (subject == null || section == null) return null;
    return ClassIdentity(
      subject: subject,
      section: section,
      gradeLevel: GradeLevel.values.asNameMap()[row.gradeLevel],
    );
  }

  @override
  Future<void> setGrading(
    String classId, {
    required String policyId,
    required String? subjectGroupId,
    GradingScheme? customScheme,
  }) =>
      (_db.update(_db.schoolClasses)..where((c) => c.id.equals(classId))).write(
        SchoolClassesCompanion(
          gradingPolicy: Value(policyId),
          subjectGroup: Value(subjectGroupId),
          customScheme: Value(_writeScheme(customScheme)),
        ),
      );

  @override
  Future<void> setOpenPeriods(String classId, int count) =>
      (_db.update(_db.schoolClasses)..where((c) => c.id.equals(classId))).write(
        SchoolClassesCompanion(openPeriods: Value(count)),
      );

  static String? _writeScheme(GradingScheme? scheme) =>
      scheme == null ? null : jsonEncode(scheme.toJson());

  /// A saved scheme that can't be read (damaged, or from a newer app)
  /// reads as none, so the class falls back to its DepEd policy.
  static GradingScheme? _readScheme(String? json) {
    if (json == null) return null;
    try {
      return GradingScheme.fromJson(jsonDecode(json));
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> deleteClass(String classId) =>
      (_db.delete(_db.schoolClasses)..where((c) => c.id.equals(classId))).go();

  @override
  Future<void> addStudents(String classId, List<Student> students) =>
      _db.transaction(() async {
        final taken = await _codesIn(classId);
        await _db.batch(
          (batch) => batch.insertAll(_db.students, [
            for (final s in students)
              StudentsCompanion.insert(
                classId: classId,
                number: s.number,
                name: s.name,
                accessCode: Value(_newCode(taken)),
                studentId: Value(_orNull(s.studentId)),
                email: Value(_orNull(s.email)),
              ),
          ]),
        );
      });

  @override
  Future<void> replaceAccessCode(String classId, int number) => _db.transaction(
    () async {
      final code = _newCode(await _codesIn(classId));
      await (_db.update(_db.students)
            ..where((s) => s.classId.equals(classId) & s.number.equals(number)))
          .write(StudentsCompanion(accessCode: Value(code)));
    },
  );

  Future<Set<String>> _codesIn(String classId) async {
    final query = _db.selectOnly(_db.students)
      ..addColumns([_db.students.accessCode])
      ..where(_db.students.classId.equals(classId));
    return {
      for (final row in await query.get()) ?row.read(_db.students.accessCode),
    };
  }

  /// A code not in [taken], which is then counted as taken.
  String _newCode(Set<String> taken) {
    final code = _codes.next(taken: taken);
    taken.add(code);
    return code;
  }

  @override
  Future<void> renameStudent(String classId, int number, String name) =>
      (_db.update(_db.students)
            ..where((s) => s.classId.equals(classId) & s.number.equals(number)))
          .write(StudentsCompanion(name: Value(name)));

  @override
  Future<void> removeStudent(String classId, int number) => (_db.delete(
    _db.students,
  )..where((s) => s.classId.equals(classId) & s.number.equals(number))).go();

  @override
  Future<void> setContacts(String classId, Map<int, StudentContact> contacts) =>
      _db.transaction(() async {
        for (final MapEntry(key: number, value: c) in contacts.entries) {
          await (_db.update(_db.students)..where(
                (s) => s.classId.equals(classId) & s.number.equals(number),
              ))
              .write(
                StudentsCompanion(
                  studentId: Value(_orNull(c.studentId)),
                  email: Value(_orNull(c.email)),
                ),
              );
        }
      });

  static String? _orNull(String? text) {
    final trimmed = text?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }
}
