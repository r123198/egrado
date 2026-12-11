import 'dart:async';

import 'package:egrado/data/auth/auth_repository.dart';
import 'package:egrado/domain/app_user.dart';

const teacher = AppUser(
  uid: 'teacher-1',
  displayName: 'Maria Clara Santos',
  email: 'maria@school.ph',
);

/// In-memory sign-in. Any email works with password "secret1"; set
/// [nextFailure] to make the next attempt fail with that message.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AppUser? signedIn}) : _user = signedIn;

  final _changes = StreamController<AppUser?>.broadcast();
  AppUser? _user;
  String? nextFailure;
  bool googleCancels = false;
  String? lastResetEmail;

  /// Accounts whose sign-in was deleted.
  final deletedUids = <String>[];

  void _set(AppUser? user) {
    _user = user;
    _changes.add(user);
  }

  void _maybeFail() {
    final failure = nextFailure;
    if (failure != null) {
      nextFailure = null;
      throw AuthFailure(failure);
    }
  }

  @override
  Stream<AppUser?> watchUser() async* {
    yield _user;
    yield* _changes.stream;
  }

  @override
  AppUser? get currentUser => _user;

  @override
  Future<AppUser?> signInWithGoogle() async {
    _maybeFail();
    if (googleCancels) return null;
    _set(teacher);
    return teacher;
  }

  @override
  Future<AppUser> signInWithEmail(String email, String password) async {
    _maybeFail();
    if (password != 'secret1') {
      throw const AuthFailure('The email or password is not correct.');
    }
    final user = AppUser(
      uid: 'u-$email',
      email: email.trim(),
      usesPassword: true,
    );
    _set(user);
    return user;
  }

  @override
  Future<AppUser> createAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    _maybeFail();
    final user = AppUser(
      uid: 'u-$email',
      displayName: name,
      email: email,
      usesPassword: true,
    );
    _set(user);
    return user;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    _maybeFail();
    lastResetEmail = email.trim();
  }

  @override
  Future<void> signOut() async => _set(null);

  /// Password accounts must give "secret1"; Google ones honour
  /// [googleCancels] and [nextFailure].
  @override
  Future<bool> confirmIdentity({String? password}) async {
    _maybeFail();
    final user = _user;
    if (user == null) throw const AuthFailure('You are signed out.');
    if (user.usesPassword) {
      if (password != 'secret1') {
        throw const AuthFailure('That password is not correct.');
      }
      return true;
    }
    return !googleCancels;
  }

  @override
  Future<void> deleteSignIn() async {
    _maybeFail();
    final user = _user;
    if (user != null) deletedUids.add(user.uid);
    _set(null);
  }
}
