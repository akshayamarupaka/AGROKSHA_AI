// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Dataset Scanner & Quality Auditor
// Discovers images, computes SHA-256, verifies headers, and normalizes labels.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:io';
import 'package:crypto/crypto.dart';
import 'canonical_condition_registry.dart';
import 'dataset_label_normalizer.dart';
import 'dataset_manifest_record.dart';

class DatasetScanResult {
  final List<DatasetManifestRecord> records;
  final List<String> corruptFiles;
  final List<String> unsupportedFiles;
  final int totalScanned;

  const DatasetScanResult({
    required this.records,
    required this.corruptFiles,
    required this.unsupportedFiles,
    required this.totalScanned,
  });
}

class DatasetScanner {
  DatasetScanner._();

  static const List<String> supportedExtensions = ['.jpg', '.jpeg', '.png', '.webp'];

  /// Recursively scans dataset directory and produces audited manifest records
  static Future<DatasetScanResult> scanDirectory(
    Directory rootDir, {
    String datasetId = 'icar_rice_maize',
  }) async {
    final List<DatasetManifestRecord> records = [];
    final List<String> corruptFiles = [];
    final List<String> unsupportedFiles = [];

    if (!await rootDir.exists()) {
      return DatasetScanResult(
        records: records,
        corruptFiles: corruptFiles,
        unsupportedFiles: unsupportedFiles,
        totalScanned: 0,
      );
    }

    final entities = rootDir.listSync(recursive: true, followLinks: false);

    for (final entity in entities) {
      if (entity is! File) continue;

      final filename = entity.uri.pathSegments.last;
      final ext = _getExtension(filename);
      final relPath = entity.path
          .replaceAll(rootDir.path, '')
          .replaceAll(r'\', '/')
          .replaceFirst(RegExp(r'^/'), '');

      // Check supported extension
      if (!supportedExtensions.contains(ext)) {
        unsupportedFiles.add(entity.path);
        continue;
      }

      final bytes = await entity.readAsBytes();
      final sizeBytes = bytes.length;

      // Quality Check: File readability & Header validation
      final auditFlags = <String>[];
      if (sizeBytes == 0) {
        auditFlags.add('EMPTY_FILE');
        corruptFiles.add(entity.path);
      } else if (!_isValidImageHeader(ext, bytes)) {
        auditFlags.add('CORRUPT_OR_INVALID_HEADER');
        corruptFiles.add(entity.path);
      }

      // Compute SHA-256
      final sha256Digest = sha256.convert(bytes).toString();

      // Parse path components (e.g. Rice/Disease/01_Bacterial_leaf_blight/file.jpg)
      final parts = relPath.split('/');
      String rawCrop = '';
      String rawCategory = '';
      String rawFolder = '';

      if (parts.length >= 3 && parts[1].toLowerCase() == 'healthy') {
        rawCrop = parts[0];
        rawCategory = 'healthy';
        rawFolder = parts[1];
      } else if (parts.length >= 4) {
        rawCrop = parts[0];
        rawCategory = parts[1];
        rawFolder = parts[2];
      } else if (parts.length >= 2) {
        rawCrop = parts[0];
        rawCategory = 'unknown';
        rawFolder = parts.length > 2 ? parts[1] : 'unknown';
      } else {
        rawCrop = 'unknown';
        rawCategory = 'unknown';
        rawFolder = 'unknown';
        auditFlags.add('UNEXPECTED_DIRECTORY_STRUCTURE');
      }

      // Normalize label
      final normalized = DatasetLabelNormalizer.normalize(
        rawCrop: rawCrop,
        rawFolder: rawFolder,
        rawCategory: rawCategory,
      );

      // Audit crop validity
      if (!CanonicalConditionRegistry.isValidCrop(normalized.cropId)) {
        auditFlags.add('UNKNOWN_CROP');
      }

      // Audit condition validity
      if (normalized.mappingStatus != MappingStatus.verified) {
        auditFlags.add('PENDING_CANONICAL_MAPPING');
      }

      records.add(DatasetManifestRecord(
        datasetId: datasetId,
        sourcePath: relPath,
        filename: filename,
        cropId: normalized.cropId,
        category: normalized.category.name,
        originalLabel: rawFolder,
        canonicalConditionId: normalized.canonicalConditionId,
        mappingStatus: normalized.mappingStatus == MappingStatus.verified
            ? 'VERIFIED'
            : 'PENDING_MAPPING',
        extension: ext,
        fileSizeBytes: sizeBytes,
        sha256: sha256Digest,
        auditFlags: auditFlags,
      ));
    }

    return DatasetScanResult(
      records: records,
      corruptFiles: corruptFiles,
      unsupportedFiles: unsupportedFiles,
      totalScanned: records.length,
    );
  }

  static String _getExtension(String filename) {
    final idx = filename.lastIndexOf('.');
    if (idx == -1) return '';
    return filename.substring(idx).toLowerCase();
  }

  static bool _isValidImageHeader(String ext, List<int> bytes) {
    if (ext == '.jpg' || ext == '.jpeg') {
      // JPEG starts with FF D8 and ends with FF D9
      return bytes.length >= 4 &&
          bytes[0] == 0xFF &&
          bytes[1] == 0xD8 &&
          bytes[bytes.length - 2] == 0xFF &&
          bytes[bytes.length - 1] == 0xD9;
    } else if (ext == '.png') {
      // PNG starts with 89 50 4E 47 0D 0A 1A 0A
      return bytes.length >= 8 &&
          bytes[0] == 0x89 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x4E &&
          bytes[3] == 0x47 &&
          bytes[4] == 0x0D &&
          bytes[5] == 0x0A &&
          bytes[6] == 0x1A &&
          bytes[7] == 0x0A;
    } else if (ext == '.webp') {
      // WEBP starts with 'RIFF' and contains 'WEBP' at offset 8
      if (bytes.length < 12) return false;
      final riff = String.fromCharCodes(bytes.sublist(0, 4));
      final webp = String.fromCharCodes(bytes.sublist(8, 12));
      return riff == 'RIFF' && webp == 'WEBP';
    }
    return false;
  }
}
