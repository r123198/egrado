import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Ways to hand a results link to students.
abstract interface class LinkShareService {
  Future<void> copy(String text);

  /// Opens the device's share menu. [origin] is where it points on iPad.
  Future<void> share(String text, {Rect? origin});

  /// Opens the share menu with a PNG picture, such as a QR code.
  Future<void> sharePicture(
    Uint8List png, {
    required String name,
    Rect? origin,
  });

  /// Opens a new message in the teacher's email app, with the students in
  /// BCC so they don't see each other. False when there is no email app.
  Future<bool> email({
    required List<String> bcc,
    required String subject,
    required String body,
  });
}

class DeviceLinkShareService implements LinkShareService {
  const DeviceLinkShareService();

  @override
  Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));

  @override
  Future<void> share(String text, {Rect? origin}) => SharePlus.instance.share(
    ShareParams(text: text, sharePositionOrigin: origin),
  );

  @override
  Future<void> sharePicture(
    Uint8List png, {
    required String name,
    Rect? origin,
  }) => SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(png, name: '$name.png', mimeType: 'image/png')],
      fileNameOverrides: ['$name.png'],
      sharePositionOrigin: origin,
    ),
  );

  @override
  Future<bool> email({
    required List<String> bcc,
    required String subject,
    required String body,
  }) async {
    try {
      return await launchUrl(
        mailtoUri(bcc: bcc, subject: subject, body: body),
        mode: LaunchMode.externalApplication,
      );
    } on PlatformException {
      return false;
    }
  }
}

/// Built by hand: [Uri]'s own query encoding writes spaces as "+", which
/// email apps show as plus signs.
Uri mailtoUri({
  required List<String> bcc,
  required String subject,
  required String body,
}) => Uri.parse(
  'mailto:?bcc=${bcc.map(Uri.encodeComponent).join(',')}'
  '&subject=${Uri.encodeComponent(subject)}'
  '&body=${Uri.encodeComponent(body)}',
);
