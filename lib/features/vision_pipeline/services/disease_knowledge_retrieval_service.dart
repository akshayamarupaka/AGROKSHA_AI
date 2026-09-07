// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Step 3: Disease Knowledge Retrieval Service
// Retrieves and ranks verified candidate agricultural conditions based on
// Step 2 visual evidence and established crop context.
// STRICT INVARIANTS:
// 1. STEP 3 IS RETRIEVAL, NOT FINAL DIAGNOSIS.
// 2. Strict crop filtering: crop-compatible conditions only.
// 3. No synthetic/hallucinated diseases or symptoms.
// 4. Never populates treatments, active ingredients, commercial products, dosages, or prices.
// 5. Preserves unresolved missing evidence for Step 4 targeted farmer questions.
// 6. No AI calls (no Gemini, no Groq).
// ─────────────────────────────────────────────────────────────────────────────

import '../../../utils/logger.dart';
import '../../dataset_engineering/canonical_condition_registry.dart';
import '../../dataset_intelligence/repositories/agricultural_knowledge_repository.dart';
import '../models/evidence_types.dart';
import '../models/visual_observation.dart';
import '../models/disease_candidate.dart';
import '../knowledge/disease_knowledge_repository.dart';

class DiseaseKnowledgeRetrievalService {
  DiseaseKnowledgeRetrievalService._();

  static IDiseaseKnowledgeRepository _defaultRepository = DiseaseKnowledgeRepository();

  /// Configure custom repository (primarily for dependency injection and automated testing)
  static void setRepository(IDiseaseKnowledgeRepository repository) {
    _defaultRepository = repository;
  }

  /// Reset to default repository
  static void resetRepository() {
    _defaultRepository = DiseaseKnowledgeRepository();
  }

  /// Core retrieval method: converts Step 2 VisualObservation into ranked DiseaseCandidateSet
  static Future<DiseaseCandidateSet> retrieveCandidates({
    required VisualObservation observation,
    String? selectedCrop,
    IDiseaseKnowledgeRepository? repository,
  }) async {
    final repo = repository ?? _defaultRepository;

    // ─────────────────────────────────────────────────────────────────────────
    // 1. Crop Context Extraction & Validation
    // ─────────────────────────────────────────────────────────────────────────
    final cleanCrop = _extractCropContext(observation, selectedCrop);

    if (cleanCrop == null || cleanCrop.isEmpty) {
      AppLogger.warning('Step 3: Insufficient crop context for condition retrieval', tag: 'STEP_3_RETRIEVAL');
      return DiseaseCandidateSet.insufficientCropContext(
        message: 'Could not establish definitive crop context from image or input. Crop identification is required for knowledge retrieval.',
      );
    }

    final formattedCropName = _formatCropName(cleanCrop);
    AppLogger.info('Step 3: Retrieving verified conditions for crop: $formattedCropName ($cleanCrop)', tag: 'STEP_3_RETRIEVAL');

    // ─────────────────────────────────────────────────────────────────────────
    // 2. Retrieve Crop-Compatible Conditions from Knowledge Source
    // ─────────────────────────────────────────────────────────────────────────
    List<AgronomicConditionKnowledge> cropConditions;
    try {
      cropConditions = await repo.getConditionsForCrop(cleanCrop);
    } on KnowledgeSourceUnavailableException catch (e) {
      AppLogger.error('Step 3: Knowledge source unavailable: $e', tag: 'STEP_3_RETRIEVAL');
      return DiseaseCandidateSet.knowledgeSourceUnavailable(
        cropId: cleanCrop,
        message: e.message,
      );
    } on KnowledgeRetrievalException catch (e) {
      AppLogger.error('Step 3: Knowledge retrieval query error: $e', tag: 'STEP_3_RETRIEVAL');
      return DiseaseCandidateSet.retrievalError(
        cropId: cleanCrop,
        error: e.message,
      );
    } catch (e) {
      AppLogger.error('Step 3: Unexpected error during retrieval: $e', tag: 'STEP_3_RETRIEVAL');
      return DiseaseCandidateSet.retrievalError(
        cropId: cleanCrop,
        error: e.toString(),
      );
    }

    // Strict crop isolation: enforce condition.cropId == cleanCrop
    final isolatedConditions = cropConditions
        .where((c) => c.cropId.toLowerCase() == cleanCrop.toLowerCase())
        .toList();

    if (isolatedConditions.isEmpty) {
      AppLogger.info('Step 3: No conditions registered in knowledge base for crop: $cleanCrop', tag: 'STEP_3_RETRIEVAL');
      return DiseaseCandidateSet.noMatchingConditions(
        cropId: cleanCrop,
        cropName: formattedCropName,
        message: 'No registered conditions found in verified knowledge repository for crop: $formattedCropName.',
      );
    }

    // ─────────────────────────────────────────────────────────────────────────
    // 3. Evidence & Symptom Matching
    // ─────────────────────────────────────────────────────────────────────────
    final scoredCandidates = <_CandidateScoringWrapper>[];

    for (final condition in isolatedConditions) {
      final matchedEvidence = <String>[];
      final missingEvidence = <String>[];
      int score = 0;

      // Dimension A: Affected Plant Organ
      final organMatch = _matchPlantOrgan(observation.plantOrgan, condition.affectedOrgans);
      if (organMatch) {
        matchedEvidence.add('Affected organ alignment: ${observation.plantOrgan.name}');
        score += 15;
      }

      // Dimension B: Visual Candidate Names Corroboration
      final visualNameMatch = _matchVisualCandidateNames(observation.visualCandidateNames, condition);
      if (visualNameMatch != null) {
        matchedEvidence.add('Visual perception candidate match: $visualNameMatch');
        score += 30;
      }

      // If specific visual candidates were identified, enforce alignment unless physical pest markers corroborate
      final hasSpecificVisualCandidates = observation.visualCandidateNames
          .where((name) => !_isGenericCandidateName(name))
          .isNotEmpty;
      if (hasSpecificVisualCandidates && visualNameMatch == null && observation.pestMarkers.isEmpty) {
        continue;
      }

      // Dimension C: Lesion Shape Corroboration
      if (observation.lesionShape.isNotEmpty && observation.lesionShape.toLowerCase() != 'none') {
        if (_containsAnyKeyword(condition.visualCharacteristics + condition.symptoms.join(' '), observation.lesionShape)) {
          matchedEvidence.add('Lesion shape: ${observation.lesionShape}');
          score += 10;
        }
      }

      // Dimension D: Lesion Coloration Corroboration
      if (observation.lesionColor.isNotEmpty && observation.lesionColor.toLowerCase() != 'none') {
        if (_containsAnyKeyword(condition.visualCharacteristics + condition.symptoms.join(' '), observation.lesionColor)) {
          matchedEvidence.add('Lesion color: ${observation.lesionColor}');
          score += 10;
        }
      }

      // Dimension E: Pest Markers Corroboration
      if (observation.pestMarkers.isNotEmpty) {
        for (final marker in observation.pestMarkers) {
          if (_containsAnyKeyword(condition.visualCharacteristics + condition.symptoms.join(' '), marker) ||
              condition.category == ConditionCategory.pest) {
            matchedEvidence.add('Pest evidence: $marker');
            score += 15;
          }
        }
      }

      // Dimension F: Symptom Pattern Corroboration
      if (observation.symptomPattern.isNotEmpty && observation.symptomPattern.toLowerCase() != 'none') {
        if (_containsAnyKeyword(condition.visualCharacteristics + condition.symptoms.join(' '), observation.symptomPattern)) {
          matchedEvidence.add('Symptom pattern corroboration: ${observation.symptomPattern}');
          score += 10;
        }
      }

      // Dimension G: Healthy Plant State
      if (observation.symptomStatus == SymptomStatus.healthyAppearance && condition.category == ConditionCategory.healthy) {
        matchedEvidence.add('Healthy crop appearance corroborated by visual observation.');
        score += 50;
      }

      // Identify Missing / Unresolved Symptoms for Step 4 Handoff
      for (final symptom in condition.symptoms) {
        if (!_isSymptomObserved(symptom, matchedEvidence, observation)) {
          missingEvidence.add(symptom);
        }
      }

      // Only retain conditions that have sufficient corroboration
      // Do not match a disease merely because a generic single symptom word looks similar
      if (visualNameMatch != null || score >= 20) {
        scoredCandidates.add(_CandidateScoringWrapper(
          condition: condition,
          score: score,
          matchedEvidence: matchedEvidence,
          missingEvidence: missingEvidence,
        ));
      }
    }

    if (scoredCandidates.isEmpty) {
      AppLogger.info('Step 3: No conditions matched observable symptoms for $cleanCrop', tag: 'STEP_3_RETRIEVAL');
      return DiseaseCandidateSet.noMatchingConditions(
        cropId: cleanCrop,
        cropName: formattedCropName,
        message: 'Visible symptoms could not be matched to verified condition profiles for $formattedCropName.',
      );
    }

    // ─────────────────────────────────────────────────────────────────────────
    // 4. Deterministic Ranking
    // ─────────────────────────────────────────────────────────────────────────
    // Sort descending by score; tie-break alphabetically by conditionId for absolute determinism
    scoredCandidates.sort((a, b) {
      final cmp = b.score.compareTo(a.score);
      if (cmp != 0) return cmp;
      return a.condition.conditionId.compareTo(b.condition.conditionId);
    });

    final rankedCandidates = <DiseaseCandidate>[];
    for (int i = 0; i < scoredCandidates.length; i++) {
      final item = scoredCandidates[i];
      final cond = item.condition;

      final probCategory = cond.category == ConditionCategory.pest
          ? ProblemCategory.pest
          : (cond.category == ConditionCategory.healthy
              ? ProblemCategory.healthy
              : ProblemCategory.disease);

      final sourceRef = cond.sourceReferences.isNotEmpty
          ? cond.sourceReferences.first
          : 'ICAR / Central Agronomic Knowledge Repository';

      rankedCandidates.add(DiseaseCandidate(
        conditionId: cond.conditionId,
        conditionName: cond.commonName,
        scientificName: cond.scientificName,
        cropId: cleanCrop,
        cropName: formattedCropName,
        category: probCategory,
        matchedEvidence: item.matchedEvidence,
        missingEvidence: item.missingEvidence,
        retrievalBasis: 'Crop relationship ($formattedCropName) verified with ${item.matchedEvidence.length} corroborating visual markers.',
        retrievalRank: i + 1,
        sourceInformation: sourceRef,
        verificationStatus: cond.verificationStatus,
      ));
    }

    AppLogger.info('Step 3: Successfully retrieved ${rankedCandidates.length} candidate conditions for $formattedCropName', tag: 'STEP_3_RETRIEVAL');

    return DiseaseCandidateSet(
      status: DiseaseRetrievalStatus.success,
      cropId: cleanCrop,
      cropName: formattedCropName,
      candidates: rankedCandidates,
      message: 'Retrieved ${rankedCandidates.length} verified candidate conditions.',
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Helper methods
  // ───────────────────────────────────────────────────────────────────────────

  /// Extracts and normalizes crop context strictly from visual observation and input
  static String? _extractCropContext(VisualObservation observation, String? selectedCrop) {
    // 1. If vision identified crop and verified it as supported
    if (observation.observedCrop.isNotEmpty && observation.observedCrop != 'unknown') {
      final normalized = _normalizeCropName(observation.observedCrop);
      if (CanonicalConditionRegistry.isValidCrop(normalized)) {
        return normalized;
      }
    }

    // 2. If caller provided selected crop
    if (selectedCrop != null && selectedCrop.trim().isNotEmpty && selectedCrop != 'unknown') {
      final normalized = _normalizeCropName(selectedCrop);
      if (CanonicalConditionRegistry.isValidCrop(normalized)) {
        // If vision explicitly marked crop as unsupportedCrop and not matching, reject
        if (observation.cropVerification == CropVerification.unsupportedCrop &&
            observation.observedCrop.isNotEmpty &&
            _normalizeCropName(observation.observedCrop) != normalized) {
          return null;
        }
        return normalized;
      }
    }

    // 3. If cropVerification is uncertain and no valid selected crop
    if (observation.cropVerification == CropVerification.uncertainCrop &&
        (selectedCrop == null || selectedCrop.trim().isEmpty)) {
      return null;
    }

    return null;
  }

  /// Normalizes colloquial Indian crop names to canonical identifiers
  static String _normalizeCropName(String raw) {
    final lower = raw.toLowerCase().trim();
    if (lower == 'paddy' || lower == 'rice') return 'rice';
    if (lower == 'corn' || lower == 'maize') return 'maize';
    if (lower == 'cotton') return 'cotton';
    if (lower == 'chilli' || lower == 'chili' || lower == 'pepper') return 'chilli';
    if (lower == 'groundnut' || lower == 'peanut') return 'groundnut';
    if (lower == 'tomato') return 'tomato';
    if (lower == 'potato') return 'potato';
    if (lower == 'soybean' || lower == 'soya') return 'soybean';
    return lower;
  }

  static String _formatCropName(String cropId) {
    switch (cropId.toLowerCase()) {
      case 'rice':
        return 'Rice';
      case 'cotton':
        return 'Cotton';
      case 'chilli':
        return 'Chilli';
      case 'groundnut':
        return 'Groundnut';
      case 'maize':
        return 'Maize';
      case 'tomato':
        return 'Tomato';
      case 'potato':
        return 'Potato';
      case 'soybean':
        return 'Soybean';
      default:
        if (cropId.isEmpty) return 'Unknown Crop';
        return cropId[0].toUpperCase() + cropId.substring(1);
    }
  }

  /// Evaluates plant organ alignment
  static bool _matchPlantOrgan(PlantOrgan organ, List<String> affectedOrgans) {
    if (organ == PlantOrgan.unknown) return false;
    final organName = organ.name.toLowerCase();
    for (final aff in affectedOrgans) {
      final a = aff.toLowerCase();
      if (a.contains(organName) || organName.contains(a)) return true;
      if (organ == PlantOrgan.leaf && (a.contains('foliage') || a.contains('leaves') || a.contains('blade'))) return true;
      if (organ == PlantOrgan.stem && (a.contains('culm') || a.contains('twig') || a.contains('stalk'))) return true;
      if (organ == PlantOrgan.fruit && (a.contains('pod') || a.contains('grain') || a.contains('boll') || a.contains('berry'))) return true;
    }
    return false;
  }

  /// Evaluates whether raw visual perception candidates align with this condition
  static String? _matchVisualCandidateNames(List<String> visualCandidates, AgronomicConditionKnowledge condition) {
    final condCommon = condition.commonName.toLowerCase();
    final condSci = condition.scientificName.toLowerCase();
    final condIdClean = condition.conditionId.toLowerCase().replaceAll('${condition.cropId}_', '').replaceAll('_', ' ');

    for (final raw in visualCandidates) {
      final r = raw.toLowerCase().trim();
      if (r.isEmpty || r.length < 3) continue;

      if (r == condCommon || r == condIdClean) return condition.commonName;
      if (condSci.isNotEmpty && r.contains(condSci)) return condition.scientificName;

      // Multi-word substring matching
      if (r.length >= 5 && (condCommon.contains(r) || r.contains(condCommon))) {
        return condition.commonName;
      }
      if (r.length >= 5 && (condIdClean.contains(r) || r.contains(condIdClean))) {
        return condition.commonName;
      }
    }
    return null;
  }

  /// Token-based overlap check
  static bool _containsAnyKeyword(String target, String source) {
    final sourceTokens = source
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((t) => t.length > 3 && !_commonStopwords.contains(t));

    final targetLower = target.toLowerCase();
    for (final token in sourceTokens) {
      if (targetLower.contains(token)) return true;
    }
    return false;
  }

  /// Determines if a specific agronomic symptom was corroborating in the visual observation
  static bool _isSymptomObserved(String symptom, List<String> matchedEvidence, VisualObservation observation) {
    final sLower = symptom.toLowerCase();
    for (final match in matchedEvidence) {
      if (_containsAnyKeyword(sLower, match)) return true;
    }
    if (_containsAnyKeyword(sLower, observation.symptomPattern)) return true;
    if (_containsAnyKeyword(sLower, observation.lesionShape)) return true;
    return false;
  }

  static const Set<String> _commonStopwords = {
    'with', 'from', 'this', 'that', 'have', 'were', 'been', 'plant', 'leaf', 'crop', 'show', 'shows', 'some'
  };

  static bool _isGenericCandidateName(String name) {
    final clean = name.toLowerCase().trim();
    return clean.isEmpty ||
        clean == 'unknown' ||
        clean == 'none' ||
        clean == 'disease' ||
        clean == 'pest' ||
        clean == 'damage' ||
        clean == 'leaf spot' ||
        clean == 'plant';
  }
}

class _CandidateScoringWrapper {
  final AgronomicConditionKnowledge condition;
  final int score;
  final List<String> matchedEvidence;
  final List<String> missingEvidence;

  _CandidateScoringWrapper({
    required this.condition,
    required this.score,
    required this.matchedEvidence,
    required this.missingEvidence,
  });
}
