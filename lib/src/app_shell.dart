import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import 'camera_capture_screen.dart';
import 'export_service.dart';
import 'id_cards.dart';
import 'models.dart';
import 'photo_processor.dart';
import 'signature_capture_screen.dart';

const _schoolDisplayName =
    'North Eastern Mindanao State University - Lianga Campus';
const _nemsuBlue = Color(0xFF183C96);
const _nemsuBlueDeep = Color(0xFF102B6A);
const _nemsuGold = Color(0xFFD9A11A);
const _nemsuPaper = Color(0xFFF7F4EE);
const _nemsuInk = Color(0xFF10203A);

// ── Dark mode palette ──
const _darkSurface = Color(0xFF0B1628);
const _darkCard = Color(0xFF111D35);
const _darkCardBorder = Color(0xFF1C2E52);
const _darkText = Color(0xFFE2E8F0);
const _darkSubtext = Color(0xFF94A3B8);

// ── NEMSU Course Programs ──
const _nemsuCourses = [
  'BS in Fisheries',
  'BS in Marine Biology',
  'BS in Environmental Science',
  'BS in Computer Science',
  'BS in Business Administration',
  'BS in Hospitality Management',
  'BS in Education',
  'Bachelor of Elementary Education',
  'Bachelor of Secondary Education',
];

enum WizardStep { information, photo, signature, preview }

class SchoolIdApp extends StatefulWidget {
  const SchoolIdApp({super.key});

  @override
  State<SchoolIdApp> createState() => _SchoolIdAppState();
}

class _SchoolIdAppState extends State<SchoolIdApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lightBase = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: _nemsuBlue),
    );
    final lightText = GoogleFonts.montserratTextTheme(lightBase.textTheme);

    final darkBase = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _nemsuBlue,
        brightness: Brightness.dark,
        surface: _darkSurface,
      ),
    );
    final darkText = GoogleFonts.montserratTextTheme(darkBase.textTheme);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NEMSU Lianga ID Automation',
      themeMode: _themeMode,
      theme: _buildTheme(lightBase, lightText, isDark: false),
      darkTheme: _buildTheme(darkBase, darkText, isDark: true),
      home: SchoolIdHomePage(
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }

  ThemeData _buildTheme(
    ThemeData base,
    TextTheme textTheme, {
    required bool isDark,
  }) {
    final cardColor = isDark ? _darkCard : Colors.white;
    final borderColor = isDark ? _darkCardBorder : const Color(0xFFD8E1F4);
    final scaffoldBg = isDark ? _darkSurface : _nemsuPaper;
    final inkColor = isDark ? _darkText : _nemsuInk;

    return base.copyWith(
      scaffoldBackgroundColor: scaffoldBg,
      colorScheme: base.colorScheme.copyWith(
        primary: _nemsuBlue,
        secondary: _nemsuGold,
        surface: cardColor,
      ),
      textTheme: textTheme.copyWith(
        headlineMedium: GoogleFonts.cormorantGaramond(
          fontSize: 38,
          fontWeight: FontWeight.w700,
          color: inkColor,
        ),
        headlineSmall: GoogleFonts.cormorantGaramond(
          fontSize: 31,
          fontWeight: FontWeight.w700,
          color: inkColor,
        ),
        titleLarge: GoogleFonts.cormorantGaramond(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: inkColor,
        ),
        titleMedium: textTheme.titleMedium?.copyWith(
          color: inkColor,
          fontWeight: FontWeight.w800,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF162040) : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: _nemsuBlue, width: 1.4),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        labelStyle: TextStyle(
          color: isDark ? _darkSubtext : const Color(0xFF5B677C),
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: isDark
              ? BorderSide(color: _darkCardBorder.withValues(alpha: 0.5))
              : BorderSide.none,
        ),
        shadowColor: Colors.black.withValues(alpha: 0.08),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _nemsuBlue,
          foregroundColor: Colors.white,
          textStyle: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: isDark ? const Color(0xFF93B4FF) : _nemsuBlueDeep,
          side: BorderSide(
            color: isDark ? _darkCardBorder : const Color(0xFFBDD0F4),
          ),
          textStyle: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: _nemsuBlueDeep,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ── Recent ID History Entry ──
class _RecentIdEntry {
  _RecentIdEntry({
    required this.studentName,
    required this.studentNumber,
    required this.course,
    required this.generatedAt,
    required this.exportedFiles,
  });

  final String studentName;
  final String studentNumber;
  final String course;
  final DateTime generatedAt;
  final ExportedFiles exportedFiles;
}

class SchoolIdHomePage extends StatefulWidget {
  const SchoolIdHomePage({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<SchoolIdHomePage> createState() => _SchoolIdHomePageState();
}

class _SchoolIdHomePageState extends State<SchoolIdHomePage> {
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _frontPreviewKey = GlobalKey();
  final _backPreviewKey = GlobalKey();
  final _picker = ImagePicker();
  final _scrollController = ScrollController();

  late final TextEditingController _nameController;
  late final TextEditingController _studentNumberController;
  late final TextEditingController _courseController;
  late final TextEditingController _birthDateController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  late final TextEditingController _emergencyNameController;
  late final TextEditingController _emergencyPhoneController;
  late final TextEditingController _emergencyAddressController;

  DateTime? _birthDate;
  ProcessedPhoto? _photo;
  Uint8List? _signaturePreviewBytes;
  ExportedFiles? _exportedFiles;
  WizardStep _currentStep = WizardStep.information;
  bool _isBusy = false;
  bool _hasSeenIntro = false;
  bool _showBackCard = false; // flip toggle
  String _statusMessage =
      'Start with the student information, then continue through photo capture, signature, and final preview.';

  // Recent IDs in-memory history
  final List<_RecentIdEntry> _recentIds = [];

  bool get _supportsMobileVision =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  String get _saveDestinationLabel {
    if (kIsWeb) {
      return 'files';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'Downloads';
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return 'Files';
    }
    return 'files';
  }

  StudentProfile get _profile => StudentProfile(
    fullName: _nameController.text.trim(),
    studentNumber: _studentNumberController.text.trim(),
    course: _courseController.text.trim(),
    birthDate: _birthDate,
    email: _emailController.text.trim(),
    address: _addressController.text.trim(),
    emergencyContactName: _emergencyNameController.text.trim(),
    emergencyContactPhone: _emergencyPhoneController.text.trim(),
    emergencyContactAddress: _emergencyAddressController.text.trim(),
    generatedAt: DateTime.now(),
  );

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _studentNumberController = TextEditingController();
    _courseController = TextEditingController();
    _birthDateController = TextEditingController();
    _emailController = TextEditingController();
    _addressController = TextEditingController();
    _emergencyNameController = TextEditingController();
    _emergencyPhoneController = TextEditingController();
    _emergencyAddressController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _studentNumberController.dispose();
    _courseController.dispose();
    _birthDateController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    _emergencyAddressController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ──────────────────────────────────────────────
  //  Messaging & Dialogs
  // ──────────────────────────────────────────────

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<bool> _showConfirmDialog({
    required String title,
    required String message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    IconData icon = Icons.help_outline_rounded,
    Color iconColor = _nemsuBlue,
  }) async {
    HapticFeedback.mediumImpact();
    final result = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      transitionBuilder: (context, a1, a2, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: a1, curve: Curves.easeOutBack),
          child: FadeTransition(opacity: a1, child: child),
        );
      },
      pageBuilder: (context, animation, secondaryAnimation) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              constraints: const BoxConstraints(maxWidth: 400),
              decoration: BoxDecoration(
                color: isDark ? _darkCard : Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: isDark ? Border.all(color: _darkCardBorder) : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 30,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: iconColor.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: iconColor, size: 36),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: isDark ? _darkText : _nemsuInk,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isDark ? _darkSubtext : const Color(0xFF64748B),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 50,
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context, false),
                              style: OutlinedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                side: BorderSide(
                                  color: isDark
                                      ? _darkCardBorder
                                      : const Color(0xFFE2E8F0),
                                ),
                                foregroundColor: isDark
                                    ? _darkSubtext
                                    : const Color(0xFF64748B),
                                textStyle: GoogleFonts.montserrat(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              child: Text(cancelLabel),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 50,
                            child: FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: FilledButton.styleFrom(
                                backgroundColor: iconColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                textStyle: GoogleFonts.montserrat(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              child: Text(confirmLabel),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    return result ?? false;
  }

  Future<void> _showSuccessDialog({
    required String title,
    required String message,
  }) async {
    HapticFeedback.heavyImpact();
    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 350),
      transitionBuilder: (context, a1, a2, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: a1, curve: Curves.easeOutBack),
          child: FadeTransition(opacity: a1, child: child),
        );
      },
      pageBuilder: (context, animation, secondaryAnimation) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              constraints: const BoxConstraints(maxWidth: 400),
              decoration: BoxDecoration(
                color: isDark ? _darkCard : Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: isDark ? Border.all(color: _darkCardBorder) : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 30,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.elasticOut,
                      builder: (context, value, child) {
                        return Transform.scale(scale: value, child: child);
                      },
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF10B981), Color(0xFF059669)],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFF10B981,
                              ).withValues(alpha: 0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 44,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: isDark ? _darkText : _nemsuInk,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isDark ? _darkSubtext : const Color(0xFF64748B),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          textStyle: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        child: const Text('Done'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _resetForNewStudent() async {
    final confirmed = await _showConfirmDialog(
      title: 'Start New Student?',
      message:
          'This will clear all current data including the photo and signature. Are you sure?',
      confirmLabel: 'Start New',
      cancelLabel: 'Keep Current',
      icon: Icons.refresh_rounded,
      iconColor: const Color(0xFFF59E0B),
    );
    if (!confirmed || !mounted) return;

    setState(() {
      _nameController.clear();
      _studentNumberController.clear();
      _courseController.clear();
      _birthDateController.clear();
      _emailController.clear();
      _addressController.clear();
      _emergencyNameController.clear();
      _emergencyPhoneController.clear();
      _emergencyAddressController.clear();
      _birthDate = null;
      _photo = null;
      _signaturePreviewBytes = null;
      _exportedFiles = null;
      _currentStep = WizardStep.information;
      _hasSeenIntro = false;
      _isBusy = false;
      _showBackCard = false;
      _formKey = GlobalKey<FormState>(); // Reset form state fully
      _statusMessage =
          'Start with the student information, then continue through photo capture, signature, and final preview.';
    });
  }

  // ──────────────────────────────────────────────
  //  Navigation & Step Logic
  // ──────────────────────────────────────────────

  void _goToStep(WizardStep step, {String? statusMessage}) {
    HapticFeedback.selectionClick();
    setState(() {
      _currentStep = step;
      if (statusMessage != null) {
        _statusMessage = statusMessage;
      }
    });
  }

  Future<void> _submitInformation() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      _showMessage('Complete the student information first.');
      return;
    }

    HapticFeedback.mediumImpact();

    setState(() {
      _hasSeenIntro = true;
      _exportedFiles = null;
      _currentStep = WizardStep.photo;
      _statusMessage =
          'Information submitted. Next step: capture or choose the student photo.';
    });
  }

  Future<void> _pickBirthDate() async {
    final selected = await showDatePicker(
      context: context,
      firstDate: DateTime(1980),
      lastDate: DateTime.now(),
      initialDate: _birthDate ?? DateTime(2004),
    );
    if (selected == null) {
      return;
    }

    setState(() {
      _birthDate = selected;
      _birthDateController.text = _profile.formattedBirthDate;
      _exportedFiles = null;
    });
  }

  // ──────────────────────────────────────────────
  //  Photo Capture & Processing
  // ──────────────────────────────────────────────

  Future<void> _openCameraCapture() async {
    if (!_supportsMobileVision) {
      _showMessage(
        'Run the app on Android or iOS to use the automatic camera and ML pipeline.',
      );
      return;
    }

    final capturedFile = await Navigator.of(context).push<XFile>(
      MaterialPageRoute(builder: (_) => const CameraCaptureScreen()),
    );
    if (capturedFile != null) {
      await _processPhoto(capturedFile.path);
    }
  }

  Future<void> _pickFromGallery() async {
    if (!_supportsMobileVision) {
      _showMessage(
        'Run the app on Android or iOS to use the automatic photo processing pipeline.',
      );
      return;
    }

    final selected = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 100,
    );
    if (selected != null) {
      await _processPhoto(selected.path);
    }
  }

  Future<void> _processPhoto(String imagePath) async {
    setState(() {
      _isBusy = true;
      _exportedFiles = null;
      _statusMessage =
          'Processing the photo. The app is centering the face and whitening the background.';
    });

    try {
      final processed = await PhotoProcessor().process(imagePath);
      if (!mounted) {
        return;
      }

      setState(() {
        _photo = processed;
        _currentStep = WizardStep.signature;
        _statusMessage =
            '${processed.feedback} Next step: create the student signature.';
      });

      _showMessage(processed.feedback);
      await _openSignatureCapture(autoAdvanceToPreview: true);
    } on PhotoValidationException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _photo = null;
        _statusMessage = error.message;
      });
      _showMessage(error.message);
    } catch (_) {
      if (!mounted) {
        return;
      }
      const fallback =
          'The photo could not be processed. Please try again with a clearer image.';
      setState(() {
        _photo = null;
        _statusMessage = fallback;
      });
      _showMessage(fallback);
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  // ──────────────────────────────────────────────
  //  Signature Capture
  // ──────────────────────────────────────────────

  Future<void> _openSignatureCapture({
    bool autoAdvanceToPreview = false,
  }) async {
    final result = await Navigator.of(context).push<Uint8List>(
      MaterialPageRoute(builder: (_) => const SignatureCaptureScreen()),
    );

    if (!mounted) {
      return;
    }

    if (result == null) {
      if (autoAdvanceToPreview) {
        setState(() {
          _currentStep = WizardStep.signature;
          _statusMessage =
              'Photo is ready. Create the student signature to continue.';
        });
      }
      return;
    }

    setState(() {
      _signaturePreviewBytes = result;
      _exportedFiles = null;
      _currentStep = WizardStep.preview;
      _statusMessage =
          'Signature saved successfully. Review the final card preview.';
    });
  }

  // ──────────────────────────────────────────────
  //  Export & Share
  // ──────────────────────────────────────────────

  Future<ExportedFiles?> _generateIdFiles({bool reuseExisting = true}) async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      _goToStep(
        WizardStep.information,
        statusMessage:
            'Review the student information before generating the ID.',
      );
      _showMessage('Complete the student information first.');
      return null;
    }
    if (_photo == null) {
      _goToStep(
        WizardStep.photo,
        statusMessage:
            'Capture or choose the student photo before generating the ID.',
      );
      _showMessage('Capture or select a photo first.');
      return null;
    }
    if (_signaturePreviewBytes == null) {
      _goToStep(
        WizardStep.signature,
        statusMessage: 'Create the student signature before generating the ID.',
      );
      _showMessage('Please create the student signature first.');
      return null;
    }
    if (reuseExisting && _exportedFiles != null) {
      return _exportedFiles;
    }

    setState(() {
      _isBusy = true;
      _statusMessage =
          'Rendering the front and back cards and saving them to $_saveDestinationLabel...';
    });

    final originalPreviewSide = _showBackCard;
    try {
      await _showPreviewSide(false);
      final frontBytes = await _captureAsPng(_frontPreviewKey);
      await _showPreviewSide(true);
      final backBytes = await _captureAsPng(_backPreviewKey);
      final exported = await ExportService().export(
        profile: _profile,
        frontBytes: frontBytes,
        backBytes: backBytes,
      );

      if (!mounted) {
        return null;
      }

      // Add to recent history
      _recentIds.insert(
        0,
        _RecentIdEntry(
          studentName: _profile.fullName,
          studentNumber: _profile.studentNumber,
          course: _profile.course,
          generatedAt: DateTime.now(),
          exportedFiles: exported,
        ),
      );
      if (_recentIds.length > 20) _recentIds.removeLast();

      setState(() {
        _exportedFiles = exported;
        _statusMessage =
            'ID saved successfully. Front, back, and PDF copies were written to $_saveDestinationLabel.';
      });
      return exported;
    } catch (_) {
      if (!mounted) {
        return null;
      }
      const fallback =
          'Saving failed. Try again after the previews finish rendering.';
      setState(() {
        _statusMessage = fallback;
      });
      _showMessage(fallback);
      return null;
    } finally {
      if (mounted) {
        setState(() {
          _showBackCard = originalPreviewSide;
          _isBusy = false;
        });
        await WidgetsBinding.instance.endOfFrame;
      }
    }
  }

  Future<void> _generateAndSaveId() async {
    final confirmed = await _showConfirmDialog(
      title: 'Generate Student ID',
      message:
          'This will render and save the front card, back card, and PDF to your $_saveDestinationLabel folder.',
      confirmLabel: 'Generate',
      cancelLabel: 'Cancel',
      icon: Icons.download_rounded,
    );
    if (!confirmed) return;

    final exported = await _generateIdFiles();
    if (exported != null && mounted) {
      await _showSuccessDialog(
        title: 'ID Generated Successfully!',
        message:
            'Front PNG, Back PNG, and PDF have been saved to $_saveDestinationLabel.',
      );
    }
  }

  Rect? _shareOriginRect(BuildContext context) {
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) {
      return null;
    }
    return renderBox.localToGlobal(Offset.zero) & renderBox.size;
  }

  Future<void> _shareId(BuildContext context) async {
    final shareOrigin = _shareOriginRect(context);
    final confirmed = await _showConfirmDialog(
      title: 'Share Student ID',
      message: 'Share the generated front card, back card, and PDF.',
      confirmLabel: 'Share',
      cancelLabel: 'Cancel',
      icon: Icons.share_rounded,
    );
    if (!confirmed) return;

    final exported = await _generateIdFiles();
    if (exported == null || !mounted) {
      return;
    }

    try {
      final files = <XFile>[];
      if (!kIsWeb) {
        files.add(XFile(exported.frontPath));
        files.add(XFile(exported.backPath));
        files.add(XFile(exported.pdfPath));
      }

      await SharePlus.instance.share(
        ShareParams(
          title: 'Share Student ID',
          text:
              'North Eastern Mindanao State University - Lianga Campus student ID export',
          files: files.isNotEmpty
              ? files
              : [
                  XFile.fromData(
                    exported.pdfBytes,
                    mimeType: 'application/pdf',
                  ),
                ],
          fileNameOverrides: files.isNotEmpty ? null : [exported.pdfFileName],
          sharePositionOrigin: shareOrigin,
        ),
      );
    } catch (_) {
      _showMessage('Sharing the generated ID failed.');
    }
  }

  Future<Uint8List> _captureAsPng(GlobalKey key) async {
    await WidgetsBinding.instance.endOfFrame;

    final renderObject = key.currentContext?.findRenderObject();
    if (renderObject is! RenderRepaintBoundary || !renderObject.attached) {
      throw StateError('Preview is not ready.');
    }

    if (renderObject.debugNeedsPaint) {
      await WidgetsBinding.instance.endOfFrame;
    }

    final image = await renderObject.toImage(pixelRatio: 3);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw StateError('Preview export failed.');
    }
    return byteData.buffer.asUint8List();
  }

  Future<void> _showPreviewSide(bool showBackCard) async {
    if (!mounted) {
      return;
    }

    if (_showBackCard != showBackCard) {
      setState(() {
        _showBackCard = showBackCard;
      });
    }

    await WidgetsBinding.instance.endOfFrame;
    await Future<void>.delayed(const Duration(milliseconds: 220));
    await WidgetsBinding.instance.endOfFrame;
  }

  // ──────────────────────────────────────────────
  //  Recent IDs Bottom Sheet
  // ──────────────────────────────────────────────

  void _showRecentIds() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? _darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.5,
          minChildSize: 0.3,
          maxChildSize: 0.8,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark
                            ? _darkCardBorder
                            : const Color(0xFFD1D5DB),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(Icons.history_rounded, color: _nemsuBlue, size: 24),
                      const SizedBox(width: 10),
                      Text(
                        'Recent IDs',
                        style: GoogleFonts.montserrat(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: isDark ? _darkText : _nemsuInk,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${_recentIds.length} total',
                        style: GoogleFonts.montserrat(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? _darkSubtext
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _recentIds.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.badge_outlined,
                                  size: 48,
                                  color: isDark
                                      ? _darkCardBorder
                                      : const Color(0xFFCBD5E1),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'No IDs generated yet this session.',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? _darkSubtext
                                        : const Color(0xFF94A3B8),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            controller: scrollController,
                            itemCount: _recentIds.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final entry = _recentIds[index];
                              return Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? _darkSurface
                                      : const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isDark
                                        ? _darkCardBorder
                                        : const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: _nemsuBlue.withValues(
                                          alpha: 0.1,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        Icons.badge_rounded,
                                        color: _nemsuBlue,
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            entry.studentName,
                                            style: GoogleFonts.montserrat(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                              color: isDark
                                                  ? _darkText
                                                  : _nemsuInk,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${entry.studentNumber} • ${entry.course}',
                                            style: GoogleFonts.montserrat(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: isDark
                                                  ? _darkSubtext
                                                  : const Color(0xFF64748B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        _shareExportedFiles(
                                          entry.exportedFiles,
                                        );
                                      },
                                      icon: Icon(
                                        Icons.share_rounded,
                                        color: _nemsuBlue,
                                        size: 20,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _shareExportedFiles(ExportedFiles exported) async {
    try {
      final files = <XFile>[];
      if (!kIsWeb) {
        files.add(XFile(exported.frontPath));
        files.add(XFile(exported.backPath));
        files.add(XFile(exported.pdfPath));
      }
      await SharePlus.instance.share(
        ShareParams(
          title: 'Share Student ID',
          files: files.isNotEmpty
              ? files
              : [
                  XFile.fromData(
                    exported.pdfBytes,
                    mimeType: 'application/pdf',
                  ),
                ],
        ),
      );
    } catch (_) {
      _showMessage('Sharing failed.');
    }
  }

  // ──────────────────────────────────────────────
  //  Step Metadata
  // ──────────────────────────────────────────────

  String _stepLabel(WizardStep step) {
    switch (step) {
      case WizardStep.information:
        return 'Information';
      case WizardStep.photo:
        return 'Photo Capture';
      case WizardStep.signature:
        return 'Student Signature';
      case WizardStep.preview:
        return 'Card Preview';
    }
  }

  int _stepNumber(WizardStep step) => WizardStep.values.indexOf(step) + 1;

  double get _progressValue =>
      _stepNumber(_currentStep) / WizardStep.values.length;

  IconData _stepIcon(WizardStep step) {
    switch (step) {
      case WizardStep.information:
        return Icons.badge_rounded;
      case WizardStep.photo:
        return Icons.camera_alt_rounded;
      case WizardStep.signature:
        return Icons.draw_rounded;
      case WizardStep.preview:
        return Icons.credit_card_rounded;
    }
  }

  String _stepHeroTitle(WizardStep step) {
    switch (step) {
      case WizardStep.information:
        return 'Enter the student details';
      case WizardStep.photo:
        return 'Capture the official 2x2 photo';
      case WizardStep.signature:
        return 'Create the student signature';
      case WizardStep.preview:
        return 'Review the final student ID';
    }
  }

  String _stepHeroDescription(WizardStep step) {
    switch (step) {
      case WizardStep.information:
        return 'Start the flow by filling up the student and emergency contact information.';
      case WizardStep.photo:
        return 'Use the built-in camera or gallery and let the app clean the photo automatically.';
      case WizardStep.signature:
        return 'Open the landscape signature pad so the student can sign with more space.';
      case WizardStep.preview:
        return 'Check both sides of the card, fix any typo, then generate or share the final output.';
    }
  }

  // ──────────────────────────────────────────────
  //  Reusable UI Builders
  // ──────────────────────────────────────────────

  Widget _buildPrimaryAction({
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton.icon(
        onPressed: onPressed != null
            ? () {
                HapticFeedback.lightImpact();
                onPressed();
              }
            : null,
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        icon: Icon(icon),
        label: Text(label),
      ),
    );
  }

  Widget _buildSecondaryAction({
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton.icon(
        onPressed: onPressed != null
            ? () {
                HapticFeedback.lightImpact();
                onPressed();
              }
            : null,
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        icon: Icon(icon),
        label: Text(label),
      ),
    );
  }

  Widget _buildSectionHeader({required String title, required IconData icon}) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _nemsuBlue.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: _nemsuBlue, size: 20),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: GoogleFonts.montserrat(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Theme.of(context).brightness == Brightness.dark
                  ? _darkText
                  : _nemsuInk,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 1.5,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _nemsuBlue.withValues(alpha: 0.25),
                    _nemsuBlue.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────
  //  Brand Header & Status
  // ──────────────────────────────────────────────

  Widget _buildBrandHeader(ThemeData theme) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_nemsuBlueDeep, _nemsuBlue, Color(0xFF2859CC)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.98),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: _nemsuGold.withValues(alpha: 0.7),
                        width: 1.4,
                      ),
                    ),
                    child: Image.asset(
                      'assets/nemsu_app_icon_master.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _nemsuGold.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: _nemsuGold.withValues(alpha: 0.48),
                            ),
                          ),
                          child: Text(
                            'OFFICIAL STUDENT ID WORKFLOW',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'North Eastern Mindanao State University',
                          style: GoogleFonts.cormorantGaramond(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w700,
                            height: 0.96,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Lianga Campus',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: _nemsuGold,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Complete the guided onboarding flow to produce an official-looking front and back school ID ready for download or sharing.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 14,
              height: 54,
              decoration: BoxDecoration(
                color: _nemsuGold,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Current Status',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: _nemsuBlue,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      _statusMessage,
                      key: ValueKey(_statusMessage),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isDark ? _darkText : _nemsuInk,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_isBusy)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(_nemsuBlue),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────
  //  Step Navigator
  // ──────────────────────────────────────────────

  Widget _buildStepNavigator(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [_darkCard, const Color(0xFF0F1A30)]
                : [
                    const Color(0xFFEEF4FF),
                    Colors.white,
                    const Color(0xFFF4F8FF),
                  ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D4ED8),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.center,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(scale: animation, child: child);
                      },
                      child: Icon(
                        _stepIcon(_currentStep),
                        key: ValueKey(_currentStep),
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Step ${_stepNumber(_currentStep)} of ${WizardStep.values.length}',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: const Color(0xFF1D4ED8),
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: Text(
                            _stepHeroTitle(_currentStep),
                            key: ValueKey('title_$_currentStep'),
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? _darkText
                                  : const Color(0xFF0F172A),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: Text(
                            _stepHeroDescription(_currentStep),
                            key: ValueKey('desc_$_currentStep'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: isDark
                                  ? _darkSubtext
                                  : const Color(0xFF475569),
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: _progressValue, end: _progressValue),
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isDark ? _darkSurface : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark
                                ? _darkCardBorder
                                : const Color(0xFFD9E4FF),
                          ),
                        ),
                        child: Text(
                          '${(value * 100).round()}%',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: const Color(0xFF1D4ED8),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: _progressValue),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return LinearProgressIndicator(
                      value: value,
                      minHeight: 10,
                      backgroundColor: isDark
                          ? _darkCardBorder
                          : const Color(0xFFD9E4FF),
                      valueColor: const AlwaysStoppedAnimation(
                        Color(0xFF1D4ED8),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              // Step buttons with connecting lines
              Row(
                children: WizardStep.values.map((step) {
                  final active = step == _currentStep;
                  final completed =
                      WizardStep.values.indexOf(step) <
                      WizardStep.values.indexOf(_currentStep);
                  final enabled =
                      step != WizardStep.preview ||
                      (_photo != null && _signaturePreviewBytes != null);
                  final isLast = step == WizardStep.values.last;

                  return Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: _isBusy || !enabled
                                ? null
                                : () => _goToStep(step),
                            borderRadius: BorderRadius.circular(16),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOutCubic,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? const Color(0xFF1D4ED8)
                                    : completed
                                    ? isDark
                                          ? const Color(0xFF1A2A4A)
                                          : const Color(0xFFE7F0FF)
                                    : isDark
                                    ? _darkSurface
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: active
                                      ? const Color(0xFF1D4ED8)
                                      : completed
                                      ? isDark
                                            ? const Color(0xFF2A3F6A)
                                            : const Color(0xFFBFD4FF)
                                      : isDark
                                      ? _darkCardBorder
                                      : const Color(0xFFE2E8F0),
                                ),
                                boxShadow: active
                                    ? [
                                        BoxShadow(
                                          color: const Color(
                                            0xFF1D4ED8,
                                          ).withValues(alpha: 0.2),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Column(
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: active
                                          ? Colors.white
                                          : completed
                                          ? const Color(0xFF1D4ED8)
                                          : isDark
                                          ? _darkCardBorder
                                          : const Color(0xFFE2E8F0),
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: completed
                                        ? const Icon(
                                            Icons.check_rounded,
                                            size: 14,
                                            color: Colors.white,
                                          )
                                        : Text(
                                            '${_stepNumber(step)}',
                                            style: theme.textTheme.labelMedium
                                                ?.copyWith(
                                                  color: active
                                                      ? const Color(0xFF1D4ED8)
                                                      : isDark
                                                      ? _darkSubtext
                                                      : const Color(0xFF475569),
                                                  fontWeight: FontWeight.w800,
                                                ),
                                          ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _stepLabel(step),
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: active
                                          ? Colors.white
                                          : isDark
                                          ? _darkSubtext
                                          : const Color(0xFF334155),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Connecting line between steps
                        if (!isLast)
                          Container(
                            width: 8,
                            height: 2,
                            color: completed
                                ? const Color(0xFF1D4ED8)
                                : isDark
                                ? _darkCardBorder
                                : const Color(0xFFD9E4FF),
                          ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────
  //  Step 1: Information
  // ──────────────────────────────────────────────

  Widget _buildInformationStep(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Step 1: Student Information',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: isDark ? _darkText : const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Fill in the student details first. After submitting this section, the app moves to photo capture.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isDark ? _darkSubtext : const Color(0xFF475569),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                _schoolDisplayName,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1D4ED8),
                ),
              ),
              const SizedBox(height: 22),
              // ── Personal Details ──
              _buildSectionHeader(
                title: 'Personal Details',
                icon: Icons.person_outline_rounded,
              ),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                onChanged: (_) => setState(() => _exportedFiles = null),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter the student name.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _studentNumberController,
                decoration: const InputDecoration(
                  labelText: 'ID number',
                  prefixIcon: Icon(Icons.numbers_rounded),
                ),
                onChanged: (_) => setState(() => _exportedFiles = null),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter the ID number.'
                    : null,
              ),
              const SizedBox(height: 12),
              // Course autocomplete
              Autocomplete<String>(
                optionsBuilder: (textEditingValue) {
                  if (textEditingValue.text.isEmpty) {
                    return _nemsuCourses;
                  }
                  return _nemsuCourses.where(
                    (c) => c.toLowerCase().contains(
                      textEditingValue.text.toLowerCase(),
                    ),
                  );
                },
                onSelected: (selected) {
                  _courseController.text = selected;
                  setState(() => _exportedFiles = null);
                },
                fieldViewBuilder:
                    (context, controller, focusNode, onSubmitted) {
                      // Sync with our master controller
                      if (controller.text != _courseController.text) {
                        controller.text = _courseController.text;
                      }
                      return TextFormField(
                        controller: controller,
                        focusNode: focusNode,
                        decoration: const InputDecoration(
                          labelText: 'Course',
                          prefixIcon: Icon(Icons.school_outlined),
                          suffixIcon: Icon(Icons.arrow_drop_down_rounded),
                        ),
                        onChanged: (value) {
                          _courseController.text = value;
                          setState(() => _exportedFiles = null);
                        },
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Enter the course.'
                            : null,
                      );
                    },
                optionsViewBuilder: (context, onSelected, options) {
                  return Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      elevation: 8,
                      borderRadius: BorderRadius.circular(16),
                      color: isDark ? _darkCard : Colors.white,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxHeight: 240,
                          maxWidth: 380,
                        ),
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shrinkWrap: true,
                          itemCount: options.length,
                          itemBuilder: (context, index) {
                            final option = options.elementAt(index);
                            return InkWell(
                              onTap: () => onSelected(option),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.school_rounded,
                                      size: 18,
                                      color: _nemsuBlue,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        option,
                                        style: GoogleFonts.montserrat(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: isDark ? _darkText : _nemsuInk,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _birthDateController,
                readOnly: true,
                onTap: _pickBirthDate,
                decoration: const InputDecoration(
                  labelText: 'Date of birth',
                  prefixIcon: Icon(Icons.cake_outlined),
                  suffixIcon: Icon(Icons.calendar_month_rounded),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Select the birth date.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                onChanged: (_) => setState(() => _exportedFiles = null),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter the email.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                onChanged: (_) => setState(() => _exportedFiles = null),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter the address.'
                    : null,
              ),
              const SizedBox(height: 24),
              // ── Emergency Contact ──
              _buildSectionHeader(
                title: 'Emergency Contact',
                icon: Icons.health_and_safety_outlined,
              ),
              TextFormField(
                controller: _emergencyNameController,
                decoration: const InputDecoration(
                  labelText: 'Emergency contact name',
                  prefixIcon: Icon(Icons.contact_emergency_outlined),
                ),
                onChanged: (_) => setState(() => _exportedFiles = null),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter the emergency contact name.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emergencyPhoneController,
                decoration: const InputDecoration(
                  labelText: 'Emergency contact phone',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                onChanged: (_) => setState(() => _exportedFiles = null),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter the emergency contact phone.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emergencyAddressController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Emergency contact address',
                  prefixIcon: Icon(Icons.home_outlined),
                ),
                onChanged: (_) => setState(() => _exportedFiles = null),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter the emergency contact address.'
                    : null,
              ),
              const SizedBox(height: 24),
              _buildPrimaryAction(
                label: 'Submit Information',
                icon: Icons.check_circle_outline_rounded,
                onPressed: _isBusy ? null : _submitInformation,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────
  //  Step Footer Actions
  // ──────────────────────────────────────────────

  Widget _buildPhotoFooterActions() {
    return Row(
      children: [
        Expanded(
          child: _buildSecondaryAction(
            label: 'Back',
            icon: Icons.arrow_back_rounded,
            onPressed: _isBusy ? null : () => _goToStep(WizardStep.information),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildPrimaryAction(
            label: _photo == null ? 'Capture First' : 'Next: Signature',
            icon: _photo == null
                ? Icons.lock_outline_rounded
                : Icons.draw_rounded,
            onPressed: _isBusy || _photo == null
                ? null
                : () => _openSignatureCapture(autoAdvanceToPreview: true),
          ),
        ),
      ],
    );
  }

  Widget _buildSignatureFooterActions() {
    return Row(
      children: [
        Expanded(
          child: _buildSecondaryAction(
            label: 'Back',
            icon: Icons.arrow_back_rounded,
            onPressed: _isBusy ? null : () => _goToStep(WizardStep.photo),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildPrimaryAction(
            label: _signaturePreviewBytes == null
                ? 'Create Signature'
                : 'Next: Preview',
            icon: _signaturePreviewBytes == null
                ? Icons.border_color_rounded
                : Icons.preview_rounded,
            onPressed: _isBusy
                ? null
                : _signaturePreviewBytes == null
                ? () => _openSignatureCapture(autoAdvanceToPreview: true)
                : () => _goToStep(
                    WizardStep.preview,
                    statusMessage:
                        'Signature saved successfully. Review the final card preview.',
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewFooterActions(BuildContext context) {
    return Column(
      children: [
        _buildPrimaryAction(
          label: 'Generate and Save to Downloads',
          icon: Icons.download_rounded,
          onPressed: _isBusy ? null : _generateAndSaveId,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSecondaryAction(
                label: 'Share',
                icon: Icons.share_rounded,
                onPressed: _isBusy ? null : () => _shareId(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: _isBusy ? null : _resetForNewStudent,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFF59E0B),
                    side: const BorderSide(color: Color(0xFFFDE68A)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: const Text('New Student'),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ──────────────────────────────────────────────
  //  Step 2: Photo
  // ──────────────────────────────────────────────

  Widget _buildPhotoStep(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Step 2: Photo Capture',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: isDark ? _darkText : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Capture the photo inside the app or choose one from the gallery. Once the photo is processed successfully, the app moves to the signature step automatically.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isDark ? _darkSubtext : const Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? _darkSurface : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? _darkCardBorder : const Color(0xFFE2E8F0),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _nemsuBlue.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.auto_fix_high_rounded,
                          color: _nemsuBlue,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Automatic 2x2 Processing',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'The app automatically centers the face, creates the 2x2 crop, and whitens the background.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark ? _darkSubtext : const Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _isBusy ? null : _openCameraCapture,
                          icon: const Icon(Icons.camera_alt_rounded),
                          label: const Text('Open Camera'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isBusy ? null : _pickFromGallery,
                          icon: const Icon(Icons.photo_library_rounded),
                          label: const Text('Use Gallery'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (_photo != null) ...[
              const SizedBox(height: 18),
              Text(
                'Current Processed Photo',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                    image: DecorationImage(
                      image: MemoryImage(_photo!.formattedPngBytes),
                      fit: BoxFit.cover,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _nemsuBlue.withValues(alpha: 0.08),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Photo info badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF0C1A3A)
                      : const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF1C3060)
                        : const Color(0xFFBFDBFE),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: Color(0xFF1E3A8A),
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _photo!.feedback,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFF1E3A8A),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${(_photo!.formattedPngBytes.lengthInBytes / 1024).toStringAsFixed(0)} KB • 600×600px',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: const Color(0xFF3B6FCF),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            _buildPhotoFooterActions(),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────
  //  Step 3: Signature
  // ──────────────────────────────────────────────

  Widget _buildSignatureStep(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Step 3: Student Signature',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: isDark ? _darkText : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'The signature step opens in landscape mode so the student has more room to sign comfortably.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isDark ? _darkSubtext : const Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? _darkSurface : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? _darkCardBorder : const Color(0xFFE2E8F0),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _nemsuBlue.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.draw_rounded,
                          color: _nemsuBlue,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Landscape Signature Pad',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Tap the button below to open the wide signature canvas. After saving the signature, the app moves to the card preview.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark ? _darkSubtext : const Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: _isBusy
                        ? null
                        : () =>
                              _openSignatureCapture(autoAdvanceToPreview: true),
                    icon: const Icon(Icons.border_color_rounded),
                    label: Text(
                      _signaturePreviewBytes == null
                          ? 'Open Signature Pad'
                          : 'Recreate Signature',
                    ),
                  ),
                ],
              ),
            ),
            if (_signaturePreviewBytes != null) ...[
              const SizedBox(height: 18),
              Text(
                'Current Signature Preview',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                  boxShadow: [
                    BoxShadow(
                      color: _nemsuBlue.withValues(alpha: 0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(12),
                child: FittedBox(
                  fit: BoxFit.contain,
                  alignment: Alignment.center,
                  child: Image.memory(_signaturePreviewBytes!),
                ),
              ),
            ],
            const SizedBox(height: 18),
            _buildSignatureFooterActions(),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────
  //  Step 4: Preview
  // ──────────────────────────────────────────────

  Widget _buildPreviewStep(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Step 4: Card Preview',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: isDark ? _darkText : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Review the final front and back cards. If there is any typo, photo issue, or signature change, use the edit buttons below before generating the files.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isDark ? _darkSubtext : const Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: _isBusy
                      ? null
                      : () => _goToStep(WizardStep.information),
                  icon: const Icon(Icons.edit_note_rounded),
                  label: const Text('Edit Information'),
                ),
                OutlinedButton.icon(
                  onPressed: _isBusy ? null : () => _goToStep(WizardStep.photo),
                  icon: const Icon(Icons.add_a_photo_rounded),
                  label: const Text('Change Photo'),
                ),
                OutlinedButton.icon(
                  onPressed: _isBusy
                      ? null
                      : () => _goToStep(WizardStep.signature),
                  icon: const Icon(Icons.draw_rounded),
                  label: const Text('Edit Signature'),
                ),
              ],
            ),
            const SizedBox(height: 18),
            // Flip toggle
            Center(
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark ? _darkSurface : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _flipToggleButton(
                      label: 'Front',
                      icon: Icons.credit_card_rounded,
                      selected: !_showBackCard,
                      onTap: () => setState(() => _showBackCard = false),
                      isDark: isDark,
                    ),
                    const SizedBox(width: 4),
                    _flipToggleButton(
                      label: 'Back',
                      icon: Icons.flip_rounded,
                      selected: _showBackCard,
                      onTap: () => setState(() => _showBackCard = true),
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                final previewWidth = constraints.maxWidth > 460
                    ? 460.0
                    : constraints.maxWidth;
                final visibleCard = _showBackCard
                    ? KeyedSubtree(
                        key: const ValueKey('preview-back'),
                        child: _buildCardWithLabel(
                          'BACK',
                          previewWidth,
                          RepaintBoundary(
                            key: _backPreviewKey,
                            child: IdBackCard(
                              profile: _profile,
                              signatureBytes: _signaturePreviewBytes,
                            ),
                          ),
                          isDark,
                        ),
                      )
                    : KeyedSubtree(
                        key: const ValueKey('preview-front'),
                        child: _buildCardWithLabel(
                          'FRONT',
                          previewWidth,
                          RepaintBoundary(
                            key: _frontPreviewKey,
                            child: IdFrontCard(
                              profile: _profile,
                              photoBytes: _photo?.formattedPngBytes,
                            ),
                          ),
                          isDark,
                        ),
                      );

                return Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.03, 0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: visibleCard,
                  ),
                );
              },
            ),
            const SizedBox(height: 18),
            _buildPreviewFooterActions(context),
            if (_exportedFiles != null) ...[
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF0A1A0F)
                      : const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF19382A)
                        : const Color(0xFFBBF7D0),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF10B981,
                            ).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.check_circle_rounded,
                            color: Color(0xFF059669),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Saved Files',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF065F46),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Android exports are written to the Download folder so they are easier to open and share later.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isDark ? _darkSubtext : const Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SelectableText('Front PNG: ${_exportedFiles!.frontPath}'),
                    const SizedBox(height: 6),
                    SelectableText('Back PNG: ${_exportedFiles!.backPath}'),
                    const SizedBox(height: 6),
                    SelectableText('PDF: ${_exportedFiles!.pdfPath}'),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _flipToggleButton({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? _nemsuBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: _nemsuBlue.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected
                  ? Colors.white
                  : isDark
                  ? _darkSubtext
                  : const Color(0xFF64748B),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.montserrat(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: selected
                    ? Colors.white
                    : isDark
                    ? _darkSubtext
                    : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardWithLabel(
    String label,
    double width,
    Widget card,
    bool isDark,
  ) {
    return SizedBox(
      width: width,
      child: Stack(
        children: [
          card,
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                label,
                style: GoogleFonts.montserrat(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────
  //  Step Router
  // ──────────────────────────────────────────────

  Widget _buildCurrentStep(ThemeData theme) {
    switch (_currentStep) {
      case WizardStep.information:
        return _buildInformationStep(theme);
      case WizardStep.photo:
        return _buildPhotoStep(theme);
      case WizardStep.signature:
        return _buildSignatureStep(theme);
      case WizardStep.preview:
        return _buildPreviewStep(theme);
    }
  }

  // ──────────────────────────────────────────────
  //  Main Build
  // ──────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    _darkSurface,
                    const Color(0xFF0D1526),
                    const Color(0xFF0B1830),
                  ]
                : [
                    _nemsuPaper,
                    const Color(0xFFF6F8FF),
                    const Color(0xFFF0F4FF),
                  ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top toolbar
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Row(
                  children: [
                    // Recent IDs
                    IconButton(
                      onPressed: _showRecentIds,
                      icon: Icon(
                        Icons.history_rounded,
                        color: isDark ? _darkSubtext : const Color(0xFF64748B),
                      ),
                      tooltip: 'Recent IDs',
                    ),
                    const Spacer(),
                    // Dark mode toggle
                    IconButton(
                      onPressed: widget.onToggleTheme,
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, animation) =>
                            RotationTransition(turns: animation, child: child),
                        child: Icon(
                          widget.isDarkMode
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                          key: ValueKey(widget.isDarkMode),
                          color: isDark ? _nemsuGold : const Color(0xFF64748B),
                        ),
                      ),
                      tooltip: widget.isDarkMode ? 'Light mode' : 'Dark mode',
                    ),
                  ],
                ),
              ),
              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Brand header: animated in/out — visible only before first submit
                          AnimatedCrossFade(
                            firstChild: Column(
                              children: [
                                _buildBrandHeader(theme),
                                const SizedBox(height: 16),
                              ],
                            ),
                            secondChild: const SizedBox(width: double.infinity),
                            crossFadeState: !_hasSeenIntro
                                ? CrossFadeState.showFirst
                                : CrossFadeState.showSecond,
                            duration: const Duration(milliseconds: 500),
                            sizeCurve: Curves.easeInOutCubic,
                            firstCurve: Curves.easeOut,
                            secondCurve: Curves.easeIn,
                          ),
                          _buildStatusCard(theme),
                          const SizedBox(height: 18),
                          _buildStepNavigator(theme),
                          const SizedBox(height: 18),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 350),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (child, animation) {
                              return FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position:
                                      Tween<Offset>(
                                        begin: const Offset(0.04, 0),
                                        end: Offset.zero,
                                      ).animate(
                                        CurvedAnimation(
                                          parent: animation,
                                          curve: Curves.easeOutCubic,
                                        ),
                                      ),
                                  child: child,
                                ),
                              );
                            },
                            child: KeyedSubtree(
                              key: ValueKey(_currentStep),
                              child: _buildCurrentStep(theme),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
