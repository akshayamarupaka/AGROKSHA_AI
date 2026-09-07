// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Dataset Label Normalizer
// Deterministically maps raw dataset folder names to canonical conditions.
// ─────────────────────────────────────────────────────────────────────────────

import 'canonical_condition_registry.dart';

class NormalizedLabel {
  final String cropId;
  final ConditionCategory category;
  final String canonicalConditionId;
  final MappingStatus mappingStatus;

  const NormalizedLabel({
    required this.cropId,
    required this.category,
    required this.canonicalConditionId,
    required this.mappingStatus,
  });

  Map<String, dynamic> toJson() => {
    'cropId': cropId,
    'category': category.name,
    'canonicalConditionId': canonicalConditionId,
    'mappingStatus': mappingStatus == MappingStatus.verified ? 'VERIFIED' : 'PENDING_MAPPING',
  };
}

class DatasetLabelNormalizer {
  DatasetLabelNormalizer._();

  static const Map<String, String> _riceDiseaseMap = {
    '01_bacterial_leaf_blight': 'rice_bacterial_leaf_blight',
    '02_brown_spot': 'rice_brown_spot',
    '03_false_smut': 'rice_false_smut',
    '04_leaf_sheath_blight': 'rice_sheath_blight',
  };

  static const Map<String, String> _ricePestMap = {
    '05_leaf_folder': 'rice_leaf_folder',
    '06_rice_skipper': 'rice_rice_skipper',
    '07_white_stem_borer': 'rice_white_stem_borer',
    '08_yellow_stem_borer': 'rice_yellow_stem_borer',
  };

  static const Map<String, String> _maizeDiseaseMap = {
    '01_maydis_leaf_blight': 'maize_maydis_leaf_blight',
    '02_turcicum_leaf_blight': 'maize_turcicum_leaf_blight',
    '03_curvularia_leaf_spot': 'maize_curvularia_leaf_spot',
    '04_sorghum_downy_mildew': 'maize_sorghum_downy_mildew',
  };

  static const Map<String, String> _maizePestMap = {
    '01_aphid': 'maize_aphid',
    '02_fall_armyworm': 'maize_fall_armyworm',
    '03_faw_symptoms': 'maize_faw_symptoms',
  };

  /// Deterministically normalize a raw folder and category for a given crop
  static NormalizedLabel normalize({
    required String rawCrop,
    required String rawFolder,
    required String rawCategory,
  }) {
    final cropClean = rawCrop.toLowerCase().trim();
    final folderClean = rawFolder.toLowerCase().trim();
    final catClean = rawCategory.toLowerCase().trim();

    String? candidateConditionId;
    ConditionCategory resolvedCategory;

    // Check Healthy
    if (folderClean == 'healthy' || catClean == 'healthy') {
      resolvedCategory = ConditionCategory.healthy;
      if (cropClean == 'rice') candidateConditionId = 'rice_healthy';
      if (cropClean == 'maize') candidateConditionId = 'maize_healthy';
    }
    // Check Rice
    else if (cropClean == 'rice') {
      if (_riceDiseaseMap.containsKey(folderClean)) {
        resolvedCategory = ConditionCategory.disease;
        candidateConditionId = _riceDiseaseMap[folderClean];
      } else if (_ricePestMap.containsKey(folderClean)) {
        resolvedCategory = ConditionCategory.pest;
        candidateConditionId = _ricePestMap[folderClean];
      } else {
        resolvedCategory = catClean.contains('pest') || catClean.contains('insect')
            ? ConditionCategory.pest
            : ConditionCategory.disease;
      }
    }
    // Check Maize
    else if (cropClean == 'maize') {
      if (_maizeDiseaseMap.containsKey(folderClean)) {
        resolvedCategory = ConditionCategory.disease;
        candidateConditionId = _maizeDiseaseMap[folderClean];
      } else if (_maizePestMap.containsKey(folderClean)) {
        resolvedCategory = ConditionCategory.pest;
        candidateConditionId = _maizePestMap[folderClean];
      } else {
        resolvedCategory = catClean.contains('pest') || catClean.contains('insect')
            ? ConditionCategory.pest
            : ConditionCategory.disease;
      }
    } else {
      resolvedCategory = ConditionCategory.disease;
    }

    // Verify against registry
    if (candidateConditionId != null &&
        CanonicalConditionRegistry.isValidCondition(cropClean, candidateConditionId)) {
      return NormalizedLabel(
        cropId: cropClean,
        category: resolvedCategory,
        canonicalConditionId: candidateConditionId,
        mappingStatus: MappingStatus.verified,
      );
    }

    // If unverified, mark as pending mapping rather than inventing a condition
    return NormalizedLabel(
      cropId: cropClean,
      category: resolvedCategory,
      canonicalConditionId: candidateConditionId ?? '${cropClean}_$folderClean',
      mappingStatus: MappingStatus.pendingMapping,
    );
  }
}
