import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/grading/grading_policy.dart';
import 'package:egrado/grading/scheme_presets.dart';
import 'package:egrado/ui/class_detail/class_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

void main() {
  group('ClassIdentity', () {
    test('a class saved with a grade level keeps its name', () {
      const c = ClassIdentity(
        gradeLevel: GradeLevel.grade7,
        section: ' Sampaguita ',
        subject: 'Mathematics ',
      );
      expect(c.name, 'Grade 7 – Sampaguita · Mathematics');
    });

    test('a class is named subject · section or block', () {
      const c = ClassIdentity(subject: 'NCM 107', section: 'BSN 2G');
      expect(c.name, 'NCM 107 · BSN 2G');
    });

    test('is incomplete until subject and section are filled in', () {
      expect(
        const ClassIdentity(subject: 'NCM 107', section: ' ').isComplete,
        isFalse,
      );
    });
  });

  group('editing a class', () {
    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('a DepEd class from before keeps its grading when renamed', () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      final classes = DriftClassRepository(db);
      final id = await classes.createClass(
        const ClassIdentity(
          gradeLevel: GradeLevel.grade7,
          section: 'Rizal',
          subject: 'Mathematics',
        ),
        policyId: do015Sy2026.id,
        subjectGroupId: 'core',
      );
      final vm = ClassViewModel(id, classes, DriftExamRepository(db));
      addTearDown(vm.dispose);
      await settle();
      expect(vm.schoolClass?.identity?.fullSection, 'Grade 7 – Rizal');

      await vm.updateIdentity(
        const ClassIdentity(section: 'Grade 8 – Rizal', subject: 'MAPEH'),
      );
      await settle();
      expect(vm.schoolClass?.name, 'MAPEH · Grade 8 – Rizal');
      expect(vm.schoolClass?.gradingPolicyId, do015Sy2026.id);
      expect(vm.schoolClass?.subjectGroupId, 'core');
    });

    test('a class keeps its own scheme when renamed', () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      final classes = DriftClassRepository(db);
      final id = await classes.createClass(
        const ClassIdentity(subject: 'NCM 107', section: 'BSN 2G'),
        customScheme: defaultScheme,
      );
      final vm = ClassViewModel(id, classes, DriftExamRepository(db));
      addTearDown(vm.dispose);
      await settle();

      await vm.updateIdentity(
        const ClassIdentity(subject: 'NCM 107', section: 'BSN 2H'),
      );
      await settle();
      expect(vm.schoolClass?.name, 'NCM 107 · BSN 2H');
      expect(vm.schoolClass?.customScheme?.id, defaultScheme.id);
    });
  });
}
