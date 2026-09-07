// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Dataset Integrity Validator
// Enforces cryptographic hash integrity, duplicate group isolation, and split purity.
// STRICT INVARIANT:
// Identical or duplicate hashes must NEVER cross train/val/test splits.
// ─────────────────────────────────────────────────────────────────────────────

import '../models/dataset_image_record.dart';

class IntegrityValidationResult {
  final bool isValid;
  final int totalChecked;
  final int duplicateGroupsCount;
  final int splitLeakageCount;
  final List<String> errors;

  const IntegrityValidationResult({
    required this.isValid,
    required this.totalChecked,
    required this.duplicateGroupsCount,
    required this.splitLeakageCount,
    this.errors = const [],
  });
}

class DatasetIntegrityValidator {
  DatasetIntegrityValidator._();

  static IntegrityValidationResult validateSplitsAndDuplicates(List<DatasetImageRecord> records) {
    final errors = <String>[];
    final hashToRecords = <String, List<DatasetImageRecord>>{};

    for (final record in records) {
      if (record.sha256.isEmpty || record.sha256.length != 64) {
        errors.add('Record ${record.imageId} has invalid SHA-256 hash: "${record.sha256}"');
      }
      hashToRecords.putIfAbsent(record.sha256, () => []).add(record);
    }

    int duplicateGroupsCount = 0;
    int splitLeakageCount = 0;

    for (final entry in hashToRecords.entries) {
      final group = entry.value;
      if (group.length > 1) {
        duplicateGroupsCount++;
        final splits = group.map((r) => r.split).where((s) => s != null).toSet();
        if (splits.length > 1) {
          splitLeakageCount++;
          errors.add('Hash ${entry.key} appears across multiple splits: $splits');
        }
      }
    }

    return IntegrityValidationResult(
      isValid: errors.isEmpty,
      totalChecked: records.length,
      duplicateGroupsCount: duplicateGroupsCount,
      splitLeakageCount: splitLeakageCount,
      errors: errors,
    );
  }
}
