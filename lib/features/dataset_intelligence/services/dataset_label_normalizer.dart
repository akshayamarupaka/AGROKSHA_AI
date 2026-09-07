// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Dataset Label Normalizer
// Deterministically maps dataset class folder names to Canonical Condition IDs.
// STRICT INVARIANTS:
// 1. Never dynamically guess or hallucinate condition mappings.
// 2. Unregistered labels must be explicitly flagged as PENDING_MAPPING.
// ─────────────────────────────────────────────────────────────────────────────

import '../../dataset_engineering/canonical_condition_registry.dart';

class NormalizedDatasetLabel {
  final String rawLabel;
  final String? canonicalConditionId;
  final String cropId;
  final ConditionCategory category;
  final MappingStatus mappingStatus;
  final String? rejectionReason;

  const NormalizedDatasetLabel({
    required this.rawLabel,
    this.canonicalConditionId,
    required this.cropId,
    required this.category,
    required this.mappingStatus,
    this.rejectionReason,
  });

  bool get isMapped => mappingStatus == MappingStatus.verified && canonicalConditionId != null;
}

class DatasetLabelNormalizer {
  DatasetLabelNormalizer._();

  static const Map<String, String> _labelToCanonical = {
    // ── Rice Diseases ──
    'bacterial_leaf_blight': 'rice_bacterial_leaf_blight',
    'bacterial leaf blight': 'rice_bacterial_leaf_blight',
    'bacterialblight': 'rice_bacterial_leaf_blight',
    'blb': 'rice_bacterial_leaf_blight',
    'bacterial_leaf_streak': 'rice_bacterial_leaf_streak',
    'bacterial leaf streak': 'rice_bacterial_leaf_streak',
    'bacterialleafstreak': 'rice_bacterial_leaf_streak',
    'bls': 'rice_bacterial_leaf_streak',
    'blast': 'rice_blast',
    'rice_blast': 'rice_blast',
    'rice blast': 'rice_blast',
    'brown_spot': 'rice_brown_spot',
    'brown spot': 'rice_brown_spot',
    'brownspot': 'rice_brown_spot',
    'false_smut': 'rice_false_smut',
    'false smut': 'rice_false_smut',
    'falsesmut': 'rice_false_smut',
    'sheath_blight': 'rice_sheath_blight',
    'sheath blight': 'rice_sheath_blight',
    'sheathblight': 'rice_sheath_blight',
    'leaf_sheath_blight': 'rice_sheath_blight',

    // ── Rice Pests ──
    'leaf_folder': 'rice_leaf_folder',
    'leaf folder': 'rice_leaf_folder',
    'leaffolder': 'rice_leaf_folder',
    'rice_skipper': 'rice_rice_skipper',
    'rice skipper': 'rice_rice_skipper',
    'riceskipper': 'rice_rice_skipper',
    'white_stem_borer': 'rice_white_stem_borer',
    'white stem borer': 'rice_white_stem_borer',
    'whitestemborer': 'rice_white_stem_borer',
    'yellow_stem_borer': 'rice_yellow_stem_borer',
    'yellow stem borer': 'rice_yellow_stem_borer',
    'yellowstemborer': 'rice_yellow_stem_borer',

    // ── Rice Healthy ──
    'rice_healthy': 'rice_healthy',
    'healthy_rice': 'rice_healthy',
    'healthy': 'rice_healthy',

    // ── Maize Diseases ──
    'maydis_leaf_blight': 'maize_maydis_leaf_blight',
    'maydis leaf blight': 'maize_maydis_leaf_blight',
    'maydisleafblight': 'maize_maydis_leaf_blight',
    'turcicum_leaf_blight': 'maize_turcicum_leaf_blight',
    'turcicum leaf blight': 'maize_turcicum_leaf_blight',
    'turcicumleafblight': 'maize_turcicum_leaf_blight',
    'curvularia_leaf_spot': 'maize_curvularia_leaf_spot',
    'curvularia leaf spot': 'maize_curvularia_leaf_spot',
    'curvularialeafspot': 'maize_curvularia_leaf_spot',
    'sorghum_downy_mildew': 'maize_sorghum_downy_mildew',
    'sorghum downy mildew': 'maize_sorghum_downy_mildew',
    'sorghumdownymildew': 'maize_sorghum_downy_mildew',
    'banded_leaf_and_sheath_blight': 'maize_banded_leaf_sheath_blight',

    // ── Maize Pests ──
    'aphid': 'maize_aphid',
    'aphids': 'maize_aphid',
    'maize_aphid': 'maize_aphid',
    'fall_armyworm': 'maize_fall_armyworm',
    'fall armyworm': 'maize_fall_armyworm',
    'fallarmyworm': 'maize_fall_armyworm',
    'faw': 'maize_fall_armyworm',
    'faw_symptoms': 'maize_faw_symptoms',
    'faw symptoms': 'maize_faw_symptoms',
    'fawsymptoms': 'maize_faw_symptoms',
    'fall_armyworm_symptoms': 'maize_faw_symptoms',
    'pink_stem_borer': 'maize_pink_stem_borer',
    'pink stem borer': 'maize_pink_stem_borer',
    'shoot_fly': 'maize_shoot_fly',
    'shoot fly': 'maize_shoot_fly',

    // ── Maize Healthy ──
    'maize_healthy': 'maize_healthy',
    'healthy_maize': 'maize_healthy',
  };

  static NormalizedDatasetLabel normalize({
    required String rawLabel,
    required String cropId,
    required String categoryHint,
  }) {
    final cleaned = rawLabel.trim().toLowerCase().replaceAll('-', '_').replaceAll(RegExp(r'\s+'), '_');

    final canonicalId = _labelToCanonical[cleaned] ?? _labelToCanonical[rawLabel.trim().toLowerCase()];

    if (canonicalId == null) {
      return NormalizedDatasetLabel(
        rawLabel: rawLabel,
        cropId: cropId,
        category: categoryHint == 'pest' ? ConditionCategory.pest : ConditionCategory.disease,
        mappingStatus: MappingStatus.pendingMapping,
        rejectionReason: 'Unregistered label "$rawLabel" requires explicit canonical mapping.',
      );
    }

    final canonical = CanonicalConditionRegistry.getCondition(canonicalId);
    if (canonical == null) {
      return NormalizedDatasetLabel(
        rawLabel: rawLabel,
        cropId: cropId,
        category: categoryHint == 'pest' ? ConditionCategory.pest : ConditionCategory.disease,
        mappingStatus: MappingStatus.pendingMapping,
        rejectionReason: 'Canonical ID "$canonicalId" not found in registry.',
      );
    }

    if (canonical.cropId != cropId) {
      return NormalizedDatasetLabel(
        rawLabel: rawLabel,
        canonicalConditionId: canonicalId,
        cropId: cropId,
        category: canonical.category,
        mappingStatus: MappingStatus.pendingMapping,
        rejectionReason: 'Cross-crop mismatch: source crop "$cropId" vs canonical crop "${canonical.cropId}".',
      );
    }

    return NormalizedDatasetLabel(
      rawLabel: rawLabel,
      canonicalConditionId: canonicalId,
      cropId: canonical.cropId,
      category: canonical.category,
      mappingStatus: MappingStatus.verified,
    );
  }
}
