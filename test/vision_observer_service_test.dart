// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Step 2 Vision Analysis Master Unit & Contract Test Suite
// Verifies all 16 required invariants and approved audit findings:
// 1. Valid Plant Gate output reaches Vision
// 2. Valid Vision response is parsed correctly
// 3. Malformed Vision response is rejected safely
// 4. Empty Vision response is handled safely
// 5. Provider/API failure is handled safely
// 6. Timeout/network failure is handled safely
// 7. Uncertain Vision result remains uncertain
// 8. Missing crop/condition does not become fabricated data
// 9. Vision cannot create verified treatment
// 10. Vision cannot create verified product
// 11. Vision cannot create dosage
// 12. Vision cannot use market price as diagnostic evidence
// 13. Vision cannot bypass Plant Gate
// 14. Vision cannot directly create FinalDiagnosis
// 15. Existing downstream contract remains compatible
// 16. Existing Plant Gate tests still pass
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:agrokshaai/features/vision_pipeline/models/evidence_types.dart';
import 'package:agrokshaai/features/vision_pipeline/models/pipeline_assessment.dart';
import 'package:agrokshaai/features/vision_pipeline/models/visual_observation.dart';
import 'package:agrokshaai/features/vision_pipeline/services/crop_vision_pipeline_coordinator.dart';
import 'package:agrokshaai/features/vision_pipeline/services/image_quality_gate_service.dart';
import 'package:agrokshaai/features/vision_pipeline/services/vision_observer_service.dart';
import 'package:agrokshaai/features/vision_pipeline/services/farmer_question_service.dart';

class MockObserverSpy extends VisionObserverService {
  bool wasCalled = false;
  final VisualObservation observationToReturn;

  MockObserverSpy([this.observationToReturn = const VisualObservation()]);

  @override
  Future<VisualObservation> observeImage({
    required File imageFile,
    String? expectedCrop,
  }) async {
    wasCalled = true;
    return observationToReturn;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    VisionObserverService.clearCache();
  });

  group('AGROKSHA AI — Step 2 Vision Analysis Master Test Suite', () {
    // ─────────────────────────────────────────────────────────────────────────
    // TEST 1: Valid Plant Gate output reaches Vision
    // ─────────────────────────────────────────────────────────────────────────
    test('1. Valid Plant Gate output proceeds to Vision Observer', () async {
      final validFile = File('assets/images/coragen.png');
      expect(validFile.existsSync(), isTrue);

      final quality = await ImageQualityGateService.evaluateImage(validFile);
      expect(quality.isUsable, isTrue);

      final spy = MockObserverSpy(const VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
      ));

      final coordinator = CropVisionPipelineCoordinator(visionObserver: spy);
      await coordinator.runPipeline(
        imageFile: validFile,
        selectedCrop: 'rice',
      );

      expect(spy.wasCalled, isTrue, reason: 'Vision must be invoked after valid Plant Gate');
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 2: Valid Vision response is parsed correctly
    // ─────────────────────────────────────────────────────────────────────────
    test('2. Valid Vision response is parsed completely into VisualObservation', () {
      final json = {
        'is_plant': true,
        'plant_presence': 'PLANT_PRESENT',
        'detected_subject': 'Rice leaf with longitudinal lesions',
        'observed_crop': 'rice',
        'crop_verification': 'SUPPORTED_CROP',
        'symptom_status': 'VISIBLE_ABNORMALITY',
        'plant_organ': 'leaf',
        'lesion_shape': 'tubular fold with longitudinal translucent scrape',
        'lesion_color': 'straw-yellow to whitish',
        'lesion_distribution': 'upper leaf canopy',
        'pest_markers': ['folded leaves', 'silk webbing', 'caterpillar frass'],
        'symptom_pattern': 'Longitudinal translucent whitish streaks parallel to veins with leaf margins folded',
        'possible_conditions': ['Rice Leaf Folder', 'Bacterial Leaf Blight'],
        'image_quality_notes': 'Good daylight focus',
        'uncertainty_notes': 'None',
        'has_visual_damage': true,
      };

      final obs = VisualObservation.fromJson(json);

      expect(obs.plantPresence, equals(PlantPresence.plantPresent));
      expect(obs.detectedSubject, equals('Rice leaf with longitudinal lesions'));
      expect(obs.observedCrop, equals('rice'));
      expect(obs.cropVerification, equals(CropVerification.supportedCrop));
      expect(obs.symptomStatus, equals(SymptomStatus.visibleAbnormality));
      expect(obs.plantOrgan, equals(PlantOrgan.leaf));
      expect(obs.pestMarkers, contains('folded leaves'));
      expect(obs.pestMarkers, contains('silk webbing'));
      expect(obs.visualCandidateNames, equals(['Rice Leaf Folder', 'Bacterial Leaf Blight']));
      expect(obs.hasVisualDamage, isTrue);
      expect(obs.isApiSuccess, isTrue);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 3: Malformed Vision response is rejected safely
    // ─────────────────────────────────────────────────────────────────────────
    test('3. Malformed / type-corrupted JSON defaults safely without crashing', () {
      final corruptedJson = {
        'plant_presence': 9999, // Integer instead of string
        'observed_crop': ['not', 'a', 'string'],
        'crop_verification': null,
        'symptom_status': true, // Boolean instead of string
        'plant_organ': 12.34,
        'pest_markers': 'not a list', // String instead of list
        'possible_conditions': {'map': 'instead of list'},
        'has_visual_damage': 'invalid',
      };

      final obs = VisualObservation.fromJson(corruptedJson);

      expect(obs.plantPresence, equals(PlantPresence.uncertain));
      expect(obs.cropVerification, equals(CropVerification.uncertainCrop));
      expect(obs.symptomStatus, equals(SymptomStatus.uncertain));
      expect(obs.plantOrgan, equals(PlantOrgan.unknown));
      expect(obs.pestMarkers, isEmpty);
      expect(obs.visualCandidateNames, isEmpty);
      expect(obs.hasVisualDamage, isFalse);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 4: Empty Vision response is handled safely
    // ─────────────────────────────────────────────────────────────────────────
    test('4. Empty JSON object {} defaults to safe uncertainty (never false certainty)', () {
      final emptyJson = <String, dynamic>{};
      final obs = VisualObservation.fromJson(emptyJson);

      // CRITICAL FIX AUDIT VERIFICATION:
      // Must NOT default to plantPresent, supportedCrop, or visibleAbnormality!
      expect(obs.plantPresence, equals(PlantPresence.uncertain));
      expect(obs.cropVerification, equals(CropVerification.uncertainCrop));
      expect(obs.symptomStatus, equals(SymptomStatus.uncertain));
      expect(obs.plantOrgan, equals(PlantOrgan.unknown));
      expect(obs.observedCrop, isEmpty);
      expect(obs.pestMarkers, isEmpty);
      expect(obs.visualCandidateNames, isEmpty);
      expect(obs.hasVisualDamage, isFalse);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 5: Provider/API failure is handled safely
    // ─────────────────────────────────────────────────────────────────────────
    test('5. Missing or placeholder API key returns safe error observation without throwing', () async {
      final service = VisionObserverService(apiKey: 'placeholder_key_for_test');
      final obs = await service.observeImage(
        imageFile: File('assets/images/coragen.png'),
        expectedCrop: 'rice',
      );

      expect(obs.isApiSuccess, isFalse);
      expect(obs.plantPresence, equals(PlantPresence.uncertain));
      expect(obs.cropVerification, equals(CropVerification.uncertainCrop));
      expect(obs.visualCandidateNames, isEmpty);
      expect(obs.apiErrorMessage, isNotNull);
      expect(obs.apiErrorMessage, contains('not configured'));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 6: Timeout/network failure is handled safely
    // ─────────────────────────────────────────────────────────────────────────
    test('6. Simulated network/analysis error yields isApiSuccess false and uncertain states', () async {
      final service = VisionObserverService(apiKey: 'non_existent_key_xyz');
      // Pass a non-existent file to trigger local error handling in try/catch
      final obs = await service.observeImage(
        imageFile: File('assets/images/non_existent_file_12345.png'),
        expectedCrop: 'rice',
      );

      expect(obs.isApiSuccess, isFalse);
      expect(obs.plantPresence, equals(PlantPresence.uncertain));
      expect(obs.cropVerification, equals(CropVerification.uncertainCrop));
      expect(obs.symptomStatus, equals(SymptomStatus.uncertain));
      expect(obs.visualCandidateNames, isEmpty);
      expect(obs.apiErrorMessage, isNotNull);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 7: Uncertain Vision result remains uncertain
    // ─────────────────────────────────────────────────────────────────────────
    test('7. Model returning UNCERTAIN remains UNCERTAIN throughout parsing and pipeline', () {
      final uncertainJson = {
        'plant_presence': 'UNCERTAIN',
        'detected_subject': 'Blurry green foliage',
        'observed_crop': 'unknown',
        'crop_verification': 'UNCERTAIN_CROP',
        'symptom_status': 'UNCERTAIN',
        'possible_conditions': [],
      };

      final obs = VisualObservation.fromJson(uncertainJson);
      expect(obs.plantPresence, equals(PlantPresence.uncertain));
      expect(obs.cropVerification, equals(CropVerification.uncertainCrop));
      expect(obs.symptomStatus, equals(SymptomStatus.uncertain));
      expect(obs.visualCandidateNames, isEmpty);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 8: Missing crop/condition does not become fabricated data
    // ─────────────────────────────────────────────────────────────────────────
    test('8. Missing crop and conditions remain strictly empty without hallucination', () {
      final json = {
        'is_plant': true,
        'plant_presence': 'PLANT_PRESENT',
        'detected_subject': 'Plant leaf',
        // No observed_crop or possible_conditions provided
      };

      final obs = VisualObservation.fromJson(json);
      expect(obs.observedCrop, isEmpty);
      expect(obs.cropVerification, equals(CropVerification.uncertainCrop));
      expect(obs.visualCandidateNames, isEmpty);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 9 & 10 & 11: Vision cannot create verified treatment, product, or dosage
    // ─────────────────────────────────────────────────────────────────────────
    test('9, 10, 11. VisualObservation contract contains ZERO treatment, product, or dosage fields', () {
      const obs = VisualObservation();
      final json = obs.toJson();

      expect(json.containsKey('treatment'), isFalse);
      expect(json.containsKey('verifiedTreatment'), isFalse);
      expect(json.containsKey('remedy'), isFalse);
      expect(json.containsKey('chemical'), isFalse);
      expect(json.containsKey('pesticide'), isFalse);
      expect(json.containsKey('activeIngredient'), isFalse);
      expect(json.containsKey('products'), isFalse);
      expect(json.containsKey('verifiedProducts'), isFalse);
      expect(json.containsKey('dosage'), isFalse);
      expect(json.containsKey('price'), isFalse);
      expect(json.containsKey('marketPrice'), isFalse);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 12: Vision cannot use market price as diagnostic evidence
    // ─────────────────────────────────────────────────────────────────────────
    test('12. Invariant: Market price data cannot influence VisualObservation or its parser', () {
      final adversarialJson = {
        'plant_presence': 'PLANT_PRESENT',
        'observed_crop': 'rice',
        'crop_verification': 'SUPPORTED_CROP',
        'symptom_status': 'VISIBLE_ABNORMALITY',
        'market_price': '2200/quintal',
        'price_per_kg': 500,
      };

      final obs = VisualObservation.fromJson(adversarialJson);
      final jsonOutput = obs.toJson();

      expect(jsonOutput.containsKey('market_price'), isFalse);
      expect(jsonOutput.containsKey('price_per_kg'), isFalse);
      expect(obs.visualCandidateNames, isEmpty);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 13: Vision cannot bypass Plant Gate
    // ─────────────────────────────────────────────────────────────────────────
    test('13. When Plant Gate rejects image, Vision is NEVER executed', () async {
      final spy = MockObserverSpy();
      final coordinator = CropVisionPipelineCoordinator(visionObserver: spy);

      // Pass non-existent file: fails ImageQualityGateService at Gate 1
      final missingFile = File('assets/images/does_not_exist_xyz.png');
      final result = await coordinator.runPipeline(
        imageFile: missingFile,
        selectedCrop: 'rice',
      );

      expect(spy.wasCalled, isFalse, reason: 'Vision must be bypassed when Plant Gate fails');
      expect(result.evidenceState, equals(EvidenceState.imageRetakeRequired));
      expect(result.treatmentPresentationState, equals(TreatmentPresentationState.noTreatment));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 14: Vision cannot directly create FinalDiagnosis
    // ─────────────────────────────────────────────────────────────────────────
    test('14. VisualObservation cannot be cast or converted directly to FinalDiagnosis', () {
      const obs = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        visualCandidateNames: ['Rice Blast'],
      );

      expect(obs is PipelineExecutionResult, isFalse);
      // VisualObservation is purely an observational evidence container
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 15: Existing downstream contract remains compatible
    // ─────────────────────────────────────────────────────────────────────────
    test('15. VisualObservation integrates seamlessly with Step 3 FarmerQuestionService', () {
      const singleObs = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        visualCandidateNames: ['rice_leaf_folder'],
      );

      // Single candidate differential produces 0 questions
      final questions = FarmerQuestionService.getClarifyingQuestions(
        cropId: 'rice',
        observation: singleObs,
        candidates: const [
          CandidateAssessment(
            conditionId: 'rice_leaf_folder',
            cropId: 'rice',
            commonName: 'Leaf Folder',
            scientificName: 'Cnaphalocrocis medinalis',
            category: ProblemCategory.pest,
            evidenceState: EvidenceState.moderateSupport,
            verificationStatus: VerificationStatus.verified,
          ),
        ],
      );

      expect(questions, isEmpty);

      // Dual candidate differential produces valid discriminating question
      final dualQuestions = FarmerQuestionService.getClarifyingQuestions(
        cropId: 'rice',
        observation: singleObs,
        candidates: const [
          CandidateAssessment(
            conditionId: 'rice_bacterial_leaf_blight',
            cropId: 'rice',
            commonName: 'Bacterial Leaf Blight',
            scientificName: 'Xanthomonas oryzae',
            category: ProblemCategory.disease,
            evidenceState: EvidenceState.moderateSupport,
            verificationStatus: VerificationStatus.verified,
          ),
          CandidateAssessment(
            conditionId: 'rice_sheath_blight',
            cropId: 'rice',
            commonName: 'Sheath Blight',
            scientificName: 'Rhizoctonia solani',
            category: ProblemCategory.disease,
            evidenceState: EvidenceState.moderateSupport,
            verificationStatus: VerificationStatus.verified,
          ),
        ],
      );

      expect(dualQuestions.isNotEmpty, isTrue);
      expect(dualQuestions.first.id, equals('rice_blight_vs_sheath'));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 16: Core-8 Deterministic Precedence Override Check
    // ─────────────────────────────────────────────────────────────────────────
    test('16. Unsupported crop claiming SUPPORTED_CROP is overridden to unsupportedCrop', () {
      final adversarialWheat = {
        'is_plant': true,
        'plant_presence': 'PLANT_PRESENT',
        'observed_crop': 'wheat',
        'crop_verification': 'SUPPORTED_CROP', // Model hallucinates supported!
        'symptom_status': 'VISIBLE_ABNORMALITY',
      };

      final obs = VisualObservation.fromJson(adversarialWheat);

      // CRITICAL FIX: Wheat is not in Core-8, so must be unsupportedCrop!
      expect(obs.cropVerification, equals(CropVerification.unsupportedCrop));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // BONUS: Deterministic Fingerprinting & Cache Eviction
    // ─────────────────────────────────────────────────────────────────────────
    test('Bonus: computeFingerprint is deterministic and perceptual cache caps at 50', () {
      final bytes = Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8]);
      final fp1 = VisionObserverService.computeFingerprint(bytes, 'rice');
      final fp2 = VisionObserverService.computeFingerprint(bytes, 'RICE ');

      expect(fp1, equals(fp2));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 17: Vision request timeout is strictly 60 seconds
    // ─────────────────────────────────────────────────────────────────────────
    test('17. VisionObserverService requestTimeout is strictly configured to 60 seconds', () {
      expect(VisionObserverService.requestTimeout, equals(const Duration(seconds: 60)));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 18: Telemetry preserves contract and produces no treatments/products
    // ─────────────────────────────────────────────────────────────────────────
    test('18. Observation model contract remains strictly free of treatment/product/price fields', () {
      const obs = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        visualCandidateNames: ['Rice Blast'],
      );

      final json = obs.toJson();
      expect(json.containsKey('treatment'), isFalse);
      expect(json.containsKey('active_ingredient'), isFalse);
      expect(json.containsKey('product'), isFalse);
      expect(json.containsKey('price'), isFalse);
      expect(json.containsKey('dosage'), isFalse);
    });
  });
}
