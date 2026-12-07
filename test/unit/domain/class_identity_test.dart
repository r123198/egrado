import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/domain/teaching_level.dart';
import 'package:egrado/grading/grading_policy.dart';
import 'package:egrado/grading/scheme_presets.dart';
import 'package:egrado/ui/class_detail/class_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

void main() {
  group('ClassIdentity', () {
    test('a DepEd class is named grade – section · subject', () {
      const c = ClassIdentity.depEd(
        gradeLevel: GradeLevel.grade7,
        section: ' Sampaguita ',
        subject: 'Mathematics ',
      );
      expect(c.name, 'Grade 7 – Sampaguita · Mathematics');
      expect(c.isCollege, isFalse);
    });

    test('a college class is named subject · block', () {
      const c = ClassIdentity.college(subject: 'NCM 107', block: 'BSN 2G');
      expect(c.name, 'NCM 107 · BSN 2G');
      expect(c.isCollege, isTrue);
    });

    test('is incomplete until subject and section are filled in', () {
      expect(
        const ClassIdentity.college(subject: 'NCM 107', block: ' ').isComplete,
        isFalse,
      );
    });
  });

  group('depEdStartFor', () {
    test('Grades 2–10 core learning areas get the core weights', () {
      for (final subject in ['Mathematics', 'english', ' Araling Panlipunan']) {
        final start = depEdStartFor(GradeLevel.grade7, subject);
        expect(start.policyId, do015Sy2026.id);
        expect(start.subjectGroupId, 'core');
      }
    });

    test('MAPEH and TLE get their own weights', () {
      expect(
        depEdStartFor(GradeLevel.grade9, 'MAPEH').subjectGroupId,
        'mapeh_tle',
      );
      expect(
        depEdStartFor(GradeLevel.grade5, 'EPP').subjectGroupId,
        'mapeh_tle',
      );
    });

    test('Grade 12 follows the Grade 12 rules for SY 2026-2027', () {
      final start = depEdStartFor(GradeLevel.grade12, 'Mathematics');
      expect(start.policyId, grade12Sy2026.id);
      expect(start.subjectGroupId, isNull);
    });

    test('leaves the weights to the teacher when the subject is unclear', () {
      expect(
        depEdStartFor(GradeLevel.grade11, 'English').subjectGroupId,
        isNull,
      );
      expect(
        depEdStartFor(GradeLevel.kinder, 'English').subjectGroupId,
        isNull,
      );
      expect(
        depEdStartFor(GradeLevel.grade7, 'Robotics').subjectGroupId,
        isNull,
      );
    });
  });

  group('editing a class', () {
    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('DepEd grading follows a changed grade level until the teacher '
        'picks it by hand', () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      final classes = DriftClassRepository(db);
      final start = depEdStartFor(GradeLevel.grade7, 'Mathematics');
      final id = await classes.createClass(
        const ClassIdentity.depEd(
          gradeLevel: GradeLevel.grade7,
          section: 'Rizal',
          subject: 'Mathematics',
        ),
        policyId: start.policyId,
        subjectGroupId: start.subjectGroupId,
      );
      final vm = ClassViewModel(id, classes, DriftExamRepository(db));
      addTearDown(vm.dispose);
      await settle();
      expect(vm.schoolClass?.level, TeachingLevel.depEd);

      await vm.updateIdentity(
        const ClassIdentity.depEd(
          gradeLevel: GradeLevel.grade8,
          section: 'Rizal',
          subject: 'MAPEH',
        ),
      );
      await settle();
      expect(vm.schoolClass?.subjectGroupId, 'mapeh_tle');

      // The teacher picks other weights; a later edit keeps them.
      await classes.setGrading(
        id,
        policyId: do8s2015.id,
        subjectGroupId: 'languages',
      );
      await settle();
      await vm.updateIdentity(
        const ClassIdentity.depEd(
          gradeLevel: GradeLevel.grade8,
          section: 'Rizal',
          subject: 'Science',
        ),
      );
      await settle();
      expect(vm.schoolClass?.gradingPolicyId, do8s2015.id);
      expect(vm.schoolClass?.subjectGroupId, 'languages');
      expect(vm.schoolClass?.name, 'Grade 8 – Rizal · Science');
    });

    test('a college class keeps its own scheme when renamed', () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      final classes = DriftClassRepository(db);
      final id = await classes.createClass(
        const ClassIdentity.college(subject: 'NCM 107', block: 'BSN 2G'),
        customScheme: collegeScheme,
      );
      final vm = ClassViewModel(id, classes, DriftExamRepository(db));
      addTearDown(vm.dispose);
      await settle();
      expect(vm.schoolClass?.level, TeachingLevel.college);

      await vm.updateIdentity(
        const ClassIdentity.college(subject: 'NCM 107', block: 'BSN 2H'),
      );
      await settle();
      expect(vm.schoolClass?.name, 'NCM 107 · BSN 2H');
      expect(vm.schoolClass?.customScheme?.id, collegeScheme.id);
    });
  });
}
