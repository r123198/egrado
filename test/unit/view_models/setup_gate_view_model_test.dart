import 'dart:async';

import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/ui/setup_guide/setup_gate_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 30));

void main() {
  late AppDatabase db;
  late DriftClassRepository classes;
  final models = <SetupGateViewModel>[];

  setUp(() {
    db = memoryDatabase();
    classes = DriftClassRepository(db);
  });
  tearDown(() async {
    for (final m in models) {
      m.dispose();
    }
    models.clear();
    await db.close();
  });

  SetupGateViewModel make({
    Future<void>? downloaded,
    Duration waitLimit = const Duration(seconds: 10),
  }) {
    final model = SetupGateViewModel(
      classes,
      DriftExamRepository(db),
      DriftWorkspaceRepository(db),
      downloaded: downloaded,
      waitLimit: waitLimit,
    );
    models.add(model);
    return model;
  }

  Future<void> addClass() => classes.createClass(
    const ClassIdentity(subject: 'Science', section: 'Rizal'),
  );

  test('a new teacher with nothing to download gets the guide', () async {
    final model = make();
    await _settle();
    expect(model.state, SetupGateState.guide);
  });

  test('waits for the download before offering the guide', () async {
    final download = Completer<void>();
    final model = make(downloaded: download.future);
    await _settle();
    expect(model.state, SetupGateState.loading);

    download.complete();
    await _settle();
    expect(model.state, SetupGateState.guide);
  });

  test('a returning teacher goes to the app once classes arrive', () async {
    final download = Completer<void>();
    final model = make(downloaded: download.future);
    await _settle();

    await addClass();
    download.complete();
    await _settle();
    expect(model.state, SetupGateState.app);
  });

  test('classes already on the phone skip the wait', () async {
    await addClass();
    final model = make(downloaded: Completer<void>().future);
    await _settle();
    expect(model.state, SetupGateState.app);
  });

  test('offline, the guide is offered after the wait limit', () async {
    final model = make(
      downloaded: Completer<void>().future,
      waitLimit: const Duration(milliseconds: 50),
    );
    await _settle();
    expect(model.state, SetupGateState.loading);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(model.state, SetupGateState.guide);
  });

  test('the guide gives way to late classes until it is started', () async {
    final model = make();
    await _settle();
    expect(model.state, SetupGateState.guide);
    await addClass();
    await _settle();
    expect(model.state, SetupGateState.app);
  });
}
