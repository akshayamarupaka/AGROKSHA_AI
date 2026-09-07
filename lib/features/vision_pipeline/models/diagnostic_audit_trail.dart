// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Diagnostic Audit Trail Model
// Comprehensive deterministic execution trace of all 11 perception & safety gates.
// Strictly for engineering, auditing, and expert review.
// ─────────────────────────────────────────────────────────────────────────────

import 'evidence_types.dart';
import 'visual_observation.dart';

class DiagnosticAuditTrail {
  final String pipelineId;
  final DateTime timestamp;
  final String userSelectedCrop;
  final bool imageQualityUsable;
  final List<String> imageQualityIssues;
  final PlantPresence plantPresence;
  final String detectedSubject;
  final CropVerification cropVerification;
  final String? observedCrop;
  final SymptomStatus symptomStatus;
  final VisualObservation visualObservation;
  final List<String> rawVisualCandidates;
  final List<String> normalizedCandidateIds;
  final int datasetReferenceCount;
  final String datasetReferenceNotes;
  final List<String> presentedQuestionIds;
  final Map<String, String> receivedFarmerAnswers;
  final bool farmerProvidedUnsureOnly;
  final bool isWeatherAvailable;
  final Map<String, dynamic> environmentalContext;
  final double internalHeuristicScore;
  final EvidenceState resolvedEvidenceState;
  final String? primaryConditionId;
  final VerificationStatus conditionVerificationStatus;
  final VerificationStatus treatmentVerificationStatus;
  final int chemicalTreatmentsCount;
  final int biologicalTreatmentsCount;
  final int culturalPracticesCount;
  final int presentedProductsCount;
  final List<String> presentedProductBrandNames;
  final List<String> suppressedProductReasons;
  final String safetyDisclaimer;

  const DiagnosticAuditTrail({
    required this.pipelineId,
    required this.timestamp,
    required this.userSelectedCrop,
    required this.imageQualityUsable,
    this.imageQualityIssues = const [],
    required this.plantPresence,
    required this.detectedSubject,
    required this.cropVerification,
    this.observedCrop,
    required this.symptomStatus,
    required this.visualObservation,
    this.rawVisualCandidates = const [],
    this.normalizedCandidateIds = const [],
    this.datasetReferenceCount = 0,
    this.datasetReferenceNotes = '',
    this.presentedQuestionIds = const [],
    this.receivedFarmerAnswers = const {},
    this.farmerProvidedUnsureOnly = false,
    this.isWeatherAvailable = false,
    this.environmentalContext = const {},
    this.internalHeuristicScore = 0.0,
    required this.resolvedEvidenceState,
    this.primaryConditionId,
    this.conditionVerificationStatus = VerificationStatus.pendingVerification,
    this.treatmentVerificationStatus = VerificationStatus.pendingVerification,
    this.chemicalTreatmentsCount = 0,
    this.biologicalTreatmentsCount = 0,
    this.culturalPracticesCount = 0,
    this.presentedProductsCount = 0,
    this.presentedProductBrandNames = const [],
    this.suppressedProductReasons = const [],
    required this.safetyDisclaimer,
  });

  Map<String, dynamic> toJson() => {
    'pipelineId': pipelineId,
    'timestamp': timestamp.toIso8601String(),
    'userSelectedCrop': userSelectedCrop,
    'imageQualityUsable': imageQualityUsable,
    'imageQualityIssues': imageQualityIssues,
    'plantPresence': plantPresence.name,
    'detectedSubject': detectedSubject,
    'cropVerification': cropVerification.name,
    'observedCrop': observedCrop,
    'symptomStatus': symptomStatus.name,
    'visualObservation': visualObservation.toJson(),
    'rawVisualCandidates': rawVisualCandidates,
    'normalizedCandidateIds': normalizedCandidateIds,
    'datasetReferenceCount': datasetReferenceCount,
    'datasetReferenceNotes': datasetReferenceNotes,
    'presentedQuestionIds': presentedQuestionIds,
    'receivedFarmerAnswers': receivedFarmerAnswers,
    'farmerProvidedUnsureOnly': farmerProvidedUnsureOnly,
    'isWeatherAvailable': isWeatherAvailable,
    'environmentalContext': environmentalContext,
    'internalHeuristicScore': internalHeuristicScore,
    'resolvedEvidenceState': resolvedEvidenceState.name,
    'primaryConditionId': primaryConditionId,
    'conditionVerificationStatus': conditionVerificationStatus.name,
    'treatmentVerificationStatus': treatmentVerificationStatus.name,
    'chemicalTreatmentsCount': chemicalTreatmentsCount,
    'biologicalTreatmentsCount': biologicalTreatmentsCount,
    'culturalPracticesCount': culturalPracticesCount,
    'presentedProductsCount': presentedProductsCount,
    'presentedProductBrandNames': presentedProductBrandNames,
    'suppressedProductReasons': suppressedProductReasons,
    'safetyDisclaimer': safetyDisclaimer,
  };
}
