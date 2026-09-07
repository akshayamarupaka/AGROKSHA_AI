// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Field-Crop Vision Pipeline Coordinator
// Master deterministic decision sequence for field crop problem analysis.
// Integrates: Image -> Plant Gate -> Vision -> Guided Questions -> Weather ->
// RAG -> AI Reasoning -> Treatment Validation -> Product Validation -> FinalDiagnosis.
// STRICT INVARIANTS:
// 1. TreatmentPresentationState strictly controls presentation.
// 2. Preserves imageEvidenceFingerprint for deterministic auditability.
// 3. Produces fully validated FinalDiagnosis as single source of truth.
// 4. Passes all execution results through AdvisoryIntegrityValidator before UI.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:io';
import '../../../models/models.dart';
import '../../../services/rag_service.dart';
import '../../../utils/logger.dart';
import '../models/evidence_types.dart';
import '../models/pipeline_assessment.dart';
import '../models/visual_observation.dart';
import '../models/disease_candidate.dart';
import 'advisory_integrity_validator.dart';
import 'candidate_normalizer_service.dart';
import 'disease_knowledge_retrieval_service.dart';
import 'diagnosis_reasoning_service.dart';
import 'environmental_context_service.dart';
import 'evidence_assessment_service.dart';
import 'farmer_question_service.dart';
import 'final_diagnosis_builder.dart';
import 'image_quality_gate_service.dart';
import 'product_presentation_service.dart';
import 'product_validation_service.dart';
import 'remedy_advisory_service.dart';
import 'treatment_validation_service.dart';
import 'vision_observer_service.dart';

class CropVisionPipelineCoordinator {
  final VisionObserverService _visionObserver;

  CropVisionPipelineCoordinator({
    VisionObserverService? visionObserver,
  }) : _visionObserver = visionObserver ?? VisionObserverService();

  /// Execute end-to-end field problem analysis on farmer image
  Future<PipelineExecutionResult> runPipeline({
    required File imageFile,
    required String selectedCrop,
    WeatherModel? weather,
    FarmerLocation? location,
    Map<String, String>? answeredQuestions,
  }) async {
    final timestamp = DateTime.now();
    final pipelineId = 'diag_${timestamp.millisecondsSinceEpoch}';
    AppLogger.info('CropVisionPipelineCoordinator: Initiating diagnosis pipeline [$pipelineId] for $selectedCrop', tag: 'PIPELINE');

    String fingerprint = 'unreadable';
    if (imageFile.existsSync()) {
      try {
        final bytes = await imageFile.readAsBytes();
        fingerprint = VisionObserverService.computeFingerprint(bytes, selectedCrop);
      } catch (_) {}
    }

    // ─────────────────────────────────────────────────────────────────────────
    // GATE 1: Image Quality Gate
    // ─────────────────────────────────────────────────────────────────────────
    final quality = await ImageQualityGateService.evaluateImage(imageFile);
    if (!quality.isUsable) {
      AppLogger.warning('Gate 1 Failed (Image Quality): ${quality.qualityIssues}', tag: 'PIPELINE');
      const disclaimer = 'Photo quality is insufficient for field diagnosis. Please take a clear, well-lit photo of the affected plant.';

      final finalDiag = FinalDiagnosisBuilder.build(
        pipelineId: pipelineId,
        fingerprint: fingerprint,
        cropName: selectedCrop,
        primaryCandidate: null,
        observation: null,
        overallEvidenceState: EvidenceState.imageRetakeRequired,
        safetyDisclaimer: disclaimer,
      );

      return PipelineExecutionResult(
        pipelineId: pipelineId,
        imageEvidenceFingerprint: fingerprint,
        evidenceState: EvidenceState.imageRetakeRequired,
        treatmentPresentationState: TreatmentPresentationState.noTreatment,
        qualityAssessment: quality,
        safetyDisclaimer: disclaimer,
        finalDiagnosis: finalDiag,
        auditTrail: DiagnosticAuditTrail(
          pipelineId: pipelineId,
          timestamp: timestamp,
          userSelectedCrop: selectedCrop,
          imageQualityUsable: false,
          imageQualityIssues: quality.qualityIssues,
          plantPresence: PlantPresence.uncertain,
          detectedSubject: 'Unusable Image',
          cropVerification: CropVerification.uncertainCrop,
          symptomStatus: SymptomStatus.uncertain,
          visualObservation: const VisualObservation(
            plantPresence: PlantPresence.uncertain,
            cropVerification: CropVerification.uncertainCrop,
            symptomStatus: SymptomStatus.uncertain,
          ),
          resolvedEvidenceState: EvidenceState.imageRetakeRequired,
          safetyDisclaimer: disclaimer,
        ),
      );
    }

    // ─────────────────────────────────────────────────────────────────────────
    // GATE 2: Vision Perception (Gemini Observer)
    // ─────────────────────────────────────────────────────────────────────────
    final observation = await _visionObserver.observeImage(
      imageFile: imageFile,
      expectedCrop: selectedCrop,
    );

    // If API failed or was unreachable
    if (!observation.isApiSuccess) {
      AppLogger.warning('Gate 2 API Failure: ${observation.apiErrorMessage}', tag: 'PIPELINE');
      final disclaimer = observation.apiErrorMessage ?? 'Could not connect to the vision analysis service. Please try again.';

      final finalDiag = FinalDiagnosisBuilder.build(
        pipelineId: pipelineId,
        fingerprint: fingerprint,
        cropName: selectedCrop,
        primaryCandidate: null,
        observation: observation,
        overallEvidenceState: EvidenceState.apiError,
        safetyDisclaimer: disclaimer,
      );

      return PipelineExecutionResult(
        pipelineId: pipelineId,
        imageEvidenceFingerprint: fingerprint,
        evidenceState: EvidenceState.apiError,
        treatmentPresentationState: TreatmentPresentationState.noTreatment,
        qualityAssessment: quality,
        visualObservation: observation,
        safetyDisclaimer: disclaimer,
        finalDiagnosis: finalDiag,
        auditTrail: DiagnosticAuditTrail(
          pipelineId: pipelineId,
          timestamp: timestamp,
          userSelectedCrop: selectedCrop,
          imageQualityUsable: true,
          plantPresence: observation.plantPresence,
          detectedSubject: observation.detectedSubject,
          cropVerification: observation.cropVerification,
          symptomStatus: observation.symptomStatus,
          visualObservation: observation,
          resolvedEvidenceState: EvidenceState.apiError,
          safetyDisclaimer: disclaimer,
        ),
      );
    }

    // ─────────────────────────────────────────────────────────────────────────
    // GATE 3: Plant Presence Gate
    // ─────────────────────────────────────────────────────────────────────────
    if (observation.plantPresence == PlantPresence.plantNotDetected) {
      AppLogger.info('Gate 3: Plant not detected in image. Subject: ${observation.detectedSubject}', tag: 'PIPELINE');
      const disclaimer = 'No plant or crop detected in this image. Please upload a clear photo of an affected plant or leaf.';

      final finalDiag = FinalDiagnosisBuilder.build(
        pipelineId: pipelineId,
        fingerprint: fingerprint,
        cropName: selectedCrop,
        primaryCandidate: null,
        observation: observation,
        overallEvidenceState: EvidenceState.plantNotDetected,
        safetyDisclaimer: disclaimer,
      );

      return PipelineExecutionResult(
        pipelineId: pipelineId,
        imageEvidenceFingerprint: fingerprint,
        evidenceState: EvidenceState.plantNotDetected,
        treatmentPresentationState: TreatmentPresentationState.noTreatment,
        qualityAssessment: quality,
        visualObservation: observation,
        safetyDisclaimer: disclaimer,
        finalDiagnosis: finalDiag,
        auditTrail: DiagnosticAuditTrail(
          pipelineId: pipelineId,
          timestamp: timestamp,
          userSelectedCrop: selectedCrop,
          imageQualityUsable: true,
          plantPresence: PlantPresence.plantNotDetected,
          detectedSubject: observation.detectedSubject,
          cropVerification: observation.cropVerification,
          symptomStatus: observation.symptomStatus,
          visualObservation: observation,
          rawVisualCandidates: observation.visualCandidateNames,
          resolvedEvidenceState: EvidenceState.plantNotDetected,
          safetyDisclaimer: disclaimer,
        ),
      );
    }

    if (observation.plantPresence == PlantPresence.uncertain) {
      AppLogger.info('Gate 3: Plant presence uncertain', tag: 'PIPELINE');
      const disclaimer = 'Plant features are unclear in this image. Please take a closer photo focusing on the affected leaf or stem.';

      final finalDiag = FinalDiagnosisBuilder.build(
        pipelineId: pipelineId,
        fingerprint: fingerprint,
        cropName: selectedCrop,
        primaryCandidate: null,
        observation: observation,
        overallEvidenceState: EvidenceState.imageRetakeRequired,
        safetyDisclaimer: disclaimer,
      );

      return PipelineExecutionResult(
        pipelineId: pipelineId,
        imageEvidenceFingerprint: fingerprint,
        evidenceState: EvidenceState.imageRetakeRequired,
        treatmentPresentationState: TreatmentPresentationState.noTreatment,
        qualityAssessment: quality,
        visualObservation: observation,
        safetyDisclaimer: disclaimer,
        finalDiagnosis: finalDiag,
        auditTrail: DiagnosticAuditTrail(
          pipelineId: pipelineId,
          timestamp: timestamp,
          userSelectedCrop: selectedCrop,
          imageQualityUsable: true,
          plantPresence: PlantPresence.uncertain,
          detectedSubject: observation.detectedSubject,
          cropVerification: observation.cropVerification,
          symptomStatus: observation.symptomStatus,
          visualObservation: observation,
          resolvedEvidenceState: EvidenceState.imageRetakeRequired,
          safetyDisclaimer: disclaimer,
        ),
      );
    }

    // ─────────────────────────────────────────────────────────────────────────
    // GATE 4: Crop Verification Gate
    // ─────────────────────────────────────────────────────────────────────────
    if (observation.cropVerification == CropVerification.unsupportedCrop) {
      AppLogger.info('Gate 4: Unsupported crop detected: ${observation.observedCrop}', tag: 'PIPELINE');
      const disclaimer = 'This crop is not currently in the Core-8 supported list (Rice, Cotton, Chilli, Groundnut, Maize, Tomato, Potato, Soybean).';

      final finalDiag = FinalDiagnosisBuilder.build(
        pipelineId: pipelineId,
        fingerprint: fingerprint,
        cropName: observation.observedCrop.isNotEmpty ? observation.observedCrop : selectedCrop,
        primaryCandidate: null,
        observation: observation,
        overallEvidenceState: EvidenceState.unsupportedCrop,
        safetyDisclaimer: disclaimer,
      );

      return PipelineExecutionResult(
        pipelineId: pipelineId,
        imageEvidenceFingerprint: fingerprint,
        evidenceState: EvidenceState.unsupportedCrop,
        treatmentPresentationState: TreatmentPresentationState.noTreatment,
        qualityAssessment: quality,
        visualObservation: observation,
        safetyDisclaimer: disclaimer,
        finalDiagnosis: finalDiag,
        auditTrail: DiagnosticAuditTrail(
          pipelineId: pipelineId,
          timestamp: timestamp,
          userSelectedCrop: selectedCrop,
          imageQualityUsable: true,
          plantPresence: observation.plantPresence,
          detectedSubject: observation.detectedSubject,
          cropVerification: CropVerification.unsupportedCrop,
          observedCrop: observation.observedCrop,
          symptomStatus: observation.symptomStatus,
          visualObservation: observation,
          rawVisualCandidates: observation.visualCandidateNames,
          resolvedEvidenceState: EvidenceState.unsupportedCrop,
          safetyDisclaimer: disclaimer,
        ),
      );
    }

    if (observation.cropVerification == CropVerification.uncertainCrop) {
      AppLogger.info('Gate 4: Crop identification uncertain', tag: 'PIPELINE');
      const disclaimer = 'AGROKSHA could not clearly identify the crop type. Please ensure the plant is well-lit and in focus.';

      final finalDiag = FinalDiagnosisBuilder.build(
        pipelineId: pipelineId,
        fingerprint: fingerprint,
        cropName: selectedCrop,
        primaryCandidate: null,
        observation: observation,
        overallEvidenceState: EvidenceState.insufficientEvidence,
        safetyDisclaimer: disclaimer,
      );

      return PipelineExecutionResult(
        pipelineId: pipelineId,
        imageEvidenceFingerprint: fingerprint,
        evidenceState: EvidenceState.insufficientEvidence,
        treatmentPresentationState: TreatmentPresentationState.noTreatment,
        qualityAssessment: quality,
        visualObservation: observation,
        safetyDisclaimer: disclaimer,
        finalDiagnosis: finalDiag,
        auditTrail: DiagnosticAuditTrail(
          pipelineId: pipelineId,
          timestamp: timestamp,
          userSelectedCrop: selectedCrop,
          imageQualityUsable: true,
          plantPresence: observation.plantPresence,
          detectedSubject: observation.detectedSubject,
          cropVerification: CropVerification.uncertainCrop,
          symptomStatus: observation.symptomStatus,
          visualObservation: observation,
          resolvedEvidenceState: EvidenceState.insufficientEvidence,
          safetyDisclaimer: disclaimer,
        ),
      );
    }

    // ─────────────────────────────────────────────────────────────────────────
    // GATE 5: Symptom Presence Gate
    // ─────────────────────────────────────────────────────────────────────────
    if (observation.symptomStatus == SymptomStatus.healthyAppearance) {
      AppLogger.info('Gate 5: Healthy plant appearance detected', tag: 'PIPELINE');
      const disclaimer = 'AGROKSHA did not observe clear signs of disease or pest damage. The plant appears healthy.';

      final finalDiag = FinalDiagnosisBuilder.build(
        pipelineId: pipelineId,
        fingerprint: fingerprint,
        cropName: selectedCrop,
        primaryCandidate: null,
        observation: observation,
        overallEvidenceState: EvidenceState.healthyAppearance,
        weather: weather,
        safetyDisclaimer: disclaimer,
      );

      return PipelineExecutionResult(
        pipelineId: pipelineId,
        imageEvidenceFingerprint: fingerprint,
        evidenceState: EvidenceState.healthyAppearance,
        treatmentPresentationState: TreatmentPresentationState.noTreatment,
        qualityAssessment: quality,
        visualObservation: observation,
        safetyDisclaimer: disclaimer,
        finalDiagnosis: finalDiag,
        auditTrail: DiagnosticAuditTrail(
          pipelineId: pipelineId,
          timestamp: timestamp,
          userSelectedCrop: selectedCrop,
          imageQualityUsable: true,
          plantPresence: observation.plantPresence,
          detectedSubject: observation.detectedSubject,
          cropVerification: observation.cropVerification,
          observedCrop: observation.observedCrop,
          symptomStatus: SymptomStatus.healthyAppearance,
          visualObservation: observation,
          resolvedEvidenceState: EvidenceState.healthyAppearance,
          safetyDisclaimer: disclaimer,
        ),
      );
    }

    // ─────────────────────────────────────────────────────────────────────────
    // STEP 3 / GATE 6: Disease / Agricultural Knowledge Retrieval
    // ─────────────────────────────────────────────────────────────────────────
    final effectiveCrop = observation.isCore8 ? observation.observedCrop : selectedCrop;
    final rawCandidates = observation.visualCandidateNames;

    final candidateSet = await DiseaseKnowledgeRetrievalService.retrieveCandidates(
      observation: observation,
      selectedCrop: effectiveCrop,
    );

    if (candidateSet.status == DiseaseRetrievalStatus.knowledgeSourceUnavailable ||
        candidateSet.status == DiseaseRetrievalStatus.retrievalError) {
      AppLogger.warning('Step 3 Knowledge Retrieval Failure: ${candidateSet.message}', tag: 'PIPELINE');
      final disclaimer = candidateSet.message ?? 'Agricultural knowledge base is temporarily unavailable.';

      final finalDiag = FinalDiagnosisBuilder.build(
        pipelineId: pipelineId,
        fingerprint: fingerprint,
        cropName: effectiveCrop,
        primaryCandidate: null,
        observation: observation,
        overallEvidenceState: EvidenceState.apiError,
        safetyDisclaimer: disclaimer,
      );

      return PipelineExecutionResult(
        pipelineId: pipelineId,
        imageEvidenceFingerprint: fingerprint,
        evidenceState: EvidenceState.apiError,
        treatmentPresentationState: TreatmentPresentationState.noTreatment,
        qualityAssessment: quality,
        visualObservation: observation,
        safetyDisclaimer: disclaimer,
        finalDiagnosis: finalDiag,
        auditTrail: DiagnosticAuditTrail(
          pipelineId: pipelineId,
          timestamp: timestamp,
          userSelectedCrop: selectedCrop,
          imageQualityUsable: true,
          plantPresence: observation.plantPresence,
          detectedSubject: observation.detectedSubject,
          cropVerification: observation.cropVerification,
          observedCrop: effectiveCrop,
          symptomStatus: observation.symptomStatus,
          visualObservation: observation,
          rawVisualCandidates: rawCandidates,
          resolvedEvidenceState: EvidenceState.apiError,
          safetyDisclaimer: disclaimer,
        ),
      );
    }

    final normalizedCandidates = candidateSet.isSuccess
        ? candidateSet.candidates.map((c) => c.toNormalizedCandidate()).toList()
        : <NormalizedCandidate>[];

    if (normalizedCandidates.isEmpty) {
      // If raw candidates were unrecognized / unmapped, degrade to EvidenceState.unknown
      final fallbackUnmapped = rawCandidates.isNotEmpty
          ? CandidateNormalizerService.normalizeCandidates(rawCandidateNames: rawCandidates, cropId: effectiveCrop)
          : <NormalizedCandidate>[];

      if (fallbackUnmapped.any((c) => !c.isMapped)) {
        AppLogger.info('Gate 6: Unrecognized candidate condition detected', tag: 'PIPELINE');
        final unmappedAssessments = await EvidenceAssessmentService.assessCandidates(
          candidates: fallbackUnmapped,
          observation: observation,
          qualityAssessment: quality,
          environmentalCompatibility: null,
          answeredQuestions: answeredQuestions,
        );

        const disclaimer = 'Visible symptoms could not be definitively matched to verified conditions in our knowledge base.';
        final finalDiag = FinalDiagnosisBuilder.build(
          pipelineId: pipelineId,
          fingerprint: fingerprint,
          cropName: effectiveCrop,
          primaryCandidate: unmappedAssessments.isNotEmpty ? unmappedAssessments.first : null,
          observation: observation,
          overallEvidenceState: EvidenceState.unknown,
          weather: weather,
          safetyDisclaimer: disclaimer,
        );

        return PipelineExecutionResult(
          pipelineId: pipelineId,
          imageEvidenceFingerprint: fingerprint,
          evidenceState: EvidenceState.unknown,
          treatmentPresentationState: TreatmentPresentationState.noTreatment,
          qualityAssessment: quality,
          visualObservation: observation,
          safetyDisclaimer: disclaimer,
          finalDiagnosis: finalDiag,
          auditTrail: DiagnosticAuditTrail(
            pipelineId: pipelineId,
            timestamp: timestamp,
            userSelectedCrop: selectedCrop,
            imageQualityUsable: true,
            plantPresence: observation.plantPresence,
            detectedSubject: observation.detectedSubject,
            cropVerification: observation.cropVerification,
            observedCrop: effectiveCrop,
            symptomStatus: observation.symptomStatus,
            visualObservation: observation,
            rawVisualCandidates: rawCandidates,
            resolvedEvidenceState: EvidenceState.unknown,
            safetyDisclaimer: disclaimer,
          ),
        );
      }

      AppLogger.info('Gate 6: No canonical candidates matched visual symptoms', tag: 'PIPELINE');
      const disclaimer = 'Visible symptoms could not be definitively matched to verified conditions in our knowledge base. Please consult your local KVK.';

      final finalDiag = FinalDiagnosisBuilder.build(
        pipelineId: pipelineId,
        fingerprint: fingerprint,
        cropName: effectiveCrop,
        primaryCandidate: null,
        observation: observation,
        overallEvidenceState: EvidenceState.insufficientEvidence,
        weather: weather,
        safetyDisclaimer: disclaimer,
      );

      return PipelineExecutionResult(
        pipelineId: pipelineId,
        imageEvidenceFingerprint: fingerprint,
        evidenceState: EvidenceState.insufficientEvidence,
        treatmentPresentationState: TreatmentPresentationState.noTreatment,
        qualityAssessment: quality,
        visualObservation: observation,
        safetyDisclaimer: disclaimer,
        finalDiagnosis: finalDiag,
        auditTrail: DiagnosticAuditTrail(
          pipelineId: pipelineId,
          timestamp: timestamp,
          userSelectedCrop: selectedCrop,
          imageQualityUsable: true,
          plantPresence: observation.plantPresence,
          detectedSubject: observation.detectedSubject,
          cropVerification: observation.cropVerification,
          observedCrop: effectiveCrop,
          symptomStatus: observation.symptomStatus,
          visualObservation: observation,
          rawVisualCandidates: rawCandidates,
          resolvedEvidenceState: EvidenceState.insufficientEvidence,
          safetyDisclaimer: disclaimer,
        ),
      );
    }

    // ─────────────────────────────────────────────────────────────────────────
    // GATE 7: Environmental Context Enrichment
    // ─────────────────────────────────────────────────────────────────────────
    final envCompatibility = EnvironmentalContextService.evaluateCompatibility(
      weather: weather,
      location: location,
      cropId: effectiveCrop,
      conditionId: normalizedCandidates.first.canonicalConditionId,
      conditionVerificationStatus: normalizedCandidates.first.verificationStatus,
    );

    // ─────────────────────────────────────────────────────────────────────────
    // GATE 8: Multi-Factor Evidence Assessment
    // ─────────────────────────────────────────────────────────────────────────
    final candidateAssessments = await EvidenceAssessmentService.assessCandidates(
      candidates: normalizedCandidates,
      observation: observation,
      qualityAssessment: quality,
      environmentalCompatibility: envCompatibility,
      answeredQuestions: answeredQuestions,
    );

    // ─────────────────────────────────────────────────────────────────────────
    // GATE 9: Clarifying Questions (Only if >= 2 candidates and unanswered)
    // ─────────────────────────────────────────────────────────────────────────
    List<FarmerQuestion> pendingQuestions = const [];
    if (answeredQuestions == null || answeredQuestions.isEmpty) {
      if (candidateSet.isSuccess && candidateSet.candidates.length >= 2) {
        pendingQuestions = FarmerQuestionService.selectQuestionsForCandidateSet(
          observation: observation,
          candidateSet: candidateSet,
        );
      }
      if (pendingQuestions.isEmpty) {
        pendingQuestions = FarmerQuestionService.getClarifyingQuestions(
          cropId: effectiveCrop,
          observation: observation,
          candidates: candidateAssessments,
        );
      }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // GATE 10: Top Candidate & Evidence State Resolution
    // ─────────────────────────────────────────────────────────────────────────
    CandidateAssessment? primaryCandidate;
    List<CandidateAssessment> differentials = const [];
    EvidenceState overallState = EvidenceState.unknown;

    if (candidateAssessments.isNotEmpty) {
      primaryCandidate = candidateAssessments.first;
      differentials = candidateAssessments.skip(1).toList();
      overallState = primaryCandidate.evidenceState;
    } else {
      overallState = EvidenceState.insufficientEvidence;
    }

    // Re-evaluate environmental context strictly matching final primary candidate!
    final finalEnvCompatibility = EnvironmentalContextService.evaluateCompatibility(
      weather: weather,
      location: location,
      cropId: effectiveCrop,
      conditionId: primaryCandidate?.conditionId,
      conditionVerificationStatus: primaryCandidate?.verificationStatus ?? VerificationStatus.pendingVerification,
    );

    // ─────────────────────────────────────────────────────────────────────────
    // GATE 10B: Agricultural Knowledge / RAG & AI Reasoning (Groq)
    // ─────────────────────────────────────────────────────────────────────────
    final ragContext = await RAGService.retrieveEvidence(
      query: '${observation.symptomPattern} on $effectiveCrop',
      crop: effectiveCrop,
      diseaseCandidates: candidateAssessments.map((c) => c.commonName).toList(),
    );

    final reasoning = await DiagnosisReasoningService.reasonOnEvidence(
      cropName: effectiveCrop,
      conditionName: primaryCandidate?.commonName ?? effectiveCrop,
      observation: observation,
      ragContext: ragContext,
      weather: weather,
      farmerAnswers: answeredQuestions,
    );

    // ─────────────────────────────────────────────────────────────────────────
    // GATE 10C: Treatment Validation & Product Validation
    // ─────────────────────────────────────────────────────────────────────────
    VerifiedTreatment? verifiedTreatment;
    ProductValidationResult productValidationResult = const ProductValidationResult();

    if (primaryCandidate != null &&
        primaryCandidate.verificationStatus == VerificationStatus.verified &&
        overallState.isActionable) {
      verifiedTreatment = await TreatmentValidationService.validateTreatment(
        cropName: effectiveCrop,
        conditionName: primaryCandidate.commonName,
        conditionId: primaryCandidate.conditionId,
        candidateActiveIngredient: reasoning.candidateActiveIngredient,
      );

      if (verifiedTreatment != null) {
        productValidationResult = await ProductValidationService.getVerifiedProducts(
          cropName: effectiveCrop,
          conditionName: primaryCandidate.commonName,
          conditionId: primaryCandidate.conditionId,
          verifiedTreatment: verifiedTreatment,
        );
      }
    }

    const disclaimer = 'AGROKSHA AI Advisory is an auxiliary decision-support tool. Always cross-verify with local agricultural extension officers before large-scale pesticide applications.';

    // ─────────────────────────────────────────────────────────────────────────
    // BUILD FINAL DIAGNOSIS (Single Source of Truth)
    // ─────────────────────────────────────────────────────────────────────────
    final finalDiagnosis = FinalDiagnosisBuilder.build(
      pipelineId: pipelineId,
      fingerprint: fingerprint,
      cropName: effectiveCrop,
      primaryCandidate: primaryCandidate,
      observation: observation,
      overallEvidenceState: overallState,
      weather: weather,
      reasoning: reasoning,
      verifiedTreatment: verifiedTreatment,
      productValidationResult: productValidationResult,
      farmerAnswers: answeredQuestions,
      safetyDisclaimer: disclaimer,
    );

    // ─────────────────────────────────────────────────────────────────────────
    // GATE 11: Legacy Remedy Advisory & Presentation Products (Backwards Compatibility)
    // ─────────────────────────────────────────────────────────────────────────
    RemedyPlan? remedyPlan;
    List<PresentationProduct> presentationProducts = const [];
    TreatmentEligibility eligibility = TreatmentEligibility.none;
    TreatmentPresentationState presentationState = TreatmentPresentationState.noTreatment;

    if (primaryCandidate != null && primaryCandidate.verificationStatus == VerificationStatus.verified) {
      if (overallState == EvidenceState.strongSupport) {
        eligibility = TreatmentEligibility.verifiedTreatment;
        presentationState = TreatmentPresentationState.verifiedTreatment;
        remedyPlan = RemedyAdvisoryService.getAdvisoryForCandidate(primaryCandidate);
        presentationProducts = ProductPresentationService.getMatchingProducts(
          cropId: effectiveCrop,
          conditionId: primaryCandidate.conditionId,
          remedyPlan: remedyPlan,
        );
      } else if (overallState == EvidenceState.moderateSupport) {
        eligibility = TreatmentEligibility.referenceOnly;
        presentationState = TreatmentPresentationState.referenceInformation;
        remedyPlan = RemedyAdvisoryService.getAdvisoryForCandidate(primaryCandidate);
        presentationProducts = const []; // NO commercial product recommendations on moderate support!
      } else {
        eligibility = TreatmentEligibility.none;
        presentationState = TreatmentPresentationState.noTreatment;
      }
    } else {
      eligibility = TreatmentEligibility.none;
      presentationState = TreatmentPresentationState.noTreatment;
    }

    final auditTrail = DiagnosticAuditTrail(
      pipelineId: pipelineId,
      timestamp: timestamp,
      userSelectedCrop: selectedCrop,
      imageQualityUsable: true,
      plantPresence: observation.plantPresence,
      detectedSubject: observation.detectedSubject,
      cropVerification: observation.cropVerification,
      observedCrop: effectiveCrop,
      symptomStatus: observation.symptomStatus,
      visualObservation: observation,
      rawVisualCandidates: rawCandidates,
      normalizedCandidateIds: normalizedCandidates.map((c) => c.canonicalConditionId ?? c.rawName).toList(),
      datasetReferenceCount: primaryCandidate?.datasetReferenceCount ?? 0,
      datasetReferenceNotes: 'ICAR reference examples are available for comparison.',
      presentedQuestionIds: pendingQuestions.map((q) => q.id).toList(),
      receivedFarmerAnswers: answeredQuestions ?? {},
      farmerProvidedUnsureOnly: answeredQuestions != null && answeredQuestions.values.every((v) => v == 'not_sure'),
      isWeatherAvailable: weather != null,
      environmentalContext: finalEnvCompatibility.toJson(),
      internalHeuristicScore: primaryCandidate?.internalHeuristicScore ?? 0.0,
      resolvedEvidenceState: overallState,
      primaryConditionId: primaryCandidate?.conditionId,
      conditionVerificationStatus: primaryCandidate?.verificationStatus ?? VerificationStatus.pendingVerification,
      treatmentVerificationStatus: remedyPlan?.verificationStatus ?? VerificationStatus.pendingVerification,
      chemicalTreatmentsCount: remedyPlan?.chemicalTreatments.length ?? 0,
      biologicalTreatmentsCount: remedyPlan?.biologicalTreatments.length ?? 0,
      culturalPracticesCount: remedyPlan?.generalCulturalPractices.length ?? 0,
      presentedProductsCount: presentationProducts.length,
      presentedProductBrandNames: presentationProducts.map((p) => p.brandName).toList(),
      safetyDisclaimer: disclaimer,
    );

    final rawResult = PipelineExecutionResult(
      pipelineId: pipelineId,
      imageEvidenceFingerprint: fingerprint,
      evidenceState: overallState,
      treatmentEligibility: eligibility,
      treatmentPresentationState: presentationState,
      primaryCandidate: primaryCandidate,
      differentialCandidates: differentials,
      qualityAssessment: quality,
      visualObservation: observation,
      environmentalCompatibility: finalEnvCompatibility,
      pendingQuestions: pendingQuestions,
      remedyPlan: remedyPlan,
      presentationProducts: presentationProducts,
      safetyDisclaimer: disclaimer,
      auditTrail: auditTrail,
      finalDiagnosis: finalDiagnosis,
    );

    // Hard Gate: Validate complete integrity before handing to UI
    return AdvisoryIntegrityValidator.validateResult(rawResult);
  }
}
