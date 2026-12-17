import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/data/repositories/result_repository.dart';
import 'package:egrado/domain/exam.dart';
import 'package:egrado/domain/exam_result.dart';
import 'package:egrado/domain/paper_check.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/omr/omr_reading.dart';
import 'package:egrado/services/sheet_reader.dart';
import 'package:egrado/ui/core/view_model.dart';

/// What the viewfinder is doing right now.
enum ViewfinderHint {
  /// No sheet seen yet: line up the corner squares.
  align,

  /// A sheet was read once; holding still lets it be read again to be sure.
  holdStill,

  /// The paper just saved is still under the camera.
  nextPaper,
}

/// One paper read by the camera, waiting for the teacher.
class ScannedPaper {
  const ScannedPaper({
    required this.reading,
    required this.studentNumber,
    required this.shadedNumber,
    required this.check,
    required this.student,
    required this.score,
    required this.total,
    required this.needsCheck,
    required this.replacedScore,
  });

  final OmrReading reading;

  /// Who the score goes to: from the bubbles, the sheet's printed code, or
  /// the teacher's choice; null when no one is known yet.
  final int? studentNumber;

  /// The number shaded on the sheet, as read; null when unreadable.
  final int? shadedNumber;

  /// What the sheet's printed code says about the test and the student.
  final PaperCheck check;

  /// Null when the number isn't on the class list.
  final Student? student;
  final int score;
  final int total;

  /// How many answers were faint or had two bubbles filled.
  final int needsCheck;

  /// The earlier score saving would replace, if this student has one.
  final int? replacedScore;

  int get percent => total == 0 ? 0 : (score * 100 / total).round();
}

/// Checks papers one after another with the live camera: frames are read
/// in the background; a sheet read the same way twice in a row is shown
/// to the teacher, who saves it with one tap and goes on to the next.
class CameraScanViewModel extends ViewModel {
  CameraScanViewModel({
    required this.examId,
    required ExamRepository exams,
    required ClassRepository classes,
    required this._results,
    required this._reader,
  }) {
    listen(exams.watchExam(examId), (exam) {
      final isFirst = _exam == null && exam != null;
      _exam = exam;
      if (isFirst) {
        listen(classes.watchClass(exam.classId), (c) {
          _schoolClass = c;
          notifyListeners();
        });
      }
      notifyListeners();
    });
    listen(_results.watchResults(examId), (list) {
      _saved = {for (final r in list) r.studentNumber: r};
      notifyListeners();
    });
  }

  final String examId;
  final ResultRepository _results;
  final SheetReader _reader;

  Exam? _exam;
  SchoolClass? _schoolClass;
  Map<int, ExamResult> _saved = const {};
  bool _isReading = false;
  String? _candidate;
  OmrReading? _justHandled;
  ViewfinderHint _hint = ViewfinderHint.align;
  ScannedPaper? _paper;
  int _savedThisSession = 0;

  Exam? get exam => _exam;
  SchoolClass? get schoolClass => _schoolClass;
  ViewfinderHint get hint => _hint;

  /// The paper waiting for the teacher; frames are ignored meanwhile.
  ScannedPaper? get paper => _paper;
  int get savedThisSession => _savedThisSession;
  int get checkedCount => _saved.length;
  int get classSize => _schoolClass?.students.length ?? 0;
  bool get isAllChecked => classSize > 0 && checkedCount >= classSize;

  /// Numbers that already have a saved paper (for the student picker).
  Set<int> get checkedNumbers => _saved.keys.toSet();

  /// Reads [frame] unless a frame is already being read or a paper is
  /// waiting; the camera sends far more frames than are needed.
  Future<void> onFrame(GreyFrame frame) async {
    final exam = _exam;
    if (_isReading || _paper != null || exam == null) return;
    _isReading = true;
    try {
      final scan = await _reader.readFrame(frame, exam);
      if (isDisposed || _paper != null) return;
      switch (scan) {
        case SheetScanFailure():
          // No sheet in view: the last paper has been taken away.
          _candidate = null;
          _justHandled = null;
          _setHint(ViewfinderHint.align);
        case SheetScanSuccess(:final reading):
          _onReading(reading);
      }
    } finally {
      _isReading = false;
    }
  }

  void _onReading(OmrReading reading) {
    if (_justHandled case final last? when _isSamePaper(last, reading)) {
      return _setHint(ViewfinderHint.nextPaper);
    }
    final signature = _signature(reading);
    if (signature != _candidate) {
      _candidate = signature;
      return _setHint(ViewfinderHint.holdStill);
    }
    _candidate = null;
    _paper = _paperFrom(reading);
    _hint = ViewfinderHint.align;
    notifyListeners();
  }

  /// [chosen] is the student the teacher picked; otherwise the sheet's
  /// code and bubbles decide.
  ScannedPaper _paperFrom(OmrReading reading, {int? chosen}) {
    final exam = _exam;
    final shaded = reading.studentNumber;
    final found = checkPaper(
      code: reading.code,
      examId: examId,
      schoolClass: _schoolClass,
      shaded: shaded,
    );
    // The teacher's choice stands; only the wrong-test warning remains.
    final check = chosen == null
        ? found
        : PaperCheck(isOtherTest: found.isOtherTest);
    final number = chosen ?? check.studentNumber(shaded);
    final answers = [for (final a in reading.answers) a.choice];
    final earlier = number == null ? null : _saved[number];
    return ScannedPaper(
      reading: reading,
      studentNumber: number,
      shadedNumber: shaded,
      check: check,
      student: number == null ? null : _schoolClass?.studentByNumber(number),
      score: exam == null ? 0 : scoreAnswers(exam, answers),
      total: exam == null ? 0 : gradableQuestions(exam),
      needsCheck: reading.answers.where((a) => a.needsReview).length,
      replacedScore: exam == null || earlier == null
          ? null
          : scoreAnswers(exam, earlier.answers),
    );
  }

  /// The teacher picked who the waiting paper belongs to.
  void chooseStudent(int number) {
    final paper = _paper;
    if (paper == null) return;
    _paper = _paperFrom(paper.reading, chosen: number);
    notifyListeners();
  }

  /// Saves the waiting paper's score and goes back to the camera. Returns
  /// false, keeping the paper, when it has no student or could not be saved.
  Future<bool> saveAndContinue() async {
    final paper = _paper;
    final number = paper?.studentNumber;
    if (paper == null || number == null) return false;
    final saved = await runCommand(
      () => _results.saveResult(
        ExamResult(
          examId: examId,
          studentNumber: number,
          answers: [for (final a in paper.reading.answers) a.choice],
          scannedAt: DateTime.now(),
        ),
      ),
    );
    if (saved) _finish(paper, counted: true);
    return saved;
  }

  /// The paper was saved from the full review screen instead.
  void savedElsewhere() {
    final paper = _paper;
    if (paper != null) _finish(paper, counted: true);
  }

  /// Back to the camera without saving.
  void discard() {
    final paper = _paper;
    if (paper != null) _finish(paper, counted: false);
  }

  /// Until this paper leaves the camera's view it isn't read again.
  void _finish(ScannedPaper paper, {required bool counted}) {
    _justHandled = paper.reading;
    _paper = null;
    if (counted) _savedThisSession++;
    _hint = ViewfinderHint.nextPaper;
    notifyListeners();
  }

  void _setHint(ViewfinderHint value) {
    if (_hint == value) return;
    _hint = value;
    notifyListeners();
  }

  /// Two readings with the same signature say the same thing. Only the
  /// choices count: a faint mark may be "unsure" in one frame and not the
  /// next.
  static String _signature(OmrReading reading) => [
    reading.code,
    for (final m in [...reading.studentDigits, ...reading.answers]) m.choice,
  ].join(',');

  /// A few answers read differently from one frame to the next still mean
  /// the same paper, as long as the student number matches.
  static bool _isSamePaper(OmrReading a, OmrReading b) {
    List<int?> choices(List<MarkReading> marks) => [
      for (final m in marks) m.choice,
    ];
    final digitsA = choices(a.studentDigits),
        digitsB = choices(b.studentDigits);
    for (var i = 0; i < digitsA.length; i++) {
      if (i >= digitsB.length || digitsA[i] != digitsB[i]) return false;
    }
    final answersA = choices(a.answers), answersB = choices(b.answers);
    var differ = (answersA.length - answersB.length).abs();
    for (var i = 0; i < answersA.length && i < answersB.length; i++) {
      if (answersA[i] != answersB[i]) differ++;
    }
    return differ <= _sameMargin(answersA.length);
  }

  /// Up to one answer in ten may flicker between frames.
  static int _sameMargin(int questions) => questions ~/ 10 + 1;
}
