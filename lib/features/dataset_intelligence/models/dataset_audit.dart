// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Dataset Audit Report Model
// Comprehensive audit trail for dataset verification, integrity, and compliance.
// ─────────────────────────────────────────────────────────────────────────────

import 'dataset_license.dart';
import 'dataset_manifest.dart';

class DatasetAuditReport {
  final String datasetId;
  final String version;
  final String sourceOrganization;
  final LicenseStatus licenseStatus;
  final int totalImages;
  final Map<String, int> classDistribution;
  final Map<String, int> cropSummary;
  final int duplicateGroupsCount;
  final int duplicateImagesCount;
  final Map<String, int> splitSummary;
  final IntegrityStatus integrityStatus;
  final int unmappedLabelsCount;
  final List<String> auditFlags;
  final DateTime auditTimestamp;

  const DatasetAuditReport({
    required this.datasetId,
    required this.version,
    required this.sourceOrganization,
    required this.licenseStatus,
    required this.totalImages,
    required this.classDistribution,
    required this.cropSummary,
    required this.duplicateGroupsCount,
    required this.duplicateImagesCount,
    required this.splitSummary,
    required this.integrityStatus,
    this.unmappedLabelsCount = 0,
    this.auditFlags = const [],
    required this.auditTimestamp,
  });

  Map<String, dynamic> toJson() => {
    'datasetId': datasetId,
    'version': version,
    'sourceOrganization': sourceOrganization,
    'licenseStatus': licenseStatus.name,
    'totalImages': totalImages,
    'classDistribution': classDistribution,
    'cropSummary': cropSummary,
    'duplicateGroupsCount': duplicateGroupsCount,
    'duplicateImagesCount': duplicateImagesCount,
    'splitSummary': splitSummary,
    'integrityStatus': integrityStatus.name,
    'unmappedLabelsCount': unmappedLabelsCount,
    'auditFlags': auditFlags,
    'auditTimestamp': auditTimestamp.toIso8601String(),
  };

  factory DatasetAuditReport.fromJson(Map<String, dynamic> json) {
    return DatasetAuditReport(
      datasetId: json['datasetId'] as String? ?? '',
      version: json['version'] as String? ?? '1.0.0',
      sourceOrganization: json['sourceOrganization'] as String? ?? '',
      licenseStatus: LicenseStatus.values.firstWhere(
        (e) => e.name == json['licenseStatus'],
        orElse: () => LicenseStatus.unknown,
      ),
      totalImages: json['totalImages'] as int? ?? 0,
      classDistribution: (json['classDistribution'] as Map<String, dynamic>?)?.map((k, v) => MapEntry(k, v as int)) ?? {},
      cropSummary: (json['cropSummary'] as Map<String, dynamic>?)?.map((k, v) => MapEntry(k, v as int)) ?? {},
      duplicateGroupsCount: json['duplicateGroupsCount'] as int? ?? 0,
      duplicateImagesCount: json['duplicateImagesCount'] as int? ?? 0,
      splitSummary: (json['splitSummary'] as Map<String, dynamic>?)?.map((k, v) => MapEntry(k, v as int)) ?? {},
      integrityStatus: IntegrityStatus.values.firstWhere(
        (e) => e.name == json['integrityStatus'],
        orElse: () => IntegrityStatus.unverified,
      ),
      unmappedLabelsCount: json['unmappedLabelsCount'] as int? ?? 0,
      auditFlags: (json['auditFlags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      auditTimestamp: DateTime.tryParse(json['auditTimestamp'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
