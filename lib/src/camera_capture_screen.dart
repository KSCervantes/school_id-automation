import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CameraCaptureScreen extends StatefulWidget {
  const CameraCaptureScreen({super.key});

  @override
  State<CameraCaptureScreen> createState() => _CameraCaptureScreenState();
}

class _CameraCaptureScreenState extends State<CameraCaptureScreen>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  bool _isLoading = true;
  bool _isCapturing = false;
  String? _errorMessage;
  FlashMode _flashMode = FlashMode.off;
  int? _countdownValue;
  late final AnimationController _bracketAnim;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bracketAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    unawaited(_initializeCamera());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _bracketAnim.dispose();
    final controller = _controller;
    _controller = null;
    controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      unawaited(controller.dispose());
      _controller = null;
    } else if (state == AppLifecycleState.resumed) {
      unawaited(_initializeCamera());
    }
  }

  Future<void> _initializeCamera({CameraDescription? preferredCamera}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw CameraException('NoCamera', 'No camera is available.');
      }

      _cameras = cameras;
      final selectedCamera =
          preferredCamera ??
          cameras
              .where(
                (camera) => camera.lensDirection == CameraLensDirection.front,
              )
              .cast<CameraDescription?>()
              .firstWhere((_) => true, orElse: () => null) ??
          cameras.first;

      await _controller?.dispose();

      final controller = CameraController(
        selectedCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      await controller.lockCaptureOrientation(DeviceOrientation.portraitUp);
      await controller.setFlashMode(_flashMode);

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
        _isLoading = false;
      });
    } on CameraException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.description ?? error.code;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleCamera() async {
    final current = _controller?.description;
    if (current == null || _cameras.length < 2) {
      return;
    }

    final currentIndex = _cameras.indexWhere(
      (camera) => camera.name == current.name,
    );
    final nextIndex = (currentIndex + 1) % _cameras.length;
    await _initializeCamera(preferredCamera: _cameras[nextIndex]);
  }

  Future<void> _cycleFlash() async {
    final modes = [FlashMode.off, FlashMode.auto, FlashMode.always];
    final nextIndex = (modes.indexOf(_flashMode) + 1) % modes.length;
    _flashMode = modes[nextIndex];
    await _controller?.setFlashMode(_flashMode);
    setState(() {});
  }

  IconData get _flashIcon {
    switch (_flashMode) {
      case FlashMode.off:
        return Icons.flash_off_rounded;
      case FlashMode.auto:
        return Icons.flash_auto_rounded;
      case FlashMode.always:
        return Icons.flash_on_rounded;
      default:
        return Icons.flash_off_rounded;
    }
  }

  String get _flashLabel {
    switch (_flashMode) {
      case FlashMode.off:
        return 'Off';
      case FlashMode.auto:
        return 'Auto';
      case FlashMode.always:
        return 'On';
      default:
        return 'Off';
    }
  }

  Future<void> _startCountdownCapture() async {
    if (_isLoading || _isCapturing || _countdownValue != null) return;

    for (var i = 3; i >= 1; i--) {
      if (!mounted) return;
      setState(() => _countdownValue = i);
      HapticFeedback.lightImpact();
      await Future.delayed(const Duration(seconds: 1));
    }
    if (!mounted) return;
    setState(() => _countdownValue = null);
    await _capture();
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _isCapturing) {
      return;
    }

    setState(() {
      _isCapturing = true;
    });

    HapticFeedback.mediumImpact();

    try {
      final file = await controller.takePicture();
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(file);
    } on CameraException {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Capture failed. Please try again.')),
      );
      setState(() {
        _isCapturing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF030712),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                  const Expanded(
                    child: Text(
                      'Center the face. The app will handle the crop and white background.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _isLoading ? null : _toggleCamera,
                    icon: const Icon(
                      Icons.flip_camera_ios_rounded,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(color: Colors.black),
                    child: _buildCameraBody(),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
              child: Column(
                children: [
                  const Text(
                    'Keep one face visible with the shoulders included.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Flash toggle
                      _CameraActionButton(
                        icon: _flashIcon,
                        label: _flashLabel,
                        onPressed: _isLoading ? null : _cycleFlash,
                      ),
                      // Shutter
                      GestureDetector(
                        onTap: _isLoading || _countdownValue != null
                            ? null
                            : _capture,
                        child: Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF1D4ED8),
                              width: 4,
                            ),
                          ),
                          padding: const EdgeInsets.all(8),
                          child: Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                            child: _isCapturing
                                ? const Padding(
                                    padding: EdgeInsets.all(22),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 3,
                                    ),
                                  )
                                : const Icon(
                                    Icons.camera_alt_rounded,
                                    size: 32,
                                    color: Color(0xFF1E3A8A),
                                  ),
                          ),
                        ),
                      ),
                      // Timer
                      _CameraActionButton(
                        icon: Icons.timer_rounded,
                        label: '3s',
                        onPressed: _isLoading || _countdownValue != null
                            ? null
                            : _startCountdownCapture,
                      ),
                      // Switch
                      _CameraActionButton(
                        icon: Icons.cameraswitch_rounded,
                        label: 'Switch',
                        onPressed: _isLoading ? null : _toggleCamera,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF1D4ED8)),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.videocam_off_rounded,
                  color: Colors.white54,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => _initializeCamera(),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF1D4ED8),
                ),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const Center(
        child: Text(
          'Camera unavailable.',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: controller.value.previewSize?.height ?? 720,
            height: controller.value.previewSize?.width ?? 1280,
            child: CameraPreview(controller),
          ),
        ),
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _bracketAnim,
            builder: (context, _) {
              return CustomPaint(
                painter: _BracketGuidePainter(
                  breathe: _bracketAnim.value,
                ),
              );
            },
          ),
        ),
        if (_countdownValue != null)
          Center(
            child: TweenAnimationBuilder<double>(
              key: ValueKey(_countdownValue),
              tween: Tween(begin: 1.5, end: 1.0),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) {
                return Transform.scale(
                  scale: scale,
                  child: child,
                );
              },
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$_countdownValue',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 52,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CameraActionButton extends StatelessWidget {
  const _CameraActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Opacity(
        opacity: onPressed == null ? 0.4 : 1.0,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white24),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Animated corner-bracket guide overlay instead of the old oval.
class _BracketGuidePainter extends CustomPainter {
  _BracketGuidePainter({required this.breathe});

  final double breathe;

  @override
  void paint(Canvas canvas, Size size) {
    // Semi-transparent overlay
    final overlay = Path()..addRect(Offset.zero & size);
    final breatheScale = 1.0 + (breathe * 0.012);
    final guideW = size.width * 0.66 * breatheScale;
    final guideH = size.height * 0.72 * breatheScale;
    final guideRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: guideW,
      height: guideH,
    );
    final rr = RRect.fromRectAndRadius(guideRect, const Radius.circular(24));
    final guide = Path()..addRRect(rr);

    canvas.drawPath(
      Path.combine(PathOperation.difference, overlay, guide),
      Paint()..color = Colors.black.withValues(alpha: 0.55),
    );

    // Corner brackets
    final bracketPaint = Paint()
      ..color = const Color(0xFF60A5FA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    const bracketLen = 30.0;
    const r = 24.0;

    // Top-left
    canvas.drawPath(
      _cornerPath(guideRect.left, guideRect.top, bracketLen, r, topLeft: true),
      bracketPaint,
    );
    // Top-right
    canvas.drawPath(
      _cornerPath(guideRect.right, guideRect.top, bracketLen, r,
          topRight: true),
      bracketPaint,
    );
    // Bottom-left
    canvas.drawPath(
      _cornerPath(guideRect.left, guideRect.bottom, bracketLen, r,
          bottomLeft: true),
      bracketPaint,
    );
    // Bottom-right
    canvas.drawPath(
      _cornerPath(guideRect.right, guideRect.bottom, bracketLen, r,
          bottomRight: true),
      bracketPaint,
    );

    // Center crosshair (subtle)
    final crossPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..strokeWidth = 1;
    final cx = size.width / 2;
    final cy = size.height / 2;
    canvas.drawLine(Offset(cx - 14, cy), Offset(cx + 14, cy), crossPaint);
    canvas.drawLine(Offset(cx, cy - 14), Offset(cx, cy + 14), crossPaint);
  }

  Path _cornerPath(
    double x,
    double y,
    double len,
    double radius, {
    bool topLeft = false,
    bool topRight = false,
    bool bottomLeft = false,
    bool bottomRight = false,
  }) {
    final path = Path();
    if (topLeft) {
      path.moveTo(x, y + len);
      path.lineTo(x, y + radius);
      path.quadraticBezierTo(x, y, x + radius, y);
      path.lineTo(x + len, y);
    } else if (topRight) {
      path.moveTo(x - len, y);
      path.lineTo(x - radius, y);
      path.quadraticBezierTo(x, y, x, y + radius);
      path.lineTo(x, y + len);
    } else if (bottomLeft) {
      path.moveTo(x, y - len);
      path.lineTo(x, y - radius);
      path.quadraticBezierTo(x, y, x + radius, y);
      path.lineTo(x + len, y);
    } else if (bottomRight) {
      path.moveTo(x - len, y);
      path.lineTo(x - radius, y);
      path.quadraticBezierTo(x, y, x, y - radius);
      path.lineTo(x, y - len);
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant _BracketGuidePainter old) =>
      old.breathe != breathe;
}
