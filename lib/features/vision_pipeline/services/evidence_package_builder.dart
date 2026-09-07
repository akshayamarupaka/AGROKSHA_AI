// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Step 6: Evidence Package Builder
// Assembles, normalizes, and freezes all upstream evidence from Steps 2, 3, 4,
// and 5 into an immutable, conflict-aware EvidencePackage snapshot.
// STRICT INVARIANTS:
// 1. STEP 6 DOES NOT DIAGNOSE, CHOOSE A DISEASE, OR RECOMMEND TREATMENT.
// 2. Complete provenance preservation for every evidence item.
// 3. Uncertainty, unsure, not-observed, and skipped states are never collapsed into false.
// 4. Conflicts are explicitly detected and preserved; never resolved by guessing.
// 5. Zero LLM calls (no Gemini, no Groq).
// 6. Output is strictly immutable and contains data only (zero service references).
// ─────────────────────────────────────────────────────────────────────────────

import '../../../utils/logger.dart';
import '../models/diagnostic_context.dart';
import '../models/disease_candidate.dart';
import '../models/evidence_package.dart';
import '../models/evidence_types.dart';
import '../models/farmer_evidence.dart';
import '../models/visual_observation.dart';

class EvidencePackageBuilder {
  EvidencePackageBuilder._();

  static const Map<String, String> _core8BotanicalNames = {
    'rice': 'Oryza sativa',
    'cotton': 'Gossypium hirsutum',
    'chilli': 'Capsicum annuum',
    'groundnut': 'Arachis hypogaea',
    'maize': 'Zea mays',
    'tomato': 'Solanum lycopersicum',
    'potato': 'Solanum tuberosum',
    'soybean': 'Glycine max',
  };

  /// Primary Step 6 assembly entrypoint
  static EvidencePackage build({
    String? pipelineId,
    String? fingerprint,
    required VisualObservation visualObservation,
    required DiseaseCandidateSet candidateSet,
    FarmerEvidenceSet? farmerEvidence,
    DiagnosticContext? diagnosticContext,
    WeatherContext? weatherContext,
    AgriculturalKnowledgeContext? knowledgeContext,
    List<EvidenceConflict>? additionalConflicts,
    DateTime? timestamp,
  }) {
    final now = timestamp ?? DateTime.now();
    final effectivePipelineId = pipelineId ?? 'pkg_${now.millisecondsSinceEpoch}';
    final effectiveFingerprint = fingerprint ?? '';

    AppLogger.info('Step 6: Assembling Evidence Package for pipeline [$effectivePipelineId]', tag: 'STEP_6_EVIDENCE');

    // ─────────────────────────────────────────────────────────────────────────
    // 1. Resolve Crop Context
    // ─────────────────────────────────────────────────────────────────────────
    final rawCrop = visualObservation.observedCrop.isNotEmpty
        ? visualObservation.observedCrop
        : (candidateSet.cropId ?? '');
    final cleanCrop = rawCrop.toLowerCase().trim();
    final isCore8 = VisualObservation.core8Crops.contains(cleanCrop);
    final botanicalName = _core8BotanicalNames[cleanCrop] ?? '';
    final cropName = cleanCrop.isNotEmpty
        ? cleanCrop[0].toUpperCase() + cleanCrop.substring(1)
        : 'Unknown Crop';

    final cropContext = CropContext(
      cropId: cleanCrop,
      cropName: cropName,
      botanicalName: botanicalName,
      isCore8: isCore8,
      cropVerification: visualObservation.cropVerification,
    );

    // ─────────────────────────────────────────────────────────────────────────
    // 2. Resolve Context Streams (DiagnosticContext as single source of truth)
    // ─────────────────────────────────────────────────────────────────────────
    final resolvedWeather = weatherContext ?? diagnosticContext?.weatherContext;
    final resolvedKnowledge = knowledgeContext ?? diagnosticContext?.knowledgeContext;
    final resolvedFarmerEvidence = farmerEvidence ?? diagnosticContext?.farmerEvidence;

    // ─────────────────────────────────────────────────────────────────────────
    // 3. Preserve & Sort Candidates Deterministically
    // ─────────────────────────────────────────────────────────────────────────
    final candidateList = List<DiseaseCandidate>.from(candidateSet.candidates);
    candidateList.sort((a, b) {
      final rankComp = a.retrievalRank.compareTo(b.retrievalRank);
      if (rankComp != 0) return rankComp;
      return a.conditionId.compareTo(b.conditionId);
    });

    final frozenCandidateSet = DiseaseCandidateSet(
      status: candidateSet.status,
      cropId: cleanCrop,
      candidates: List.unmodifiable(candidateList),
      message: candidateSet.message,
    );

    // ─────────────────────────────────────────────────────────────────────────
    // 4. Explicit Conflict Detection (Vision vs Farmer Evidence)
    // ─────────────────────────────────────────────────────────────────────────
    final detectedConflicts = <EvidenceConflict>[];

    if (resolvedFarmerEvidence != null) {
      for (final fe in resolvedFarmerEvidence.evidenceItems) {
        // Conflict Case 1: Farmer reports positive feature, Vision explicitly contradicts
        if (fe.isPositive) {
          final obsKey = fe.observationKey.toLowerCase();
          if (obsKey.contains('caterpillar') || obsKey.contains('larva')) {
            if (visualObservation.pestMarkers.isEmpty &&
                !visualObservation.symptomPattern.toLowerCase().contains('caterpillar') &&
                !visualObservation.symptomPattern.toLowerCase().contains('larva')) {
              detectedConflicts.add(
                EvidenceConflict(
                  subject: 'Pest Presence (Caterpillar / Larva)',
                  featureKey: fe.observationKey,
                  provenanceA: EvidenceProvenance.vision,
                  descriptionA: 'No visible caterpillars, larva, or pest markers detected in photo',
                  valueA: false,
                  provenanceB: EvidenceProvenance.farmer,
                  descriptionB: fe.description,
                  valueB: true,
                  explanation: 'Vision perception did not detect pest markers, but farmer reported caterpillar/larva presence.',
                ),
              );
            }
          } else if (obsKey.contains('fold') || obsKey.contains('roll')) {
            if (visualObservation.symptomPattern.toLowerCase().contains('no folding') ||
                visualObservation.symptomPattern.toLowerCase().contains('flat lesions')) {
              detectedConflicts.add(
                EvidenceConflict(
                  subject: 'Leaf Architecture (Folding / Rolling)',
                  featureKey: fe.observationKey,
                  provenanceA: EvidenceProvenance.vision,
                  descriptionA: 'Visual pattern indicates unrolled / flat foliage',
                  valueA: false,
                  provenanceB: EvidenceProvenance.farmer,
                  descriptionB: fe.description,
                  valueB: true,
                  explanation: 'Vision analysis observed flat/unfolded foliage, but farmer reported folded leaves.',
                ),
              );
            }
          }
        }

        // Conflict Case 2: Farmer reports absence (negative), Vision observed the feature
        if (fe.isNegative) {
          final obsKey = fe.observationKey.toLowerCase();
          if (obsKey.contains('water_soaked') || obsKey.contains('leaf_tip')) {
            if (visualObservation.symptomPattern.toLowerCase().contains('water-soaked') ||
                visualObservation.symptomPattern.toLowerCase().contains('leaf tips')) {
              detectedConflicts.add(
                EvidenceConflict(
                  subject: 'Leaf Tip Lesions',
                  featureKey: fe.observationKey,
                  provenanceA: EvidenceProvenance.vision,
                  descriptionA: visualObservation.symptomPattern,
                  valueA: true,
                  provenanceB: EvidenceProvenance.farmer,
                  descriptionB: fe.description,
                  valueB: false,
                  explanation: 'Vision observed water-soaked lesions extending from leaf tips, but farmer reported absence.',
                ),
              );
            }
          }
        }
      }
    }

    if (additionalConflicts != null && additionalConflicts.isNotEmpty) {
      detectedConflicts.addAll(additionalConflicts);
    }

    // ─────────────────────────────────────────────────────────────────────────
    // 5. Determine Overall Package Status
    // ─────────────────────────────────────────────────────────────────────────
    EvidencePackageStatus status;
    if (visualObservation.plantPresence != PlantPresence.plantPresent) {
      status = EvidencePackageStatus.insufficientEvidence;
    } else if (frozenCandidateSet.candidates.isEmpty ||
        frozenCandidateSet.status == DiseaseRetrievalStatus.noMatchingConditions) {
      status = EvidencePackageStatus.noCandidates;
    } else if (resolvedWeather == null ||
        !resolvedWeather.isAvailable ||
        resolvedKnowledge == null ||
        !resolvedKnowledge.isAvailable) {
      status = EvidencePackageStatus.partial;
    } else {
      status = EvidencePackageStatus.complete;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // 6. Freeze Package into Immutable Snapshot
    // ─────────────────────────────────────────────────────────────────────────
    return EvidencePackage(
      packageId: 'pkg_${now.millisecondsSinceEpoch}',
      pipelineId: effectivePipelineId,
      fingerprint: effectiveFingerprint,
      status: status,
      cropContext: cropContext,
      visualObservation: visualObservation,
      candidateSet: frozenCandidateSet,
      farmerEvidence: resolvedFarmerEvidence,
      weatherContext: resolvedWeather,
      knowledgeContext: resolvedKnowledge,
      conflicts: List.unmodifiable(detectedConflicts),
      createdAt: now,
    );
  }
}
