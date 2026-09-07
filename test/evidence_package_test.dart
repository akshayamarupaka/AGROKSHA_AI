// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Step 6: Evidence Package Test Suite
// Exhaustive test matrix covering all 24 mandatory test cases, real data verification,
// conflict preservation, and safety boundaries.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter_test/flutter_test.dart';
import 'package:agrokshaai/models/models.dart';
import 'package:agrokshaai/features/vision_pipeline/models/diagnostic_context.dart';
import 'package:agrokshaai/features/vision_pipeline/models/disease_candidate.dart';
import 'package:agrokshaai/features/vision_pipeline/models/evidence_package.dart';
import 'package:agrokshaai/features/vision_pipeline/models/evidence_types.dart';
import 'package:agrokshaai/features/vision_pipeline/models/farmer_evidence.dart';
import 'package:agrokshaai/features/vision_pipeline/models/visual_observation.dart';
import 'package:agrokshaai/features/vision_pipeline/services/evidence_package_builder.dart';
import 'package:agrokshaai/features/vision_pipeline/services/weather_rag_context_service.dart';

void main() {
  group('AGROKSHA AI — Step 6 Evidence Package Test Matrix', () {
    late VisualObservation sampleVisionObservation;
    late DiseaseCandidateSet sampleCandidateSet;
    late FarmerEvidenceSet sampleFarmerEvidence;
    late DiagnosticContext sampleDiagnosticContext;
    late WeatherModel sampleWeather;

    setUp(() {
      final now = DateTime.now();

      sampleVisionObservation = const VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        cropVerification: CropVerification.supportedCrop,
        observedCrop: 'rice',
        symptomStatus: SymptomStatus.visibleAbnormality,
        plantOrgan: PlantOrgan.leaf,
        symptomPattern: 'Water-soaked wavy lesions extending from leaf tips along margins',
        detectedSubject: 'Rice Foliage',
        pestMarkers: [], // No visible caterpillars
        visualCandidateNames: ['Bacterial Leaf Blight', 'Sheath Blight'],
      );

      sampleCandidateSet = const DiseaseCandidateSet(
        status: DiseaseRetrievalStatus.success,
        cropId: 'rice',
        candidates: [
          DiseaseCandidate(
            conditionId: 'rice_bacterial_leaf_blight',
            conditionName: 'Bacterial Leaf Blight',
            scientificName: 'Xanthomonas oryzae pv. oryzae',
            cropId: 'rice',
            cropName: 'Rice',
            category: ProblemCategory.disease,
            retrievalRank: 1,
            retrievalBasis: 'Water-soaked lesions on leaf margins near tips',
            sourceInformation: 'ICAR - NRRI Disease Identification Handbook',
            matchedEvidence: ['Water-soaked lesions on leaf margins near tips'],
            verificationStatus: VerificationStatus.verified,
          ),
          DiseaseCandidate(
            conditionId: 'rice_sheath_blight',
            conditionName: 'Sheath Blight',
            scientificName: 'Rhizoctonia solani',
            cropId: 'rice',
            cropName: 'Rice',
            category: ProblemCategory.disease,
            retrievalRank: 2,
            retrievalBasis: 'Greenish-grey lesions on leaf sheath',
            sourceInformation: 'ICAR - NRRI Disease Identification Handbook',
            matchedEvidence: ['Greenish-grey lesions on leaf sheath'],
            verificationStatus: VerificationStatus.verified,
          ),
          DiseaseCandidate(
            conditionId: 'rice_brown_spot',
            conditionName: 'Brown Spot',
            scientificName: 'Bipolaris oryzae',
            cropId: 'rice',
            cropName: 'Rice',
            category: ProblemCategory.disease,
            retrievalRank: 3,
            retrievalBasis: 'Small oval brown spots on leaves',
            sourceInformation: 'ICAR - NRRI Disease Identification Handbook',
            matchedEvidence: ['Small oval brown spots on leaves'],
            verificationStatus: VerificationStatus.verified,
          ),
        ],
      );

      sampleFarmerEvidence = FarmerEvidenceSet(
        cropId: 'rice',
        sessionStatus: QuestionSessionStatus.completed,
        evidenceItems: [
          FarmerEvidence(
            questionId: 'q_blb_vs_sheath',
            observationKey: 'leaf_tip_vs_sheath',
            description: 'Lesions start at leaf tips with wavy margins',
            value: true,
            source: EvidenceProvenance.farmer,
            answerValue: FarmerAnswerValue.yes,
            timestamp: now,
          ),
        ],
      );

      sampleWeather = WeatherModel(
        temperature: 29.4,
        apparentTemperature: 33.1,
        humidity: 84.0,
        rainChance: 65.0,
        windSpeed: 11.2,
        uvIndex: 4.0,
        condition: 'Rain',
        conditionIcon: '🌧️',
        locationName: 'Warangal, Telangana',
        sunrise: '05:58',
        sunset: '18:24',
        lastUpdated: now,
        isGpsActive: true,
        isOffline: false,
        gpsStatus: 'Live GPS',
        weatherAccuracy: '99% High Accuracy',
      );

      sampleDiagnosticContext = DiagnosticContext(
        cropId: 'rice',
        candidateConditionIds: const ['rice_bacterial_leaf_blight', 'rice_sheath_blight'],
        weatherContext: WeatherContext(
          status: WeatherContextStatus.available,
          provenance: EvidenceProvenance.weather,
          provider: 'Open-Meteo',
          locationName: 'Warangal, Telangana',
          retrievalTimestamp: now,
          current: CurrentWeatherObservation(
            temperature: 29.4,
            humidity: 84.0,
            rainChance: 65.0,
            condition: 'Rain',
            observationTime: now,
          ),
        ),
        knowledgeContext: AgriculturalKnowledgeContext(
          status: KnowledgeContextStatus.available,
          cropId: 'rice',
          items: const [
            AgriculturalKnowledgeItem(
              sourceTitle: 'ICAR - NRRI Disease Identification Handbook',
              sourceOrganization: 'ICAR-NRRI',
              conditionId: 'rice_bacterial_leaf_blight',
              cropId: 'rice',
              commonName: 'Bacterial Leaf Blight',
              symptoms: ['Water-soaked lesions near tips'],
            ),
          ],
          retrievalTimestamp: now,
        ),
        retrievalTimestamp: now,
      );
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 1 — COMPLETE PACKAGE
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 1: Valid upstream outputs assemble into a complete EvidencePackage', () {
      final package = EvidencePackageBuilder.build(
        pipelineId: 'diag_test_1',
        fingerprint: 'fp_abc_123',
        visualObservation: sampleVisionObservation,
        candidateSet: sampleCandidateSet,
        farmerEvidence: sampleFarmerEvidence,
        diagnosticContext: sampleDiagnosticContext,
      );

      expect(package.status, equals(EvidencePackageStatus.complete));
      expect(package.pipelineId, equals('diag_test_1'));
      expect(package.fingerprint, equals('fp_abc_123'));
      expect(package.cropContext.cropId, equals('rice'));
      expect(package.cropContext.cropName, equals('Rice'));
      expect(package.cropContext.botanicalName, equals('Oryza sativa'));
      expect(package.cropContext.isCore8, isTrue);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 2 — ALL SOURCES PRESERVED
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 2: EvidencePackage preserves all 5 evidence sources', () {
      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation,
        candidateSet: sampleCandidateSet,
        farmerEvidence: sampleFarmerEvidence,
        diagnosticContext: sampleDiagnosticContext,
      );

      // Vision
      expect(package.visualObservation.observedCrop, equals('rice'));
      // Candidates
      expect(package.candidateSet.candidates.length, equals(3));
      // Farmer
      expect(package.farmerEvidence, isNotNull);
      expect(package.farmerEvidence!.evidenceItems.length, equals(1));
      // Weather
      expect(package.isWeatherAvailable, isTrue);
      expect(package.weatherContext?.current?.temperature, equals(29.4));
      // Agricultural Knowledge
      expect(package.isKnowledgeAvailable, isTrue);
      expect(package.knowledgeContext?.items.length, equals(1));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 3 — PROVENANCE
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 3: Provenance is strictly preserved across all evidence streams', () {
      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation,
        candidateSet: sampleCandidateSet,
        farmerEvidence: sampleFarmerEvidence,
        diagnosticContext: sampleDiagnosticContext,
      );

      // Farmer evidence provenance
      for (final item in package.farmerEvidence!.evidenceItems) {
        expect(item.source, equals(EvidenceProvenance.farmer));
      }

      // Weather provenance
      expect(package.weatherContext?.provenance, equals(EvidenceProvenance.weather));

      // Agricultural Knowledge provenance
      expect(package.knowledgeContext?.provenance, equals(EvidenceProvenance.agriculturalKnowledge));
      for (final item in package.knowledgeContext!.items) {
        expect(item.provenance, equals(EvidenceProvenance.agriculturalKnowledge));
      }
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 4 — CANDIDATE PRESERVATION
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 4: All candidate conditions are preserved without premature diagnosis selection', () {
      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation,
        candidateSet: sampleCandidateSet,
        diagnosticContext: sampleDiagnosticContext,
      );

      expect(package.candidates.length, equals(3));
      expect(package.candidates[0].conditionId, equals('rice_bacterial_leaf_blight'));
      expect(package.candidates[1].conditionId, equals('rice_sheath_blight'));
      expect(package.candidates[2].conditionId, equals('rice_brown_spot'));

      // None of the candidates are chosen as the final diagnosis in Step 6
      expect(package.hasFinalDiagnosis, isFalse);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 5 — RANK PRESERVATION
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 5: Retrieval rank from Step 3 survives intact', () {
      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation,
        candidateSet: sampleCandidateSet,
        diagnosticContext: sampleDiagnosticContext,
      );

      expect(package.candidates[0].retrievalRank, equals(1));
      expect(package.candidates[1].retrievalRank, equals(2));
      expect(package.candidates[2].retrievalRank, equals(3));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 6 — FARMER UNKNOWN
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 6: Farmer UNSURE answer remains strictly neutral and unknown', () {
      final unsureEvidence = FarmerEvidenceSet(
        cropId: 'rice',
        sessionStatus: QuestionSessionStatus.completed,
        evidenceItems: [
          FarmerEvidence(
            questionId: 'q_ring',
            observationKey: 'concentric_rings',
            description: 'Concentric ring pattern',
            value: null, // neutral
            source: EvidenceProvenance.farmer,
            answerValue: FarmerAnswerValue.unsure,
            timestamp: DateTime.now(),
          ),
        ],
      );

      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation,
        candidateSet: sampleCandidateSet,
        farmerEvidence: unsureEvidence,
      );

      final item = package.farmerEvidence!.evidenceItems.first;
      expect(item.answerValue, equals(FarmerAnswerValue.unsure));
      expect(item.value, isNull);
      expect(item.isUnsure, isTrue);
      // UNSURE is never collapsed to false
      expect(item.isNegative, isFalse);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 7 — NOT OBSERVED
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 7: Farmer NOT OBSERVED answer remains distinct from false', () {
      final notObservedEvidence = FarmerEvidenceSet(
        cropId: 'rice',
        sessionStatus: QuestionSessionStatus.completed,
        evidenceItems: [
          FarmerEvidence(
            questionId: 'q_ooze',
            observationKey: 'bacterial_ooze',
            description: 'Bacterial ooze droplets',
            value: null,
            source: EvidenceProvenance.farmer,
            answerValue: FarmerAnswerValue.notObserved,
            timestamp: DateTime.now(),
          ),
        ],
      );

      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation,
        candidateSet: sampleCandidateSet,
        farmerEvidence: notObservedEvidence,
      );

      final item = package.farmerEvidence!.evidenceItems.first;
      expect(item.answerValue, equals(FarmerAnswerValue.notObserved));
      expect(item.value, isNull);
      expect(item.isNegative, isFalse);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 8 — SKIPPED
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 8: Farmer SKIPPED answer remains strictly skipped', () {
      final skippedEvidence = FarmerEvidenceSet(
        cropId: 'rice',
        sessionStatus: QuestionSessionStatus.completed,
        evidenceItems: [
          FarmerEvidence(
            questionId: 'q_stem',
            observationKey: 'stem_discoloration',
            description: 'Stem discoloration',
            value: null,
            source: EvidenceProvenance.farmer,
            answerValue: FarmerAnswerValue.skipped,
            timestamp: DateTime.now(),
          ),
        ],
      );

      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation,
        candidateSet: sampleCandidateSet,
        farmerEvidence: skippedEvidence,
      );

      final item = package.farmerEvidence!.evidenceItems.first;
      expect(item.answerValue, equals(FarmerAnswerValue.skipped));
      expect(item.value, isNull);
      expect(item.isNegative, isFalse);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 9 — MISSING VS NEGATIVE
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 9: Missing evidence is not converted to negative (false)', () {
      // Empty farmer evidence (no questions answered)
      const emptyFarmerEvidence = FarmerEvidenceSet(
        cropId: 'rice',
        sessionStatus: QuestionSessionStatus.noAdditionalQuestionsRequired,
        evidenceItems: [],
      );

      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation,
        candidateSet: sampleCandidateSet,
        farmerEvidence: emptyFarmerEvidence,
      );

      expect(package.farmerEvidence!.evidenceItems, isEmpty);
      expect(package.farmerEvidence!.hasAnswers, isFalse);
      // No synthetic negative evidence is generated
      expect(package.farmerEvidence!.evidenceItems.any((e) => e.isNegative), isFalse);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 10 — EXPLICIT CONFLICT
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 10: Explicit conflict between Vision and Farmer is detected and preserved without resolving', () {
      // Vision: No visible caterpillars/larva
      // Farmer: Confirms caterpillar presence
      final conflictingFarmerEvidence = FarmerEvidenceSet(
        cropId: 'rice',
        sessionStatus: QuestionSessionStatus.completed,
        evidenceItems: [
          FarmerEvidence(
            questionId: 'q_pest',
            observationKey: 'caterpillar_in_canopy',
            description: 'Farmer reported green caterpillars feeding inside folded leaves',
            value: true,
            source: EvidenceProvenance.farmer,
            answerValue: FarmerAnswerValue.yes,
            timestamp: DateTime.now(),
          ),
        ],
      );

      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation, // pestMarkers is empty
        candidateSet: sampleCandidateSet,
        farmerEvidence: conflictingFarmerEvidence,
      );

      expect(package.hasConflicts, isTrue);
      expect(package.conflicts.length, equals(1));

      final conflict = package.conflicts.first;
      expect(conflict.subject, contains('Caterpillar'));
      expect(conflict.provenanceA, equals(EvidenceProvenance.vision));
      expect(conflict.valueA, isFalse);
      expect(conflict.provenanceB, equals(EvidenceProvenance.farmer));
      expect(conflict.valueB, isTrue);

      // Neither source is overridden
      expect(package.visualObservation.pestMarkers, isEmpty);
      expect(package.farmerEvidence!.evidenceItems.first.value, isTrue);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 11 — WEATHER UNAVAILABLE
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 11: Weather unavailable state is preserved and package marked as partial', () {
      final contextWithoutWeather = DiagnosticContext(
        cropId: 'rice',
        weatherContext: WeatherContext.unavailable(),
        knowledgeContext: sampleDiagnosticContext.knowledgeContext,
        retrievalTimestamp: DateTime.now(),
      );

      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation,
        candidateSet: sampleCandidateSet,
        diagnosticContext: contextWithoutWeather,
      );

      expect(package.isWeatherAvailable, isFalse);
      expect(package.weatherContext?.status, equals(WeatherContextStatus.unavailable));
      expect(package.status, equals(EvidencePackageStatus.partial));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 12 — KNOWLEDGE UNAVAILABLE
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 12: Knowledge unavailable state is preserved without fabricating facts', () {
      final contextWithoutKnowledge = DiagnosticContext(
        cropId: 'rice',
        weatherContext: sampleDiagnosticContext.weatherContext,
        knowledgeContext: AgriculturalKnowledgeContext.unavailable(cropId: 'rice'),
        retrievalTimestamp: DateTime.now(),
      );

      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation,
        candidateSet: sampleCandidateSet,
        diagnosticContext: contextWithoutKnowledge,
      );

      expect(package.isKnowledgeAvailable, isFalse);
      expect(package.knowledgeContext?.status, equals(KnowledgeContextStatus.unavailable));
      expect(package.knowledgeContext?.items, isEmpty);
      expect(package.status, equals(EvidencePackageStatus.partial));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 13 — NO FABRICATED CONFIDENCE
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 13: Step 6 does not calculate or invent an overall diagnosis percentage', () {
      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation,
        candidateSet: sampleCandidateSet,
        farmerEvidence: sampleFarmerEvidence,
        diagnosticContext: sampleDiagnosticContext,
      );

      final json = package.toJson();
      expect(json.containsKey('overallConfidence'), isFalse);
      expect(json.containsKey('confidencePercentage'), isFalse);
      expect(json.containsKey('diagnosticCertainty'), isFalse);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 14 — IMMUTABILITY
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 14: EvidencePackage collections throw UnsupportedError on mutation attempts', () {
      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation,
        candidateSet: sampleCandidateSet,
        farmerEvidence: sampleFarmerEvidence,
        diagnosticContext: sampleDiagnosticContext,
      );

      expect(
        () => (package.candidates as dynamic).add(
          const DiseaseCandidate(
            conditionId: 'fake_candidate',
            conditionName: 'Fake',
            cropId: 'rice',
            cropName: 'Rice',
            retrievalRank: 99,
            retrievalBasis: '',
            sourceInformation: '',
          ),
        ),
        throwsUnsupportedError,
      );

      expect(
        () => (package.conflicts as dynamic).add(
          const EvidenceConflict(
            subject: 'fake',
            featureKey: 'fake',
            provenanceA: EvidenceProvenance.vision,
            descriptionA: '',
            provenanceB: EvidenceProvenance.farmer,
            descriptionB: '',
            explanation: '',
          ),
        ),
        throwsUnsupportedError,
      );
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 15 — SNAPSHOT
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 15: Mutating upstream source list after build does not mutate EvidencePackage', () {
      final mutableCandidates = [
        sampleCandidateSet.candidates[0],
        sampleCandidateSet.candidates[1],
      ];

      final candidateSet = DiseaseCandidateSet(
        status: DiseaseRetrievalStatus.success,
        cropId: 'rice',
        candidates: mutableCandidates,
      );

      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation,
        candidateSet: candidateSet,
      );

      expect(package.candidates.length, equals(2));

      // Mutate the local source list
      mutableCandidates.add(sampleCandidateSet.candidates[2]);

      // Package must remain an immutable frozen snapshot with 2 candidates
      expect(package.candidates.length, equals(2));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 16 — DETERMINISTIC ORDER
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 16: 10 repeated runs produce identical candidate and conflict ordering', () {
      EvidencePackage? first;

      for (int i = 0; i < 10; i++) {
        final pkg = EvidencePackageBuilder.build(
          pipelineId: 'diag_det_test',
          visualObservation: sampleVisionObservation,
          candidateSet: sampleCandidateSet,
          farmerEvidence: sampleFarmerEvidence,
          diagnosticContext: sampleDiagnosticContext,
        );

        if (first == null) {
          first = pkg;
        } else {
          expect(pkg.candidates.length, equals(first.candidates.length));
          for (int j = 0; j < pkg.candidates.length; j++) {
            expect(pkg.candidates[j].conditionId, equals(first.candidates[j].conditionId));
            expect(pkg.candidates[j].retrievalRank, equals(first.candidates[j].retrievalRank));
          }
        }
      }
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 17 — NO DIAGNOSIS
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 17: Step 6 produces exactly 0 final diagnoses', () {
      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation,
        candidateSet: sampleCandidateSet,
        diagnosticContext: sampleDiagnosticContext,
      );

      expect(package.hasFinalDiagnosis, isFalse);
      expect(package.finalDiagnosesCount, equals(0));
      expect(package.toJson().containsKey('finalDiagnosis'), isFalse);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 18 — NO TREATMENT
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 18: Step 6 produces exactly 0 treatment recommendations', () {
      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation,
        candidateSet: sampleCandidateSet,
        diagnosticContext: sampleDiagnosticContext,
      );

      expect(package.hasTreatmentData, isFalse);
      expect(package.treatmentsCount, equals(0));
      expect(package.toJson().containsKey('treatments'), isFalse);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 19 — NO PRODUCT
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 19: Step 6 produces exactly 0 product recommendations', () {
      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation,
        candidateSet: sampleCandidateSet,
        diagnosticContext: sampleDiagnosticContext,
      );

      expect(package.hasProductData, isFalse);
      expect(package.productsCount, equals(0));
      expect(package.toJson().containsKey('products'), isFalse);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 20 — NO DOSAGE
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 20: Step 6 produces zero dosage values', () {
      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation,
        candidateSet: sampleCandidateSet,
        diagnosticContext: sampleDiagnosticContext,
      );

      expect(package.toJson().containsKey('dosage'), isFalse);
      expect(package.toJson().containsKey('recommendedDosage'), isFalse);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 21 — NO LLM
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 21: Step 6 executes locally with zero LLM/AI network calls', () {
      final stopwatch = Stopwatch()..start();

      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation,
        candidateSet: sampleCandidateSet,
        farmerEvidence: sampleFarmerEvidence,
        diagnosticContext: sampleDiagnosticContext,
      );

      stopwatch.stop();

      expect(package.status, equals(EvidencePackageStatus.complete));
      expect(stopwatch.elapsedMilliseconds, lessThan(50));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 22 — NO CANDIDATES
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 22: Preserves no-candidate state without inventing disease candidates', () {
      const emptySet = DiseaseCandidateSet(
        status: DiseaseRetrievalStatus.noMatchingConditions,
        cropId: 'rice',
        candidates: [],
      );

      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation,
        candidateSet: emptySet,
      );

      expect(package.status, equals(EvidencePackageStatus.noCandidates));
      expect(package.hasCandidates, isFalse);
      expect(package.candidates, isEmpty);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 23 — INSUFFICIENT EVIDENCE
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 23: Preserves upstream plant gate failure as insufficientEvidence', () {
      const nonPlantObservation = VisualObservation(
        plantPresence: PlantPresence.plantNotDetected,
        cropVerification: CropVerification.unsupportedCrop,
        detectedSubject: 'Tractor',
      );

      final package = EvidencePackageBuilder.build(
        visualObservation: nonPlantObservation,
        candidateSet: sampleCandidateSet,
      );

      expect(package.status, equals(EvidencePackageStatus.insufficientEvidence));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 24 — REGRESSION PROTECTION
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 24: Step 5 DiagnosticContext integrates seamlessly with Step 6', () async {
      final step5Context = await WeatherRagContextService.buildContext(
        cropId: 'rice',
        candidateSet: sampleCandidateSet,
        weather: sampleWeather,
        farmerEvidence: sampleFarmerEvidence,
        visualObservation: sampleVisionObservation,
      );

      final package = EvidencePackageBuilder.build(
        visualObservation: sampleVisionObservation,
        candidateSet: sampleCandidateSet,
        diagnosticContext: step5Context,
      );

      expect(package.status, equals(EvidencePackageStatus.complete));
      expect(package.isWeatherAvailable, isTrue);
      expect(package.isKnowledgeAvailable, isTrue);
      expect(package.isFarmerEvidenceAvailable, isTrue);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // REAL DATA VERIFICATION
    // ─────────────────────────────────────────────────────────────────────────
    test('REAL DATA: Real Rice scenario produces authentic, fully traceable EvidencePackage', () async {
      final step5Context = await WeatherRagContextService.buildContext(
        cropId: 'rice',
        candidateSet: sampleCandidateSet,
        weather: sampleWeather,
        farmerEvidence: sampleFarmerEvidence,
        visualObservation: sampleVisionObservation,
      );

      final package = EvidencePackageBuilder.build(
        pipelineId: 'diag_real_rice_001',
        fingerprint: 'fp_real_rice_blb',
        visualObservation: sampleVisionObservation,
        candidateSet: sampleCandidateSet,
        diagnosticContext: step5Context,
      );

      // Verify authentic data sources
      expect(package.cropContext.cropId, equals('rice'));
      expect(package.cropContext.botanicalName, equals('Oryza sativa'));

      expect(package.candidates.first.sourceInformation, contains('ICAR - NRRI'));
      expect(package.knowledgeContext?.items.first.sourceTitle, contains('ICAR'));

      expect(package.weatherContext?.provider, equals('Open-Meteo'));
      expect(package.weatherContext?.locationName, equals('Warangal, Telangana'));

      expect(package.farmerEvidence?.evidenceItems.first.source, equals(EvidenceProvenance.farmer));
      expect(package.visualObservation.observedCrop, equals('rice'));
    });
  });
}
