import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/domain/plan.dart';
import 'package:egrado/ui/home/home_view_model.dart';
import 'package:egrado/ui/setup_guide/setup_guide_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

void main() {
  late AppDatabase db;
  late DriftClassRepository classes;

  setUp(() {
    db = memoryDatabase();
    classes = DriftClassRepository(db);
  });
  tearDown(() => db.close());

  Future<void> addClasses(int count) async {
    for (var i = 1; i <= count; i++) {
      await classes.createClass(
        ClassIdentity(subject: 'Math', section: 'Block $i'),
      );
    }
  }

  Future<int> classCount() async =>
      (await classes.watchOverviews().first).length;

  const extra = ClassIdentity(subject: 'Science', section: 'Block 9');

  group('Classes tab', () {
    Future<HomeViewModel> open() async {
      final vm = HomeViewModel(classes);
      addTearDown(vm.dispose);
      await pumpEventQueue();
      return vm;
    }

    test('a free teacher adds up to three classes', () async {
      await addClasses(2);
      final vm = await open();
      expect(vm.canAddClass(const PlanState.free()), isTrue);
      expect(await vm.addClass(extra, plan: const PlanState.free()), isNotNull);
      await pumpEventQueue();
      expect(vm.canAddClass(const PlanState.free()), isFalse);
    });

    test('a free teacher with three classes cannot add a fourth', () async {
      await addClasses(3);
      final vm = await open();
      expect(vm.canAddClass(const PlanState.free()), isFalse);
      expect(await vm.addClass(extra, plan: const PlanState.free()), isNull);
      expect(await classCount(), 3);
    });

    test('a Pro teacher has no limit', () async {
      await addClasses(5);
      final vm = await open();
      expect(vm.canAddClass(const PlanState.pro()), isTrue);
      expect(await vm.addClass(extra, plan: const PlanState.pro()), isNotNull);
      expect(await classCount(), 6);
    });
  });

  group('setup guide', () {
    Future<SetupGuideViewModel> open({required bool hasPro}) async {
      final vm = SetupGuideViewModel(classes, plan: PlanState(hasPro: hasPro));
      addTearDown(vm.dispose);
      await pumpEventQueue();
      return vm;
    }

    Future<bool> fillIn(SetupGuideViewModel vm) async {
      await vm.next(); // welcome → subject
      vm.setSubject('Science');
      await vm.next(); // subject → section
      vm.setSection('Block 9');
      return vm.next(); // saves the class
    }

    test('says so at once when a free teacher has three classes', () async {
      await addClasses(3);
      final vm = await open(hasPro: false);
      expect(vm.atClassLimit, isTrue);
      expect(await fillIn(vm), isFalse);
      expect(vm.step, SetupStep.section);
      expect(await classCount(), 3);
    });

    test('makes the class below the limit, or with Pro', () async {
      await addClasses(2);
      final free = await open(hasPro: false);
      expect(free.atClassLimit, isFalse);
      expect(await fillIn(free), isTrue);
      // Its own class doesn't count against it afterwards.
      await pumpEventQueue();
      expect(free.atClassLimit, isFalse);
      expect(await classCount(), 3);

      final pro = await open(hasPro: true);
      expect(pro.atClassLimit, isFalse);
      expect(await fillIn(pro), isTrue);
      expect(await classCount(), 4);
    });
  });
}
