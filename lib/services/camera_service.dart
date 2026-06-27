import 'package:camera/camera.dart';

/// Lifecycle wrapper around the `camera` package.
///
/// Picks the back-facing camera (falls back to the first available), builds a
/// [CameraController] at [ResolutionPreset.high] with JPEG capture, and exposes
/// [takePicture] for the shutter. The screen owns calling [dispose].
class CameraService {
  CameraController? _controller;
  CameraDescription? _camera;

  /// Whether the controller is initialized and ready to drive a preview.
  bool get isInitialized => _controller?.value.isInitialized ?? false;

  /// The active camera controller, or null if not yet initialized.
  CameraController? get controller => _controller;

  /// Initializes the controller. Returns false if no cameras are available
  /// (e.g. on web/desktop), so the caller can show a fallback view.
  Future<bool> init() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return false;

    // Prefer the back camera; fall back to the first available.
    _camera = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    _controller = CameraController(
      _camera!,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    await _controller!.initialize();
    return true;
  }

  /// Flips between back and front cameras. Returns true on success.
  Future<bool> flip() async {
    if (_camera == null) return false;
    final cameras = await availableCameras();
    final target = _camera!.lensDirection == CameraLensDirection.back
        ? cameras.firstWhere(
            (c) => c.lensDirection == CameraLensDirection.front,
            orElse: () => cameras.first,
          )
        : cameras.firstWhere(
            (c) => c.lensDirection == CameraLensDirection.back,
            orElse: () => cameras.first,
          );

    await _controller?.dispose();
    _camera = target;
    _controller = CameraController(
      target,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    await _controller!.initialize();
    return true;
  }

  /// Captures a still image and returns it as an in-memory [XFile].
  Future<XFile> takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      throw StateError('CameraController not initialized');
    }
    // Pause any active image stream so takePicture() doesn't conflict.
    if (_controller!.value.isStreamingImages) {
      await _controller!.stopImageStream();
    }
    return _controller!.takePicture();
  }

  Future<void> dispose() async {
    await _controller?.dispose();
    _controller = null;
    _camera = null;
  }
}
