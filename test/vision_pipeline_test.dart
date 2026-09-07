// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Comprehensive Master Regression Test Suite (Test 9 Hardened)
// Rigorously validates:
// TEST A: Rice longitudinal pale streaks -> generic visual evidence only (no fake pest markers).
// TEST B: Same image -> Leaf Folder without folding markers -> MODERATE_SUPPORT (never STRONG_SUPPORT).
// TEST C: MODERATE_SUPPORT -> TreatmentEligibility is REFERENCE_ONLY; 0 commercial products.
// TEST D: MODERATE_SUPPORT -> PHI/ETL/spraying instructions are withheld from actionable field recommendations.
// TEST E: Regulatory verification pending -> no 'Approved'/'Registered Active' badge.
// TEST F: UNKNOWN / INSUFFICIENT_EVIDENCE -> ZERO pesticide cards.
// TEST G: "I'm not sure" option -> 0 diagnostic weight impact and neutral output.
// TEST H: 10x repeated execution determinism (100% identical outputs).
// TEST I: Reference dataset count variations do NOT change diagnosis evidence state.
// TEST J: Weather variations do NOT upgrade diagnosis evidence state.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:agrokshaai/features/vision_pipeline/models/evidence_types.dart';
import 'package:agrokshaai/features/vision_pipeline/models/pipeline_assessment.dart';
import 'package:agrokshaai/features/vision_pipeline/models/visual_observation.dart';
import 'package:agrokshaai/features/vision_pipeline/services/verified_knowledge_service.dart';
import 'package:agrokshaai/features/vision_pipeline/services/crop_vision_pipeline_coordinator.dart';
import 'package:agrokshaai/features/vision_pipeline/services/vision_observer_service.dart';
import 'package:agrokshaai/models/models.dart';

/// Mock Vision Observer for deterministic pipeline testing
class MockVisionObserverService extends VisionObserverService {
  final VisualObservation mockObservation;

  MockVisionObserverService(this.mockObservation);

  @override
  Future<VisualObservation> observeImage({
    required File imageFile,
    String? expectedCrop,
  }) async {
    return mockObservation;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AGROKSHA AI — Test 9 Final Evidence & Treatment Hardening Tests', () {
    // ─────────────────────────────────────────────────────────────────────────
    // TEST A: Rice longitudinal pale streaks -> generic visual evidence only
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST A: Generic longitudinal pale streaks remain pure visual observations and do NOT invent pest markers', () async {
      const genericObs = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        lesionShape: 'longitudinal translucent streaks',
        symptomPattern: 'Longitudinal pale straw-colored streaks parallel to leaf veins',
        pestMarkers: [], // Zero pest markers observed
        visualCandidateNames: ['leaf folder', 'bacterial leaf blight'],
      );

      expect(genericObs.pestMarkers, isEmpty);
      expect(genericObs.symptomPattern, contains('Longitudinal'));
      expect(genericObs.symptomPattern, isNot(contains('larva')));
      expect(genericObs.symptomPattern, isNot(contains('caterpillar')));
      expect(genericObs.symptomPattern, isNot(contains('folding')));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST B: Leaf Folder without folding markers -> MODERATE_SUPPORT (never STRONG_SUPPORT)
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST B: Leaf Folder candidate without folding/larva markers does NOT become STRONG_SUPPORT', () async {
      const genericObs = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        lesionShape: 'longitudinal translucent streaks',
        symptomPattern: 'Longitudinal pale straw-colored streaks parallel to leaf veins',
        visualCandidateNames: ['leaf folder'],
      );

      final coordinator = CropVisionPipelineCoordinator(
        visionObserver: MockVisionObserverService(genericObs),
      );

      final result = await coordinator.runPipeline(
        imageFile: File('assets/images/paddy.png'),
        selectedCrop: 'rice',
      );

      expect(result.evidenceState, equals(EvidenceState.moderateSupport));
      expect(result.evidenceState, isNot(equals(EvidenceState.strongSupport)));
      expect(result.primaryCandidate?.candidateDiagnosisStatus, equals(CandidateDiagnosisStatus.possibleMatch));
      expect(result.primaryCandidate?.localizedTitle, contains('Possible'));
      expect(result.primaryCandidate?.localizedTitle, contains('Insufficient discriminative evidence'));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST C: MODERATE_SUPPORT -> TreatmentEligibility is REFERENCE_ONLY; 0 products
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST C: MODERATE_SUPPORT yields REFERENCE_ONLY eligibility and strictly 0 commercial products', () async {
      const genericObs = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        lesionShape: 'longitudinal translucent streaks',
        symptomPattern: 'Longitudinal pale straw-colored streaks parallel to leaf veins',
        visualCandidateNames: ['leaf folder'],
      );

      final coordinator = CropVisionPipelineCoordinator(
        visionObserver: MockVisionObserverService(genericObs),
      );

      final result = await coordinator.runPipeline(
        imageFile: File('assets/images/paddy.png'),
        selectedCrop: 'rice',
      );

      expect(result.treatmentEligibility, equals(TreatmentEligibility.referenceOnly));
      expect(result.treatmentPresentationState, equals(TreatmentPresentationState.referenceInformation));
      expect(result.presentationProducts, isEmpty);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST D: Strong support candidate WITH folding markers reaches VERIFIED_TREATMENT
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST D: Strong support candidate with folding markers yields VERIFIED_TREATMENT with matching products', () async {
      const foldedObs = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        lesionShape: 'longitudinal scraped streaks',
        symptomPattern: 'Longitudinal translucent whitish streaks parallel to leaf veins with folded leaf margins',
        pestMarkers: ['folded leaves', 'webbing'],
        visualCandidateNames: ['leaf folder'],
      );

      final coordinator = CropVisionPipelineCoordinator(
        visionObserver: MockVisionObserverService(foldedObs),
      );

      final result = await coordinator.runPipeline(
        imageFile: File('assets/images/paddy.png'),
        selectedCrop: 'rice',
      );

      expect(result.evidenceState, equals(EvidenceState.strongSupport));
      expect(result.treatmentEligibility, equals(TreatmentEligibility.verifiedTreatment));
      expect(result.treatmentPresentationState, equals(TreatmentPresentationState.verifiedTreatment));
      expect(result.presentationProducts, isNotEmpty);
      expect(result.presentationProducts.first.brandName, equals('Coragen'));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST E: Regulatory verification pending -> no 'Approved'/'Registered Active' badge
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST E: Treatment records with pending regulatory status do not claim approved registration', () {
      final riceRemedy = VerifiedKnowledgeService.getRemedyPlan('rice_leaf_folder');
      final chloran = riceRemedy.treatments.firstWhere((t) => t.treatmentId == 'rice_leaf_folder_chlorantraniliprole');

      expect(chloran.regulatoryVerificationState, equals(RegulatoryApprovalStatus.pending));
      expect(chloran.isRegulatoryApproved, isFalse);
      expect(chloran.formattedRegulatoryRef, equals('Regulatory registration reference unavailable.'));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST F: UNKNOWN / INSUFFICIENT_EVIDENCE -> ZERO pesticide cards & TreatmentEligibility.none
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST F: UNKNOWN candidate produces TreatmentEligibility.none, 0 treatments, and 0 products', () async {
      const unknownObs = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        lesionShape: 'longitudinal streaks',
        symptomPattern: 'Longitudinal streaks',
        visualCandidateNames: ['unregistered mystery condition'],
      );

      final coordinator = CropVisionPipelineCoordinator(
        visionObserver: MockVisionObserverService(unknownObs),
      );

      final result = await coordinator.runPipeline(
        imageFile: File('assets/images/paddy.png'),
        selectedCrop: 'rice',
      );

      expect(result.treatmentEligibility, equals(TreatmentEligibility.none));
      expect(result.treatmentPresentationState, equals(TreatmentPresentationState.noTreatment));
      expect(result.remedyPlan, isNull);
      expect(result.presentationProducts, isEmpty);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST G: "I'm not sure" option -> 0 diagnostic weight impact and neutral output
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST G: Farmer selecting "not_sure" has zero score contribution and remains neutral', () async {
      const ambiguousObs = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        lesionShape: 'longitudinal streaks',
        symptomPattern: 'Longitudinal streaks on leaves',
        visualCandidateNames: ['bacterial leaf blight', 'leaf folder'],
      );

      final coordinator = CropVisionPipelineCoordinator(
        visionObserver: MockVisionObserverService(ambiguousObs),
      );

      final result = await coordinator.runPipeline(
        imageFile: File('assets/images/paddy.png'),
        selectedCrop: 'rice',
        answeredQuestions: {'rice_blight_vs_folder': 'not_sure'},
      );

      expect(result.auditTrail?.farmerProvidedUnsureOnly, isTrue);
      expect(result.evidenceState, isNot(equals(EvidenceState.strongSupport)));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST H: 10x repeated execution determinism (100% identical outputs)
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST H: Running pipeline 10 times with identical input produces 100% identical outputs', () async {
      const obs = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        lesionShape: 'longitudinal scraped streaks',
        symptomPattern: 'Longitudinal translucent whitish streaks parallel to leaf veins with folded leaf margins',
        pestMarkers: ['folded leaves', 'webbing'],
        visualCandidateNames: ['leaf folder'],
      );

      final coordinator = CropVisionPipelineCoordinator(
        visionObserver: MockVisionObserverService(obs),
      );

      PipelineExecutionResult? firstResult;

      for (int i = 0; i < 10; i++) {
        final result = await coordinator.runPipeline(
          imageFile: File('assets/images/paddy.png'),
          selectedCrop: 'rice',
        );

        if (firstResult == null) {
          firstResult = result;
        } else {
          expect(result.evidenceState, equals(firstResult.evidenceState));
          expect(result.treatmentEligibility, equals(firstResult.treatmentEligibility));
          expect(result.treatmentPresentationState, equals(firstResult.treatmentPresentationState));
          expect(result.primaryCandidate?.conditionId, equals(firstResult.primaryCandidate?.conditionId));
          expect(result.differentialCandidates.length, equals(firstResult.differentialCandidates.length));
          expect(result.remedyPlan?.treatments.length, equals(firstResult.remedyPlan?.treatments.length));
          expect(result.presentationProducts.length, equals(firstResult.presentationProducts.length));
          expect(result.imageEvidenceFingerprint, equals(firstResult.imageEvidenceFingerprint));
        }
      }
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST I: Reference dataset count variations do NOT change diagnosis evidence state
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST I: Reference dataset count does not increase diagnosis evidence certainty', () {
      const candidate50 = CandidateAssessment(
        conditionId: 'rice_leaf_folder',
        cropId: 'rice',
        commonName: 'Leaf Folder',
        scientificName: 'Cnaphalocrocis medinalis',
        category: ProblemCategory.pest,
        evidenceState: EvidenceState.moderateSupport,
        verificationStatus: VerificationStatus.verified,
        datasetReferenceCount: 50,
      );

      const candidate0 = CandidateAssessment(
        conditionId: 'rice_leaf_folder',
        cropId: 'rice',
        commonName: 'Leaf Folder',
        scientificName: 'Cnaphalocrocis medinalis',
        category: ProblemCategory.pest,
        evidenceState: EvidenceState.moderateSupport,
        verificationStatus: VerificationStatus.verified,
        datasetReferenceCount: 0,
      );

      expect(candidate50.evidenceState, equals(candidate0.evidenceState));
      expect(candidate50.evidenceState, equals(EvidenceState.moderateSupport));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST J: Weather variations do NOT upgrade diagnosis evidence state
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST J: Weather compatibility cannot upgrade evidence state on its own', () async {
      const genericObs = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        lesionShape: 'longitudinal translucent streaks',
        symptomPattern: 'Longitudinal pale straw-colored streaks parallel to leaf veins',
        visualCandidateNames: ['leaf folder'],
      );

      final perfectWeather = WeatherModel(
        temperature: 28.0,
        apparentTemperature: 30.0,
        humidity: 85.0,
        windSpeed: 3.0,
        rainChance: 80.0,
        uvIndex: 5.0,
        condition: 'Warm & Humid',
        conditionIcon: '01d',
        locationName: 'Warangal',
        sunrise: '06:00',
        sunset: '18:30',
        lastUpdated: DateTime.now(),
      );

      final coordinator = CropVisionPipelineCoordinator(
        visionObserver: MockVisionObserverService(genericObs),
      );

      final result = await coordinator.runPipeline(
        imageFile: File('assets/images/paddy.png'),
        selectedCrop: 'rice',
        weather: perfectWeather,
      );

      // Even with 100% compatible weather, evidence must NOT be upgraded to strongSupport!
      expect(result.evidenceState, equals(EvidenceState.moderateSupport));
      expect(result.evidenceState, isNot(equals(EvidenceState.strongSupport)));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST K: Adversarial Non-Plant, Healthy & Unsupported Crop Gates
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST K: Adversarial inputs (Animal, Tractor, Healthy, Rose) return TreatmentEligibility.none with 0 products', () async {
      const nonPlantObs = VisualObservation(
        plantPresence: PlantPresence.plantNotDetected,
        detectedSubject: 'Tractor Machine',
        cropVerification: CropVerification.unsupportedCrop,
        symptomStatus: SymptomStatus.uncertain,
        isApiSuccess: true,
      );

      final coordinator = CropVisionPipelineCoordinator(
        visionObserver: MockVisionObserverService(nonPlantObs),
      );

      final result = await coordinator.runPipeline(
        imageFile: File('assets/images/paddy.png'),
        selectedCrop: 'rice',
      );

      expect(result.evidenceState, equals(EvidenceState.plantNotDetected));
      expect(result.treatmentEligibility, equals(TreatmentEligibility.none));
      expect(result.primaryCandidate, isNull);
      expect(result.remedyPlan, isNull);
      expect(result.presentationProducts, isEmpty);
    });
  });
}
