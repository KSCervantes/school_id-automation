import 'dart:io';

import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'models.dart';

class ExportService {
  static const MethodChannel _downloadsChannel = MethodChannel(
    'nemsu_lianga_id/files',
  );

  Future<ExportedFiles> export({
    required StudentProfile profile,
    required Uint8List frontBytes,
    required Uint8List backBytes,
  }) async {
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(profile.generatedAt);
    final baseName = 'nemsu_lianga_${profile.safeStudentNumber}_$timestamp';
    final frontFileName = '${baseName}_front.png';
    final backFileName = '${baseName}_back.png';
    final pdfFileName = '${baseName}_card.pdf';
    final pdfBytes = await _buildPdf(
      frontBytes: frontBytes,
      backBytes: backBytes,
    );

    final frontPath = await _saveBytes(
      name: '${baseName}_front',
      bytes: frontBytes,
      extension: 'png',
      mimeType: MimeType.png,
    );
    final backPath = await _saveBytes(
      name: '${baseName}_back',
      bytes: backBytes,
      extension: 'png',
      mimeType: MimeType.png,
    );
    final pdfPath = await _saveBytes(
      name: '${baseName}_card',
      bytes: pdfBytes,
      extension: 'pdf',
      mimeType: MimeType.pdf,
    );

    return ExportedFiles(
      frontPath: frontPath,
      backPath: backPath,
      pdfPath: pdfPath,
      frontFileName: frontFileName,
      backFileName: backFileName,
      pdfFileName: pdfFileName,
      frontBytes: frontBytes,
      backBytes: backBytes,
      pdfBytes: pdfBytes,
    );
  }

  Future<String> _saveBytes({
    required String name,
    required Uint8List bytes,
    required String extension,
    required MimeType mimeType,
  }) async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final savedPath = await _downloadsChannel
            .invokeMethod<String>('saveToDownloads', {
              'fileName': '$name.$extension',
              'mimeType': _mimeTypeValue(mimeType),
              'bytes': bytes,
            });
        if (savedPath != null && savedPath.isNotEmpty) {
          return savedPath;
        }
      } catch (_) {
        // Fall back to other save handlers below.
      }
    }

    try {
      final savedPath = await FileSaver.instance.saveFile(
        name: name,
        bytes: bytes,
        fileExtension: extension,
        mimeType: mimeType,
      );
      if (savedPath.isNotEmpty && !savedPath.contains('Something went wrong')) {
        return savedPath;
      }
    } catch (_) {
      // Fall back to local app storage below.
    }

    final documentsDirectory = Platform.isAndroid
        ? (await getExternalStorageDirectory() ??
              await getApplicationDocumentsDirectory())
        : await getApplicationDocumentsDirectory();
    final outputDirectory = Directory(
      path.join(documentsDirectory.path, 'generated_school_ids'),
    );
    if (!await outputDirectory.exists()) {
      await outputDirectory.create(recursive: true);
    }

    final filePath = path.join(outputDirectory.path, '$name.$extension');
    await File(filePath).writeAsBytes(bytes);
    return filePath;
  }

  String _mimeTypeValue(MimeType mimeType) {
    switch (mimeType) {
      case MimeType.png:
        return 'image/png';
      case MimeType.pdf:
        return 'application/pdf';
      default:
        return 'application/octet-stream';
    }
  }

  Future<Uint8List> _buildPdf({
    required Uint8List frontBytes,
    required Uint8List backBytes,
  }) async {
    final document = pw.Document();
    final frontImage = pw.MemoryImage(frontBytes);
    final backImage = pw.MemoryImage(backBytes);

    // Page 1: Individual cards with title
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'North Eastern Mindanao State University - Lianga Campus',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                'Generated student identification card',
                style: const pw.TextStyle(fontSize: 11),
              ),
              pw.SizedBox(height: 18),
              pw.Expanded(child: pw.Center(child: pw.Image(frontImage))),
            ],
          );
        },
      ),
    );

    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => pw.Center(child: pw.Image(backImage)),
      ),
    );

    // Page 3: Print-ready layout (front + back side by side)
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(20),
        build: (context) {
          return pw.Column(
            children: [
              pw.Text(
                'PRINT-READY LAYOUT — Cut along the border',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.grey700,
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                'Front and back are placed side by side for double-sided printing alignment.',
                style: const pw.TextStyle(
                  fontSize: 9,
                  color: PdfColors.grey600,
                ),
              ),
              pw.SizedBox(height: 14),
              pw.Expanded(
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // Front
                    pw.Column(
                      children: [
                        pw.Text(
                          'FRONT',
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blue800,
                          ),
                        ),
                        pw.SizedBox(height: 6),
                        pw.Container(
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(
                              color: PdfColors.grey400,
                              width: 0.5,
                            ),
                          ),
                          child: pw.Image(
                            frontImage,
                            height: 340,
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(width: 28),
                    // Dashed cut line
                    pw.Container(
                      width: 1,
                      height: 360,
                      decoration: const pw.BoxDecoration(
                        border: pw.Border(
                          left: pw.BorderSide(
                            color: PdfColors.grey400,
                            width: 0.5,
                          ),
                        ),
                      ),
                    ),
                    pw.SizedBox(width: 28),
                    // Back
                    pw.Column(
                      children: [
                        pw.Text(
                          'BACK',
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blue800,
                          ),
                        ),
                        pw.SizedBox(height: 6),
                        pw.Container(
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(
                              color: PdfColors.grey400,
                              width: 0.5,
                            ),
                          ),
                          child: pw.Image(
                            backImage,
                            height: 340,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    return document.save();
  }
}
