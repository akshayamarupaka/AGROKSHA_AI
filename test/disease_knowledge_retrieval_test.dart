// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Step 3: Disease Knowledge Retrieval Test Suite
// Rigorously tests the 10 mandated specifications for Step 3:
// TEST 1: Valid Crop + Matching Conditions -> returns candidates
// TEST 2: Valid Crop + No Match -> NO_MATCHING_CONDITIONS (no fabrication)
// TEST 3: Insufficient Crop -> INSUFFICIENT_CROP_CONTEXT (no guessing)
// TEST 4: Knowledge Source Failure -> KNOWLEDGE_SOURCE_UNAVAILABLE / RETRIEVAL_ERROR (not silent empty)
// TEST 5: Crop Isolation -> Rice evidence NEVER returns non-rice condition
// TEST 6: Evidence Matching -> Appropriate ranking & matched evidence
// TEST 7: Multiple Candidates -> Preserves uncertainty without forcing single diagnosis
// TEST 8: Determinism -> Same input + DB = 100% identical ordering
// TEST 9: No Treatment Leakage -> Zero chemical, dosage, product, or price fields
// TEST 10: Real Data Only -> All candidates exist in verified knowledge registry
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter_test/flutter_test.dart';
import 'package:agrokshaai/features/vision_pipeline/models/evidence_types.dart';
import 'package:agrokshaai/features/vision_pipeline/models/visual_observation.dart';
import 'package:agrokshaai/features/vision_pipeline/models/disease_candidate.dart';
import 'package:agrokshaai/features/vision_pipeline/knowledge/disease_knowledge_repository.dart';
import 'package:agrokshaai/features/vision_pipeline/services/disease_knowledge_retrieval_service.dart';
import 'package:agrokshaai/features/dataset_intelligence/repositories/agricultural_knowledge_repository.dart';
import 'package:agrokshaai/features/dataset_engineering/canonical_condition_registry.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    DiseaseKnowledgeRetrievalService.resetRepository();
  });

  tearDown(() {
    DiseaseKnowledgeRetrievalService.resetRepository();
  });

  group('AGROKSHA AI — Step 3 Disease Knowledge Retrieval Test Suite', () {
    // ─────────────────────────────────────────────────────────────────────────
    // TEST 1: VALID CROP + MATCHING CONDITIONS
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 1: Valid Crop + Matching Conditions returns verified candidates', () async {
      const observation = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        plantOrgan: PlantOrgan.leaf,
        lesionShape: 'longitudinal streaks with wavy margins',
        lesionColor: 'yellowish-white turning grey',
        symptomPattern: 'wavy margins along leaf veins',
        pestMarkers: [],
        visualCandidateNames: ['bacterial leaf blight'],
      );

      final result = await DiseaseKnowledgeRetrievalService.retrieveCandidates(
        observation: observation,
        selectedCrop: 'rice',
      );

      expect(result.status, equals(DiseaseRetrievalStatus.success));
      expect(result.cropId, equals('rice'));
      expect(result.cropName, equals('Rice'));
      expect(result.candidates, isNotEmpty);

      final primary = result.candidates.first;
      expect(primary.conditionId, contains('bacterial_leaf_blight'));
      expect(primary.cropId, equals('rice'));
      expect(primary.matchedEvidence, isNotEmpty);
      expect(primary.retrievalRank, equals(1));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 2: VALID CROP + NO MATCH
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 2: Valid Crop + No Match returns NO_MATCHING_CONDITIONS with no fabrication', () async {
      const observation = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        plantOrgan: PlantOrgan.leaf,
        lesionShape: 'concentric geometric polygons',
        lesionColor: 'fluorescent neon cyan',
        symptomPattern: 'alien crystal tessellation',
        pestMarkers: [],
        visualCandidateNames: ['unregistered mystery condition'],
      );

      final result = await DiseaseKnowledgeRetrievalService.retrieveCandidates(
        observation: observation,
        selectedCrop: 'rice',
      );

      expect(result.status, equals(DiseaseRetrievalStatus.noMatchingConditions));
      expect(result.candidates, isEmpty);
      expect(result.cropId, equals('rice'));
      expect(result.message, isNotNull);
      expect(result.message, contains('could not be matched'));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 3: INSUFFICIENT CROP
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 3: Insufficient Crop returns INSUFFICIENT_CROP_CONTEXT without guessing', () async {
      const observation = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'unknown',
        cropVerification: CropVerification.uncertainCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        plantOrgan: PlantOrgan.leaf,
        lesionShape: 'brown spots',
        symptomPattern: 'general spots',
        pestMarkers: [],
        visualCandidateNames: ['leaf spot'],
      );

      final result = await DiseaseKnowledgeRetrievalService.retrieveCandidates(
        observation: observation,
        selectedCrop: null, // No farmer selected crop either
      );

      expect(result.status, equals(DiseaseRetrievalStatus.insufficientCropContext));
      expect(result.candidates, isEmpty);
      expect(result.cropId, isNull);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 4: KNOWLEDGE SOURCE FAILURE
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 4: Knowledge Source Failure returns KNOWLEDGE_SOURCE_UNAVAILABLE / RETRIEVAL_ERROR (not silent empty)', () async {
      const observation = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        plantOrgan: PlantOrgan.leaf,
        lesionShape: 'longitudinal streaks',
        visualCandidateNames: ['bacterial leaf blight'],
      );

      // 4A. Test Knowledge Source Unavailable
      final unavailableRepo = DiseaseKnowledgeRepository(simulateSourceFailure: true);
      final unavailableResult = await DiseaseKnowledgeRetrievalService.retrieveCandidates(
        observation: observation,
        selectedCrop: 'rice',
        repository: unavailableRepo,
      );

      expect(unavailableResult.status, equals(DiseaseRetrievalStatus.knowledgeSourceUnavailable));
      expect(unavailableResult.candidates, isEmpty);
      expect(unavailableResult.message, contains('Simulated database source unavailability'));

      // 4B. Test Database Transport/Query Error
      final errorRepo = DiseaseKnowledgeRepository(simulateQueryError: true);
      final errorResult = await DiseaseKnowledgeRetrievalService.retrieveCandidates(
        observation: observation,
        selectedCrop: 'rice',
        repository: errorRepo,
      );

      expect(errorResult.status, equals(DiseaseRetrievalStatus.retrievalError));
      expect(errorResult.candidates, isEmpty);
      expect(errorResult.message, contains('Simulated database transport error'));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 5: CROP ISOLATION
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 5: Crop Isolation enforces that Rice evidence NEVER returns conditions belonging to other crops', () async {
      const observation = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        plantOrgan: PlantOrgan.leaf,
        lesionShape: 'leaf curl and yellowing',
        symptomPattern: 'stunted growth with curling leaves',
        visualCandidateNames: ['chilli leaf curl', 'cotton leaf curl', 'bacterial leaf blight'],
      );

      final result = await DiseaseKnowledgeRetrievalService.retrieveCandidates(
        observation: observation,
        selectedCrop: 'rice',
      );

      expect(result.status, equals(DiseaseRetrievalStatus.success));
      expect(result.candidates, isNotEmpty);

      // Every returned candidate MUST strictly belong to rice
      for (final candidate in result.candidates) {
        expect(candidate.cropId.toLowerCase(), equals('rice'),
            reason: 'Condition ${candidate.conditionId} for crop ${candidate.cropId} leaked into rice retrieval!');
        expect(candidate.conditionId.toLowerCase(), isNot(contains('cotton')));
        expect(candidate.conditionId.toLowerCase(), isNot(contains('chilli')));
        expect(candidate.conditionId.toLowerCase(), isNot(contains('tomato')));
      }
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 6: EVIDENCE MATCHING
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 6: Evidence Matching assigns appropriate retrieval rank and structured evidence', () async {
      const observation = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'tomato',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        plantOrgan: PlantOrgan.leaf,
        lesionShape: 'target-like dark concentric rings',
        lesionColor: 'brown to black',
        symptomPattern: 'concentric target board rings surrounded by yellow chlorotic halo',
        pestMarkers: [],
        visualCandidateNames: ['early blight', 'late blight'],
      );

      final result = await DiseaseKnowledgeRetrievalService.retrieveCandidates(
        observation: observation,
        selectedCrop: 'tomato',
      );

      expect(result.status, equals(DiseaseRetrievalStatus.success));
      expect(result.candidates, isNotEmpty);

      final topCandidate = result.candidates.first;
      expect(topCandidate.conditionId, contains('early_blight'));
      expect(topCandidate.retrievalRank, equals(1));
      expect(topCandidate.matchedEvidence, isNotEmpty);
      expect(topCandidate.retrievalBasis, contains('verified with'));
      expect(topCandidate.sourceInformation, isNotEmpty);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 7: MULTIPLE CANDIDATES
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 7: Multiple Candidates returned when evidence is consistent with multiple conditions (preserves uncertainty)', () async {
      const observation = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        plantOrgan: PlantOrgan.leaf,
        lesionShape: 'longitudinal streaks',
        symptomPattern: 'pale streaks on leaf surface',
        pestMarkers: [],
        visualCandidateNames: ['leaf folder', 'bacterial leaf blight'],
      );

      final result = await DiseaseKnowledgeRetrievalService.retrieveCandidates(
        observation: observation,
        selectedCrop: 'rice',
      );

      expect(result.status, equals(DiseaseRetrievalStatus.success));
      // Must preserve multiple candidates and not arbitrarily force a single diagnosis
      expect(result.candidates.length, greaterThanOrEqualTo(2));

      final conditionIds = result.candidates.map((c) => c.conditionId).toList();
      expect(conditionIds.any((id) => id.contains('bacterial_leaf_blight')), isTrue);
      expect(conditionIds.any((id) => id.contains('leaf_folder')), isTrue);

      // Verify each candidate has retrieval rank properly sequenced
      for (int i = 0; i < result.candidates.length; i++) {
        expect(result.candidates[i].retrievalRank, equals(i + 1));
      }
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 8: DETERMINISM
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 8: Determinism: Identical inputs produce 100% identical outputs across 10 repeated executions', () async {
      const observation = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        plantOrgan: PlantOrgan.leaf,
        lesionShape: 'longitudinal streaks',
        symptomPattern: 'pale straw-colored streaks',
        pestMarkers: ['leaf longitudinal folding with white streaks'],
        visualCandidateNames: ['leaf folder', 'bacterial leaf blight'],
      );

      final baseline = await DiseaseKnowledgeRetrievalService.retrieveCandidates(
        observation: observation,
        selectedCrop: 'rice',
      );

      for (int run = 1; run <= 10; run++) {
        final current = await DiseaseKnowledgeRetrievalService.retrieveCandidates(
          observation: observation,
          selectedCrop: 'rice',
        );

        expect(current.status, equals(baseline.status));
        expect(current.cropId, equals(baseline.cropId));
        expect(current.candidates.length, equals(baseline.candidates.length));

        for (int i = 0; i < current.candidates.length; i++) {
          final c = current.candidates[i];
          final b = baseline.candidates[i];
          expect(c.conditionId, equals(b.conditionId));
          expect(c.conditionName, equals(b.conditionName));
          expect(c.retrievalRank, equals(b.retrievalRank));
          expect(c.matchedEvidence, equals(b.matchedEvidence));
          expect(c.missingEvidence, equals(b.missingEvidence));
        }
      }
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 9: NO TREATMENT LEAKAGE
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 9: No Treatment Leakage: DiseaseCandidate never populates treatments, chemicals, dosages, or prices', () async {
      const observation = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'cotton',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        plantOrgan: PlantOrgan.fruit,
        lesionShape: 'entry boreholes in boll',
        pestMarkers: ['pink caterpillar inside boll'],
        visualCandidateNames: ['pink bollworm'],
      );

      final result = await DiseaseKnowledgeRetrievalService.retrieveCandidates(
        observation: observation,
        selectedCrop: 'cotton',
      );

      expect(result.status, equals(DiseaseRetrievalStatus.success));
      expect(result.candidates, isNotEmpty);

      for (final candidate in result.candidates) {
        final json = candidate.toJson();

        // Strictly verify forbidden fields do not exist in the candidate contract
        expect(json.containsKey('treatment'), isFalse);
        expect(json.containsKey('treatments'), isFalse);
        expect(json.containsKey('chemical'), isFalse);
        expect(json.containsKey('activeIngredient'), isFalse);
        expect(json.containsKey('active_ingredient'), isFalse);
        expect(json.containsKey('product'), isFalse);
        expect(json.containsKey('products'), isFalse);
        expect(json.containsKey('commercialProducts'), isFalse);
        expect(json.containsKey('dosage'), isFalse);
        expect(json.containsKey('price'), isFalse);
        expect(json.containsKey('mrp'), isFalse);
        expect(json.containsKey('applicationFrequency'), isFalse);
        expect(json.containsKey('finalDiagnosis'), isFalse);
        expect(json.containsKey('guaranteedRecommendation'), isFalse);
      }
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 10: REAL DATA ONLY
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 10: Real Data Only: Every retrieved candidate corresponds to a real record in approved knowledge sources', () async {
      const cropsToTest = ['rice', 'cotton', 'tomato', 'chilli', 'groundnut', 'maize'];

      for (final crop in cropsToTest) {
        final observation = VisualObservation(
          plantPresence: PlantPresence.plantPresent,
          observedCrop: crop,
          cropVerification: CropVerification.supportedCrop,
          symptomStatus: SymptomStatus.visibleAbnormality,
          plantOrgan: PlantOrgan.leaf,
          visualCandidateNames: [crop == 'rice' ? 'bacterial leaf blight' : 'leaf spot'],
        );

        final result = await DiseaseKnowledgeRetrievalService.retrieveCandidates(
          observation: observation,
          selectedCrop: crop,
        );

        if (result.status == DiseaseRetrievalStatus.success) {
          for (final candidate in result.candidates) {
            // Verify record exists in AgriculturalKnowledgeRepository or CanonicalConditionRegistry
            final existsInKnowledgeRepo = AgriculturalKnowledgeRepository.getKnowledge(candidate.conditionId) != null;
            final existsInCanonicalRegistry = CanonicalConditionRegistry.getCondition(candidate.conditionId) != null;

            expect(
              existsInKnowledgeRepo || existsInCanonicalRegistry,
              isTrue,
              reason: 'Candidate ${candidate.conditionId} is not in any approved knowledge repository!',
            );
            expect(candidate.cropId, equals(crop));
          }
        }
      }
    });
  });
}
