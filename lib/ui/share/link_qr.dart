import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:egrado/domain/results_link.dart';
import 'package:egrado/ui/core/messages.dart';
import 'package:egrado/ui/share/share_results_view_model.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// The link as a QR code, big enough to scan off the screen or a
/// projector, and to send as a picture.
class LinkQrPage extends StatelessWidget {
  const LinkQrPage({super.key, required this.link, required this.viewModel});

  final ResultsLink link;
  final ShareResultsViewModel viewModel;

  static const double _maxSize = 420;

  Future<void> _send(BuildContext buttonContext) async {
    final box = buttonContext.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    final sent = await viewModel.shareQr(
      link,
      () => qrPicture(link.url),
      origin: origin,
    );
    if (!sent && buttonContext.mounted) {
      showMessage(buttonContext, Messages.qrFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: PageAppBar(title: const Text('QR code')),
      body: PageList(
        children: [
          Text(
            link.title,
            style: text.headlineMedium,
            textAlign: TextAlign.center,
          ),
          Text(
            link.className,
            style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Gap.m),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxSize),
              child: AspectRatio(
                aspectRatio: 1,
                child: SurfaceCard(
                  child: QrImageView(
                    data: link.url,
                    padding: EdgeInsets.zero,
                    semanticsLabel: 'QR code for ${link.title}',
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: Gap.m),
          Text(
            'Students point their phone camera at this, then type their '
            'Student ID and personal code.',
            style: text.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Gap.m),
          Builder(
            builder: (buttonContext) => FilledButton.icon(
              icon: const Icon(Icons.ios_share),
              label: const Text('Send QR picture'),
              onPressed: () => _send(buttonContext),
            ),
          ),
        ],
      ),
    );
  }
}

/// [data] as a PNG of a QR code, black on white with the white edge
/// scanners need.
Future<Uint8List?> qrPicture(String data) async {
  const size = 1024.0;
  const margin = 112.0;
  final painter = QrPainter(data: data, version: QrVersions.auto);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(
      const Rect.fromLTWH(0, 0, size, size),
      Paint()..color = Colors.white,
    )
    ..translate(margin, margin);
  painter.paint(canvas, const Size.square(size - margin * 2));
  final picture = recorder.endRecording();
  final image = await picture.toImage(size.toInt(), size.toInt());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  return bytes?.buffer.asUint8List();
}
