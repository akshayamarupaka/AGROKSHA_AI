// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Image Quality Gate Service
// Inspects file integrity, luminance, and basic quality before AI inference.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:io';
import 'dart:typed_data';
import '../models/evidence_types.dart';
import '../models/pipeline_assessment.dart';

class ImageQualityGateService {
  ImageQualityGateService._();

  static const int minFileSizeBytes = 5 * 1024; // 5 KB minimum
  static const int maxFileSizeBytes = 25 * 1024 * 1024; // 25 MB max

  /// Evaluates the input image file for basic technical usability
  static Future<ImageQualityAssessment> evaluateImage(File imageFile) async {
    final issues = <String>[];

    if (!await imageFile.exists()) {
      return const ImageQualityAssessment(
        isUsable: false,
        qualityIssues: ['FILE_NOT_FOUND'],
        heuristicScore: 0.0,
      );
    }

    final bytes = await imageFile.readAsBytes();
    final length = bytes.length;

    // 1. File size checks
    if (length < minFileSizeBytes) {
      issues.add('IMAGE_TOO_SMALL_OR_EMPTY');
    } else if (length > maxFileSizeBytes) {
      issues.add('IMAGE_EXCEEDS_MAX_SIZE');
    }

    // 2. Header validation
    if (!_isValidHeader(bytes)) {
      issues.add('CORRUPT_OR_UNSUPPORTED_IMAGE_FORMAT');
    }

    // 3. Luminance & basic distribution heuristic
    if (bytes.length >= 1024) {
      final luminanceCheck = _checkLuminance(bytes);
      if (luminanceCheck == _LuminanceStatus.pitchBlack) {
        issues.add('IMAGE_TOO_DARK');
      } else if (luminanceCheck == _LuminanceStatus.overexposed) {
        issues.add('IMAGE_OVEREXPOSED_OR_GLARE');
      }
    }

    final isUsable = !issues.contains('FILE_NOT_FOUND') &&
        !issues.contains('IMAGE_TOO_SMALL_OR_EMPTY') &&
        !issues.contains('CORRUPT_OR_UNSUPPORTED_IMAGE_FORMAT') &&
        !issues.contains('IMAGE_TOO_DARK');

    double score = 1.0;
    if (issues.isNotEmpty) {
      score = isUsable ? 0.6 : 0.2;
    }

    return ImageQualityAssessment(
      isUsable: isUsable,
      qualityIssues: issues,
      plantOrgan: PlantOrgan.unknown,
      heuristicScore: score,
    );
  }

  static bool _isValidHeader(Uint8List bytes) {
    if (bytes.length < 4) return false;
    // JPEG
    if (bytes[0] == 0xFF && bytes[1] == 0xD8) return true;
    // PNG
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return true;
    }
    // WEBP
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46) {
      return true;
    }
    return false;
  }

  static _LuminanceStatus _checkLuminance(Uint8List bytes) {
    // Sample byte distribution across middle chunk
    final start = (bytes.length * 0.25).toInt();
    final end = (bytes.length * 0.75).toInt();
    final sampleStep = ((end - start) / 500).clamp(1, 1000).toInt();

    int total = 0;
    int samples = 0;
    int zeros = 0;
    int maxes = 0;

    for (int i = start; i < end; i += sampleStep) {
      final b = bytes[i];
      total += b;
      samples++;
      if (b == 0) zeros++;
      if (b == 255) maxes++;
    }

    if (samples == 0) return _LuminanceStatus.normal;

    final avg = total / samples;
    if (avg < 8 && (zeros / samples) > 0.85) return _LuminanceStatus.pitchBlack;
    if (avg > 250 && (maxes / samples) > 0.85) return _LuminanceStatus.overexposed;

    return _LuminanceStatus.normal;
  }
}

enum _LuminanceStatus {
  normal,
  pitchBlack,
  overexposed,
}
