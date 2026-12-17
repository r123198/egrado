import 'dart:async';

import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/data/repositories/result_repository.dart';
import 'package:egrado/services/sheet_camera.dart';
import 'package:egrado/services/sheet_reader.dart';
import 'package:egrado/ui/core/navigation.dart';
import 'package:egrado/ui/scan/camera_scan_view_model.dart';
import 'package:egrado/ui/scan/result_review_view.dart';
import 'package:egrado/ui/scan/scan_session_view.dart';
import 'package:egrado/ui/scan/scanned_paper_sheet.dart';
import 'package:egrado/ui/scan/viewfinder.dart';
import 'package:egrado/ui/score_sheet/score_sheet_view.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

/// Checks papers with the live camera: line the sheet's four corner
/// squares up with the boxes and it is read by itself.
class CameraScanPage extends StatelessWidget {
  const CameraScanPage(this.examId, {super.key});

  final String examId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CameraScanViewModel(
        examId: examId,
        exams: context.read<ExamRepository>(),
        classes: context.read<ClassRepository>(),
        results: context.read<ResultRepository>(),
        reader: context.read<SheetReader>(),
      ),
      child: const _CameraScanView(),
    );
  }
}

class _CameraScanView extends StatefulWidget {
  const _CameraScanView();

  @override
  State<_CameraScanView> createState() => _CameraScanViewState();
}

class _CameraScanViewState extends State<_CameraScanView>
    with WidgetsBindingObserver {
  SheetCamera? _camera;
  CameraUnavailableException? _cameraError;
  bool _isOpening = false;
  bool _isSheetOpen = false;
  bool _isTorchOn = false;

  /// Another page (the score sheet) is on top: the camera stays off.
  bool _isAway = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_openCamera());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_camera?.close());
    super.dispose();
  }

  /// The camera is let go while the app is in the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        if (_camera == null && _cameraError == null && !_isAway) {
          unawaited(_openCamera());
        }
      case AppLifecycleState.inactive || AppLifecycleState.paused:
        final camera = _camera;
        if (camera == null) return;
        setState(() {
          _camera = null;
          _isTorchOn = false;
        });
        unawaited(camera.close());
      case AppLifecycleState.detached || AppLifecycleState.hidden:
        break;
    }
  }

  Future<void> _openCamera() async {
    if (_isOpening) return;
    _isOpening = true;
    final viewModel = context.read<CameraScanViewModel>();
    final cameras = context.read<SheetCameras>();
    try {
      final camera = await cameras.open((f) => unawaited(viewModel.onFrame(f)));
      if (!mounted || _isAway) return unawaited(camera.close());
      setState(() => _camera = camera);
    } on CameraUnavailableException catch (e) {
      if (mounted) setState(() => _cameraError = e);
    } finally {
      _isOpening = false;
    }
  }

  Future<void> _toggleTorch() async {
    final camera = _camera;
    if (camera == null) return;
    final on = !_isTorchOn;
    if (await camera.setTorch(on: on)) {
      if (mounted) setState(() => _isTorchOn = on);
    } else if (mounted) {
      showMessage(context, 'This phone has no light to turn on.');
    }
  }

  void _usePhotos() {
    final examId = context.read<CameraScanViewModel>().examId;
    unawaited(
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ScanSessionPage(examId)),
      ),
    );
  }

  /// Opens the score sheet at this test's term. The camera is let go
  /// meanwhile, so no paper is read behind it, and comes back after.
  Future<void> _seeGrades() async {
    final exam = context.read<CameraScanViewModel>().exam;
    if (exam == null) return;
    final tag = exam.gradeTag;
    if (tag == null) {
      return showMessage(
        context,
        "This test isn't counted. Set \"Counts toward\" in Test settings.",
      );
    }
    final camera = _camera;
    setState(() {
      _isAway = true;
      _camera = null;
      _isTorchOn = false;
    });
    await camera?.close();
    if (!mounted) return;
    await openFullScreen<void>(
      context,
      ScoreSheetPage(exam.classId, initialPeriod: tag.period),
    );
    _isAway = false;
    if (mounted && _cameraError == null) unawaited(_openCamera());
  }

  /// A paper was read: show it, then act on what the teacher chose.
  Future<void> _showPaper(CameraScanViewModel viewModel) async {
    final paper = viewModel.paper;
    if (_isSheetOpen || paper == null) return;
    _isSheetOpen = true;
    // A buzz tells the teacher the paper was read without looking up.
    unawaited(HapticFeedback.vibrate());
    final choice = await showScannedPaper(context, viewModel);
    _isSheetOpen = false;
    if (!mounted) return;
    switch (choice) {
      case PaperChoice.saved:
        showMessage(context, 'Score saved. Next paper.');
      case PaperChoice.review:
        final outcome = await Navigator.push<ReviewOutcome>(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ResultReviewPage.scanned(viewModel.examId, paper.reading),
          ),
        );
        if (outcome == ReviewOutcome.saved) {
          viewModel.savedElsewhere();
          if (mounted) showMessage(context, 'Score saved. Next paper.');
        } else {
          viewModel.discard();
        }
      case PaperChoice.discard || null:
        viewModel.discard();
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CameraScanViewModel>();
    final exam = viewModel.exam;
    if (viewModel.paper != null && !_isSheetOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_showPaper(viewModel));
      });
    }

    return Scaffold(
      appBar: PageAppBar(
        title: Text(exam?.title ?? 'Scan'),
        actions: [
          if (_camera != null)
            IconButton(
              tooltip: _isTorchOn ? 'Turn light off' : 'Turn light on',
              icon: Icon(
                _isTorchOn ? Icons.flashlight_on : Icons.flashlight_off,
              ),
              onPressed: _toggleTorch,
            ),
          MoreMenu(
            items: [
              MoreMenuItem(
                icon: Icons.photo_library_outlined,
                label: 'Use a saved photo instead',
                onTap: _usePhotos,
              ),
            ],
          ),
        ],
      ),
      body: switch ((_camera, _cameraError)) {
        (_, final error?) => _CameraUnavailable(
          permissionDenied: error.permissionDenied,
          onUsePhotos: _usePhotos,
        ),
        (final camera?, _) => _LiveView(camera: camera),
        (null, null) => const ColoredBox(
          color: AppColors.ink,
          child: Center(child: CircularProgressIndicator()),
        ),
      },
      bottomNavigationBar: _cameraError != null
          ? null
          : PinnedFooter(
              child: OutlinedButton.icon(
                onPressed: _seeGrades,
                icon: const Icon(Icons.edit_note),
                label: const Text('See grades'),
              ),
            ),
    );
  }
}

class _LiveView extends StatefulWidget {
  const _LiveView({required this.camera});

  final SheetCamera camera;

  @override
  State<_LiveView> createState() => _LiveViewState();
}

class _LiveViewState extends State<_LiveView> {
  /// The teacher may close the instructions once they know what to do;
  /// the boxes still turn green when a paper is found.
  bool _isCardShown = true;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CameraScanViewModel>();
    return ColoredBox(
      color: AppColors.ink,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.camera.preview(),
          Viewfinder(isLocked: viewModel.hint == ViewfinderHint.holdStill),
          if (_isCardShown)
            Positioned(
              top: Gap.s,
              left: Gap.m,
              right: Gap.m,
              child: Center(
                child: _InfoCard(
                  viewModel: viewModel,
                  onClose: () => setState(() => _isCardShown = false),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// What to do now; it turns green while a sheet is being read.
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.viewModel, required this.onClose});

  final CameraScanViewModel viewModel;
  final VoidCallback onClose;

  /// Room for the close button, kept on both sides so the text stays
  /// centred.
  static const double _buttonRoom = 44;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final isReading = viewModel.hint == ViewfinderHint.holdStill;
    final (instruction, color) = switch (viewModel.hint) {
      _ when viewModel.isAllChecked => (
        'All papers checked.',
        AppColors.correct,
      ),
      ViewfinderHint.align => (
        'Line up the 4 black corner squares with the boxes',
        AppColors.ink,
      ),
      ViewfinderHint.holdStill => ('Paper found. Hold still…', Colors.white),
      ViewfinderHint.nextPaper => (
        'Put the next paper under the camera',
        AppColors.ink,
      ),
    };
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: Gap.xs),
        decoration: BoxDecoration(
          color: isReading
              ? AppColors.correct
              : AppColors.surface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isReading ? AppColors.correct : AppColors.line,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            const SizedBox(width: _buttonRoom),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  instruction,
                  textAlign: TextAlign.center,
                  style: text.titleMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: _buttonRoom,
              child: IconButton(
                tooltip: 'Close instructions',
                icon: Icon(Icons.close_rounded, color: color),
                onPressed: onClose,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CameraUnavailable extends StatelessWidget {
  const _CameraUnavailable({
    required this.permissionDenied,
    required this.onUsePhotos,
  });

  final bool permissionDenied;
  final VoidCallback onUsePhotos;

  @override
  Widget build(BuildContext context) {
    return PageList(
      top: Gap.xl,
      children: [
        EmptyState(
          icon: Icons.no_photography_outlined,
          title: permissionDenied
              ? 'eGrado may not use the camera'
              : 'The live camera is not available here',
          message: permissionDenied
              ? 'Allow the camera in your phone Settings, or use a photo.'
              : 'You can still check papers from a photo.',
        ),
        const SizedBox(height: Gap.l),
        BigActionButton(
          icon: Icons.photo_camera_outlined,
          label: 'Use a photo instead',
          onPressed: onUsePhotos,
        ),
      ],
    );
  }
}
