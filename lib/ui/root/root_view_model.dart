import 'dart:async';

import 'package:egrado/data/accounts/account_repository.dart';
import 'package:egrado/data/auth/auth_repository.dart';
import 'package:egrado/domain/access_control.dart';
import 'package:egrado/domain/app_user.dart';
import 'package:egrado/ui/core/view_model.dart';
import 'package:flutter/foundation.dart';

sealed class RootState {
  const RootState();
}

final class RootLoading extends RootState {
  const RootLoading();
}

final class RootSignedOut extends RootState {
  const RootSignedOut();
}

final class RootSignedIn extends RootState {
  const RootSignedIn(this.user, this.profile);

  final AppUser user;

  /// Roles and permissions; a plain teacher until the saved one is read.
  final AccountProfile profile;
}

/// An admin turned this account off: it may only sign out.
final class RootAccountDisabled extends RootState {
  const RootAccountDisabled(this.user);

  final AppUser user;
}

/// In the browser without Pro: eGrado is a phone app, so the teacher is
/// sent to the App Store or Google Play instead of their classes.
final class RootWebNeedsPro extends RootState {
  const RootWebNeedsPro(this.user);

  final AppUser user;
}

/// Decides what the app shows: sign-in → the teacher's classes.
class RootViewModel extends ViewModel {
  RootViewModel(
    this._auth,
    this._accounts, {
    this.profileWait = const Duration(seconds: 4),
    this.onWeb = false,
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now {
    listen(_auth.watchUser(), (user) {
      if (user?.uid != _user?.uid) _followProfile(user);
      _user = user;
      _authKnown = true;
      notifyListeners();
    });
  }

  final AuthRepository _auth;
  final AccountRepository _accounts;

  /// How long to wait for the saved profile before going on as a plain
  /// teacher, so a slow or missing connection never blocks the classroom.
  final Duration profileWait;

  /// In the browser, where only Pro accounts (and admins) get the app.
  final bool onWeb;

  final DateTime Function() _now;

  AppUser? _user;
  bool _authKnown = false;
  AccountProfile? _profile;
  bool _profileKnown = false;
  StreamSubscription<AccountProfile?>? _profileSubscription;
  Timer? _profileTimer;
  Timer? _proEnds;

  RootState get state {
    if (!_authKnown) return const RootLoading();
    final user = _user;
    if (user != null) {
      if (!_profileKnown) return const RootLoading();
      final profile =
          _profile ??
          AccountProfile.fallback(
            uid: user.uid,
            email: user.email,
            displayName: user.displayName,
          );
      if (profile.disabled) return RootAccountDisabled(user);
      if (onWeb && !profile.mayUseWebAt(_now())) return RootWebNeedsPro(user);
      return RootSignedIn(user, profile);
    }
    return const RootSignedOut();
  }

  void _followProfile(AppUser? user) {
    unawaited(_profileSubscription?.cancel());
    _profileSubscription = null;
    _profileTimer?.cancel();
    _proEnds?.cancel();
    _profile = null;
    _profileKnown = false;
    if (user == null) return;

    _profileTimer = Timer(profileWait, _profileArrived);
    _profileSubscription = _accounts
        .watchProfile(user.uid)
        .listen(
          (profile) {
            _profile = profile;
            _watchProEnd(profile?.pro?.until);
            _profileArrived();
          },
          onError: (Object e) {
            debugPrint('Account profile could not be read: $e');
            _profileArrived();
          },
        );
    unawaited(_recordSignIn(user));
  }

  void _profileArrived() {
    _profileTimer?.cancel();
    _profileKnown = true;
    notifyListeners();
  }

  /// In the browser, closes the app the moment Pro runs out.
  void _watchProEnd(DateTime? until) {
    _proEnds?.cancel();
    if (!onWeb || until == null) return;
    final left = until.difference(_now());
    // Timers can't wait longer than this; a session is never that long.
    const longest = Duration(days: 24);
    if (left.isNegative || left >= longest) return;
    _proEnds = Timer(left, notifyListeners);
  }

  Future<void> _recordSignIn(AppUser user) async {
    try {
      await _accounts.recordSignIn(user);
    } on Exception catch (e) {
      // Retried on the next sign-in; the app works without it.
      debugPrint('Sign-in could not be recorded: $e');
    }
  }

  Future<void> signOut() => _auth.signOut();

  @override
  void dispose() {
    _profileTimer?.cancel();
    _proEnds?.cancel();
    unawaited(_profileSubscription?.cancel());
    super.dispose();
  }
}
