import 'dart:typed_data';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'models.dart';

const _schoolName = 'North Eastern Mindanao State University';
const _campusName = 'Lianga Campus';
const _directorName = 'Doe John, Ph. D. (C)';
const _directorTitle1 = 'Board Secretary';
const _directorTitle2 = 'Campus Director';
const _presidentName = 'John Doe, Ph. D.';
const _presidentTitle = 'University President';
const _directorSignatureAsset =
    'assets/official_signatures/campus_director_signature.svg';
const _presidentSignatureAsset =
    'assets/official_signatures/university_president_signature.png';

const _portraitIdAspectRatio = 53.98 / 85.60;
const _cardDesignWidth = 540.0;
const _cardDesignHeight = 856.0;

const _nemsuBlue = Color(0xFF1542A8);
const _nemsuBlueDeep = Color(0xFF102B6A);
const _nemsuGold = Color(0xFFD9A11A);
const _nemsuPaper = Color(0xFFFFFEFB);
const _nemsuInk = Color(0xFF101828);
const _nemsuSlate = Color(0xFF5B657A);

class IdFrontCard extends StatelessWidget {
  const IdFrontCard({
    super.key,
    required this.profile,
    required this.photoBytes,
  });

  final StudentProfile profile;
  final Uint8List? photoBytes;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: _portraitIdAspectRatio,
      child: _ScaledCardCanvas(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: _nemsuBlue, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Container(
              margin: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: _nemsuPaper,
                borderRadius: BorderRadius.circular(21),
                border: Border.all(color: const Color(0xFFBFD1F6), width: 1.1),
              ),
              child: Stack(
                children: [
                  // Watermark pattern
                  const Positioned.fill(child: _WatermarkPattern()),
                  // Main content
                  Row(
                    children: [
                      // Left vertical blue bar with school name
                      Container(
                        width: 56,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [_nemsuBlue, _nemsuBlueDeep],
                          ),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(20),
                            bottomLeft: Radius.circular(20),
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 8,
                        ),
                        child: Center(
                          child: RotatedBox(
                            quarterTurns: 3,
                            child: Text(
                              '${_schoolName.toUpperCase()}-${_campusName.toUpperCase()}',
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.montserrat(
                                color: Colors.white,
                                fontSize: 16.6,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.6,
                                height: 1.1,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Main content area
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
                          child: Column(
                            children: [
                              // Top row: Photo (left) + Seal & ID (right)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // 2x2 Photo
                                  Container(
                                    width: 178,
                                    height: 210,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: Colors.black87,
                                        width: 1.7,
                                      ),
                                      color: const Color(0xFFF8FBFF),
                                      image: photoBytes == null
                                          ? null
                                          : DecorationImage(
                                              image:
                                                  MemoryImage(photoBytes!),
                                              fit: BoxFit.cover,
                                            ),
                                    ),
                                    alignment: Alignment.center,
                                    child: photoBytes == null
                                        ? Text(
                                            '2x2\nPHOTO',
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.montserrat(
                                              fontWeight: FontWeight.w800,
                                              color: _nemsuSlate,
                                              letterSpacing: 0.75,
                                              fontSize: 14,
                                            ),
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 14),
                                  // Right column: Seal + ID number
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 10),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          // University seal
                                          Container(
                                            width: 130,
                                            height: 130,
                                            padding:
                                                const EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Colors.white,
                                              border: Border.all(
                                                color: _nemsuBlue,
                                                width: 1.6,
                                              ),
                                            ),
                                            child: SvgPicture.asset(
                                              'assets/nemsu_logo.svg',
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                          const SizedBox(height: 14),
                                          // ID Number
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.baseline,
                                            textBaseline:
                                                TextBaseline.alphabetic,
                                            children: [
                                              Text(
                                                'ID No. ',
                                                style:
                                                    GoogleFonts.montserrat(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: _nemsuInk,
                                                ),
                                              ),
                                              Flexible(
                                                child: Text(
                                                  profile.studentNumber
                                                          .trim()
                                                          .isEmpty
                                                      ? 'Pending'
                                                      : profile
                                                            .studentNumber
                                                            .trim(),
                                                  style:
                                                      GoogleFonts.montserrat(
                                                    fontSize: 22,
                                                    fontWeight:
                                                        FontWeight.w900,
                                                    color: _nemsuInk,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              // "STUDENT" label above name
                              Text(
                                'STUDENT',
                                style: GoogleFonts.montserrat(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  color: _nemsuSlate,
                                  letterSpacing: 3.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              // Name banner
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [_nemsuBlue, _nemsuBlueDeep],
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    profile.uppercaseName,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.montserrat(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ),
                              ),
                              // Gold accent line under name
                              Container(
                                width: double.infinity,
                                height: 3,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      _nemsuGold.withValues(alpha: 0.0),
                                      _nemsuGold,
                                      _nemsuGold,
                                      _nemsuGold.withValues(alpha: 0.0),
                                    ],
                                    stops: const [0.0, 0.2, 0.8, 1.0],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              // Field rows
                              _FieldRow(
                                  label: 'COURSE', value: profile.course),
                              _FieldRow(
                                label: 'DATE OF BIRTH',
                                value: profile.formattedBirthDate,
                              ),
                              _FieldRow(
                                label: 'EMAIL',
                                value: profile.email,
                                maxLines: 2,
                              ),
                              _FieldRow(
                                label: 'ADDRESS',
                                value: profile.address,
                                maxLines: 3,
                              ),
                              const SizedBox(height: 72),
                              Center(
                                child: SizedBox(
                                  width: 250,
                                  child: _OfficialSignatureBlock(
                                    signatureName: _directorName,
                                    signatureAsset: _directorSignatureAsset,
                                    isSvg: true,
                                    titleLines: [
                                      _directorTitle1,
                                      _directorTitle2
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 36),
                              Center(
                                child: SizedBox(
                                  width: 250,
                                  child: _OfficialSignatureBlock(
                                    signatureName: _presidentName,
                                    signatureAsset: _presidentSignatureAsset,
                                    titleLines: [_presidentTitle],
                                  ),
                                ),
                              ),
                              const Spacer(),
                            ],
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
      ),
    );
  }
}

class IdBackCard extends StatelessWidget {
  const IdBackCard({
    super.key,
    required this.profile,
    required this.signatureBytes,
  });

  final StudentProfile profile;
  final Uint8List? signatureBytes;

  String get _qrData {
    final name = profile.fullName.trim().isEmpty
        ? 'N/A'
        : profile.fullName.trim();
    final id = profile.studentNumber.trim().isEmpty
        ? 'N/A'
        : profile.studentNumber.trim();
    final course = profile.course.trim().isEmpty
        ? 'N/A'
        : profile.course.trim();
    return 'NEMSU-LIANGA\n'
        'Name: $name\n'
        'ID: $id\n'
        'Course: $course';
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: _portraitIdAspectRatio,
      child: _ScaledCardCanvas(
        child: _PrintedCardShell(
          header: Text(
            'NORTH EASTERN MINDANAO STATE UNIVERSITY - LIANGA CAMPUS',
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(
              color: Colors.white,
              fontSize: 11.2,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.35,
            ),
          ),
          body: Column(
            children: [
              // Title
              Text(
                'VALIDATION OF ENROLLMENT',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: _nemsuInk,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 6),
              // Policy lines
              _PolicyLine('This Card is NON-TRANSFERABLE and VALID'),
              _PolicyLine('ONLY for the semester last validated.'),
              _PolicyLine(
                'It must be worn inside the University premises at all times',
              ),
              const SizedBox(height: 14),
              // QR Code section (replaces validation sticker)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFD0D8EB),
                    width: 1.2,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'STUDENT QR CODE',
                      style: GoogleFonts.montserrat(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: _nemsuBlueDeep,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: 140,
                      height: 140,
                      child: QrImageView(
                        data: _qrData,
                        version: QrVersions.auto,
                        gapless: true,
                        dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: Color(0xFF101828),
                        ),
                        eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: Color(0xFF102B6A),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Validation sticker grid
              const _ValidationStickerGrid(),
              const SizedBox(height: 10),
              // IN CASE FOUND notice
              _NoticeBlock(
                bannerText: 'IN CASE FOUND, PLEASE RETURN TO THE',
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                  child: Text(
                    'OFFICE OF THE STUDENTS WELFARE AND DEVELOPMENT',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(
                      fontSize: 14.8,
                      fontWeight: FontWeight.w900,
                      color: _nemsuInk,
                      height: 1.18,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Emergency contact notice
              _NoticeBlock(
                bannerText: 'IN CASE OF EMERGENCY, PLEASE NOTIFY',
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                  child: Column(
                    children: [
                      _EmergencyValue(
                        value: profile.emergencyContactName,
                        fallback: 'Emergency Contact Name',
                      ),
                      _EmergencyValue(
                        value: profile.emergencyContactPhone,
                        fallback: 'Mobile Number',
                      ),
                      _EmergencyValue(
                        value: profile.emergencyContactAddress,
                        fallback: 'Emergency Address',
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              // Student signature
              _StudentSignatureSection(signatureBytes: signatureBytes),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScaledCardCanvas extends StatelessWidget {
  const _ScaledCardCanvas({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: _cardDesignWidth,
          height: _cardDesignHeight,
          child: child,
        ),
      ),
    );
  }
}

/// Subtle watermark pattern for card authenticity.
class _WatermarkPattern extends StatelessWidget {
  const _WatermarkPattern();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _WatermarkPainter());
  }
}

class _WatermarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _nemsuBlue.withValues(alpha: 0.022)
      ..style = PaintingStyle.fill;

    const spacing = 60.0;
    const dotRadius = 2.2;

    for (var y = 0.0; y < size.height; y += spacing) {
      for (var x = 0.0; x < size.width; x += spacing) {
        final offsetX = (y ~/ spacing).isOdd ? spacing / 2 : 0;
        canvas.drawCircle(
          Offset(x + offsetX, y),
          dotRadius,
          paint,
        );
      }
    }

    // Large centered NEMSU text watermark
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'NEMSU',
        style: GoogleFonts.montserrat(
          fontSize: 90,
          fontWeight: FontWeight.w900,
          color: _nemsuBlue.withValues(alpha: 0.028),
          letterSpacing: 20,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-math.pi / 6);
    textPainter.paint(
      canvas,
      Offset(-textPainter.width / 2, -textPainter.height / 2),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PrintedCardShell extends StatelessWidget {
  const _PrintedCardShell({required this.header, required this.body});

  final Widget header;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _nemsuBlue, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: _nemsuPaper,
            borderRadius: BorderRadius.circular(21),
            border: Border.all(color: const Color(0xFFBFD1F6), width: 1.1),
          ),
          child: Stack(
            children: [
              // Decorative inner border pattern
              Positioned.fill(
                child: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _nemsuBlue.withValues(alpha: 0.06),
                      width: 1.0,
                    ),
                  ),
                ),
              ),
              Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [_nemsuBlue, _nemsuBlueDeep],
                      ),
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    child: header,
                  ),
                  // Gold accent under header
                  Container(
                    width: double.infinity,
                    height: 2.5,
                    color: _nemsuGold.withValues(alpha: 0.6),
                  ),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [_nemsuPaper, Color(0xFFFFFFFF)],
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                        child: body,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Validation sticker grid — 2 rows × 4 columns of semester slots.
class _ValidationStickerGrid extends StatelessWidget {
  const _ValidationStickerGrid();

  static const _semesters = [
    '1st Yr\n1st Sem',
    '1st Yr\n2nd Sem',
    '2nd Yr\n1st Sem',
    '2nd Yr\n2nd Sem',
    '3rd Yr\n1st Sem',
    '3rd Yr\n2nd Sem',
    '4th Yr\n1st Sem',
    '4th Yr\n2nd Sem',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'VALIDATION STICKERS',
          style: GoogleFonts.montserrat(
            fontSize: 9,
            fontWeight: FontWeight.w900,
            color: _nemsuSlate,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: List.generate(4, (i) => _stickerSlot(_semesters[i])),
        ),
        const SizedBox(height: 4),
        Row(
          children: List.generate(4, (i) => _stickerSlot(_semesters[i + 4])),
        ),
      ],
    );
  }

  Widget _stickerSlot(String label) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        height: 44,
        decoration: BoxDecoration(
          border: Border.all(
            color: const Color(0xFFD0D8EB),
            width: 0.8,
          ),
          borderRadius: BorderRadius.circular(4),
          color: Colors.white,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.montserrat(
            fontSize: 7.2,
            fontWeight: FontWeight.w700,
            color: const Color(0xFFB0B8C8),
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.label,
    required this.value,
    this.maxLines = 1,
  });

  final String label;
  final String value;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 148,
            child: Text(
              label,
              style: GoogleFonts.montserrat(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: _nemsuInk,
                letterSpacing: 0.3,
              ),
            ),
          ),
          Text(
            ': ',
            style: GoogleFonts.montserrat(
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
              color: _nemsuInk,
            ),
          ),
          Expanded(
            child: Text(
              value.trim().isEmpty ? '-' : value.trim(),
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.montserrat(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _nemsuInk,
                height: 1.16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OfficialSignatureBlock extends StatelessWidget {
  const _OfficialSignatureBlock({
    required this.signatureName,
    required this.titleLines,
    required this.signatureAsset,
    this.isSvg = false,
  });

  final String signatureName;
  final List<String> titleLines;
  final String signatureAsset;
  final bool isSvg;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 56,
          child: isSvg
              ? SvgPicture.asset(signatureAsset, fit: BoxFit.contain)
              : Image.asset(signatureAsset, fit: BoxFit.contain),
        ),
        const SizedBox(height: 2),
        Container(
          margin: const EdgeInsets.only(bottom: 5),
          height: 1.3,
          color: Colors.black,
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            signatureName,
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(
              fontSize: 10.4,
              fontWeight: FontWeight.w900,
              color: _nemsuInk,
            ),
          ),
        ),
        for (final title in titleLines)
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(
              fontSize: 10.8,
              fontWeight: FontWeight.w700,
              color: _nemsuInk,
            ),
          ),
      ],
    );
  }
}

class _SectionBanner extends StatelessWidget {
  const _SectionBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF111827),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: GoogleFonts.montserrat(
          color: Colors.white,
          fontSize: 10.8,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.35,
        ),
      ),
    );
  }
}

class _PolicyLine extends StatelessWidget {
  const _PolicyLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.montserrat(
        fontSize: 11.2,
        fontWeight: FontWeight.w700,
        color: _nemsuInk,
        height: 1.18,
      ),
    );
  }
}

class _NoticeBlock extends StatelessWidget {
  const _NoticeBlock({required this.bannerText, required this.child});

  final String bannerText;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SectionBanner(text: bannerText),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFE3E8F5)),
          ),
          child: child,
        ),
      ],
    );
  }
}

class _EmergencyValue extends StatelessWidget {
  const _EmergencyValue({
    required this.value,
    required this.fallback,
    this.maxLines = 1,
  });

  final String value;
  final String fallback;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        value.trim().isEmpty ? fallback : value.trim(),
        textAlign: TextAlign.center,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.montserrat(
          fontSize: 13.4,
          fontWeight: FontWeight.w900,
          color: _nemsuInk,
          height: 1.15,
        ),
      ),
    );
  }
}

class _StudentSignatureSection extends StatelessWidget {
  const _StudentSignatureSection({required this.signatureBytes});

  final Uint8List? signatureBytes;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDCE4F5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 110,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 12,
                  child: Container(height: 1.6, color: _nemsuInk),
                ),
                if (signatureBytes != null)
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 18),
                      child: ClipRect(
                        child: FittedBox(
                          fit: BoxFit.contain,
                          alignment: Alignment.bottomCenter,
                          child: Image.memory(signatureBytes!),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "STUDENT'S SIGNATURE",
            style: GoogleFonts.montserrat(
              fontSize: 11.8,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.45,
              color: _nemsuInk,
            ),
          ),
        ],
      ),
    );
  }
}
