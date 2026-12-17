import 'package:camera/camera.dart';
import 'package:egrado/services/sheet_reader.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The live camera could not be used: no permission, no camera, or a
/// platform (web, desktop) without a live grey feed.
class CameraUnavailableException implements Exception {
  const CameraUnavailableException({required this.permissionDenied});

  final bool permissionDenied;
}

/// Opens the camera for the live viewfinder.
abstract interface class SheetCameras {
  /// Starts the back camera; every frame goes to [onFrame] as brightness
  /// only. Throws [CameraUnavailableException].
  Future<SheetCamera> open(void Function(GreyFrame frame) onFrame);
}

/// A running camera. [close] it when the page goes away or the app is
/// put in the background.
abstract interface class SheetCamera {
  /// What the camera sees, filling its box (edges cropped as needed).
  Widget preview();

  /// Turns the phone's light on or off. Returns false when it has none.
  Future<bool> setTorch({required bool on});

  Future<void> close();
}

class DeviceSheetCameras implements SheetCameras {
  const DeviceSheetCameras();

  @override
  Future<SheetCamera> open(void Function(GreyFrame frame) onFrame) async {
    // The browser's camera gives no grey frames to read.
    if (kIsWeb) {
      throw const CameraUnavailableException(permissionDenied: false);
    }
    CameraController? controller;
    try {
      final cameras = await availableCameras();
      final back =
          cameras
              .where((c) => c.lensDirection == CameraLensDirection.back)
              .firstOrNull ??
          cameras.firstOrNull;
      if (back == null) {
        throw const CameraUnavailableException(permissionDenied: false);
      }
      // 1280×720 frames give about 4 pixels per millimetre of paper when
      // the sheet fills the view: plenty for 5 mm bubbles, and quick.
      controller = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await controller.initialize();
      await controller.startImageStream((image) {
        // The first plane of YUV is brightness alone.
        final plane = image.planes.first;
        onFrame(
          GreyFrame(
            bytes: plane.bytes,
            width: image.width,
            height: image.height,
            rowStride: plane.bytesPerRow,
          ),
        );
      });
      return _DeviceSheetCamera(controller);
    } on CameraException catch (e) {
      await controller?.dispose();
      final code = e.code.toLowerCase();
      throw CameraUnavailableException(
        permissionDenied:
            code.contains('denied') || code.contains('restricted'),
      );
    } on MissingPluginException {
      await controller?.dispose();
      throw const CameraUnavailableException(permissionDenied: false);
    } on PlatformException {
      await controller?.dispose();
      throw const CameraUnavailableException(permissionDenied: false);
    }
  }
}

class _DeviceSheetCamera implements SheetCamera {
  _DeviceSheetCamera(this._controller);

  final CameraController _controller;

  @override
  Widget preview() {
    // The preview size is given sideways (landscape); upright it swaps.
    final size = _controller.value.previewSize ?? const Size(1280, 720);
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: size.shortestSide,
          height: size.longestSide,
          child: CameraPreview(_controller),
        ),
      ),
    );
  }

  @override
  Future<bool> setTorch({required bool on}) async {
    try {
      await _controller.setFlashMode(on ? FlashMode.torch : FlashMode.off);
      return true;
    } on CameraException {
      return false;
    }
  }

  @override
  Future<void> close() async {
    try {
      if (_controller.value.isStreamingImages) {
        await _controller.stopImageStream();
      }
    } on CameraException {
      // Closing anyway.
    }
    await _controller.dispose();
  }
}
