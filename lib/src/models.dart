import 'dart:typed_data';

import 'package:intl/intl.dart';

class StudentProfile {
  StudentProfile({
    required this.fullName,
    required this.studentNumber,
    required this.course,
    required this.birthDate,
    required this.email,
    required this.address,
    required this.emergencyContactName,
    required this.emergencyContactPhone,
    required this.emergencyContactAddress,
    required this.generatedAt,
  });

  final String fullName;
  final String studentNumber;
  final String course;
  final DateTime? birthDate;
  final String email;
  final String address;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final String emergencyContactAddress;
  final DateTime generatedAt;

  String get formattedBirthDate =>
      birthDate == null ? '-' : DateFormat('MMMM d, yyyy').format(birthDate!);

  String get uppercaseName =>
      fullName.trim().isEmpty ? 'STUDENT NAME' : fullName.trim().toUpperCase();

  String get safeStudentNumber {
    final value = studentNumber.trim();
    if (value.isEmpty) {
      return 'student';
    }
    return value.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
  }
}

class ProcessedPhoto {
  const ProcessedPhoto({
    required this.sourceImagePath,
    required this.formattedPngBytes,
    required this.feedback,
  });

  final String sourceImagePath;
  final Uint8List formattedPngBytes;
  final String feedback;
}

class ExportedFiles {
  const ExportedFiles({
    required this.frontPath,
    required this.backPath,
    required this.pdfPath,
    required this.frontFileName,
    required this.backFileName,
    required this.pdfFileName,
    required this.frontBytes,
    required this.backBytes,
    required this.pdfBytes,
  });

  final String frontPath;
  final String backPath;
  final String pdfPath;
  final String frontFileName;
  final String backFileName;
  final String pdfFileName;
  final Uint8List frontBytes;
  final Uint8List backBytes;
  final Uint8List pdfBytes;
}

class PhotoValidationException implements Exception {
  const PhotoValidationException(this.message);

  final String message;
}
