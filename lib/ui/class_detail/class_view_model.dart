import 'package:egrado/data/links/results_link_repository.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/domain/overviews.dart';
import 'package:egrado/domain/results_link.dart';
import 'package:egrado/domain/school_class.dart';
import 'package:egrado/ui/core/view_model.dart';
import 'package:flutter/foundation.dart';

class ClassViewModel extends ViewModel {
  ClassViewModel(
    this.classId,
    this._classes,
    ExamRepository exams, {
    this._linkRepository = const NoResultsLinks(),
  }) {
    // Only needed for deleting: the class itself works without them.
    listen(
      _linkRepository.watchLinks(classId).handleError((Object e) {
        debugPrint('$runtimeType links: $e');
      }),
      (list) {
        _links = list;
        notifyListeners();
      },
    );
    listen(_classes.watchClass(classId), (c) {
      _schoolClass = c;
      _isClassLoaded = true;
      notifyListeners();
    });
    listen(exams.watchOverviews(classId), (list) {
      _exams = list;
      notifyListeners();
    });
  }

  final String classId;
  final ClassRepository _classes;
  final ResultsLinkRepository _linkRepository;

  SchoolClass? _schoolClass;
  bool _isClassLoaded = false;
  List<ExamOverview>? _exams;
  List<ResultsLink> _links = const [];

  bool get isLoading => !_isClassLoaded || _exams == null;

  /// Null after the class was deleted.
  SchoolClass? get schoolClass => _schoolClass;
  List<ExamOverview> get exams => _exams ?? const [];
  int get studentCount => _schoolClass?.students.length ?? 0;

  /// Saves the new subject, section or block. Grading is left as it is.
  Future<bool> updateIdentity(ClassIdentity identity) =>
      runCommand(() => _classes.updateIdentity(classId, identity));

  /// Whether students can still open results of this class.
  bool get hasLinks => _links.isNotEmpty;

  /// Stops the class's results links first, so no student's results stay
  /// online without a class to manage them from.
  Future<bool> delete() => runCommand(() async {
    for (final link in [..._links]) {
      await _linkRepository.stop(link.id);
    }
    await _classes.deleteClass(classId);
  });
}
