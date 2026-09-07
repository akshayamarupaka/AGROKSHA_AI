// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Dataset Manifest Model
// Comprehensive metadata describing vision and image reference datasets.
// STRICT INVARIANTS:
// 1. Image counts and stats are populated only from verified dataset records.
// 2. Collection context (real field vs controlled) is explicitly tracked.
// 3. Dataset role is explicit and license-governed.
// ─────────────────────────────────────────────────────────────────────────────

import 'dataset_license.dart';

enum DatasetRole {
  visionTraining,
  visionValidation,
  visionTesting,
  referenceOnly,
  pestDetection,
  diseaseClassification,
  segmentation,
  researchOnly,
}

enum CollectionContext {
  realField,
  controlledBackground,
  laboratory,
  curatedLeaf,
  mixed,
  unknown,
}

enum IngestionStatus {
  ready,
  notIngested,
  pendingValidation,
  blocked,
}

enum IntegrityStatus {
  verified,
  corrupted,
  checksumMismatch,
  missingFiles,
  unverified,
}

class DatasetManifest {
  final String datasetId;
  final String name;
  final String provider;
  final String sourceOrganization;
  final String sourceUrl;
  final DatasetLicense license;
  final String usageRestrictions;
  final String version;
  final String geographicCoverage;
  final bool isIndianRelevant;
  final CollectionContext collectionContext;
  final List<DatasetRole> roles;
  final List<String> cropCoverage;
  final List<String> conditionCoverage;
  final bool healthyClassAvailability;
  final String annotationType;
  final int imageCount;
  final int trainCount;
  final int valCount;
  final int testCount;
  final int duplicateCount;
  final String hashingMethod;
  final String checksum;
  final IntegrityStatus integrityStatus;
  final IngestionStatus ingestionStatus;
  final String localPath;
  final String lastAuditedAt;

  const DatasetManifest({
    required this.datasetId,
    required this.name,
    required this.provider,
    required this.sourceOrganization,
    this.sourceUrl = '',
    required this.license,
    this.usageRestrictions = '',
    required this.version,
    required this.geographicCoverage,
    this.isIndianRelevant = true,
    this.collectionContext = CollectionContext.realField,
    required this.roles,
    required this.cropCoverage,
    required this.conditionCoverage,
    this.healthyClassAvailability = false,
    this.annotationType = 'multi_class_classification',
    this.imageCount = 0,
    this.trainCount = 0,
    this.valCount = 0,
    this.testCount = 0,
    this.duplicateCount = 0,
    this.hashingMethod = 'SHA-256',
    this.checksum = '',
    this.integrityStatus = IntegrityStatus.unverified,
    this.ingestionStatus = IngestionStatus.notIngested,
    this.localPath = '',
    this.lastAuditedAt = '',
  });

  bool get isReadyForUse =>
      ingestionStatus == IngestionStatus.ready && integrityStatus == IntegrityStatus.verified;

  Map<String, dynamic> toJson() => {
    'datasetId': datasetId,
    'name': name,
    'provider': provider,
    'sourceOrganization': sourceOrganization,
    'sourceUrl': sourceUrl,
    'license': license.toJson(),
    'usageRestrictions': usageRestrictions,
    'version': version,
    'geographicCoverage': geographicCoverage,
    'isIndianRelevant': isIndianRelevant,
    'collectionContext': collectionContext.name,
    'roles': roles.map((e) => e.name).toList(),
    'cropCoverage': cropCoverage,
    'conditionCoverage': conditionCoverage,
    'healthyClassAvailability': healthyClassAvailability,
    'annotationType': annotationType,
    'imageCount': imageCount,
    'trainCount': trainCount,
    'valCount': valCount,
    'testCount': testCount,
    'duplicateCount': duplicateCount,
    'hashingMethod': hashingMethod,
    'checksum': checksum,
    'integrityStatus': integrityStatus.name,
    'ingestionStatus': ingestionStatus.name,
    'localPath': localPath,
    'lastAuditedAt': lastAuditedAt,
  };

  factory DatasetManifest.fromJson(Map<String, dynamic> json) {
    return DatasetManifest(
      datasetId: json['datasetId'] as String? ?? 'unknown',
      name: json['name'] as String? ?? '',
      provider: json['provider'] as String? ?? '',
      sourceOrganization: json['sourceOrganization'] as String? ?? '',
      sourceUrl: json['sourceUrl'] as String? ?? '',
      license: json['license'] != null
          ? DatasetLicense.fromJson(json['license'] as Map<String, dynamic>)
          : const DatasetLicense(licenseName: 'UNKNOWN', status: LicenseStatus.unknown),
      usageRestrictions: json['usageRestrictions'] as String? ?? '',
      version: json['version'] as String? ?? '1.0.0',
      geographicCoverage: json['geographicCoverage'] as String? ?? 'Unknown',
      isIndianRelevant: json['isIndianRelevant'] as bool? ?? true,
      collectionContext: CollectionContext.values.firstWhere(
        (e) => e.name == json['collectionContext'],
        orElse: () => CollectionContext.unknown,
      ),
      roles: (json['roles'] as List<dynamic>?)
              ?.map((e) => DatasetRole.values.firstWhere(
                    (r) => r.name == e,
                    orElse: () => DatasetRole.referenceOnly,
                  ))
              .toList() ??
          const [DatasetRole.referenceOnly],
      cropCoverage: (json['cropCoverage'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      conditionCoverage: (json['conditionCoverage'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      healthyClassAvailability: json['healthyClassAvailability'] as bool? ?? false,
      annotationType: json['annotationType'] as String? ?? 'multi_class_classification',
      imageCount: json['imageCount'] as int? ?? 0,
      trainCount: json['trainCount'] as int? ?? 0,
      valCount: json['valCount'] as int? ?? 0,
      testCount: json['testCount'] as int? ?? 0,
      duplicateCount: json['duplicateCount'] as int? ?? 0,
      hashingMethod: json['hashingMethod'] as String? ?? 'SHA-256',
      checksum: json['checksum'] as String? ?? '',
      integrityStatus: IntegrityStatus.values.firstWhere(
        (e) => e.name == json['integrityStatus'],
        orElse: () => IntegrityStatus.unverified,
      ),
      ingestionStatus: IngestionStatus.values.firstWhere(
        (e) => e.name == json['ingestionStatus'],
        orElse: () => IngestionStatus.notIngested,
      ),
      localPath: json['localPath'] as String? ?? '',
      lastAuditedAt: json['lastAuditedAt'] as String? ?? '',
    );
  }
}
