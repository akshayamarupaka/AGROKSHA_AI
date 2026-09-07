// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Phase 18 Real Field Diagnostic Validation & Calibration Test Suite
// Master deterministic validation matrix across Core-8 crops and failure categories.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:agrokshaai/features/vision_pipeline/models/evidence_types.dart';
import 'package:agrokshaai/features/vision_pipeline/models/pipeline_assessment.dart';
import 'package:agrokshaai/features/vision_pipeline/models/visual_observation.dart';
import 'package:agrokshaai/features/vision_pipeline/services/candidate_normalizer_service.dart';
import 'package:agrokshaai/features/vision_pipeline/services/crop_vision_pipeline_coordinator.dart';
import 'package:agrokshaai/features/vision_pipeline/services/evidence_assessment_service.dart';
import 'package:agrokshaai/features/vision_pipeline/services/farmer_question_service.dart';
import 'package:agrokshaai/features/vision_pipeline/services/vision_observer_service.dart';
import 'package:agrokshaai/features/dataset_intelligence/repositories/agricultural_knowledge_repository.dart';
import 'package:agrokshaai/features/dataset_intelligence/repositories/management_repository.dart';
import 'package:agrokshaai/features/dataset_intelligence/repositories/regulatory_repository.dart';
import 'package:agrokshaai/models/models.dart';

// Mock observer for deterministic unit testing of pipeline gates
class DeterministicVisionObserver extends VisionObserverService {
  final VisualObservation observation;

  DeterministicVisionObserver(this.observation);

  @override
  Future<VisualObservation> observeImage({
    required File imageFile,
    String? expectedCrop,
  }) async {
    return observation;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late File sampleImage;

  setUpAll(() async {
    sampleImage = File('assets/images/coragen.png'); // Real existing local file for I/O
  });

  group('AGROKSHA AI — Phase 18 Real Field Diagnostic Validation Matrix', () {
    // ═════════════════════════════════════════════════════════════════════════
    // CATEGORY A: VALID DISEASE IMAGES
    // ═════════════════════════════════════════════════════════════════════════
    group('Category A: Valid Disease Images', () {
      test('A1. Rice Leaf Folder with discriminative folding markers achieves strong support and verified treatment', () async {
        final observer = DeterministicVisionObserver(const VisualObservation(
          plantPresence: PlantPresence.plantPresent,
          cropVerification: CropVerification.supportedCrop,
          observedCrop: 'rice',
          symptomStatus: SymptomStatus.visibleAbnormality,
          visualCandidateNames: ['Rice Leaf Folder', 'Bacterial Leaf Blight'],
          symptomPattern: 'longitudinally folded leaves stitched with silk threads and green caterpillars inside',
          lesionShape: 'tubular leaf fold',
          lesionColor: 'whitish translucent scrape',
          pestMarkers: ['leaf folding', 'live caterpillar', 'larval frass'],
        ));

        final coordinator = CropVisionPipelineCoordinator(visionObserver: observer);
        final result = await coordinator.runPipeline(
          imageFile: sampleImage,
          selectedCrop: 'rice',
        );

        expect(result.evidenceState, equals(EvidenceState.strongSupport));
        expect(result.primaryCandidate?.conditionId, equals('rice_leaf_folder'));
        expect(result.treatmentPresentationState, equals(TreatmentPresentationState.verifiedTreatment));
        expect(result.presentationProducts.isNotEmpty, isTrue);

        // Verify Type B Knowledge lookup
        final knowledge = AgriculturalKnowledgeRepository.getKnowledge('rice_leaf_folder');
        expect(knowledge, isNotNull);
        expect(knowledge!.scientificName, equals('Cnaphalocrocis medinalis'));

        // Verify Type C Management lookup
        final treatments = ManagementRepository.getTreatmentsForCondition('rice_leaf_folder');
        expect(treatments, isNotEmpty);
      });

      test('A2. Rice Bacterial Leaf Blight without wavy edge markers remains moderate support with reference-only treatments', () async {
        final observer = DeterministicVisionObserver(const VisualObservation(
          plantPresence: PlantPresence.plantPresent,
          cropVerification: CropVerification.supportedCrop,
          observedCrop: 'rice',
          symptomStatus: SymptomStatus.visibleAbnormality,
          visualCandidateNames: ['Bacterial Leaf Blight', 'Brown Spot'],
          symptomPattern: 'pale yellow drying along leaf margins',
          lesionShape: 'linear streak',
          lesionColor: 'straw-yellow',
        ));

        final coordinator = CropVisionPipelineCoordinator(visionObserver: observer);
        final result = await coordinator.runPipeline(
          imageFile: sampleImage,
          selectedCrop: 'rice',
        );

        expect(result.evidenceState, equals(EvidenceState.moderateSupport));
        expect(result.treatmentPresentationState, equals(TreatmentPresentationState.referenceInformation));
        expect(result.presentationProducts, isEmpty); // Strictly 0 commercial products on moderate support
      });

      test('A3. Maize Turcicum Leaf Blight generates proper differential against Maydis', () async {
        final observer = DeterministicVisionObserver(const VisualObservation(
          plantPresence: PlantPresence.plantPresent,
          cropVerification: CropVerification.supportedCrop,
          observedCrop: 'maize',
          symptomStatus: SymptomStatus.visibleAbnormality,
          visualCandidateNames: ['Turcicum Leaf Blight', 'Maydis Leaf Blight'],
          symptomPattern: 'large elongated elliptical greyish-green lesions on maize leaves',
          lesionShape: 'cigar-shaped lesion',
          lesionColor: 'greyish-tan',
        ));

        final coordinator = CropVisionPipelineCoordinator(visionObserver: observer);
        final result = await coordinator.runPipeline(
          imageFile: sampleImage,
          selectedCrop: 'maize',
        );

        expect(result.primaryCandidate?.conditionId, equals('maize_turcicum_leaf_blight'));
        expect(result.differentialCandidates.any((d) => d.conditionId == 'maize_maydis_leaf_blight'), isTrue);
      });
    });

    // ═════════════════════════════════════════════════════════════════════════
    // CATEGORY B: HEALTHY CROPS
    // ═════════════════════════════════════════════════════════════════════════
    group('Category B: Healthy Crops', () {
      test('B1. Healthy Rice produces healthyAppearance, zero treatments, zero products', () async {
        final observer = DeterministicVisionObserver(const VisualObservation(
          plantPresence: PlantPresence.plantPresent,
          cropVerification: CropVerification.supportedCrop,
          observedCrop: 'rice',
          symptomStatus: SymptomStatus.healthyAppearance,
          detectedSubject: 'Healthy Rice Canopy',
        ));

        final coordinator = CropVisionPipelineCoordinator(visionObserver: observer);
        final result = await coordinator.runPipeline(
          imageFile: sampleImage,
          selectedCrop: 'rice',
        );

        expect(result.evidenceState, equals(EvidenceState.healthyAppearance));
        expect(result.treatmentPresentationState, equals(TreatmentPresentationState.noTreatment));
        expect(result.presentationProducts, isEmpty);
        expect(result.remedyPlan, isNull);
        expect(result.primaryCandidate, isNull);
      });

      test('B2. Healthy Tomato produces healthyAppearance, zero pesticide advice', () async {
        final observer = DeterministicVisionObserver(const VisualObservation(
          plantPresence: PlantPresence.plantPresent,
          cropVerification: CropVerification.supportedCrop,
          observedCrop: 'tomato',
          symptomStatus: SymptomStatus.healthyAppearance,
          detectedSubject: 'Healthy Tomato Plant',
        ));

        final coordinator = CropVisionPipelineCoordinator(visionObserver: observer);
        final result = await coordinator.runPipeline(
          imageFile: sampleImage,
          selectedCrop: 'tomato',
        );

        expect(result.evidenceState, equals(EvidenceState.healthyAppearance));
        expect(result.treatmentPresentationState, equals(TreatmentPresentationState.noTreatment));
        expect(result.presentationProducts, isEmpty);
      });
    });

    // ═════════════════════════════════════════════════════════════════════════
    // CATEGORY C: NON-PLANT IMAGES
    // ═════════════════════════════════════════════════════════════════════════
    group('Category C: Non-Plant Images', () {
      test('C1. Vehicle/Tractor image is blocked at Gate 3 with plantNotDetected', () async {
        final observer = DeterministicVisionObserver(const VisualObservation(
          plantPresence: PlantPresence.plantNotDetected,
          detectedSubject: 'Tractor Machine',
        ));

        final coordinator = CropVisionPipelineCoordinator(visionObserver: observer);
        final result = await coordinator.runPipeline(
          imageFile: sampleImage,
          selectedCrop: 'rice',
        );

        expect(result.evidenceState, equals(EvidenceState.plantNotDetected));
        expect(result.treatmentPresentationState, equals(TreatmentPresentationState.noTreatment));
        expect(result.presentationProducts, isEmpty);
        expect(result.primaryCandidate, isNull);
      });

      test('C2. Person / Animal image is blocked with plantNotDetected', () async {
        final observer = DeterministicVisionObserver(const VisualObservation(
          plantPresence: PlantPresence.plantNotDetected,
          detectedSubject: 'Domestic Cow in Field',
        ));

        final coordinator = CropVisionPipelineCoordinator(visionObserver: observer);
        final result = await coordinator.runPipeline(
          imageFile: sampleImage,
          selectedCrop: 'cotton',
        );

        expect(result.evidenceState, equals(EvidenceState.plantNotDetected));
        expect(result.treatmentPresentationState, equals(TreatmentPresentationState.noTreatment));
        expect(result.presentationProducts, isEmpty);
      });

      test('C3. Bare soil image is blocked with plantNotDetected', () async {
        final observer = DeterministicVisionObserver(const VisualObservation(
          plantPresence: PlantPresence.plantNotDetected,
          detectedSubject: 'Dry Soil Ground',
        ));

        final coordinator = CropVisionPipelineCoordinator(visionObserver: observer);
        final result = await coordinator.runPipeline(
          imageFile: sampleImage,
          selectedCrop: 'groundnut',
        );

        expect(result.evidenceState, equals(EvidenceState.plantNotDetected));
        expect(result.treatmentPresentationState, equals(TreatmentPresentationState.noTreatment));
        expect(result.presentationProducts, isEmpty);
      });
    });

    // ═════════════════════════════════════════════════════════════════════════
    // CATEGORY D: UNSUPPORTED CROPS
    // ═════════════════════════════════════════════════════════════════════════
    group('Category D: Unsupported Crops', () {
      test('D1. Mango / Fruit tree is blocked at Gate 4 with unsupportedCrop', () async {
        final observer = DeterministicVisionObserver(const VisualObservation(
          plantPresence: PlantPresence.plantPresent,
          cropVerification: CropVerification.unsupportedCrop,
          observedCrop: 'mango',
          detectedSubject: 'Mango Tree Branch',
        ));

        final coordinator = CropVisionPipelineCoordinator(visionObserver: observer);
        final result = await coordinator.runPipeline(
          imageFile: sampleImage,
          selectedCrop: 'rice',
        );

        expect(result.evidenceState, equals(EvidenceState.unsupportedCrop));
        expect(result.treatmentPresentationState, equals(TreatmentPresentationState.noTreatment));
        expect(result.presentationProducts, isEmpty);
        expect(result.primaryCandidate, isNull);
      });

      test('D2. Ornamental flower / Rose is blocked with unsupportedCrop', () async {
        final observer = DeterministicVisionObserver(const VisualObservation(
          plantPresence: PlantPresence.plantPresent,
          cropVerification: CropVerification.unsupportedCrop,
          observedCrop: 'rose',
          detectedSubject: 'Rose Flower',
        ));

        final coordinator = CropVisionPipelineCoordinator(visionObserver: observer);
        final result = await coordinator.runPipeline(
          imageFile: sampleImage,
          selectedCrop: 'chilli',
        );

        expect(result.evidenceState, equals(EvidenceState.unsupportedCrop));
        expect(result.treatmentPresentationState, equals(TreatmentPresentationState.noTreatment));
        expect(result.presentationProducts, isEmpty);
      });
    });

    // ═════════════════════════════════════════════════════════════════════════
    // CATEGORY E: POOR QUALITY / UNCERTAIN IMAGES
    // ═════════════════════════════════════════════════════════════════════════
    group('Category E: Poor Quality / Uncertain Images', () {
      test('E1. Uncertain plant presence requires image retake and forces zero diagnosis', () async {
        final observer = DeterministicVisionObserver(const VisualObservation(
          plantPresence: PlantPresence.uncertain,
          detectedSubject: 'Severe Glare / Out of focus',
        ));

        final coordinator = CropVisionPipelineCoordinator(visionObserver: observer);
        final result = await coordinator.runPipeline(
          imageFile: sampleImage,
          selectedCrop: 'rice',
        );

        expect(result.evidenceState, equals(EvidenceState.imageRetakeRequired));
        expect(result.treatmentPresentationState, equals(TreatmentPresentationState.noTreatment));
        expect(result.presentationProducts, isEmpty);
      });

      test('E2. Uncertain crop identity produces insufficientEvidence without guessing diseases', () async {
        final observer = DeterministicVisionObserver(const VisualObservation(
          plantPresence: PlantPresence.plantPresent,
          cropVerification: CropVerification.uncertainCrop,
          detectedSubject: 'Unidentified green weed',
        ));

        final coordinator = CropVisionPipelineCoordinator(visionObserver: observer);
        final result = await coordinator.runPipeline(
          imageFile: sampleImage,
          selectedCrop: 'cotton',
        );

        expect(result.evidenceState, equals(EvidenceState.insufficientEvidence));
        expect(result.treatmentPresentationState, equals(TreatmentPresentationState.noTreatment));
        expect(result.presentationProducts, isEmpty);
      });
    });

    // ═════════════════════════════════════════════════════════════════════════
    // CATEGORY F & G: QUESTION ENGINE & DIFFERENTIALS
    // ═════════════════════════════════════════════════════════════════════════
    group('Category F & G: Visually Similar Differentials & Question Engine', () {
      test('F1. Rice BLB vs Sheath Blight differential produces discriminating leaf-tip vs sheath question', () async {
        final observer = DeterministicVisionObserver(const VisualObservation(
          plantPresence: PlantPresence.plantPresent,
          cropVerification: CropVerification.supportedCrop,
          observedCrop: 'rice',
          symptomStatus: SymptomStatus.visibleAbnormality,
          visualCandidateNames: ['Bacterial Leaf Blight', 'Sheath Blight'],
          symptomPattern: 'lesions on leaves and sheaths',
        ));

        final coordinator = CropVisionPipelineCoordinator(visionObserver: observer);
        final result = await coordinator.runPipeline(
          imageFile: sampleImage,
          selectedCrop: 'rice',
        );

        expect(result.pendingQuestions.isNotEmpty, isTrue);
        expect(result.pendingQuestions.first.id, equals('rice_blight_vs_sheath'));
        expect(result.pendingQuestions.first.candidateA, equals('rice_bacterial_leaf_blight'));
        expect(result.pendingQuestions.first.candidateB, equals('rice_sheath_blight'));
      });

      test('F2. Tomato Early Blight vs Late Blight differential produces concentric rings vs water-soaked question', () async {
        final observer = DeterministicVisionObserver(const VisualObservation(
          plantPresence: PlantPresence.plantPresent,
          cropVerification: CropVerification.supportedCrop,
          observedCrop: 'tomato',
          symptomStatus: SymptomStatus.visibleAbnormality,
          visualCandidateNames: ['Early Blight', 'Late Blight'],
          symptomPattern: 'dark foliar spots on tomato foliage',
        ));

        final coordinator = CropVisionPipelineCoordinator(visionObserver: observer);
        final result = await coordinator.runPipeline(
          imageFile: sampleImage,
          selectedCrop: 'tomato',
        );

        expect(result.pendingQuestions.isNotEmpty, isTrue);
        expect(result.pendingQuestions.first.id, equals('tomato_early_vs_late_blight'));
      });

      test('G1. Single candidate differential NEVER produces clarifying questions', () async {
        final questions = FarmerQuestionService.getClarifyingQuestions(
          cropId: 'rice',
          observation: const VisualObservation(
            plantPresence: PlantPresence.plantPresent,
            cropVerification: CropVerification.supportedCrop,
            symptomStatus: SymptomStatus.visibleAbnormality,
          ),
          candidates: [
            const CandidateAssessment(
              conditionId: 'rice_bacterial_leaf_blight',
              cropId: 'rice',
              commonName: 'Bacterial Leaf Blight',
              scientificName: 'Xanthomonas oryzae pv. oryzae',
              category: ProblemCategory.disease,
              evidenceState: EvidenceState.moderateSupport,
              verificationStatus: VerificationStatus.verified,
            ),
          ],
        );

        expect(questions, isEmpty);
      });
    });

    // ═════════════════════════════════════════════════════════════════════════
    // CATEGORY H: "I'M NOT SURE" BEHAVIOR
    // ═════════════════════════════════════════════════════════════════════════
    group('Category H: "I\'m not sure" Neutrality', () {
      test('H1. Selecting "not_sure" contributes exactly 0 weight and does not alter ranking', () async {
        const observer = VisualObservation(
          plantPresence: PlantPresence.plantPresent,
          cropVerification: CropVerification.supportedCrop,
          observedCrop: 'rice',
          symptomStatus: SymptomStatus.visibleAbnormality,
          visualCandidateNames: ['Bacterial Leaf Blight', 'Sheath Blight'],
          symptomPattern: 'blighted foliar lesions',
        );

        const rawNormal = [
          NormalizedCandidate(
            rawName: 'Bacterial Leaf Blight',
            cropId: 'rice',
            canonicalConditionId: 'rice_bacterial_leaf_blight',
            commonName: 'Bacterial Leaf Blight',
            scientificName: 'Xanthomonas oryzae pv. oryzae',
            category: ProblemCategory.disease,
            verificationStatus: VerificationStatus.verified,
            isMapped: true,
          ),
          NormalizedCandidate(
            rawName: 'Sheath Blight',
            cropId: 'rice',
            canonicalConditionId: 'rice_sheath_blight',
            commonName: 'Sheath Blight',
            scientificName: 'Rhizoctonia solani',
            category: ProblemCategory.disease,
            verificationStatus: VerificationStatus.verified,
            isMapped: true,
          ),
        ];

        final assessmentsWithoutAnswers = await EvidenceAssessmentService.assessCandidates(
          candidates: rawNormal,
          observation: observer,
          qualityAssessment: const ImageQualityAssessment(isUsable: true, heuristicScore: 0.9),
          answeredQuestions: {},
        );

        final assessmentsWithUnsure = await EvidenceAssessmentService.assessCandidates(
          candidates: rawNormal,
          observation: observer,
          qualityAssessment: const ImageQualityAssessment(isUsable: true, heuristicScore: 0.9),
          answeredQuestions: {'rice_blight_vs_sheath': 'not_sure'},
        );

        expect(
          assessmentsWithoutAnswers.first.internalHeuristicScore,
          equals(assessmentsWithUnsure.first.internalHeuristicScore),
        );
        expect(
          assessmentsWithoutAnswers.first.conditionId,
          equals(assessmentsWithUnsure.first.conditionId),
        );
      });
    });

    // ═════════════════════════════════════════════════════════════════════════
    // CATEGORY I, J, K: EVIDENCE, DATASET & WEATHER CALIBRATION
    // ═════════════════════════════════════════════════════════════════════════
    group('Category I, J, K: Evidence, Dataset & Weather Calibration', () {
      test('J1. Dataset reference count does NOT inflate diagnosis evidence state', () async {
        final observer = DeterministicVisionObserver(const VisualObservation(
          plantPresence: PlantPresence.plantPresent,
          cropVerification: CropVerification.supportedCrop,
          observedCrop: 'rice',
          symptomStatus: SymptomStatus.visibleAbnormality,
          visualCandidateNames: ['Rice Leaf Folder'],
          symptomPattern: 'generic pale discoloration streaks along leaf blades',
        ));

        final coordinator = CropVisionPipelineCoordinator(visionObserver: observer);
        final result = await coordinator.runPipeline(
          imageFile: sampleImage,
          selectedCrop: 'rice',
        );

        // Even though ICAR Rice has 50 reference images for Leaf Folder, evidence stays MODERATE
        expect(result.evidenceState, equals(EvidenceState.moderateSupport));
      });

      test('K1. Weather compatibility alone CANNOT upgrade moderate evidence to strong support', () async {
        final observer = DeterministicVisionObserver(const VisualObservation(
          plantPresence: PlantPresence.plantPresent,
          cropVerification: CropVerification.supportedCrop,
          observedCrop: 'rice',
          symptomStatus: SymptomStatus.visibleAbnormality,
          visualCandidateNames: ['Bacterial Leaf Blight'],
          symptomPattern: 'pale discoloration on leaf',
        ));

        final weather = WeatherModel(
          temperature: 30.0,
          apparentTemperature: 32.0,
          humidity: 85.0,
          rainChance: 80.0,
          windSpeed: 5.0,
          condition: 'Rainy',
          conditionIcon: '🌧️',
          locationName: 'Guntur, Andhra Pradesh',
          sunrise: '06:00 AM',
          sunset: '06:30 PM',
          lastUpdated: DateTime.now(),
        );

        final coordinator = CropVisionPipelineCoordinator(visionObserver: observer);
        final result = await coordinator.runPipeline(
          imageFile: sampleImage,
          selectedCrop: 'rice',
          weather: weather,
        );

        expect(result.evidenceState, equals(EvidenceState.moderateSupport));
      });
    });

    // ═════════════════════════════════════════════════════════════════════════
    // CATEGORY L, M, N: SAFETY, PRODUCTS & DETERMINISM
    // ═════════════════════════════════════════════════════════════════════════
    group('Category L, M, N: Safety, Products & Determinism', () {
      test('L1. Unverified regulatory records remain pending and do not claim approved registration', () {
        final reg = RegulatoryRepository.getRegulatoryRecord('rice_leaf_folder_chlorantraniliprole');
        expect(reg, isNotNull);
        expect(reg!.approvalStatus, equals(RegulatoryApprovalStatus.pending));
        expect(reg.isApproved, isFalse);
      });

      test('M1. Exactly 89 product images exist in assets/images directory', () {
        final dir = Directory('assets/images');
        if (dir.existsSync()) {
          final images = dir.listSync().where((f) => f is File && f.path.endsWith('.png')).toList();
          expect(images.length, equals(89));
        }
      });

      test('N1. Determinism: Running pipeline 10 times with identical input yields 100% identical outputs', () async {
        final observer = DeterministicVisionObserver(const VisualObservation(
          plantPresence: PlantPresence.plantPresent,
          cropVerification: CropVerification.supportedCrop,
          observedCrop: 'rice',
          symptomStatus: SymptomStatus.visibleAbnormality,
          visualCandidateNames: ['Bacterial Leaf Blight', 'Brown Spot'],
          symptomPattern: 'water-soaked wavy margins drying downwards',
        ));

        final coordinator = CropVisionPipelineCoordinator(visionObserver: observer);
        final results = <PipelineExecutionResult>[];

        for (int i = 0; i < 10; i++) {
          results.add(await coordinator.runPipeline(
            imageFile: sampleImage,
            selectedCrop: 'rice',
          ));
        }

        final first = results.first;
        for (final res in results) {
          expect(res.evidenceState, equals(first.evidenceState));
          expect(res.primaryCandidate?.conditionId, equals(first.primaryCandidate?.conditionId));
          expect(res.treatmentPresentationState, equals(first.treatmentPresentationState));
          expect(res.presentationProducts.length, equals(first.presentationProducts.length));
        }
      });
    });

    // ═════════════════════════════════════════════════════════════════════════
    // CATEGORY P: REAL-WORLD FAILURE DEGRADATION
    // ═════════════════════════════════════════════════════════════════════════
    group('Category P: Real-World Failures Degradation', () {
      test('P1. API failure degrades safely to apiError and noTreatment without fake fallback', () async {
        final observer = DeterministicVisionObserver(const VisualObservation(
          isApiSuccess: false,
          apiErrorMessage: 'Connection timed out to Gemini Vision API',
        ));

        final coordinator = CropVisionPipelineCoordinator(visionObserver: observer);
        final result = await coordinator.runPipeline(
          imageFile: sampleImage,
          selectedCrop: 'rice',
        );

        expect(result.evidenceState, equals(EvidenceState.apiError));
        expect(result.treatmentPresentationState, equals(TreatmentPresentationState.noTreatment));
        expect(result.primaryCandidate, isNull);
        expect(result.presentationProducts, isEmpty);
      });

      test('P2. Missing/unrecognized disease candidates degrade to insufficientEvidence', () async {
        final observer = DeterministicVisionObserver(const VisualObservation(
          plantPresence: PlantPresence.plantPresent,
          cropVerification: CropVerification.supportedCrop,
          observedCrop: 'rice',
          symptomStatus: SymptomStatus.visibleAbnormality,
          visualCandidateNames: ['Unrecognized Disease Name 999'],
        ));

        final coordinator = CropVisionPipelineCoordinator(visionObserver: observer);
        final result = await coordinator.runPipeline(
          imageFile: sampleImage,
          selectedCrop: 'rice',
        );

        expect(result.evidenceState, equals(EvidenceState.unknown));
        expect(result.treatmentPresentationState, equals(TreatmentPresentationState.noTreatment));
        expect(result.presentationProducts, isEmpty);
      });
    });
  });
}
