// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Dataset Integrity Service
// Cryptographic hash computation, duplicate detection, and split isolation checks.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:io';
import 'package:crypto/crypto.dart';
import '../models/dataset_image_record.dart';

class DatasetIntegrityService {
  DatasetIntegrityService._();

  /// Computes SHA-256 hash of a file
  static Future<String> computeSha256(File file) async {
    final bytes = await file.readAsBytes();
    return sha256.convert(bytes).toString();
  }

  /// Computes SHA-256 hash from raw bytes
  static String computeSha256Bytes(List<int> bytes) {
    return sha256.convert(bytes).toString();
  }

  /// Identifies duplicate hash groups
  static Map<String, List<DatasetImageRecord>> findDuplicateGroups(List<DatasetImageRecord> records) {
    final map = <String, List<DatasetImageRecord>>{};
    for (final r in records) {
      map.putIfAbsent(r.sha256, () => []).add(r);
    }
    return Map.fromEntries(map.entries.where((e) => e.value.length > 1));
  }

  /// Verifies split isolation (ensures no hash crosses train/val/test splits)
  static bool verifySplitIsolation(List<DatasetImageRecord> records) {
    final map = <String, Set<String>>{};
    for (final r in records) {
      if (r.split != null) {
        map.putIfAbsent(r.sha256, () => {}).add(r.split!);
      }
    }
    return map.values.every((splits) => splits.length <= 1);
  }
}
