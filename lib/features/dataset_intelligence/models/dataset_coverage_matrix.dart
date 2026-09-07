// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Dataset & Knowledge Coverage Matrix Model
// Programmatically maps Core-8 conditions across Vision, Knowledge, Management,
// Regulatory, and Production Eligibility layers.
// STRICT INVARIANTS:
// 1. Vision support alone does NOT establish production diagnosis eligibility.
// 2. Management support requires independent agronomic and clinical evidence.
// 3. Regulatory support is true only when statutory registration is approved.
// ─────────────────────────────────────────────────────────────────────────────

import '../../dataset_engineering/canonical_condition_registry.dart';

class ConditionCoverageEntry {
  final String cropId;
  final String conditionId;
  final String commonName;
  final String scientificName;
  final ConditionCategory category;
  final bool hasVisionSupport;
  final List<String> visionDatasetIds;
  final int referenceImageCount;
  final bool hasKnowledgeSupport;
  final String knowledgeSource;
  final bool hasManagementSupport;
  final String managementSource;
  final bool hasRegulatorySupport;
  final String regulatoryStatus;
  final bool isProductionDiagnosisEligible;
  final bool isProductionTreatmentEligible;

  const ConditionCoverageEntry({
    required this.cropId,
    required this.conditionId,
    required this.commonName,
    this.scientificName = '',
    required this.category,
    required this.hasVisionSupport,
    this.visionDatasetIds = const [],
    this.referenceImageCount = 0,
    required this.hasKnowledgeSupport,
    this.knowledgeSource = 'NOT_AVAILABLE',
    required this.hasManagementSupport,
    this.managementSource = 'NOT_AVAILABLE',
    required this.hasRegulatorySupport,
    this.regulatoryStatus = 'REGULATORY_VERIFICATION_PENDING',
    required this.isProductionDiagnosisEligible,
    required this.isProductionTreatmentEligible,
  });

  Map<String, dynamic> toJson() => {
    'cropId': cropId,
    'conditionId': conditionId,
    'commonName': commonName,
    'scientificName': scientificName,
    'category': category.name,
    'hasVisionSupport': hasVisionSupport,
    'visionDatasetIds': visionDatasetIds,
    'referenceImageCount': referenceImageCount,
    'hasKnowledgeSupport': hasKnowledgeSupport,
    'knowledgeSource': knowledgeSource,
    'hasManagementSupport': hasManagementSupport,
    'managementSource': managementSource,
    'hasRegulatorySupport': hasRegulatorySupport,
    'regulatoryStatus': regulatoryStatus,
    'isProductionDiagnosisEligible': isProductionDiagnosisEligible,
    'isProductionTreatmentEligible': isProductionTreatmentEligible,
  };

  factory ConditionCoverageEntry.fromJson(Map<String, dynamic> json) {
    return ConditionCoverageEntry(
      cropId: json['cropId'] as String? ?? '',
      conditionId: json['conditionId'] as String? ?? '',
      commonName: json['commonName'] as String? ?? '',
      scientificName: json['scientificName'] as String? ?? '',
      category: ConditionCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => ConditionCategory.disease,
      ),
      hasVisionSupport: json['hasVisionSupport'] as bool? ?? false,
      visionDatasetIds: (json['visionDatasetIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      referenceImageCount: json['referenceImageCount'] as int? ?? 0,
      hasKnowledgeSupport: json['hasKnowledgeSupport'] as bool? ?? false,
      knowledgeSource: json['knowledgeSource'] as String? ?? 'NOT_AVAILABLE',
      hasManagementSupport: json['hasManagementSupport'] as bool? ?? false,
      managementSource: json['managementSource'] as String? ?? 'NOT_AVAILABLE',
      hasRegulatorySupport: json['hasRegulatorySupport'] as bool? ?? false,
      regulatoryStatus: json['regulatoryStatus'] as String? ?? 'REGULATORY_VERIFICATION_PENDING',
      isProductionDiagnosisEligible: json['isProductionDiagnosisEligible'] as bool? ?? false,
      isProductionTreatmentEligible: json['isProductionTreatmentEligible'] as bool? ?? false,
    );
  }
}

class DatasetCoverageMatrix {
  final String version;
  final DateTime generatedAt;
  final int totalCore8Crops;
  final int totalConditions;
  final int visionSupportedConditions;
  final int knowledgeSupportedConditions;
  final int managementSupportedConditions;
  final int regulatoryApprovedConditions;
  final int productionDiagnosisEligibleConditions;
  final int productionTreatmentEligibleConditions;
  final List<ConditionCoverageEntry> entries;

  const DatasetCoverageMatrix({
    this.version = '1.0.0',
    required this.generatedAt,
    required this.totalCore8Crops,
    required this.totalConditions,
    required this.visionSupportedConditions,
    required this.knowledgeSupportedConditions,
    required this.managementSupportedConditions,
    required this.regulatoryApprovedConditions,
    required this.productionDiagnosisEligibleConditions,
    required this.productionTreatmentEligibleConditions,
    required this.entries,
  });

  Map<String, dynamic> toJson() => {
    'version': version,
    'generatedAt': generatedAt.toIso8601String(),
    'summary': {
      'totalCore8Crops': totalCore8Crops,
      'totalConditions': totalConditions,
      'visionSupportedConditions': visionSupportedConditions,
      'knowledgeSupportedConditions': knowledgeSupportedConditions,
      'managementSupportedConditions': managementSupportedConditions,
      'regulatoryApprovedConditions': regulatoryApprovedConditions,
      'productionDiagnosisEligibleConditions': productionDiagnosisEligibleConditions,
      'productionTreatmentEligibleConditions': productionTreatmentEligibleConditions,
    },
    'entries': entries.map((e) => e.toJson()).toList(),
  };
}
