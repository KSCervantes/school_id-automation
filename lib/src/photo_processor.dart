import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:google_mlkit_selfie_segmentation/google_mlkit_selfie_segmentation.dart';
import 'package:image/image.dart' as img;

import 'models.dart';

class PhotoProcessor {
  Future<ProcessedPhoto> process(String imagePath) async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      throw const PhotoValidationException(
        'Automatic face processing is available on Android and iOS only.',
      );
    }

    final detector = FaceDetector(
      options: FaceDetectorOptions(
        performanceMode: FaceDetectorMode.accurate,
        enableLandmarks: true,
      ),
    );
    final segmenter = SelfieSegmenter(mode: SegmenterMode.single);

    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final faces = await detector.processImage(inputImage);
      if (faces.isEmpty) {
        throw const PhotoValidationException(
          'No face detected. Capture a clearer front-facing photo.',
        );
      }
      if (faces.length > 1) {
        throw const PhotoValidationException(
          'Only one face is allowed in the frame.',
        );
      }

      final rawBytes = await File(imagePath).readAsBytes();
      final decoded = img.decodeImage(rawBytes);
      if (decoded == null) {
        throw const PhotoValidationException(
          'The selected image is unreadable.',
        );
      }

      final normalized = img.bakeOrientation(decoded);
      final face = faces.single;
      _validateFace(face, normalized);

      final mask = await segmenter.processImage(inputImage);
      final whitened = _applyWhiteBackground(normalized, mask);
      final subjectBounds =
          _subjectBounds(mask, normalized) ?? face.boundingBox;
      final squareCrop = _buildSquareCrop(
        image: whitened,
        face: face.boundingBox,
        subject: subjectBounds,
      );

      final cropped = img.copyCrop(
        whitened,
        x: squareCrop.left.round(),
        y: squareCrop.top.round(),
        width: squareCrop.width.round(),
        height: squareCrop.height.round(),
      );
      final output = img.copyResize(
        cropped,
        width: 600,
        height: 600,
        interpolation: img.Interpolation.linear,
      );
      final bytes = Uint8List.fromList(img.encodePng(output));

      return ProcessedPhoto(
        sourceImagePath: imagePath,
        formattedPngBytes: bytes,
        feedback:
            'Photo processed successfully. The app centered the face, prepared a 2x2 crop, and whitened the background automatically.',
      );
    } finally {
      await detector.close();
      await segmenter.close();
    }
  }

  void _validateFace(Face face, img.Image image) {
    final box = face.boundingBox;
    final centerX = box.left + (box.width / 2);
    final centerY = box.top + (box.height / 2);
    final widthRatio = box.width / image.width;
    final horizontalOffset = ((centerX / image.width) - 0.5).abs();
    final verticalOffset = ((centerY / image.height) - 0.42).abs();

    if (widthRatio < 0.14) {
      throw const PhotoValidationException(
        'Move closer to the camera. The face is too small for the ID layout.',
      );
    }
    if (widthRatio > 0.7) {
      throw const PhotoValidationException(
        'Move slightly back. The face is too close for the ID layout.',
      );
    }
    if (horizontalOffset > 0.24 || verticalOffset > 0.26) {
      throw const PhotoValidationException(
        'Keep the face more centered before capturing the photo.',
      );
    }
    if ((face.headEulerAngleY?.abs() ?? 0) > 18 ||
        (face.headEulerAngleZ?.abs() ?? 0) > 15) {
      throw const PhotoValidationException(
        'Please face the camera directly for the ID photo.',
      );
    }
  }

  img.Image _applyWhiteBackground(img.Image image, SegmentationMask? mask) {
    final output = img.Image(width: image.width, height: image.height);

    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final confidence = mask == null
            ? 0.0
            : _confidenceAt(mask, x, y, image);
        final alpha = ((confidence - 0.2) / 0.55).clamp(0.0, 1.0);

        final r = ((255 * (1 - alpha)) + (pixel.r * alpha)).round();
        final g = ((255 * (1 - alpha)) + (pixel.g * alpha)).round();
        final b = ((255 * (1 - alpha)) + (pixel.b * alpha)).round();
        output.setPixelRgba(x, y, r, g, b, 255);
      }
    }

    return output;
  }

  double _confidenceAt(SegmentationMask mask, int x, int y, img.Image image) {
    final mappedX = ((x / image.width) * (mask.width - 1))
        .clamp(0, mask.width - 1)
        .round();
    final mappedY = ((y / image.height) * (mask.height - 1))
        .clamp(0, mask.height - 1)
        .round();
    final index = (mappedY * mask.width) + mappedX;
    if (index < 0 || index >= mask.confidences.length) {
      return 0;
    }
    return mask.confidences[index];
  }

  Rect? _subjectBounds(SegmentationMask? mask, img.Image image) {
    if (mask == null) {
      return null;
    }

    var left = image.width.toDouble();
    var top = image.height.toDouble();
    var right = 0.0;
    var bottom = 0.0;
    var found = false;

    for (var y = 0; y < image.height; y += 2) {
      for (var x = 0; x < image.width; x += 2) {
        final confidence = _confidenceAt(mask, x, y, image);
        if (confidence > 0.45) {
          found = true;
          if (x < left) left = x.toDouble();
          if (y < top) top = y.toDouble();
          if (x > right) right = x.toDouble();
          if (y > bottom) bottom = y.toDouble();
        }
      }
    }

    if (!found) {
      return null;
    }

    return Rect.fromLTRB(left, top, right, bottom);
  }

  Rect _buildSquareCrop({
    required img.Image image,
    required Rect face,
    required Rect subject,
  }) {
    final desiredLeft = math.min(subject.left, face.left - (face.width * 0.55));
    final desiredTop = math.min(subject.top, face.top - (face.height * 0.45));
    final desiredRight = math.max(
      subject.right,
      face.right + (face.width * 0.55),
    );
    final desiredBottom = math.max(
      subject.bottom,
      face.bottom + (face.height * 0.8),
    );

    final width = desiredRight - desiredLeft;
    final height = desiredBottom - desiredTop;
    final size = math.min(
      math.max(width, height) * 1.08,
      math.min(image.width.toDouble(), image.height.toDouble()),
    );

    final center = Offset(
      face.left + (face.width / 2),
      ((desiredTop + desiredBottom) / 2),
    );

    final left = (center.dx - (size / 2)).clamp(0.0, image.width - size);
    final top = (center.dy - (size / 2)).clamp(0.0, image.height - size);

    return Rect.fromLTWH(left, top, size, size);
  }
}
