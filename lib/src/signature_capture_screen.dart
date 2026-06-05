import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image/image.dart' as img;
import 'package:signature/signature.dart';

const _nemsuBlue = Color(0xFF183C96);
const _nemsuBlueDeep = Color(0xFF102B6A);
const _nemsuInk = Color(0xFF10203A);

class SignatureCaptureScreen extends StatefulWidget {
  const SignatureCaptureScreen({super.key});

  @override
  State<SignatureCaptureScreen> createState() => _SignatureCaptureScreenState();
}

class _SignatureCaptureScreenState extends State<SignatureCaptureScreen> {
  late SignatureController _controller;
  double _penThickness = 3.0;
  final List<List<Point>> _undoStack = [];

  static const _thicknessOptions = [
    (label: 'Fine', value: 2.0),
    (label: 'Medium', value: 3.5),
    (label: 'Bold', value: 5.5),
  ];

  @override
  void initState() {
    super.initState();
    _controller = _createController(_penThickness);
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  SignatureController _createController(double strokeWidth) {
    return SignatureController(
      penStrokeWidth: strokeWidth,
      penColor: Colors.black,
      exportBackgroundColor: Colors.transparent,
    );
  }

  void _changePenThickness(double thickness) {
    if (thickness == _penThickness) return;
    // Save current points before switching
    final currentPoints = List<Point>.from(_controller.points);
    _controller.dispose();
    _penThickness = thickness;
    _controller = _createController(thickness);
    // Restore points
    for (final p in currentPoints) {
      _controller.addPoint(p);
    }
    setState(() {});
  }

  void _undoLastStroke() {
    if (_controller.isEmpty) return;
    final points = List<Point>.from(_controller.points);

    // Find the last stroke boundary (a point with NaN offset)
    var lastBoundary = -1;
    for (var i = points.length - 1; i >= 0; i--) {
      final offset = points[i].offset;
      if (offset.dx.isNaN || offset.dy.isNaN) {
        lastBoundary = i;
        break;
      }
    }

    if (lastBoundary > 0) {
      _undoStack.add(points.sublist(lastBoundary));
      _controller.clear();
      for (final p in points.sublist(0, lastBoundary)) {
        _controller.addPoint(p);
      }
    } else {
      // Only one stroke — remove it all
      _undoStack.add(points);
      _controller.clear();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  Future<void> _saveSignature() async {
    if (_controller.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please create the student signature.'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: _nemsuBlueDeep,
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();

    try {
      final rawBytes = await _controller.toPngBytes(width: 720, height: 240);
      if (!mounted || rawBytes == null) {
        return;
      }

      Navigator.of(context).pop(_trimSignaturePng(rawBytes));
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('The signature could not be saved.'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  Uint8List _trimSignaturePng(Uint8List rawBytes) {
    final decoded = img.decodePng(rawBytes);
    if (decoded == null) {
      return rawBytes;
    }

    var left = decoded.width;
    var top = decoded.height;
    var right = -1;
    var bottom = -1;

    for (var y = 0; y < decoded.height; y++) {
      for (var x = 0; x < decoded.width; x++) {
        if (decoded.getPixel(x, y).a > 10) {
          if (x < left) left = x;
          if (y < top) top = y;
          if (x > right) right = x;
          if (y > bottom) bottom = y;
        }
      }
    }

    if (right < left || bottom < top) {
      return rawBytes;
    }

    const horizontalPadding = 28;
    const topPadding = 10;
    const bottomPadding = 18;

    final cropLeft = (left - horizontalPadding).clamp(0, decoded.width - 1);
    final cropTop = (top - topPadding).clamp(0, decoded.height - 1);
    final cropRight = (right + horizontalPadding).clamp(0, decoded.width - 1);
    final cropBottom = (bottom + bottomPadding).clamp(0, decoded.height - 1);

    final cropped = img.copyCrop(
      decoded,
      x: cropLeft,
      y: cropTop,
      width: (cropRight - cropLeft + 1).clamp(1, decoded.width),
      height: (cropBottom - cropTop + 1).clamp(1, decoded.height),
    );

    return Uint8List.fromList(img.encodePng(cropped));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FB),
      appBar: AppBar(
        title: Text(
          'Student Signature',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.white,
        foregroundColor: _nemsuInk,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: Border(
          bottom: BorderSide(
            color: _nemsuBlue.withValues(alpha: 0.12),
            width: 1,
          ),
        ),
        actions: [
          // Undo
          IconButton(
            onPressed: _controller.isEmpty ? null : _undoLastStroke,
            icon: const Icon(Icons.undo_rounded),
            tooltip: 'Undo last stroke',
            color: _nemsuBlue,
          ),
          // Clear
          TextButton.icon(
            onPressed: () {
              _controller.clear();
              _undoStack.clear();
              setState(() {});
            },
            icon: const Icon(Icons.clear_rounded),
            label: Text(
              'Clear',
              style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
            ),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFEF4444),
            ),
          ),
          const SizedBox(width: 6),
          FilledButton.icon(
            onPressed: _saveSignature,
            icon: const Icon(Icons.check_rounded),
            label: Text(
              'Use Signature',
              style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: _nemsuBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Pen thickness selector
              LayoutBuilder(
                builder: (context, constraints) {
                  final canShowHintInline = constraints.maxWidth >= 980;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Text(
                              'Pen:',
                              style: GoogleFonts.montserrat(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF475569),
                              ),
                            ),
                          ),
                          ..._thicknessOptions.map((opt) {
                            final selected = _penThickness == opt.value;
                            return ChoiceChip(
                              labelPadding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 18,
                                    height: opt.value,
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? Colors.white
                                          : _nemsuInk,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    opt.label,
                                    style: GoogleFonts.montserrat(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: selected
                                          ? Colors.white
                                          : _nemsuInk,
                                    ),
                                  ),
                                ],
                              ),
                              selected: selected,
                              selectedColor: _nemsuBlue,
                              backgroundColor: Colors.white,
                              side: BorderSide(
                                color: selected
                                    ? _nemsuBlue
                                    : const Color(0xFFCBD5E1),
                              ),
                              showCheckmark: false,
                              onSelected: (_) => _changePenThickness(opt.value),
                            );
                          }),
                          if (canShowHintInline)
                            Padding(
                              padding: const EdgeInsets.only(left: 12),
                              child: Text(
                                'Sign in landscape for more space',
                                style: GoogleFonts.montserrat(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF94A3B8),
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (!canShowHintInline) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Sign in landscape for more space',
                          style: GoogleFonts.montserrat(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              // Signature pad
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                    boxShadow: [
                      BoxShadow(
                        color: _nemsuBlue.withValues(alpha: 0.06),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(23),
                    child: Stack(
                      children: [
                        // Baseline guide
                        Positioned(
                          left: 40,
                          right: 40,
                          bottom: 40,
                          child: Container(
                            height: 1.5,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  const Color(0xFFCBD5E1),
                                  const Color(0xFFCBD5E1),
                                  Colors.transparent,
                                ],
                                stops: const [0.0, 0.15, 0.85, 1.0],
                              ),
                            ),
                          ),
                        ),
                        // X mark on baseline
                        Positioned(
                          left: 50,
                          bottom: 28,
                          child: Text(
                            '✕',
                            style: TextStyle(
                              fontSize: 18,
                              color: const Color(0xFFCBD5E1),
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                        ),
                        Signature(
                          controller: _controller,
                          backgroundColor: Colors.transparent,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (Platform.isAndroid || Platform.isIOS) ...[
                const SizedBox(height: 12),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 16,
                      color: const Color(0xFF94A3B8),
                    ),
                    Text(
                      'Tip: sign using one continuous stroke for the cleanest preview.',
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
