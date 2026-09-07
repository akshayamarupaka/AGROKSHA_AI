// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Multi-Factor Evidence Assessment Service (Phase 18 Calibrated)
// Integrates visual corroboration, discriminative features, farmer questionnaire,
// and environmental context into grounded diagnostic confidence states.
// STRICT INVARIANTS:
// 1. Same image yields deterministic assessment.
// 2. Generic leaf features do not reach STRONG_SUPPORT without explicit discriminative markers.
// 3. Environmental context and reference counts NEVER upgrade evidence to STRONG_SUPPORT on their own.
// 4. "I'm not sure" options have zero weight impact (strictly neutral).
// ─────────────────────────────────────────────────────────────────────────────

import '../models/evidence_types.dart';
import '../models/pipeline_assessment.dart';
import '../models/visual_observation.dart';
import 'candidate_normalizer_service.dart';
import 'dataset_reference_service.dart';
import 'farmer_question_service.dart';

class EvidenceAssessmentService {
  EvidenceAssessmentService._();

  /// Assess multiple canonical candidates against visual observation, farmer responses, and context
  static Future<List<CandidateAssessment>> assessCandidates({
    required List<NormalizedCandidate> candidates,
    required VisualObservation observation,
    required ImageQualityAssessment qualityAssessment,
    EnvironmentalCompatibility? environmentalCompatibility,
    Map<String, String>? answeredQuestions,
  }) async {
    if (candidates.isEmpty) return const [];

    final availableQuestions = FarmerQuestionService.getClarifyingQuestions(
      cropId: candidates.first.cropId,
      observation: observation,
      candidates: candidates.map((c) => CandidateAssessment(
        conditionId: c.canonicalConditionId ?? c.rawName,
        cropId: c.cropId,
        commonName: c.commonName,
        scientificName: c.scientificName,
        category: c.category,
        evidenceState: EvidenceState.moderateSupport,
        verificationStatus: c.verificationStatus,
      )).toList(),
    );

    final assessments = <CandidateAssessment>[];

    for (final candidate in candidates) {
      if (candidate.canonicalConditionId == null) {
        assessments.add(CandidateAssessment(
          conditionId: candidate.rawName.toLowerCase().replaceAll(' ', '_'),
          cropId: candidate.cropId,
          commonName: candidate.commonName,
          scientificName: candidate.scientificName,
          category: ProblemCategory.unknown,
          evidenceState: EvidenceState.unknown,
          verificationStatus: VerificationStatus.pendingVerification,
          internalHeuristicScore: 0.1,
          visualEvidenceSummary: 'Condition not in canonical Core-8 registry.',
        ));
        continue;
      }

      final conditionId = candidate.canonicalConditionId!;
      final refInfo = await DatasetReferenceService.getReferenceInfo(conditionId);

      // Start baseline visual heuristic score
      double heuristic = 0.50;

      // 1. Visual feature corroboration
      final obsText = '${observation.lesionShape} ${observation.lesionColor} ${observation.symptomPattern} ${observation.pestMarkers.join(" ")}'.toLowerCase();
      final nameClean = candidate.commonName.toLowerCase();
      final hasDirectVisualName = observation.visualCandidateNames.any((v) => v.toLowerCase().contains(nameClean));
      final hasVisualSymptomMatch = obsText.contains(nameClean) || observation.symptomPattern.isNotEmpty;

      if (hasDirectVisualName && hasVisualSymptomMatch) {
        heuristic += 0.15;
      } else if (hasDirectVisualName || hasVisualSymptomMatch) {
        heuristic += 0.05;
      }

      // 2. Discriminative Feature Evaluation across Core-8 conditions
      if (conditionId == 'rice_leaf_folder') {
        final hasPestSpecificMarkers = obsText.contains('fold') ||
            obsText.contains('stitch') ||
            obsText.contains('caterpillar') ||
            obsText.contains('larva') ||
            obsText.contains('web') ||
            obsText.contains('frass');
        if (hasPestSpecificMarkers) {
          heuristic += 0.20;
        }
      } else if (conditionId == 'rice_bacterial_leaf_blight') {
        final hasBacterialMarks = obsText.contains('wavy') ||
            obsText.contains('water-soaked') ||
            obsText.contains('ooze') ||
            obsText.contains('undulate') ||
            obsText.contains('kresek');
        if (hasBacterialMarks) {
          heuristic += 0.20;
        }
      } else if (conditionId == 'rice_sheath_blight') {
        final hasSheathMarks = obsText.contains('snake-skin') ||
            obsText.contains('sheath') ||
            obsText.contains('banded') ||
            obsText.contains('water-line');
        if (hasSheathMarks) {
          heuristic += 0.20;
        }
      } else if (conditionId == 'rice_brown_spot') {
        final hasSpotMarks = obsText.contains('circular spot') ||
            obsText.contains('oval brown') ||
            obsText.contains('yellow halo') ||
            obsText.contains('eye-shaped');
        if (hasSpotMarks) {
          heuristic += 0.20;
        }
      } else if (conditionId == 'maize_turcicum_leaf_blight') {
        final hasTurcicumMarks = obsText.contains('cigar') ||
            obsText.contains('spindle') ||
            obsText.contains('large elongated') ||
            obsText.contains('turcicum');
        if (hasTurcicumMarks) {
          heuristic += 0.20;
        }
      } else if (conditionId == 'maize_maydis_leaf_blight') {
        final hasMaydisMarks = obsText.contains('rectangular') ||
            obsText.contains('diamond') ||
            obsText.contains('vein-bounded') ||
            obsText.contains('maydis');
        if (hasMaydisMarks) {
          heuristic += 0.20;
        }
      } else if (conditionId == 'tomato_early_blight') {
        final hasEbMarks = obsText.contains('concentric') ||
            obsText.contains('target-board') ||
            obsText.contains('target ring');
        if (hasEbMarks) {
          heuristic += 0.20;
        }
      } else if (conditionId == 'tomato_late_blight') {
        final hasLbMarks = obsText.contains('water-soaked rot') ||
            obsText.contains('cottony') ||
            obsText.contains('downy') ||
            obsText.contains('late blight');
        if (hasLbMarks) {
          heuristic += 0.20;
        }
      } else if (conditionId == 'groundnut_early_leaf_spot') {
        final hasEarlyTikka = obsText.contains('prominent yellow halo') ||
            obsText.contains('bright yellow halo') ||
            obsText.contains('upper leaf');
        if (hasEarlyTikka) {
          heuristic += 0.20;
        }
      } else if (conditionId == 'groundnut_late_leaf_spot') {
        final hasLateTikka = obsText.contains('carbon-black') ||
            obsText.contains('lower leaf') ||
            obsText.contains('without halo');
        if (hasLateTikka) {
          heuristic += 0.20;
        }
      } else if (conditionId == 'chilli_thrips') {
        final hasThripsMarks = obsText.contains('upward') ||
            obsText.contains('boat-shaped') ||
            obsText.contains('silvery');
        if (hasThripsMarks) {
          heuristic += 0.20;
        }
      } else if (conditionId == 'chilli_mites') {
        final hasMiteMarks = obsText.contains('downward') ||
            obsText.contains('inverted boat') ||
            obsText.contains('bronzed');
        if (hasMiteMarks) {
          heuristic += 0.20;
        }
      }

      // 3. Environmental context (contextual modifier only; never alone creates strong evidence)
      if (environmentalCompatibility != null) {
        if (environmentalCompatibility.cautionNotes.isNotEmpty) {
          heuristic -= 0.10;
        }
      }

      // 4. Farmer questionnaire answer evidence
      if (answeredQuestions != null && answeredQuestions.isNotEmpty) {
        for (final entry in answeredQuestions.entries) {
          final qId = entry.key;
          final optId = entry.value;

          final question = availableQuestions.cast<FarmerQuestion?>().firstWhere(
            (q) => q?.id == qId,
            orElse: () => null,
          );

          if (question != null) {
            final option = question.options.cast<QuestionOption?>().firstWhere(
              (o) => o?.id == optId,
              orElse: () => null,
            );

            // "I'm not sure" has isNeutralUnsure = true and zero weight impact
            if (option != null && !option.isNeutralUnsure && option.candidateWeights.containsKey(conditionId)) {
              heuristic += option.candidateWeights[conditionId]!;
            }
          }
        }
      }

      heuristic = heuristic.clamp(0.0, 1.0);

      // 5. Strict EvidenceState Gating (Hard gate for STRONG_SUPPORT)
      EvidenceState state;
      final isVerifiedCondition = candidate.verificationStatus == VerificationStatus.verified;
      final hasNoEnvironmentalConflict = environmentalCompatibility?.cautionNotes.isEmpty ?? true;

      // STRONG_SUPPORT requires >= 0.80 score, verified record, and zero environmental contradictions
      if (heuristic >= 0.80 && isVerifiedCondition && hasNoEnvironmentalConflict) {
        state = EvidenceState.strongSupport;
      } else if (heuristic >= 0.50) {
        state = EvidenceState.moderateSupport;
      } else if (heuristic >= 0.30) {
        state = EvidenceState.weakSupport;
      } else {
        state = EvidenceState.insufficientEvidence;
      }

      CandidateDiagnosisStatus diagStatus;
      if (state == EvidenceState.strongSupport) {
        diagStatus = CandidateDiagnosisStatus.supportedDiagnosis;
      } else if (state == EvidenceState.moderateSupport) {
        diagStatus = CandidateDiagnosisStatus.possibleMatch;
      } else {
        diagStatus = CandidateDiagnosisStatus.candidate;
      }

      assessments.add(CandidateAssessment(
        conditionId: conditionId,
        cropId: candidate.cropId,
        commonName: candidate.commonName,
        scientificName: candidate.scientificName,
        category: candidate.category,
        evidenceState: state,
        verificationStatus: candidate.verificationStatus,
        referenceEvidenceState: refInfo.referenceSampleCount > 0 ? ReferenceEvidenceState.available : ReferenceEvidenceState.unavailable,
        candidateDiagnosisStatus: diagStatus,
        internalHeuristicScore: heuristic,
        visualEvidenceSummary: observation.symptomPattern.isNotEmpty
            ? observation.symptomPattern
            : '${observation.lesionShape} ${observation.lesionColor}'.trim(),
        environmentalNotes: environmentalCompatibility?.contextualNotes.join('; ') ?? '',
        datasetReferenceCount: refInfo.referenceSampleCount,
      ));
    }

    // Deterministic sort: highest heuristic score first; ties broken lexicographically by conditionId
    assessments.sort((a, b) {
      final scoreCmp = b.internalHeuristicScore.compareTo(a.internalHeuristicScore);
      if (scoreCmp != 0) return scoreCmp;
      return a.conditionId.compareTo(b.conditionId);
    });

    return assessments;
  }
}
