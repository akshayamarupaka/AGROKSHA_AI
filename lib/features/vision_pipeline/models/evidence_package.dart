// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Step 6: Immutable Evidence Package Models
// Represents the complete, normalized, and immutable evidence snapshot assembled
// from Steps 2, 3, 4, and 5 for handoff to Step 7 (AI Reasoning).
// STRICT INVARIANTS:
// 1. STEP 6 DOES NOT DIAGNOSE, SELECT DISEASES, OR RECOMMEND TREATMENTS.
// 2. STEP 6 DOES NOT GENERATE ACTIVE INGREDIENTS, PRODUCTS, DOSAGES, OR PRICES.
// 3. Complete provenance preservation for every evidence stream.
// 4. Uncertainty, unsure, not-observed, and skipped states are never collapsed to false.
// 5. Conflicts are explicitly detected and preserved; never resolved by guessing.
// 6. Zero LLM calls (no Gemini, no Groq).
// 7. Strictly immutable snapshot: contains data only, zero live service references.
// ─────────────────────────────────────────────────────────────────────────────

import 'diagnostic_context.dart';
import 'disease_candidate.dart';
import 'evidence_types.dart';
import 'farmer_evidence.dart';
import 'visual_observation.dart';

/// Status of the assembled evidence package
enum EvidencePackageStatus {
  complete,
  partial,
  noCandidates,
  insufficientEvidence,
  invalid;

  String get displayName {
    switch (this) {
      case EvidencePackageStatus.complete:
        return 'Complete Evidence Package';
      case EvidencePackageStatus.partial:
        return 'Partial Evidence Package';
      case EvidencePackageStatus.noCandidates:
        return 'No Matching Disease Candidates';
      case EvidencePackageStatus.insufficientEvidence:
        return 'Insufficient Evidence';
      case EvidencePackageStatus.invalid:
        return 'Invalid Evidence Package';
    }
  }
}

/// Explicit contradiction between two evidence streams (e.g. Vision vs Farmer)
/// Preserved without resolution for downstream reasoning auditability.
class EvidenceConflict {
  final String subject;
  final String featureKey;
  final EvidenceProvenance provenanceA;
  final String descriptionA;
  final dynamic valueA;
  final EvidenceProvenance provenanceB;
  final String descriptionB;
  final dynamic valueB;
  final String explanation;

  const EvidenceConflict({
    required this.subject,
    required this.featureKey,
    required this.provenanceA,
    required this.descriptionA,
    this.valueA,
    required this.provenanceB,
    required this.descriptionB,
    this.valueB,
    required this.explanation,
  });

  Map<String, dynamic> toJson() => {
    'subject': subject,
    'featureKey': featureKey,
    'provenanceA': provenanceA.name,
    'descriptionA': descriptionA,
    'valueA': valueA,
    'provenanceB': provenanceB.name,
    'descriptionB': descriptionB,
    'valueB': valueB,
    'explanation': explanation,
  };

  @override
  String toString() => 'EvidenceConflict($subject: [${provenanceA.name}] $valueA vs [${provenanceB.name}] $valueB)';
}

/// Immutable crop identification context extracted from upstream evidence
class CropContext {
  final String cropId;
  final String cropName;
  final String botanicalName;
  final bool isCore8;
  final CropVerification cropVerification;

  const CropContext({
    required this.cropId,
    required this.cropName,
    this.botanicalName = '',
    this.isCore8 = true,
    this.cropVerification = CropVerification.supportedCrop,
  });

  Map<String, dynamic> toJson() => {
    'cropId': cropId,
    'cropName': cropName,
    'botanicalName': botanicalName,
    'isCore8': isCore8,
    'cropVerification': cropVerification.name,
  };
}

/// The Canonical Step 6 Immutable Evidence Package
/// Contains the complete, frozen evidence snapshot assembled from Steps 2 to 5.
class EvidencePackage {
  final String packageId;
  final String pipelineId;
  final String fingerprint;
  final EvidencePackageStatus status;
  final CropContext cropContext;
  final VisualObservation visualObservation;
  final DiseaseCandidateSet candidateSet;
  final FarmerEvidenceSet? farmerEvidence;
  final WeatherContext? weatherContext;
  final AgriculturalKnowledgeContext? knowledgeContext;
  final List<EvidenceConflict> conflicts;
  final DateTime createdAt;

  const EvidencePackage({
    required this.packageId,
    required this.pipelineId,
    this.fingerprint = '',
    required this.status,
    required this.cropContext,
    required this.visualObservation,
    required this.candidateSet,
    this.farmerEvidence,
    this.weatherContext,
    this.knowledgeContext,
    this.conflicts = const [],
    required this.createdAt,
  });

  List<DiseaseCandidate> get candidates => candidateSet.candidates;
  bool get hasCandidates => candidateSet.candidates.isNotEmpty;
  bool get hasConflicts => conflicts.isNotEmpty;
  bool get isWeatherAvailable => weatherContext?.isAvailable ?? false;
  bool get isKnowledgeAvailable => knowledgeContext?.isAvailable ?? false;
  bool get isFarmerEvidenceAvailable => farmerEvidence?.hasAnswers ?? false;

  // ─────────────────────────────────────────────────────────────────────────
  // STRICT SAFETY INVARIANTS:
  // Step 6 NEVER contains final diagnosis, treatments, active ingredients, products, dosages, prices.
  // ─────────────────────────────────────────────────────────────────────────
  bool get hasTreatmentData => false;
  bool get hasProductData => false;
  bool get hasFinalDiagnosis => false;
  int get finalDiagnosesCount => 0;
  int get treatmentsCount => 0;
  int get productsCount => 0;

  Map<String, dynamic> toJson() => {
    'packageId': packageId,
    'pipelineId': pipelineId,
    'fingerprint': fingerprint,
    'status': status.name,
    'cropContext': cropContext.toJson(),
    'visualObservation': visualObservation.toJson(),
    'candidateSet': candidateSet.toJson(),
    'farmerEvidence': farmerEvidence?.toJson(),
    'weatherContext': weatherContext?.toJson(),
    'knowledgeContext': knowledgeContext?.toJson(),
    'conflicts': conflicts.map((c) => c.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'hasConflicts': hasConflicts,
    'isWeatherAvailable': isWeatherAvailable,
    'isKnowledgeAvailable': isKnowledgeAvailable,
    'isFarmerEvidenceAvailable': isFarmerEvidenceAvailable,
    'hasTreatmentData': hasTreatmentData,
    'hasProductData': hasProductData,
    'hasFinalDiagnosis': hasFinalDiagnosis,
  };
}
