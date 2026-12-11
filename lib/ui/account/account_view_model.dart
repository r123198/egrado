import 'package:egrado/data/accounts/account_deletion.dart';
import 'package:egrado/data/auth/auth_repository.dart';
import 'package:egrado/domain/app_user.dart';
import 'package:egrado/services/error_reporter.dart';
import 'package:egrado/ui/core/view_model.dart';

/// What came of asking to delete the account.
sealed class DeleteOutcome {
  const DeleteOutcome();
}

/// Deleted; the app is already on its way back to the sign-in screen.
final class DeleteDone extends DeleteOutcome {
  const DeleteDone();
}

/// The teacher closed the Google window; nothing was deleted.
final class DeleteCancelled extends DeleteOutcome {
  const DeleteCancelled();
}

final class DeleteFailed extends DeleteOutcome {
  const DeleteFailed(this.message);

  final String message;
}

class AccountViewModel extends ViewModel {
  AccountViewModel(
    this._auth, {
    Future<String> Function()? loadVersion,
    this._deletion,
    this.platformName = '',
  }) {
    listen(_auth.watchUser(), (user) {
      _user = user;
      notifyListeners();
    });
    if (loadVersion != null) _loadVersion(loadVersion);
  }

  final AuthRepository _auth;
  final AccountDeletion? _deletion;

  /// The kind of device, for feedback ("Android", "iOS", "web").
  final String platformName;

  AppUser? _user;
  String? _version;
  bool _isDeleting = false;

  AppUser? get user => _user ?? _auth.currentUser;
  String? get version => _version;

  /// True while the account is being deleted: the screen waits.
  bool get isDeleting => _isDeleting;

  /// Whether this session can delete the account (it can whenever the
  /// app runs for real; some tests leave it out).
  bool get canDeleteAccount => _deletion != null;

  /// Deleting asks for the password first, rather than Google's window.
  bool get deleteNeedsPassword => user?.usesPassword ?? false;

  /// Initials for the profile circle.
  String get initials {
    final name = user?.displayName?.trim() ?? '';
    final parts = name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p[0].toUpperCase()).join();
    if (letters.isNotEmpty) return letters;
    return (user?.email ?? '?').substring(0, 1).toUpperCase();
  }

  /// What a feedback message starts with, so we know which copy of the
  /// app it is about.
  String get feedbackBody {
    final about = [
      'eGrado ${_version ?? ''}'.trim(),
      if (platformName.isNotEmpty) platformName,
    ].join(' · ');
    return '$about\n\nWhat happened, or what would help?\n\n';
  }

  /// The app then returns to the sign-in screen by itself.
  Future<bool> signOut() => runCommand(_auth.signOut);

  /// Deletes the account and everything in it. [password] is needed when
  /// [deleteNeedsPassword].
  Future<DeleteOutcome> deleteAccount({String? password}) async {
    final deletion = _deletion;
    if (deletion == null || _isDeleting) return const DeleteCancelled();
    _isDeleting = true;
    notifyListeners();
    try {
      final deleted = await deletion.run(password: password);
      return deleted ? const DeleteDone() : const DeleteCancelled();
    } on AccountDeletionFailure catch (e, s) {
      ErrorReporter.report(e, s, reason: 'Account deletion failed');
      return DeleteFailed(e.message);
    } finally {
      _isDeleting = false;
      notifyListeners();
    }
  }

  Future<void> _loadVersion(Future<String> Function() load) async {
    try {
      _version = await load();
      notifyListeners();
    } on Exception {
      // The version line is optional.
    }
  }
}
