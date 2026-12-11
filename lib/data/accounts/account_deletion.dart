import 'package:egrado/data/accounts/account_repository.dart';
import 'package:egrado/data/auth/auth_repository.dart';
import 'package:egrado/data/links/results_link_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';

/// Account deletion could not finish; [message] is for the teacher.
class AccountDeletionFailure implements Exception {
  const AccountDeletionFailure(this.message);

  final String message;

  @override
  String toString() => 'AccountDeletionFailure: $message';
}

/// Deletes a teacher's account and everything in it, online and on this
/// device, as the app stores require.
///
/// Order matters: the teacher proves who they are first, so the last
/// step (deleting the sign-in) can't be refused for an old sign-in after
/// their data is already gone. Sync stops before anything is deleted, so
/// nothing is uploaded again behind the deletion.
class AccountDeletion {
  const AccountDeletion({
    required this.auth,
    required this.accounts,
    required this.links,
    required this.workspace,
    required this.stopSync,
  });

  final AuthRepository auth;
  final AccountRepository accounts;
  final ResultsLinkRepository links;
  final WorkspaceRepository workspace;
  final void Function() stopSync;

  /// Returns false if the teacher closed the Google window (nothing was
  /// deleted). On success the teacher is signed out. Throws
  /// [AccountDeletionFailure].
  Future<bool> run({String? password}) async {
    final user = auth.currentUser;
    if (user == null) {
      throw const AccountDeletionFailure(
        'You are signed out. Please sign in again.',
      );
    }
    try {
      if (!await auth.confirmIdentity(password: password)) return false;
    } on AuthFailure catch (e) {
      throw AccountDeletionFailure(e.message);
    }

    stopSync();
    try {
      await links.stopAll();
      await accounts.deleteOnlineData(user.uid);
    } on Exception {
      // Some rows may be gone online already; send them all up again
      // the next time the app opens, so nothing is lost if the teacher
      // stops here.
      await workspace.uploadEverythingAgain();
      throw const AccountDeletionFailure(
        'Your account could not be deleted. Check the internet '
        'connection and try again. Your classes are still on this phone.',
      );
    }

    await workspace.erase();
    try {
      await auth.deleteSignIn();
    } on AuthFailure catch (e) {
      throw AccountDeletionFailure(
        'Your classes and scores are deleted, but the account itself was '
        'not. ${e.message}',
      );
    }
    return true;
  }
}
