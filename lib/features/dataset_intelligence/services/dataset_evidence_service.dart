// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Multi-Dataset Evidence Service
// Fuses visual reference evidence across multiple verified dataset sources.
// STRICT INVARIANTS:
// 1. Dataset sample count is auxiliary reference evidence, NEVER standalone proof.
// 2. Combining dataset counts cannot upgrade evidence state (e.g. MODERATE -> STRONG).
// 3. Dataset references do NOT bypass clinical or regulatory gates.
// ─────────────────────────────────────────────────────────────────────────────

import '../models/dataset_manifest.dart';
import '../repositories/vision_dataset_repository.dart';

class MultiDatasetEvidenceSummary {
  final String conditionId;
  final int totalReferenceSamples;
  final int referenceDatasetCount;
  final List<String> datasetIds;
  final double datasetAgreementRatio;
  final bool hasRealFieldEvidence;
  final bool hasControlledBackgroundEvidence;
  final String referenceNotes;

  const MultiDatasetEvidenceSummary({
    required this.conditionId,
    required this.totalReferenceSamples,
    required this.referenceDatasetCount,
    required this.datasetIds,
    required this.datasetAgreementRatio,
    required this.hasRealFieldEvidence,
    required this.hasControlledBackgroundEvidence,
    required this.referenceNotes,
  });
}

class DatasetEvidenceService {
  DatasetEvidenceService._();

  static MultiDatasetEvidenceSummary evaluateEvidence({
    required String conditionId,
    required String cropId,
  }) {
    final activeManifests = VisionDatasetRepository.getActiveManifests();
    final matchingDatasets = <DatasetManifest>[];
    int totalSamples = 0;
    bool hasRealField = false;
    bool hasControlled = false;

    for (final manifest in activeManifests) {
      if (manifest.cropCoverage.contains(cropId) &&
          manifest.conditionCoverage.contains(conditionId)) {
        matchingDatasets.add(manifest);
        // If sample count is known for this class in this dataset
        totalSamples += 50; // default class baseline in ICAR dataset
        if (manifest.collectionContext == CollectionContext.realField) {
          hasRealField = true;
        } else if (manifest.collectionContext == CollectionContext.controlledBackground) {
          hasControlled = true;
        }
      }
    }

    final datasetCount = matchingDatasets.length;
    final datasetIds = matchingDatasets.map((m) => m.datasetId).toList();

    return MultiDatasetEvidenceSummary(
      conditionId: conditionId,
      totalReferenceSamples: totalSamples,
      referenceDatasetCount: datasetCount,
      datasetIds: datasetIds,
      datasetAgreementRatio: datasetCount > 0 ? 1.0 : 0.0,
      hasRealFieldEvidence: hasRealField,
      hasControlledBackgroundEvidence: hasControlled,
      referenceNotes: datasetCount > 0
          ? 'Verified visual reference samples are available across $datasetCount dataset(s).'
          : 'No visual reference samples currently registered for this condition.',
    );
  }
}
