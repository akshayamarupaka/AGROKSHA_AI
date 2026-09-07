// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Dataset Condition Mapping Model
// Maps raw dataset class labels to verified canonical conditions.
// STRICT INVARIANT:
// Unknown labels must be explicitly mapped to PENDING_MAPPING, never silently mapped.
// ─────────────────────────────────────────────────────────────────────────────

import '../../dataset_engineering/canonical_condition_registry.dart';
import '../../vision_pipeline/models/evidence_types.dart';

class DatasetConditionMapping {
  final String datasetId;
  final String rawLabel;
  final String? canonicalConditionId;
  final String cropId;
  final ConditionCategory category;
  final MappingStatus mappingStatus;
  final VerificationStatus verificationStatus;
  final String notes;

  const DatasetConditionMapping({
    required this.datasetId,
    required this.rawLabel,
    this.canonicalConditionId,
    required this.cropId,
    required this.category,
    required this.mappingStatus,
    this.verificationStatus = VerificationStatus.pendingVerification,
    this.notes = '',
  });

  bool get isMapped => mappingStatus == MappingStatus.verified && canonicalConditionId != null;

  Map<String, dynamic> toJson() => {
    'datasetId': datasetId,
    'rawLabel': rawLabel,
    'canonicalConditionId': canonicalConditionId,
    'cropId': cropId,
    'category': category.name,
    'mappingStatus': mappingStatus.name,
    'verificationStatus': verificationStatus.name,
    'notes': notes,
  };

  factory DatasetConditionMapping.fromJson(Map<String, dynamic> json) {
    return DatasetConditionMapping(
      datasetId: json['datasetId'] as String? ?? '',
      rawLabel: json['rawLabel'] as String? ?? '',
      canonicalConditionId: json['canonicalConditionId'] as String?,
      cropId: json['cropId'] as String? ?? '',
      category: ConditionCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => ConditionCategory.disease,
      ),
      mappingStatus: MappingStatus.values.firstWhere(
        (e) => e.name == json['mappingStatus'],
        orElse: () => MappingStatus.pendingMapping,
      ),
      verificationStatus: VerificationStatus.values.firstWhere(
        (e) => e.name == json['verificationStatus'],
        orElse: () => VerificationStatus.pendingVerification,
      ),
      notes: json['notes'] as String? ?? '',
    );
  }
}
