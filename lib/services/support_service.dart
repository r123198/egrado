import 'package:egrado/services/link_share_service.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Where feedback goes: set at build time with
/// `--dart-define=FEEDBACK_EMAIL=you@example.com`. Without it, feedback
/// opens the share sheet so the teacher can send it any way they like.
const feedbackEmail = String.fromEnvironment('FEEDBACK_EMAIL');

/// The privacy policy, served from `web/legal/` by Firebase Hosting.
final privacyPolicyUrl = Uri.parse(
  'https://egrado-dddb4.web.app/legal/privacy.html',
);

/// The terms of use, served the same way.
final termsUrl = Uri.parse('https://egrado-dddb4.web.app/legal/terms.html');

/// Feedback and the legal pages.
abstract interface class SupportService {
  /// Opens a message to us with [body] already written in.
  Future<void> sendFeedback(String body, {Rect? origin});

  /// Opens the privacy policy in the browser. Returns false if it could
  /// not be opened.
  Future<bool> openPrivacyPolicy();

  /// Opens the terms of use, like [openPrivacyPolicy].
  Future<bool> openTerms();
}

class DeviceSupportService implements SupportService {
  const DeviceSupportService(this._share, {this.email = feedbackEmail});

  final LinkShareService _share;
  final String email;

  @override
  Future<void> sendFeedback(String body, {Rect? origin}) async {
    if (email.isNotEmpty && await _open(feedbackMailto(email, body))) return;
    await _share.share(body, origin: origin);
  }

  @override
  Future<bool> openPrivacyPolicy() => _open(privacyPolicyUrl);

  @override
  Future<bool> openTerms() => _open(termsUrl);

  static Future<bool> _open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    }
  }
}

/// Built by hand, like [mailtoUri]: [Uri]'s own query encoding writes
/// spaces as "+", which email apps show as plus signs.
Uri feedbackMailto(String email, String body) => Uri.parse(
  'mailto:$email'
  '?subject=${Uri.encodeComponent('eGrado feedback')}'
  '&body=${Uri.encodeComponent(body)}',
);
