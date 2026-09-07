// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Final Diagnosis Builder
// Assembles, correlates, and validates the complete FinalDiagnosis report.
// STRICT INVARIANTS:
// 1. Single source of truth creation for the entire diagnosis workflow.
// 2. Passes all constructed results through FinalDiagnosisValidator before emission.
// ─────────────────────────────────────────────────────────────────────────────

import '../../../models/models.dart';
import '../models/evidence_types.dart';
import '../models/pipeline_assessment.dart';
import '../models/visual_observation.dart';
import 'diagnosis_reasoning_service.dart';
import 'final_diagnosis_validator.dart';
import 'product_validation_service.dart';

class FinalDiagnosisBuilder {
  FinalDiagnosisBuilder._();

  /// Build and validate FinalDiagnosis
  static FinalDiagnosis build({
    required String pipelineId,
    required String fingerprint,
    required String cropName,
    required CandidateAssessment? primaryCandidate,
    required VisualObservation? observation,
    required EvidenceState overallEvidenceState,
    WeatherModel? weather,
    DiagnosisReasoningResult? reasoning,
    VerifiedTreatment? verifiedTreatment,
    ProductValidationResult? productValidationResult,
    Map<String, String>? farmerAnswers,
    required String safetyDisclaimer,
  }) {
    // 1. Determine FinalDiagnosisStatus
    FinalDiagnosisStatus status;
    String confidence;

    switch (overallEvidenceState) {
      case EvidenceState.strongSupport:
        status = FinalDiagnosisStatus.supportedDiagnosis;
        confidence = 'High Confidence';
        break;
      case EvidenceState.moderateSupport:
        status = FinalDiagnosisStatus.possibleMatch;
        confidence = 'Medium Confidence';
        break;
      case EvidenceState.weakSupport:
      case EvidenceState.insufficientEvidence:
      case EvidenceState.unknown:
        status = FinalDiagnosisStatus.insufficientEvidence;
        confidence = 'Uncertain';
        break;
      case EvidenceState.plantNotDetected:
        status = FinalDiagnosisStatus.plantNotDetected;
        confidence = 'Uncertain';
        break;
      case EvidenceState.unsupportedCrop:
        status = FinalDiagnosisStatus.unsupportedCrop;
        confidence = 'Uncertain';
        break;
      case EvidenceState.imageRetakeRequired:
        status = FinalDiagnosisStatus.imageRetakeRequired;
        confidence = 'Uncertain';
        break;
      case EvidenceState.healthyAppearance:
        status = FinalDiagnosisStatus.healthyAppearance;
        confidence = 'High Confidence';
        break;
      case EvidenceState.apiError:
        status = FinalDiagnosisStatus.apiError;
        confidence = 'Uncertain';
        break;
      case EvidenceState.conflict:
      case EvidenceState.expertReviewRecommended:
        status = FinalDiagnosisStatus.insufficientEvidence;
        confidence = 'Low Confidence';
        break;
    }

    // 2. Build WhyIdentifiedEvidence
    final visualObsList = <String>[];
    if (observation != null) {
      if (observation.symptomPattern.isNotEmpty) {
        visualObsList.add(observation.symptomPattern);
      }
      if (observation.lesionShape.isNotEmpty && observation.lesionShape != 'none') {
        visualObsList.add('Lesion Shape: ${observation.lesionShape}');
      }
      if (observation.lesionColor.isNotEmpty && observation.lesionColor != 'none') {
        visualObsList.add('Discoloration: ${observation.lesionColor}');
      }
      if (observation.pestMarkers.isNotEmpty) {
        visualObsList.add('Pest markers observed: ${observation.pestMarkers.join(', ')}');
      }
    }

    final farmerObsList = <String>[];
    if (farmerAnswers != null && farmerAnswers.isNotEmpty) {
      for (final entry in farmerAnswers.entries) {
        if (entry.value != 'not_sure') {
          farmerObsList.add('Confirmed ${entry.value.replaceAll('_', ' ')}');
        }
      }
    }

    final why = WhyIdentifiedEvidence(
      visualObservations: visualObsList,
      farmerObservations: farmerObsList,
      supportingAgriculturalEvidence: reasoning?.whyIdentifiedPoints ?? const [],
      weatherRelevance: reasoning?.weatherRelevance,
      uncertaintyNotes: (overallEvidenceState == EvidenceState.moderateSupport ||
              overallEvidenceState == EvidenceState.weakSupport)
          ? 'Diagnosis confidence is moderate. Field verification recommended before chemical application.'
          : null,
    );

    // 3. Build WeatherAdvisory
    WeatherAdvisory? weatherAdvisory;
    if (weather != null) {
      weatherAdvisory = WeatherAdvisory(
        temperature: weather.temperature,
        humidity: weather.humidity,
        rainChance: weather.rainChance,
        condition: weather.condition,
        advisoryNote: reasoning?.weatherRelevance ??
            'Current temperature: ${weather.temperature.toStringAsFixed(1)}°C with ${weather.humidity.toStringAsFixed(0)}% humidity.',
      );
    }

    // 4. Condition names
    final condName = primaryCandidate?.commonName ??
        (status == FinalDiagnosisStatus.healthyAppearance
            ? 'Healthy Plant'
            : (status == FinalDiagnosisStatus.plantNotDetected
                ? 'Plant Not Detected'
                : (status == FinalDiagnosisStatus.unsupportedCrop
                    ? 'Unsupported Crop'
                    : 'Unresolved Problem')));

    final sciName = primaryCandidate?.scientificName;
    final cat = primaryCandidate?.category ?? ProblemCategory.unknown;

    final rawDiagnosis = FinalDiagnosis(
      pipelineId: pipelineId,
      imageEvidenceFingerprint: fingerprint,
      cropName: cropName,
      conditionName: condName,
      scientificName: sciName,
      problemCategory: cat,
      diagnosisStatus: status,
      confidenceLevel: confidence,
      whyIdentified: why,
      verifiedTreatment: verifiedTreatment,
      verifiedProducts: productValidationResult?.products ?? const [],
      verifiedOtherUses: productValidationResult?.otherUses ?? const {},
      managementGuidance: reasoning?.managementGuidance,
      precautions: reasoning?.precautions,
      weatherAdvisory: weatherAdvisory,
      safetyDisclaimer: safetyDisclaimer,
      observedCrop: observation?.observedCrop ?? cropName,
      visualObservation: observation,
    );

    // 5. Enforce safety invariants through validator
    return FinalDiagnosisValidator.validate(rawDiagnosis);
  }
}
