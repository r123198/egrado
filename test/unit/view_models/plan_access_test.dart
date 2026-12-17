import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/domain/access_control.dart';
import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/domain/plan.dart';
import 'package:egrado/ui/core/plan_access.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

void main() {
  late AppDatabase db;
  late DriftClassRepository classes;
  late DriftWorkspaceRepository workspace;

  setUp(() {
    db = memoryDatabase();
    classes = DriftClassRepository(db);
    workspace = DriftWorkspaceRepository(db);
  });
  tearDown(() => db.close());

  Future<List<String>> addClasses(int count) async => [
    for (var i = 1; i <= count; i++)
      await classes.createClass(
        ClassIdentity(subject: 'Math', section: 'Block $i'),
      ),
  ];

  Future<PlanAccess> open({bool onWeb = false}) async {
    final access = PlanAccess(
      classes: classes,
      workspace: workspace,
      onWeb: onWeb,
    );
    addTearDown(access.dispose);
    await pumpEventQueue();
    return access;
  }

  AccountProfile withPro(Duration left) => AccountProfile(
    uid: 'u',
  ).withPro(ProGrant(until: DateTime.now().add(left), source: ProSource.admin));

  test('kept classes are saved, replaced and read back', () async {
    await workspace.setKeptClasses({'a', 'b'});
    expect(await workspace.watchKeptClasses().first, {'a', 'b'});
    await workspace.setKeptClasses({'b', 'c'});
    expect(await workspace.watchKeptClasses().first, {'b', 'c'});
    // Other settings are left alone.
    await workspace.closeNotice('x');
    await workspace.setKeptClasses({});
    expect(await workspace.watchKeptClasses().first, isEmpty);
    expect(await workspace.watchClosedNotices().first, {'x'});
  });

  test('after Pro ends, a free teacher picks the classes to edit', () async {
    final ids = await addClasses(5);
    final access = await open();
    access.setProfile(withPro(const Duration(days: 1)));
    expect(access.hasPro, isTrue);
    expect(ids.every(access.canEdit), isTrue);

    access.setProfile(withPro(const Duration(days: -1)));
    expect(access.hasPro, isFalse);
    expect(access.mustChoose, isTrue);
    expect(ids.any(access.canEdit), isFalse);
    expect(access.canAddClass, isFalse);

    expect(await access.keep({ids[0], ids[3], ids[4]}), isTrue);
    await pumpEventQueue();
    expect(access.mustChoose, isFalse);
    expect(
      [for (final id in ids) access.canEdit(id)],
      [true, false, false, true, true],
    );
    expect(access.hasViewOnly, isTrue);
  });

  test('more than three classes cannot be kept', () async {
    final ids = await addClasses(5);
    final access = await open();
    expect(await access.keep(ids.take(4).toSet()), isFalse);
    expect(await workspace.watchKeptClasses().first, isEmpty);
  });

  test('a free teacher in the browser can only look', () async {
    final ids = await addClasses(2);
    final access = await open(onWeb: true);
    expect(ids.any(access.canEdit), isFalse);
    expect(access.canAddClass, isFalse);
    expect(access.mustChoose, isFalse);

    access.setProfile(withPro(const Duration(days: 1)));
    expect(ids.every(access.canEdit), isTrue);
    expect(access.canAddClass, isTrue);
  });

  test('Pro closes the moment it ends', () async {
    final ids = await addClasses(4);
    final access = await open();
    access.setProfile(withPro(const Duration(milliseconds: 80)));
    expect(access.canEdit(ids.first), isTrue);
    var told = false;
    access.addListener(() => told = true);
    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(told, isTrue);
    expect(access.hasPro, isFalse);
    expect(access.canEdit(ids.first), isFalse);
  });
}
