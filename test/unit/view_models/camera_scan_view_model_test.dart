import 'dart:typed_data';

import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/data/repositories/result_repository.dart';
import 'package:egrado/omr/omr_reading.dart';
import 'package:egrado/omr/sheet_code.dart';
import 'package:egrado/services/sheet_reader.dart';
import 'package:egrado/ui/scan/camera_scan_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../../support/fixtures.dart';
import '../../support/seed.dart';

const _clear = MarkStatus.clear;
final _frame = GreyFrame(
  bytes: Uint8List(0),
  width: 0,
  height: 0,
  rowStride: 0,
);

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

/// A paper for student [number] (one digit place each) with [answers].
SheetScan _paper(int tens, int ones, List<int?> answers, {SheetCode? code}) =>
    SheetScanSuccess(
      reading(
        digits: [MarkReading(tens, _clear), MarkReading(ones, _clear)],
        answers: [
          for (final a in answers)
            a == null ? const MarkReading.blank() : MarkReading(a, _clear),
        ],
        code: code,
      ),
    );

const _noSheet = SheetScanFailure(ScanProblem.cornersNotFound);

void main() {
  late AppDatabase db;
  late ResultRepository results;
  late FakeSheetReader reader;
  late CameraScanViewModel vm;

  setUp(() async {
    db = memoryDatabase();
    results = DriftResultRepository(db);
    await seedSchool(
      db,
      results: [
        testResult(1, [0, 0, 0, 0, 0]),
      ],
    );
    reader = FakeSheetReader(_noSheet);
    vm = CameraScanViewModel(
      examId: 'e1',
      exams: DriftExamRepository(db),
      classes: DriftClassRepository(db),
      results: results,
      reader: reader,
    );
    await _settle();
  });

  tearDown(() async {
    vm.dispose();
    await db.close();
  });

  Future<void> frame() async {
    await vm.onFrame(_frame);
    await _settle();
  }

  test('a paper is shown only once it reads the same twice', () async {
    reader.result = _paper(0, 2, [0, 1, 2, 3, 0]);
    await frame();
    expect(vm.paper, isNull);
    expect(vm.hint, ViewfinderHint.holdStill);

    await frame();
    final paper = vm.paper;
    expect(paper?.studentNumber, 2);
    expect(paper?.student?.name, isNotNull);
    expect(paper?.score, 5);
    expect(paper?.total, 5);
    expect(paper?.replacedScore, isNull);
  });

  test('a different reading starts the check over', () async {
    reader.result = _paper(0, 2, [0, 1, 2, 3, 0]);
    await frame();
    reader.result = _paper(0, 2, [1, 1, 2, 3, 0]);
    await frame();
    expect(vm.paper, isNull);
    await frame();
    expect(vm.paper, isNotNull);
  });

  test('Continue saves the score and the camera goes on', () async {
    reader.result = _paper(0, 2, [0, 1, 2, 3, 1]);
    await frame();
    await frame();
    expect(await vm.saveAndContinue(), isTrue);
    await _settle();

    expect(vm.paper, isNull);
    expect(vm.savedThisSession, 1);
    expect(vm.checkedCount, 2);
    final saved = await results.getResult('e1', 2);
    expect(saved?.answers, [0, 1, 2, 3, 1]);
  });

  test('the paper just saved is not read again until it is moved', () async {
    reader.result = _paper(0, 2, [0, 1, 2, 3, 0]);
    await frame();
    await frame();
    await vm.saveAndContinue();

    // Still under the camera, one bubble read differently: same paper.
    reader.result = _paper(0, 2, [0, 1, 2, 3, null]);
    await frame();
    await frame();
    expect(vm.paper, isNull);
    expect(vm.hint, ViewfinderHint.nextPaper);

    // Taken away, then the next student's paper.
    reader.result = _noSheet;
    await frame();
    expect(vm.hint, ViewfinderHint.align);
    reader.result = _paper(0, 3, [0, 1, 2, 3, 0]);
    await frame();
    await frame();
    expect(vm.paper?.studentNumber, 3);
  });

  test('an unread number must be chosen before saving', () async {
    reader.result = SheetScanSuccess(
      reading(
        digits: const [MarkReading.blank(), MarkReading.blank()],
        answers: const [MarkReading(0, _clear)],
      ),
    );
    await frame();
    await frame();
    expect(vm.paper?.studentNumber, isNull);
    expect(await vm.saveAndContinue(), isFalse);

    vm.chooseStudent(1);
    expect(vm.paper?.studentNumber, 1);
    expect(vm.paper?.replacedScore, 2); // [0,0,0,0,0] against the key
    expect(await vm.saveAndContinue(), isTrue);
  });

  test("Don't save goes back to the camera without saving", () async {
    reader.result = _paper(0, 2, [0, 1, 2, 3, 0]);
    await frame();
    await frame();
    vm.discard();
    await _settle();
    expect(vm.paper, isNull);
    expect(vm.savedThisSession, 0);
    expect(await results.getResult('e1', 2), isNull);
  });

  test('frames are ignored while a paper waits', () async {
    reader.result = _paper(0, 2, [0, 1, 2, 3, 0]);
    await frame();
    await frame();
    final reads = reader.frames;
    await frame();
    expect(reader.frames, reads);
  });

  group("the sheet's code", () {
    test('a paper printed for another test is flagged', () async {
      reader.result = _paper(0, 2, [
        0,
        1,
        2,
        3,
        0,
      ], code: SheetCode.forSheet('another-test'));
      await frame();
      await frame();
      expect(vm.paper?.check.isOtherTest, isTrue);
      expect(vm.paper?.studentNumber, 2);
    });

    test('a renumbered student gets their own score', () async {
      // Printed for Ana when she was No. 2; she is No. 3 now.
      reader.result = _paper(0, 2, [
        0,
        1,
        2,
        3,
        0,
      ], code: SheetCode.forSheet('e1', studentName: 'Reyes, Ana'));
      await frame();
      await frame();
      expect(vm.paper?.studentNumber, 3);
      expect(vm.paper?.shadedNumber, 2);
      expect(vm.paper?.check.printedFor?.name, 'Reyes, Ana');
      expect(await vm.saveAndContinue(), isTrue);
      expect(await results.getResult('e1', 3), isNotNull);
      expect(await results.getResult('e1', 2), isNull);
    });

    test("the teacher's own choice of student is kept", () async {
      reader.result = _paper(0, 2, [
        0,
        1,
        2,
        3,
        0,
      ], code: SheetCode.forSheet('e1', studentName: 'Reyes, Ana'));
      await frame();
      await frame();
      vm.chooseStudent(2);
      expect(vm.paper?.studentNumber, 2);
      expect(vm.paper?.check.printedFor, isNull);
    });
  });
}
