// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Dataset Audit Service
// Generates developer audit reports in JSON and Markdown formats.
// STRICT INVARIANT:
// Never fabricate numbers. Audits reflect actual parsed manifest records.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:convert';
import 'dart:io';
import '../models/dataset_audit.dart';
import '../models/dataset_license.dart';
import '../models/dataset_manifest.dart';
import '../repositories/vision_dataset_repository.dart';

class DatasetAuditService {
  DatasetAuditService._();

  static Future<DatasetAuditReport> generateAuditForManifest({
    required String datasetId,
    String manifestPath = 'assets/data/vision/datasets/icar_rice_maize_manifest.json',
  }) async {
    final manifest = VisionDatasetRepository.getManifest(datasetId);
    final file = File(manifestPath);

    int totalImages = 0;
    final classDist = <String, int>{};
    final cropSummary = <String, int>{};
    int duplicateGroups = 0;
    int duplicateImages = 0;
    final splitSummary = <String, int>{};
    int unmapped = 0;

    if (file.existsSync()) {
      try {
        final content = await file.readAsString();
        final json = jsonDecode(content);
        if (json is Map<String, dynamic> && json['records'] is List) {
          final records = json['records'] as List;
          totalImages = records.length;
          final hashCount = <String, int>{};

          for (final r in records) {
            final crop = r['cropId'] as String? ?? 'unknown';
            final cond = r['canonicalConditionId'] as String? ?? 'unmapped';
            final split = r['split'] as String? ?? 'unassigned';
            final hash = r['sha256'] as String? ?? '';
            final status = r['mappingStatus'] as String? ?? '';

            cropSummary[crop] = (cropSummary[crop] ?? 0) + 1;
            classDist[cond] = (classDist[cond] ?? 0) + 1;
            splitSummary[split] = (splitSummary[split] ?? 0) + 1;

            if (hash.isNotEmpty) {
              hashCount[hash] = (hashCount[hash] ?? 0) + 1;
            }

            if (status == 'PENDING_MAPPING' || cond == 'unmapped') {
              unmapped++;
            }
          }

          for (final c in hashCount.values) {
            if (c > 1) {
              duplicateGroups++;
              duplicateImages += c;
            }
          }
        }
      } catch (_) {}
    } else if (manifest != null) {
      totalImages = manifest.imageCount;
    }

    return DatasetAuditReport(
      datasetId: datasetId,
      version: manifest?.version ?? '1.0.0',
      sourceOrganization: manifest?.sourceOrganization ?? 'Unknown',
      licenseStatus: manifest?.license.status ?? LicenseStatus.unknown,
      totalImages: totalImages,
      classDistribution: classDist,
      cropSummary: cropSummary,
      duplicateGroupsCount: duplicateGroups,
      duplicateImagesCount: duplicateImages,
      splitSummary: splitSummary,
      integrityStatus: manifest?.integrityStatus ?? IntegrityStatus.unverified,
      unmappedLabelsCount: unmapped,
      auditFlags: duplicateGroups > 0 ? ['DUPLICATE_HASHES_DETECTED'] : [],
      auditTimestamp: DateTime.now(),
    );
  }

  static String generateMarkdownAudit(DatasetAuditReport audit) {
    final buffer = StringBuffer();
    buffer.writeln('# AGROKSHA AI — Dataset Intelligence Audit Report');
    buffer.writeln('**Dataset ID:** `${audit.datasetId}`');
    buffer.writeln('**Version:** `${audit.version}`');
    buffer.writeln('**Source Organization:** ${audit.sourceOrganization}');
    buffer.writeln('**License Status:** `${audit.licenseStatus.name}`');
    buffer.writeln('**Total Verified Images:** ${audit.totalImages}');
    buffer.writeln('**Integrity Status:** `${audit.integrityStatus.name}`');
    buffer.writeln('**Duplicate Groups:** ${audit.duplicateGroupsCount} (${audit.duplicateImagesCount} images)');
    buffer.writeln('**Unmapped Labels:** ${audit.unmappedLabelsCount}');
    buffer.writeln('**Audit Timestamp:** ${audit.auditTimestamp.toIso8601String()}\n');

    buffer.writeln('### Summary by Crop:');
    for (final entry in audit.cropSummary.entries) {
      buffer.writeln('- **${entry.key.toUpperCase()}**: ${entry.value} images');
    }

    buffer.writeln('\n### Class Distribution:');
    for (final entry in audit.classDistribution.entries) {
      buffer.writeln('- `${entry.key}`: ${entry.value}');
    }

    buffer.writeln('\n### Split Summary:');
    for (final entry in audit.splitSummary.entries) {
      buffer.writeln('- **${entry.key}**: ${entry.value}');
    }

    return buffer.toString();
  }
}
