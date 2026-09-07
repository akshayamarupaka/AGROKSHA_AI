// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Pipeline Assessment Models (Test 9 Hardened)
// Discrete, scientifically honest verification states and domain models.
// STRICT INVARIANTS:
// 1. TreatmentEligibility strictly gates actionable pesticide recommendations:
//    - NONE: for unknown, insufficient, plantNotDetected, unsupported, apiError
//    - REFERENCE_ONLY: for moderateSupport (actionable dosage/PHI/ETL suppressed)
//    - VERIFIED_TREATMENT: for strongSupport + verified condition
// 2. CandidateDiagnosisStatus distinguishes candidates, possible matches, and supported diagnoses.
// 3. Separate verification states: diagnosisEvidenceState, referenceEvidenceState,
//    agronomicVerificationState, regulatoryVerificationState, productVerificationState.
// 4. EtlRecord with source-bound verification status.
// ─────────────────────────────────────────────────────────────────────────────

import 'diagnostic_audit_trail.dart';
import 'evidence_types.dart';
import 'final_diagnosis.dart';
import 'visual_observation.dart';

export 'diagnostic_audit_trail.dart';
export 'final_diagnosis.dart';

class ImageQualityAssessment {
  final bool isUsable;
  final List<String> qualityIssues;
  final PlantOrgan plantOrgan;
  final double heuristicScore;

  const ImageQualityAssessment({
    required this.isUsable,
    this.qualityIssues = const [],
    this.plantOrgan = PlantOrgan.unknown,
    this.heuristicScore = 1.0,
  });

  Map<String, dynamic> toJson() => {
    'isUsable': isUsable,
    'qualityIssues': qualityIssues,
    'plantOrgan': plantOrgan.name,
    'heuristicScore': heuristicScore,
  };
}

enum EnvironmentalState {
  verifiedCompatible,
  verifiedNotCompatible,
  contextOnly,
  unknown,
}

class EnvironmentalCompatibility {
  final String conditionId;
  final String cropId;
  final bool isCompatible;
  final EnvironmentalState environmentalState;
  final String temperatureContext;
  final String humidityContext;
  final String rainfallContext;
  final List<String> contextualNotes;
  final List<String> cautionNotes;

  const EnvironmentalCompatibility({
    this.conditionId = '',
    this.cropId = '',
    required this.isCompatible,
    this.environmentalState = EnvironmentalState.unknown,
    this.temperatureContext = '',
    this.humidityContext = '',
    this.rainfallContext = '',
    this.contextualNotes = const [],
    this.cautionNotes = const [],
  });

  Map<String, dynamic> toJson() => {
    'conditionId': conditionId,
    'cropId': cropId,
    'isCompatible': isCompatible,
    'environmentalState': environmentalState.name,
    'temperatureContext': temperatureContext,
    'humidityContext': humidityContext,
    'rainfallContext': rainfallContext,
    'contextualNotes': contextualNotes,
    'cautionNotes': cautionNotes,
  };
}

class QuestionOption {
  final String id;
  final String icon;
  final String textEn;
  final String textTe;
  final String textHi;
  final Map<String, double> candidateWeights;
  final bool isNeutralUnsure;

  const QuestionOption({
    required this.id,
    this.icon = '🌱',
    required this.textEn,
    required this.textTe,
    required this.textHi,
    this.candidateWeights = const {},
    this.isNeutralUnsure = false,
  });

  String getLocalized(String langCode) {
    if (langCode == 'te') return textTe;
    if (langCode == 'hi') return textHi;
    return textEn;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'icon': icon,
    'textEn': textEn,
    'textTe': textTe,
    'textHi': textHi,
    'candidateWeights': candidateWeights,
    'isNeutralUnsure': isNeutralUnsure,
  };
}

class FarmerQuestion {
  final String id;
  final String candidateA;
  final String candidateB;
  final String discriminatingFeature;
  final String questionEn;
  final String questionTe;
  final String questionHi;
  final List<QuestionOption> options;
  final List<String> candidateConditionIds;
  final String evidenceBeingTested;
  final String? selectedOptionId;

  const FarmerQuestion({
    required this.id,
    this.candidateA = '',
    this.candidateB = '',
    this.discriminatingFeature = '',
    required this.questionEn,
    required this.questionTe,
    required this.questionHi,
    required this.options,
    this.candidateConditionIds = const [],
    this.evidenceBeingTested = '',
    this.selectedOptionId,
  });

  FarmerQuestion copyWith({String? selectedOptionId}) {
    return FarmerQuestion(
      id: id,
      candidateA: candidateA,
      candidateB: candidateB,
      discriminatingFeature: discriminatingFeature,
      questionEn: questionEn,
      questionTe: questionTe,
      questionHi: questionHi,
      options: options,
      candidateConditionIds: candidateConditionIds,
      evidenceBeingTested: evidenceBeingTested,
      selectedOptionId: selectedOptionId ?? this.selectedOptionId,
    );
  }

  String getLocalized(String langCode) {
    if (langCode == 'te') return questionTe;
    if (langCode == 'hi') return questionHi;
    return questionEn;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'candidateA': candidateA,
    'candidateB': candidateB,
    'discriminatingFeature': discriminatingFeature,
    'questionEn': questionEn,
    'questionTe': questionTe,
    'questionHi': questionHi,
    'options': options.map((e) => e.toJson()).toList(),
    'candidateConditionIds': candidateConditionIds,
    'evidenceBeingTested': evidenceBeingTested,
    'selectedOptionId': selectedOptionId,
  };
}

enum ReferenceEvidenceState {
  available,
  unavailable,
}

enum CandidateDiagnosisStatus {
  candidate,
  possibleMatch,
  supportedDiagnosis,
}

class CandidateAssessment {
  final String conditionId;
  final String cropId;
  final String commonName;
  final String scientificName;
  final ProblemCategory category;
  final EvidenceState evidenceState;
  final VerificationStatus verificationStatus;
  final ReferenceEvidenceState referenceEvidenceState;
  final CandidateDiagnosisStatus candidateDiagnosisStatus;
  final double internalHeuristicScore;
  final String visualEvidenceSummary;
  final String environmentalNotes;
  final int datasetReferenceCount;

  const CandidateAssessment({
    required this.conditionId,
    required this.cropId,
    required this.commonName,
    required this.scientificName,
    required this.category,
    required this.evidenceState,
    required this.verificationStatus,
    this.referenceEvidenceState = ReferenceEvidenceState.available,
    this.candidateDiagnosisStatus = CandidateDiagnosisStatus.supportedDiagnosis,
    this.internalHeuristicScore = 0.0,
    this.visualEvidenceSummary = '',
    this.environmentalNotes = '',
    this.datasetReferenceCount = 0,
  });

  String get localizedTitle {
    if (verificationStatus == VerificationStatus.pendingVerification) {
      return 'Possible Match: $commonName';
    }
    if (candidateDiagnosisStatus == CandidateDiagnosisStatus.possibleMatch) {
      return 'Possible $commonName — Insufficient discriminative evidence';
    }
    return commonName;
  }

  Map<String, dynamic> toJson() => {
    'conditionId': conditionId,
    'cropId': cropId,
    'commonName': commonName,
    'scientificName': scientificName,
    'category': category.name,
    'evidenceState': evidenceState.name,
    'verificationStatus': verificationStatus.name,
    'referenceEvidenceState': referenceEvidenceState.name,
    'candidateDiagnosisStatus': candidateDiagnosisStatus.name,
    'internalHeuristicScore': internalHeuristicScore,
    'visualEvidenceSummary': visualEvidenceSummary,
    'environmentalNotes': environmentalNotes,
    'datasetReferenceCount': datasetReferenceCount,
  };
}

enum InterventionType {
  chemical,
  biological,
  cultural,
}

enum RegulatoryApprovalStatus {
  approved,
  pending,
  notApplicable,
  unknown,
}

enum TreatmentEligibility {
  none,
  referenceOnly,
  verifiedTreatment,
}

enum TreatmentPresentationState {
  noTreatment,
  referenceInformation,
  verifiedTreatment,
  verifiedProductRecommendation,
}

class AgronomicSource {
  final String sourceId;
  final String sourceTitle;
  final String sourceOrganization;
  final String sourceType;
  final String sourceDocument;
  final String sourceSection;
  final VerificationStatus verificationStatus;

  const AgronomicSource({
    required this.sourceId,
    required this.sourceTitle,
    required this.sourceOrganization,
    required this.sourceType,
    this.sourceDocument = '',
    this.sourceSection = '',
    this.verificationStatus = VerificationStatus.verified,
  });

  Map<String, dynamic> toJson() => {
    'sourceId': sourceId,
    'sourceTitle': sourceTitle,
    'sourceOrganization': sourceOrganization,
    'sourceType': sourceType,
    'sourceDocument': sourceDocument,
    'sourceSection': sourceSection,
    'verificationStatus': verificationStatus.name,
  };
}

class RegulatorySource {
  final String registrationNumber;
  final String authority;
  final RegulatoryApprovalStatus approvalStatus;
  final String labelApprovedCrops;
  final String sourceGazette;

  const RegulatorySource({
    this.registrationNumber = '',
    this.authority = 'CIB&RC',
    this.approvalStatus = RegulatoryApprovalStatus.pending,
    this.labelApprovedCrops = '',
    this.sourceGazette = '',
  });

  bool get isApproved => approvalStatus == RegulatoryApprovalStatus.approved && registrationNumber.isNotEmpty;

  Map<String, dynamic> toJson() => {
    'registrationNumber': registrationNumber,
    'authority': authority,
    'approvalStatus': approvalStatus.name,
    'labelApprovedCrops': labelApprovedCrops,
    'sourceGazette': sourceGazette,
  };
}

class EtlRecord {
  final String etlValue;
  final String etlUnit;
  final String etlCondition;
  final String sourceDocument;
  final String sourceSection;
  final VerificationStatus verificationStatus;

  const EtlRecord({
    this.etlValue = '',
    this.etlUnit = '',
    this.etlCondition = '',
    this.sourceDocument = '',
    this.sourceSection = '',
    this.verificationStatus = VerificationStatus.pendingVerification,
  });

  bool get isVerified => verificationStatus == VerificationStatus.verified && etlValue.isNotEmpty;

  String get formattedEtl => isVerified
      ? 'Economic Threshold Level (ETL): $etlValue $etlUnit ($etlCondition)'
      : 'ETL: No verified threshold available.';

  Map<String, dynamic> toJson() => {
    'etlValue': etlValue,
    'etlUnit': etlUnit,
    'etlCondition': etlCondition,
    'sourceDocument': sourceDocument,
    'sourceSection': sourceSection,
    'verificationStatus': verificationStatus.name,
  };
}

class TreatmentRecord {
  final String treatmentId;
  final String knowledgeRecordId;
  final String conditionId;
  final String cropId;
  final InterventionType interventionType;
  final String name;
  final String activeIngredient;
  final String formulation;
  final String sourceStatedDose;
  final bool isCalculatedConversion;
  final String calculatedDose;
  final String recommendedDosage;
  final String doseValue;
  final String doseUnit;
  final String areaBasis;
  final String waterVolumeBasis;
  final String applicationMethod;
  final String applicationTiming;
  final int? phiDays;
  final EtlRecord etlRecord;
  final String precautions;
  final AgronomicSource agronomicSource;
  final RegulatorySource regulatorySource;
  final VerificationStatus agronomicVerificationState;
  final RegulatoryApprovalStatus regulatoryVerificationState;
  final VerificationStatus productLabelVerificationState;
  final VerificationStatus verificationStatus;
  final String sourceDate;

  const TreatmentRecord({
    required this.treatmentId,
    this.knowledgeRecordId = '',
    required this.conditionId,
    required this.cropId,
    required this.interventionType,
    required this.name,
    this.activeIngredient = '',
    this.formulation = '',
    this.sourceStatedDose = '',
    this.isCalculatedConversion = false,
    this.calculatedDose = '',
    required this.recommendedDosage,
    this.doseValue = '',
    this.doseUnit = '',
    this.areaBasis = '',
    this.waterVolumeBasis = '',
    this.applicationMethod = '',
    this.applicationTiming = '',
    this.phiDays,
    this.etlRecord = const EtlRecord(),
    this.precautions = '',
    this.agronomicSource = const AgronomicSource(
      sourceId: 'icar_pop_general',
      sourceTitle: 'ICAR Package of Practices',
      sourceOrganization: 'ICAR',
      sourceType: 'Package of Practices',
    ),
    this.regulatorySource = const RegulatorySource(),
    this.agronomicVerificationState = VerificationStatus.verified,
    this.regulatoryVerificationState = RegulatoryApprovalStatus.pending,
    this.productLabelVerificationState = VerificationStatus.pendingVerification,
    this.verificationStatus = VerificationStatus.verified,
    this.sourceDate = '',
  });

  bool get isRegulatoryApproved => regulatorySource.isApproved;

  String get formattedPhi => phiDays != null
      ? 'Pre-Harvest Interval (PHI): $phiDays days'
      : 'PHI: Refer to the current registered product label.';

  String get formattedRegulatoryRef => regulatorySource.registrationNumber.isNotEmpty
      ? '${regulatorySource.authority} Reg #${regulatorySource.registrationNumber}'
      : 'Regulatory registration reference unavailable.';

  String get formattedEtl => etlRecord.formattedEtl;

  String get sourceAuthority => agronomicSource.sourceTitle.isNotEmpty
      ? '${agronomicSource.sourceTitle} (${agronomicSource.sourceOrganization})'
      : (regulatorySource.registrationNumber.isNotEmpty
          ? '${regulatorySource.authority} Reg: ${regulatorySource.registrationNumber}'
          : 'Source verification pending');

  Map<String, dynamic> toJson() => {
    'treatmentId': treatmentId,
    'knowledgeRecordId': knowledgeRecordId,
    'conditionId': conditionId,
    'cropId': cropId,
    'interventionType': interventionType.name,
    'name': name,
    'activeIngredient': activeIngredient,
    'formulation': formulation,
    'sourceStatedDose': sourceStatedDose,
    'isCalculatedConversion': isCalculatedConversion,
    'calculatedDose': calculatedDose,
    'recommendedDosage': recommendedDosage,
    'doseValue': doseValue,
    'doseUnit': doseUnit,
    'areaBasis': areaBasis,
    'waterVolumeBasis': waterVolumeBasis,
    'applicationMethod': applicationMethod,
    'applicationTiming': applicationTiming,
    'phiDays': phiDays,
    'etlRecord': etlRecord.toJson(),
    'precautions': precautions,
    'agronomicSource': agronomicSource.toJson(),
    'regulatorySource': regulatorySource.toJson(),
    'agronomicVerificationState': agronomicVerificationState.name,
    'regulatoryVerificationState': regulatoryVerificationState.name,
    'productLabelVerificationState': productLabelVerificationState.name,
    'verificationStatus': verificationStatus.name,
    'sourceDate': sourceDate,
  };
}

class RemedyPlan {
  final String conditionId;
  final VerificationStatus verificationStatus;
  final List<TreatmentRecord> treatments;
  final List<String> generalCulturalPractices;
  final String sourceAuthority;

  const RemedyPlan({
    required this.conditionId,
    required this.verificationStatus,
    this.treatments = const [],
    this.generalCulturalPractices = const [],
    this.sourceAuthority = 'ICAR / State Agronomy Guidelines',
  });

  List<TreatmentRecord> get chemicalTreatments =>
      treatments.where((t) => t.interventionType == InterventionType.chemical && t.verificationStatus == VerificationStatus.verified).toList();

  List<TreatmentRecord> get biologicalTreatments =>
      treatments.where((t) => t.interventionType == InterventionType.biological && t.verificationStatus == VerificationStatus.verified).toList();

  List<TreatmentRecord> get culturalTreatments =>
      treatments.where((t) => t.interventionType == InterventionType.cultural && t.verificationStatus == VerificationStatus.verified).toList();

  Map<String, dynamic> toJson() => {
    'conditionId': conditionId,
    'verificationStatus': verificationStatus.name,
    'treatments': treatments.map((e) => e.toJson()).toList(),
    'generalCulturalPractices': generalCulturalPractices,
    'sourceAuthority': sourceAuthority,
  };
}

class PresentationProduct {
  final String productId;
  final String conditionId;
  final String treatmentId;
  final String brandName;
  final String activeIngredient;
  final String formulation;
  final String manufacturer;
  final String imageAssetPath;
  final String category;
  final VerificationStatus verificationStatus;

  const PresentationProduct({
    this.productId = '',
    this.conditionId = '',
    this.treatmentId = '',
    required this.brandName,
    required this.activeIngredient,
    this.formulation = '',
    required this.manufacturer,
    required this.imageAssetPath,
    required this.category,
    this.verificationStatus = VerificationStatus.verified,
  });

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'conditionId': conditionId,
    'treatmentId': treatmentId,
    'brandName': brandName,
    'activeIngredient': activeIngredient,
    'formulation': formulation,
    'manufacturer': manufacturer,
    'imageAssetPath': imageAssetPath,
    'category': category,
    'verificationStatus': verificationStatus.name,
  };
}

class PipelineExecutionResult {
  final String pipelineId;
  final String imageEvidenceFingerprint;
  final EvidenceState evidenceState;
  final TreatmentEligibility treatmentEligibility;
  final TreatmentPresentationState treatmentPresentationState;
  final CandidateAssessment? primaryCandidate;
  final List<CandidateAssessment> differentialCandidates;
  final ImageQualityAssessment qualityAssessment;
  final VisualObservation? visualObservation;
  final EnvironmentalCompatibility? environmentalCompatibility;
  final List<FarmerQuestion> pendingQuestions;
  final RemedyPlan? remedyPlan;
  final List<PresentationProduct> presentationProducts;
  final String safetyDisclaimer;
  final DiagnosticAuditTrail? auditTrail;
  final FinalDiagnosis? finalDiagnosis;

  const PipelineExecutionResult({
    required this.pipelineId,
    this.imageEvidenceFingerprint = '',
    required this.evidenceState,
    this.treatmentEligibility = TreatmentEligibility.none,
    this.treatmentPresentationState = TreatmentPresentationState.noTreatment,
    this.primaryCandidate,
    this.differentialCandidates = const [],
    required this.qualityAssessment,
    this.visualObservation,
    this.environmentalCompatibility,
    this.pendingQuestions = const [],
    this.remedyPlan,
    this.presentationProducts = const [],
    required this.safetyDisclaimer,
    this.auditTrail,
    this.finalDiagnosis,
  });

  Map<String, dynamic> toJson() => {
    'pipelineId': pipelineId,
    'imageEvidenceFingerprint': imageEvidenceFingerprint,
    'evidenceState': evidenceState.name,
    'treatmentEligibility': treatmentEligibility.name,
    'treatmentPresentationState': treatmentPresentationState.name,
    'primaryCandidate': primaryCandidate?.toJson(),
    'differentialCandidates': differentialCandidates.map((e) => e.toJson()).toList(),
    'qualityAssessment': qualityAssessment.toJson(),
    'visualObservation': visualObservation?.toJson(),
    'environmentalCompatibility': environmentalCompatibility?.toJson(),
    'pendingQuestions': pendingQuestions.map((e) => e.toJson()).toList(),
    'remedyPlan': remedyPlan?.toJson(),
    'presentationProducts': presentationProducts.map((e) => e.toJson()).toList(),
    'safetyDisclaimer': safetyDisclaimer,
    'auditTrail': auditTrail?.toJson(),
    'finalDiagnosis': finalDiagnosis?.toJson(),
  };
}
