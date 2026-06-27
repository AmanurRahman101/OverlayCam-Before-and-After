import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/haptics.dart';
import '../../core/utils/photo_storage.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../providers/project_provider.dart';
import '../../services/camera_service.dart';

/// Full-screen camera capture with the signature ghost baseline overlay.
///
/// On Android this drives a real [CameraController]; on web/desktop (or when no
/// camera is available) it shows a graceful fallback. Captured JPEGs are saved
/// to the app documents directory and appended via [ProjectProvider.addPhoto].
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key, required this.projectId});

  final int projectId;

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

enum _CameraState { loading, ready, permissionDenied, unsupported, failed }

class _CameraScreenState extends State<CameraScreen> {
  final CameraService _service = CameraService();
  _CameraState _state = _CameraState.loading;
  String? _error;

  double _ghostOpacity = AppConstants.defaultGhostOpacity;
  bool _capturing = false;
  bool _flash = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
      setState(() => _state = _CameraState.unsupported);
      return;
    }

    final status = await Permission.camera.request();
    if (!mounted) return;
    if (status.isDenied || status.isPermanentlyDenied) {
      setState(() => _state = _CameraState.permissionDenied);
      return;
    }

    try {
      final ok = await _service.init();
      if (!mounted) return;
      setState(
          () => _state = ok ? _CameraState.ready : _CameraState.unsupported);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _state = _CameraState.failed;
        _error = e.toString();
      });
    }
  }

  Future<void> _retry() async {
    setState(() {
      _state = _CameraState.loading;
      _error = null;
    });
    await _bootstrap();
  }

  Future<void> _flip() async {
    Haptics.tap();
    try {
      await _service.flip();
      if (mounted) setState(() {});
    } catch (_) {
      // ignore flip failures silently
    }
  }

  Future<void> _capture() async {
    if (_capturing || _state != _CameraState.ready) return;

    setState(() {
      _capturing = true;
      _flash = true;
    });
    await Haptics.confirm();

    try {
      final XFile file = await _service.takePicture();
      final path = await saveCapturedPhoto(file);
      if (!mounted) return;
      await context.read<ProjectProvider>().addPhoto(widget.projectId, path);
      await Future<void>.delayed(const Duration(milliseconds: 180));
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _state = _CameraState.failed;
        _error = e.toString();
        _capturing = false;
        _flash = false;
      });
    }
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppTheme.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          switch (_state) {
            _CameraState.loading => const _LoadingView(),
            _CameraState.unsupported => const _UnsupportedView(),
            _CameraState.permissionDenied => const _PermissionDeniedView(),
            _CameraState.failed => _FailedView(error: _error, onRetry: _retry),
            _CameraState.ready => _CameraView(
                service: _service,
                projectId: widget.projectId,
                ghostOpacity: _ghostOpacity,
                onOpacityChange: (v) {
                  setState(() => _ghostOpacity = v);
                  Haptics.select();
                },
                onCapture: _capture,
                onFlip: _flip,
                onClose: () {
                  Haptics.tap();
                  Navigator.of(context).pop();
                },
                capturing: _capturing,
              ),
          },

          if (_flash)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _flash ? 1 : 0,
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOut,
                  onEnd: () {
                    if (mounted && _flash) setState(() => _flash = false);
                  },
                  child: const ColoredBox(color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ready state
// ---------------------------------------------------------------------------

class _CameraView extends StatelessWidget {
  const _CameraView({
    required this.service,
    required this.projectId,
    required this.ghostOpacity,
    required this.onOpacityChange,
    required this.onCapture,
    required this.onFlip,
    required this.onClose,
    required this.capturing,
  });

  final CameraService service;
  final int projectId;
  final double ghostOpacity;
  final ValueChanged<double> onOpacityChange;
  final VoidCallback onCapture;
  final VoidCallback onFlip;
  final VoidCallback onClose;
  final bool capturing;

  @override
  Widget build(BuildContext context) {
    final baseline =
        context.read<ProjectProvider>().baselinePhotoFor(projectId);
    final hasBaseline = baseline != null && File(baseline.filePath).existsSync();
    final controller = service.controller;

    return SafeArea(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (controller != null && controller.value.isInitialized)
            ClipRect(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: controller.value.previewSize?.height ?? 0,
                  height: controller.value.previewSize?.width ?? 0,
                  child: CameraPreview(controller),
                ),
              ),
            )
          else
            const ColoredBox(color: Colors.black, child: SizedBox.expand()),

          if (hasBaseline)
            Positioned.fill(
              child: Opacity(
                opacity: ghostOpacity,
                child: Image.file(
                  File(baseline.filePath),
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                ),
              ),
            ),

          // Vignette for legible controls.
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.18, 0.82, 1.0],
                    colors: [
                      Colors.black.withValues(alpha: 0.45),
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.55),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Top bar.
          Positioned(
            top: 8,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _CircleButton(icon: Icons.close_rounded, onPressed: onClose),
                if (hasBaseline)
                  _BaselineChip(opacity: ghostOpacity)
                      .animate()
                      .fadeIn(duration: 420.ms, delay: 120.ms)
                      .slideY(
                        begin: 0.04,
                        duration: 420.ms,
                        delay: 120.ms,
                      ),
                _CircleButton(
                    icon: Icons.cameraswitch_rounded, onPressed: onFlip),
              ],
            ),
          ),

          // Bottom controls.
          Positioned(
            left: 0,
            right: 0,
            bottom: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hasBaseline)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: _OpacitySlider(
                      value: ghostOpacity,
                      onChanged: onOpacityChange,
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 420.ms, delay: 120.ms)
                      .slideY(begin: 0.04, duration: 420.ms, delay: 120.ms),
                const SizedBox(height: 16),
                _ShutterButton(onPressed: onCapture, capturing: capturing)
                    .animate()
                    .fadeIn(duration: 420.ms, delay: 200.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onPressed});
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surface.withValues(alpha: 0.6),
      shape: const CircleBorder(
        side: BorderSide(color: AppTheme.gold, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: AppTheme.gold, size: 20),
        ),
      ),
    );
  }
}

class _BaselineChip extends StatelessWidget {
  const _BaselineChip({required this.opacity});
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.gold, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_awesome_rounded,
              size: 14, color: AppTheme.gold),
          const SizedBox(width: 6),
          Text(
            'Ghost ${(opacity * 100).round()}%',
            style: const TextStyle(
              color: AppTheme.onSurface,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _OpacitySlider extends StatelessWidget {
  const _OpacitySlider({required this.value, required this.onChanged});
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.black.withValues(alpha: 0.5),
      radius: 999,
      child: Row(
        children: [
          const Icon(Icons.visibility_outlined,
              color: AppTheme.onSurfaceMuted, size: 18),
          Expanded(
            child: Slider(
              value: value,
              min: 0.0,
              max: 1.0,
              divisions: 100,
              onChanged: onChanged,
            ),
          ),
          const Icon(Icons.visibility_rounded, color: AppTheme.gold, size: 18),
        ],
      ),
    );
  }
}

class _ShutterButton extends StatefulWidget {
  const _ShutterButton({required this.onPressed, required this.capturing});
  final VoidCallback onPressed;
  final bool capturing;

  @override
  State<_ShutterButton> createState() => _ShutterButtonState();
}

class _ShutterButtonState extends State<_ShutterButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final scale = widget.capturing ? 0.9 : (_pressed ? 0.96 : 1.0);
    return AnimatedScale(
      scale: scale,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.capturing ? null : widget.onPressed,
        child: Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.gold,
            border: Border.all(color: AppTheme.onSurface, width: 3),
          ),
          child: widget.capturing
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: Color(0xFF1A140A),
                  ),
                )
              : const Icon(Icons.camera_rounded,
                  color: Color(0xFF1A140A), size: 32),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Non-ready states
// ---------------------------------------------------------------------------

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Static abstract gradient circle.
          SizedBox(
            width: 110,
            height: 110,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.gold.withValues(alpha: 0.4),
                        AppTheme.gold.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.gold,
                  ),
                  child: const Icon(Icons.photo_camera_rounded,
                      color: Color(0xFF1A140A), size: 28),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 600.ms).scale(
                begin: const Offset(0.96, 0.96),
                end: const Offset(1.0, 1.0),
                duration: 600.ms,
                curve: Curves.easeOut,
              ),
          const SizedBox(height: 24),
          Text(
            'Starting camera...',
            style: AppTheme.italic(
              size: 18,
              weight: FontWeight.w500,
              color: AppTheme.mutedText,
            ),
          ).animate().fadeIn(duration: 420.ms, delay: 200.ms),
        ],
      ),
    );
  }
}

class _UnsupportedView extends StatelessWidget {
  const _UnsupportedView();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: GlassCard(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.phone_android_rounded,
                  color: AppTheme.gold, size: 32),
              const SizedBox(height: 20),
              Text(
                'Open on Android',
                style: AppTheme.italic(
                  size: 24,
                  weight: FontWeight.w700,
                  color: AppTheme.onSurface,
                ),
              ).animate().fadeIn(duration: 420.ms, delay: 100.ms).slideY(
                    begin: 0.04,
                    duration: 420.ms,
                    delay: 100.ms,
                  ),
              const SizedBox(height: 10),
              Text(
                'The live camera with the ghost overlay runs on an Android '
                'device or emulator. This preview is web/desktop, where the '
                'native camera path is unavailable.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppTheme.mutedText,
                  height: 1.6,
                ),
              ).animate().fadeIn(duration: 420.ms, delay: 180.ms),
              const SizedBox(height: 24),
              GradientButton(
                label: 'Go back',
                icon: Icons.arrow_back_rounded,
                onPressed: () => Navigator.of(context).pop(),
              ).animate().fadeIn(duration: 420.ms, delay: 260.ms),
            ],
          ),
        ),
      ),
    );
  }
}

class _PermissionDeniedView extends StatelessWidget {
  const _PermissionDeniedView();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: GlassCard(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.no_photography_rounded,
                  color: AppTheme.terracotta, size: 36),
              const SizedBox(height: 18),
              Text(
                'Camera access needed',
                style: AppTheme.italic(
                  size: 24,
                  weight: FontWeight.w700,
                  color: AppTheme.onSurface,
                ),
              ).animate().fadeIn(duration: 420.ms, delay: 100.ms).slideY(
                    begin: 0.04,
                    duration: 420.ms,
                    delay: 100.ms,
                  ),
              const SizedBox(height: 10),
              Text(
                'GhostCam needs the camera to capture your progress photos. '
                'Please grant camera access in settings to continue.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppTheme.mutedText,
                  height: 1.6,
                ),
              ).animate().fadeIn(duration: 420.ms, delay: 180.ms),
              const SizedBox(height: 24),
              GradientButton(
                label: 'Open settings',
                icon: Icons.settings_rounded,
                onPressed: () => openAppSettings(),
              ).animate().fadeIn(duration: 420.ms, delay: 260.ms),
            ],
          ),
        ),
      ),
    );
  }
}

class _FailedView extends StatelessWidget {
  const _FailedView({required this.error, required this.onRetry});
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: GlassCard(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: AppTheme.terracotta, size: 36),
              const SizedBox(height: 16),
              Text(
                "Couldn't start the camera",
                style: AppTheme.italic(
                  size: 22,
                  weight: FontWeight.w700,
                  color: AppTheme.onSurface,
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: 10),
                Text(
                  error!,
                  textAlign: TextAlign.center,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppTheme.mutedText,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              GradientButton(
                label: 'Try again',
                icon: Icons.refresh_rounded,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
