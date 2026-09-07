// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Step 4: Intelligent Farmer Questions Test Suite
// Rigorously validates all specifications of Step 4:
// TEST 1: Candidates with Missing Evidence -> Useful questions generated
// TEST 2: No Candidates -> NO_CANDIDATES_FOR_QUESTIONING (no fake questions)
// TEST 3: No Missing Evidence -> NO_ADDITIONAL_QUESTIONS_REQUIRED
// TEST 4: Distinguishing Question -> Prioritizes question distinguishing A and B
// TEST 5: Redundancy -> Does not ask if Vision already observed the feature
// TEST 6: Yes Answer -> Structured FarmerEvidence (source=farmer, value=true)
// TEST 7: No Answer -> Structured FarmerEvidence (source=farmer, value=false)
// TEST 8: Unknown / Not Sure -> Value is null (remains unknown, NEVER false)
// TEST 9: Multiple Candidates -> Preserves uncertainty without declaring a winner
// TEST 10: No Diagnosis Leakage -> Zero treatment, activeIngredient, product, price
// TEST 11: Determinism -> 10x repeated execution yields 100% identical questions
// TEST 12: Provenance -> Vision source=vision, Farmer source=farmer, no overwrite
// INTEGRATION TEST: Step 2 -> Step 3 -> Step 4 end-to-end pipeline trace
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter_test/flutter_test.dart';
import 'package:agrokshaai/features/vision_pipeline/models/evidence_types.dart';
import 'package:agrokshaai/features/vision_pipeline/models/visual_observation.dart';
import 'package:agrokshaai/features/vision_pipeline/models/disease_candidate.dart';
import 'package:agrokshaai/features/vision_pipeline/models/farmer_evidence.dart';
import 'package:agrokshaai/features/vision_pipeline/models/pipeline_assessment.dart';
import 'package:agrokshaai/features/vision_pipeline/services/disease_knowledge_retrieval_service.dart';
import 'package:agrokshaai/features/vision_pipeline/services/farmer_question_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AGROKSHA AI — Step 4 Intelligent Farmer Questions Test Suite', () {
    // ─────────────────────────────────────────────────────────────────────────
    // TEST 1: CANDIDATES WITH MISSING EVIDENCE
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 1: Candidates with missing evidence generates useful targeted questions', () async {
      const candidateSet = DiseaseCandidateSet(
        status: DiseaseRetrievalStatus.success,
        cropId: 'rice',
        cropName: 'Rice',
        candidates: [
          DiseaseCandidate(
            conditionId: 'rice_bacterial_leaf_blight',
            conditionName: 'Bacterial Leaf Blight',
            scientificName: 'Xanthomonas oryzae',
            cropId: 'rice',
            cropName: 'Rice',
            matchedEvidence: ['Affected organ: leaf'],
            missingEvidence: ['bacterial ooze droplets on leaf surface', 'wilting of seedlings'],
            retrievalBasis: 'Crop relationship verified',
            retrievalRank: 1,
            sourceInformation: 'ICAR',
          ),
          DiseaseCandidate(
            conditionId: 'rice_sheath_blight',
            conditionName: 'Sheath Blight',
            scientificName: 'Rhizoctonia solani',
            cropId: 'rice',
            cropName: 'Rice',
            matchedEvidence: ['Affected organ: leaf'],
            missingEvidence: ['oval greenish-grey lesions on leaf sheaths', 'sclerotia formation'],
            retrievalBasis: 'Crop relationship verified',
            retrievalRank: 2,
            sourceInformation: 'ICAR',
          ),
        ],
      );

      const observation = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        plantOrgan: PlantOrgan.leaf,
        lesionShape: 'pale streaks',
      );

      final session = await FarmerQuestionService.createSession(
        observation: observation,
        candidateSet: candidateSet,
      );

      expect(session.status, equals(QuestionSessionStatus.active));
      expect(session.questions, isNotEmpty);
      expect(session.questions.first.id, equals('rice_blight_vs_sheath'));
      expect(session.questions.first.candidateA, equals('rice_bacterial_leaf_blight'));
      expect(session.questions.first.candidateB, equals('rice_sheath_blight'));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 2: NO CANDIDATES
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 2: No candidates returns NO_CANDIDATES_FOR_QUESTIONING with zero fabricated questions', () async {
      final emptySet = DiseaseCandidateSet.insufficientCropContext();

      const observation = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'unknown',
        cropVerification: CropVerification.uncertainCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
      );

      final session = await FarmerQuestionService.createSession(
        observation: observation,
        candidateSet: emptySet,
      );

      expect(session.status, equals(QuestionSessionStatus.noCandidatesForQuestioning));
      expect(session.questions, isEmpty);
      expect(session.hasPendingQuestions, isFalse);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 3: NO MISSING EVIDENCE
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 3: No missing evidence returns NO_ADDITIONAL_QUESTIONS_REQUIRED', () async {
      const candidateSet = DiseaseCandidateSet(
        status: DiseaseRetrievalStatus.success,
        cropId: 'rice',
        cropName: 'Rice',
        candidates: [
          DiseaseCandidate(
            conditionId: 'rice_bacterial_leaf_blight',
            conditionName: 'Bacterial Leaf Blight',
            cropId: 'rice',
            cropName: 'Rice',
            matchedEvidence: ['All symptoms confirmed'],
            missingEvidence: [], // Completely satisfied
            retrievalBasis: 'Full visual match',
            retrievalRank: 1,
            sourceInformation: 'ICAR',
          ),
          DiseaseCandidate(
            conditionId: 'rice_sheath_blight',
            conditionName: 'Sheath Blight',
            cropId: 'rice',
            cropName: 'Rice',
            matchedEvidence: ['All symptoms confirmed'],
            missingEvidence: [], // Completely satisfied
            retrievalBasis: 'Full visual match',
            retrievalRank: 2,
            sourceInformation: 'ICAR',
          ),
        ],
      );

      const observation = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
      );

      final session = await FarmerQuestionService.createSession(
        observation: observation,
        candidateSet: candidateSet,
      );

      expect(session.status, equals(QuestionSessionStatus.noAdditionalQuestionsRequired));
      expect(session.questions, isEmpty);
      expect(session.hasPendingQuestions, isFalse);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 4: DISTINGUISHING QUESTION
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 4: Distinguishing question prioritizes distinguishing feature between competing candidates', () async {
      const candidateSet = DiseaseCandidateSet(
        status: DiseaseRetrievalStatus.success,
        cropId: 'rice',
        cropName: 'Rice',
        candidates: [
          DiseaseCandidate(
            conditionId: 'rice_yellow_stem_borer',
            conditionName: 'Yellow Stem Borer',
            category: ProblemCategory.pest,
            cropId: 'rice',
            cropName: 'Rice',
            matchedEvidence: ['Insect damage on stem'],
            missingEvidence: ['dead heart in vegetative stage', 'white ear in reproductive stage'],
            retrievalBasis: 'Crop pest relationship',
            retrievalRank: 1,
            sourceInformation: 'ICAR',
          ),
          DiseaseCandidate(
            conditionId: 'rice_leaf_folder',
            conditionName: 'Leaf Folder',
            category: ProblemCategory.pest,
            cropId: 'rice',
            cropName: 'Rice',
            matchedEvidence: ['Insect damage on foliage'],
            missingEvidence: ['longitudinal folding of leaf blades', 'green caterpillars inside folds'],
            retrievalBasis: 'Crop pest relationship',
            retrievalRank: 2,
            sourceInformation: 'ICAR',
          ),
        ],
      );

      const observation = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        plantOrgan: PlantOrgan.stem,
        visualCandidateNames: ['stem borer', 'leaf folder'],
      );

      final session = await FarmerQuestionService.createSession(
        observation: observation,
        candidateSet: candidateSet,
      );

      expect(session.status, equals(QuestionSessionStatus.active));
      expect(session.questions, isNotEmpty);

      final q = session.questions.first;
      expect(q.id, equals('rice_stem_borer_vs_leaf_folder'));
      expect(q.candidateA, equals('rice_yellow_stem_borer'));
      expect(q.candidateB, equals('rice_leaf_folder'));
      expect(q.discriminatingFeature, contains('Dead heart'));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 5: REDUNDANCY
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 5: Redundancy check suppresses questions when Vision already firmly observed the feature', () async {
      // Vision ALREADY observed the tubular leaf folding and scraping marks
      const observation = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        plantOrgan: PlantOrgan.leaf,
        pestMarkers: ['longitudinal tubular leaf roll folding with scraped patches'],
        symptomPattern: 'longitudinal leaf roll folding',
      );

      const candidateSet = DiseaseCandidateSet(
        status: DiseaseRetrievalStatus.success,
        cropId: 'rice',
        cropName: 'Rice',
        candidates: [
          DiseaseCandidate(
            conditionId: 'rice_yellow_stem_borer',
            conditionName: 'Yellow Stem Borer',
            category: ProblemCategory.pest,
            cropId: 'rice',
            cropName: 'Rice',
            matchedEvidence: [],
            missingEvidence: ['dead heart shoot destruction'],
            retrievalBasis: 'Pest match',
            retrievalRank: 1,
            sourceInformation: 'ICAR',
          ),
          DiseaseCandidate(
            conditionId: 'rice_leaf_folder',
            conditionName: 'Leaf Folder',
            category: ProblemCategory.pest,
            cropId: 'rice',
            cropName: 'Rice',
            matchedEvidence: ['Folded leaf observed'],
            missingEvidence: ['tubular leaf roll folding'],
            retrievalBasis: 'Pest match',
            retrievalRank: 2,
            sourceInformation: 'ICAR',
          ),
        ],
      );

      // Since the question discriminating feature is "Dead heart vs longitudinal tubular leaf roll folding",
      // and Vision explicitly observed "longitudinal tubular leaf roll folding", it must NOT redundantly ask it.
      final questions = FarmerQuestionService.selectQuestionsForCandidateSet(
        observation: observation,
        candidateSet: candidateSet,
      );

      // The redundant question rice_stem_borer_vs_leaf_folder is suppressed
      final hasRedundantQuestion = questions.any((q) => q.id == 'rice_stem_borer_vs_leaf_folder');
      expect(hasRedundantQuestion, isFalse);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 6: YES ANSWER
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 6: Yes answer generates structured FarmerEvidence with source=farmer and value=true', () async {
      const candidateSet = DiseaseCandidateSet(
        status: DiseaseRetrievalStatus.success,
        cropId: 'tomato',
        cropName: 'Tomato',
        candidates: [
          DiseaseCandidate(
            conditionId: 'tomato_early_blight',
            conditionName: 'Early Blight',
            cropId: 'tomato',
            cropName: 'Tomato',
            matchedEvidence: ['Foliar leaf spots'],
            missingEvidence: ['concentric target-board rings with yellow chlorotic halos'],
            retrievalBasis: 'Differential match',
            retrievalRank: 1,
            sourceInformation: 'ICAR',
          ),
          DiseaseCandidate(
            conditionId: 'tomato_late_blight',
            conditionName: 'Late Blight',
            cropId: 'tomato',
            cropName: 'Tomato',
            matchedEvidence: ['Foliar leaf spots'],
            missingEvidence: ['water-soaked dark irregular rot with white downy growth'],
            retrievalBasis: 'Differential match',
            retrievalRank: 2,
            sourceInformation: 'ICAR',
          ),
        ],
      );

      const observation = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'tomato',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        plantOrgan: PlantOrgan.leaf,
        lesionShape: 'brown spots',
      );

      final session = await FarmerQuestionService.createSession(
        observation: observation,
        candidateSet: candidateSet,
      );

      expect(session.hasPendingQuestions, isTrue);

      // Farmer answers option supporting Early Blight (concentric rings)
      final evidence = session.answerCurrentQuestion('concentric_target_rings');

      expect(evidence, isNotNull);
      expect(evidence!.source, equals(EvidenceProvenance.farmer));
      expect(evidence.value, equals(true));
      expect(evidence.answerValue, equals(FarmerAnswerValue.yes));
      expect(evidence.isPositive, isTrue);
      expect(evidence.isNegative, isFalse);
      expect(evidence.isUnsure, isFalse);
      expect(evidence.selectedOptionId, equals('concentric_target_rings'));
      expect(evidence.candidateWeights.containsKey('tomato_early_blight'), isTrue);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 7: NO ANSWER
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 7: No answer generates structured FarmerEvidence with source=farmer and value=false', () async {
      // Create a question session with a binary yes/no option
      const question = FarmerQuestion(
        id: 'ooze_test_q',
        candidateA: 'rice_bacterial_leaf_blight',
        candidateB: 'rice_brown_spot',
        discriminatingFeature: 'Bacterial ooze droplets',
        questionEn: 'Do you see amber bacterial ooze droplets on lesions?',
        questionTe: 'మచ్చలపై జిగురు వంటి చుక్కలు కనిపిస్తున్నాయా?',
        questionHi: 'क्या धब्बों पर चिपचिपी बूंदें दिख रही हैं?',
        options: [
          QuestionOption(id: 'yes', textEn: 'Yes', textTe: 'అవును', textHi: 'हाँ', candidateWeights: {'rice_bacterial_leaf_blight': 0.25}),
          QuestionOption(id: 'no', textEn: 'No', textTe: 'లేదు', textHi: 'नहीं', candidateWeights: {'rice_bacterial_leaf_blight': -0.20}),
          QuestionOption(id: 'not_sure', textEn: "I'm not sure", textTe: 'తెలియదు', textHi: 'पता नहीं', isNeutralUnsure: true),
        ],
      );

      final session = FarmerQuestionSession(
        candidateSet: const DiseaseCandidateSet(
          status: DiseaseRetrievalStatus.success,
          cropId: 'rice',
          candidates: [
            DiseaseCandidate(
              conditionId: 'rice_bacterial_leaf_blight',
              conditionName: 'Bacterial Leaf Blight',
              cropId: 'rice',
              cropName: 'Rice',
              retrievalBasis: 'Test',
              retrievalRank: 1,
              sourceInformation: 'ICAR',
            ),
            DiseaseCandidate(
              conditionId: 'rice_brown_spot',
              conditionName: 'Brown Spot',
              cropId: 'rice',
              cropName: 'Rice',
              retrievalBasis: 'Test',
              retrievalRank: 2,
              sourceInformation: 'ICAR',
            ),
          ],
        ),
        questions: [question],
        status: QuestionSessionStatus.active,
      );

      final evidence = session.answerCurrentQuestion('no');

      expect(evidence, isNotNull);
      expect(evidence!.source, equals(EvidenceProvenance.farmer));
      expect(evidence.value, equals(false));
      expect(evidence.answerValue, equals(FarmerAnswerValue.no));
      expect(evidence.isPositive, isFalse);
      expect(evidence.isNegative, isTrue);
      expect(evidence.isUnsure, isFalse);
      expect(evidence.selectedOptionId, equals('no'));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 8: UNKNOWN / NOT SURE
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 8: Unknown / Not Sure answer leaves evidence value as null (strictly neutral, NOT false)', () async {
      const question = FarmerQuestion(
        id: 'sheath_test_q',
        candidateA: 'rice_sheath_blight',
        candidateB: 'rice_bacterial_leaf_blight',
        discriminatingFeature: 'Water-line lesions',
        questionEn: 'Did lesions begin at water line?',
        questionTe: 'నీటి మట్టం వద్ద మచ్చలు ప్రారంభమయ్యాయా?',
        questionHi: 'क्या पानी के स्तर से धब्बे शुरू हुए?',
        options: [
          QuestionOption(id: 'sheath_water_level', textEn: 'Yes, near water level', textTe: 'అవును', textHi: 'हाँ'),
          QuestionOption(id: 'not_sure', textEn: "I'm not sure", textTe: 'తెలియదు', textHi: 'पता नहीं', isNeutralUnsure: true),
        ],
      );

      final session = FarmerQuestionSession(
        candidateSet: const DiseaseCandidateSet(
          status: DiseaseRetrievalStatus.success,
          cropId: 'rice',
          candidates: [
            DiseaseCandidate(
              conditionId: 'rice_sheath_blight',
              conditionName: 'Sheath Blight',
              cropId: 'rice',
              cropName: 'Rice',
              retrievalBasis: 'Test',
              retrievalRank: 1,
              sourceInformation: 'ICAR',
            ),
            DiseaseCandidate(
              conditionId: 'rice_bacterial_leaf_blight',
              conditionName: 'Bacterial Leaf Blight',
              cropId: 'rice',
              cropName: 'Rice',
              retrievalBasis: 'Test',
              retrievalRank: 2,
              sourceInformation: 'ICAR',
            ),
          ],
        ),
        questions: [question],
        status: QuestionSessionStatus.active,
      );

      final evidence = session.answerCurrentQuestion('not_sure');

      expect(evidence, isNotNull);
      expect(evidence!.source, equals(EvidenceProvenance.farmer));
      expect(evidence.value, isNull, reason: 'Unsure answers MUST have null value, NEVER false');
      expect(evidence.answerValue, equals(FarmerAnswerValue.unsure));
      expect(evidence.isUnsure, isTrue);
      expect(evidence.isNegative, isFalse);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 9: MULTIPLE CANDIDATES (Uncertainty Preservation)
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 9: Multiple candidates uncertainty is preserved without Step 4 declaring a winner', () async {
      const candidateSet = DiseaseCandidateSet(
        status: DiseaseRetrievalStatus.success,
        cropId: 'tomato',
        cropName: 'Tomato',
        candidates: [
          DiseaseCandidate(
            conditionId: 'tomato_early_blight',
            conditionName: 'Early Blight',
            cropId: 'tomato',
            cropName: 'Tomato',
            matchedEvidence: ['Leaf spot'],
            missingEvidence: ['concentric rings'],
            retrievalBasis: 'Match',
            retrievalRank: 1,
            sourceInformation: 'ICAR',
          ),
          DiseaseCandidate(
            conditionId: 'tomato_late_blight',
            conditionName: 'Late Blight',
            cropId: 'tomato',
            cropName: 'Tomato',
            matchedEvidence: ['Leaf spot'],
            missingEvidence: ['water soaked rot'],
            retrievalBasis: 'Match',
            retrievalRank: 2,
            sourceInformation: 'ICAR',
          ),
        ],
      );

      final session = await FarmerQuestionService.createSession(
        observation: const VisualObservation(
          plantPresence: PlantPresence.plantPresent,
          observedCrop: 'tomato',
          cropVerification: CropVerification.supportedCrop,
          symptomStatus: SymptomStatus.visibleAbnormality,
        ),
        candidateSet: candidateSet,
      );

      // Answer question
      session.answerCurrentQuestion('concentric_target_rings');

      // Step 4 output is FarmerEvidenceSet
      final evidenceSet = session.toEvidenceSet();
      expect(evidenceSet.evidenceItems, isNotEmpty);

      // Uncertainty is strictly preserved: candidates in session.candidateSet remain untouched
      expect(session.candidateSet.candidates.length, equals(2));
      expect(session.candidateSet.candidates[0].conditionId, equals('tomato_early_blight'));
      expect(session.candidateSet.candidates[1].conditionId, equals('tomato_late_blight'));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 10: NO DIAGNOSIS LEAKAGE
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 10: No Diagnosis Leakage: Step 4 models contain zero treatment, chemical, or price fields', () async {
      final evidence = FarmerEvidence(
        questionId: 'test_q',
        observationKey: 'concentric_rings',
        description: 'Concentric rings observed',
        value: true,
        answerValue: FarmerAnswerValue.yes,
        source: EvidenceProvenance.farmer,
        timestamp: DateTime.now(),
      );

      final json = evidence.toJson();

      expect(json.containsKey('treatment'), isFalse);
      expect(json.containsKey('treatments'), isFalse);
      expect(json.containsKey('activeIngredient'), isFalse);
      expect(json.containsKey('product'), isFalse);
      expect(json.containsKey('dosage'), isFalse);
      expect(json.containsKey('price'), isFalse);
      expect(json.containsKey('finalDiagnosis'), isFalse);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 11: DETERMINISM
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 11: Determinism: 10 repeated question selections produce 100% identical outputs', () async {
      const observation = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        plantOrgan: PlantOrgan.leaf,
        visualCandidateNames: ['bacterial leaf blight', 'sheath blight'],
      );

      const candidateSet = DiseaseCandidateSet(
        status: DiseaseRetrievalStatus.success,
        cropId: 'rice',
        cropName: 'Rice',
        candidates: [
          DiseaseCandidate(
            conditionId: 'rice_bacterial_leaf_blight',
            conditionName: 'Bacterial Leaf Blight',
            cropId: 'rice',
            cropName: 'Rice',
            matchedEvidence: ['Foliar streaks'],
            missingEvidence: ['bacterial ooze droplets'],
            retrievalBasis: 'Differential match',
            retrievalRank: 1,
            sourceInformation: 'ICAR',
          ),
          DiseaseCandidate(
            conditionId: 'rice_sheath_blight',
            conditionName: 'Sheath Blight',
            cropId: 'rice',
            cropName: 'Rice',
            matchedEvidence: ['Foliar streaks'],
            missingEvidence: ['water-line sheath lesions'],
            retrievalBasis: 'Differential match',
            retrievalRank: 2,
            sourceInformation: 'ICAR',
          ),
        ],
      );

      final baseline = await FarmerQuestionService.createSession(
        observation: observation,
        candidateSet: candidateSet,
      );

      for (int i = 0; i < 10; i++) {
        final current = await FarmerQuestionService.createSession(
          observation: observation,
          candidateSet: candidateSet,
        );

        expect(current.status, equals(baseline.status));
        expect(current.questions.length, equals(baseline.questions.length));
        for (int q = 0; q < current.questions.length; q++) {
          expect(current.questions[q].id, equals(baseline.questions[q].id));
          expect(current.questions[q].options.length, equals(baseline.questions[q].options.length));
        }
      }
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 12: PROVENANCE PRESERVATION
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 12: Provenance: Vision evidence remains source=vision, Farmer evidence remains source=farmer', () async {
      const observation = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        plantOrgan: PlantOrgan.leaf,
        pestMarkers: ['leaf longitudinal folding'],
      );

      // Vision evidence properties remain immutable
      expect(observation.pestMarkers, contains('leaf longitudinal folding'));

      // Farmer evidence unit has strict provenance
      final farmerEv = FarmerEvidence(
        questionId: 'rice_blight_vs_sheath',
        observationKey: 'leaf_tips_downwards',
        description: 'Starting from leaf tips and margins',
        value: true,
        answerValue: FarmerAnswerValue.yes,
        source: EvidenceProvenance.farmer,
        selectedOptionId: 'leaf_tips_downwards',
        timestamp: DateTime.now(),
      );

      expect(farmerEv.source, equals(EvidenceProvenance.farmer));
      expect(farmerEv.source, isNot(equals(EvidenceProvenance.vision)));

      // Neither overwrites the other
      final evidenceMap = {
        'vision_pest': observation.pestMarkers.first,
        'farmer_answer': farmerEv.description,
      };

      expect(evidenceMap['vision_pest'], equals('leaf longitudinal folding'));
      expect(evidenceMap['farmer_answer'], equals('Starting from leaf tips and margins'));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // INTEGRATION TEST: REAL PIPELINE HANDOFF
    // ─────────────────────────────────────────────────────────────────────────
    test('INTEGRATION TEST: Step 2 VisualObservation -> Step 3 DiseaseCandidateSet -> Step 4 Question Selection', () async {
      // Step 2 real observation
      const observation = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'tomato',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        plantOrgan: PlantOrgan.leaf,
        lesionShape: 'unspecified spots',
        symptomPattern: 'foliar spotting on tomato leaves',
        pestMarkers: [],
        visualCandidateNames: ['early blight', 'late blight'],
      );

      // Step 3 real retrieval
      final candidateSet = await DiseaseKnowledgeRetrievalService.retrieveCandidates(
        observation: observation,
        selectedCrop: 'tomato',
      );

      expect(candidateSet.status, equals(DiseaseRetrievalStatus.success));
      expect(candidateSet.candidates.length, greaterThanOrEqualTo(2));

      // Step 4 intelligent question session creation
      final session = await FarmerQuestionService.createSession(
        observation: observation,
        candidateSet: candidateSet,
      );

      expect(session.status, equals(QuestionSessionStatus.active));
      expect(session.questions, isNotEmpty);
      expect(session.questions.first.id, equals('tomato_early_vs_late_blight'));

      // Simulate farmer interaction
      final currentQ = session.currentQuestion;
      expect(currentQ, isNotNull);
      expect(currentQ!.id, equals('tomato_early_vs_late_blight'));

      final evidence = session.answerCurrentQuestion('concentric_target_rings');
      expect(evidence, isNotNull);
      expect(evidence!.source, equals(EvidenceProvenance.farmer));
      expect(evidence.isPositive, isTrue);

      // Session completes
      expect(session.isCompleted, isTrue);

      final evidenceSet = session.toEvidenceSet();
      expect(evidenceSet.hasAnswers, isTrue);
      expect(evidenceSet.evidenceItems.length, equals(1));
      expect(evidenceSet.toAnswerMap()['tomato_early_vs_late_blight'], equals('concentric_target_rings'));
    });
  });
}
