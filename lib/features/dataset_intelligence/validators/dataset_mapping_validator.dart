// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Dataset Mapping Validator
// Validates raw label to canonical condition mapping integrity.
// STRICT INVARIANT:
// Mappings must resolve only to registered canonical conditions in supported crops.
// ─────────────────────────────────────────────────────────────────────────────

import '../models/dataset_condition_mapping.dart';
import '../../dataset_engineering/canonical_condition_registry.dart';

class MappingValidationResult {
  final bool isValid;
  final int totalMappings;
  final int verifiedCount;
  final int pendingMappingCount;
  final List<String> errors;

  const MappingValidationResult({
    required this.isValid,
    required this.totalMappings,
    required this.verifiedCount,
    required this.pendingMappingCount,
    this.errors = const [],
  });
}

class DatasetMappingValidator {
  DatasetMappingValidator._();

  static MappingValidationResult validate(List<DatasetConditionMapping> mappings) {
    final errors = <String>[];
    int verifiedCount = 0;
    int pendingCount = 0;

    for (final mapping in mappings) {
      if (mapping.mappingStatus == MappingStatus.verified) {
        if (mapping.canonicalConditionId == null || mapping.canonicalConditionId!.isEmpty) {
          errors.add('Mapping for "${mapping.rawLabel}" marked VERIFIED but has null canonicalConditionId.');
        } else {
          final canonical = CanonicalConditionRegistry.getCondition(mapping.canonicalConditionId!);
          if (canonical == null) {
            errors.add('Mapping for "${mapping.rawLabel}" references non-existent condition "${mapping.canonicalConditionId}".');
          } else if (canonical.cropId != mapping.cropId) {
            errors.add('Cross-crop mismatch: Mapping cropId "${mapping.cropId}" != Canonical cropId "${canonical.cropId}".');
          } else {
            verifiedCount++;
          }
        }
      } else {
        pendingCount++;
      }
    }

    return MappingValidationResult(
      isValid: errors.isEmpty,
      totalMappings: mappings.length,
      verifiedCount: verifiedCount,
      pendingMappingCount: pendingCount,
      errors: errors,
    );
  }
}
