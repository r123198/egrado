import 'package:meta/meta.dart';

/// The signed-in teacher.
@immutable
class AppUser {
  const AppUser({
    required this.uid,
    this.displayName,
    this.email,
    this.usesPassword = false,
  });

  final String uid;
  final String? displayName;
  final String? email;

  /// Signs in with email and password rather than Google, so confirming
  /// who they are takes their password.
  final bool usesPassword;

  /// What to call the teacher on screen.
  String get greetingName {
    final name = displayName?.trim();
    if (name != null && name.isNotEmpty) return name.split(' ').first;
    return email?.split('@').first ?? 'Teacher';
  }
}
