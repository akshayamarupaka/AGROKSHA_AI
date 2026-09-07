// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Step 3: Disease Candidate & Candidate Set Models
// Domain models representing retrieved agricultural candidates from verified datasets.
// STRICT INVARIANTS:
// 1. STEP 3 IS RETRIEVAL, NOT FINAL DIAGNOSIS.
// 2. Never contains treatments, active ingredients, commercial products, dosages, or prices.
// 3. Transparent evidence-based retrieval ranking only (no fabricated confidence).
// 4. Preserves unresolved/missing evidence for Step 4 Farmer Question targeting.
// ─────────────────────────────────────────────────────────────────────────────

import 'evidence_types.dart';
import '../services/candidate_normalizer_service.dart';

/// Status of the Step 3 knowledge retrieval stage
enum DiseaseRetrievalStatus {
  /// Successfully retrieved candidate conditions matching crop and observable evidence
  success,

  /// No usable crop context could be established from vision or input
  insufficientCropContext,

  /// Crop is known, but no matching conditions exist for the symptoms
  noMatchingConditions,

  /// Knowledge base or database source is offline or unavailable
  knowledgeSourceUnavailable,

  /// Database or network query error during retrieval
  retrievalError,
}

/// An individual agricultural condition retrieved from the authoritative database
class DiseaseCandidate {
  /// Canonical condition identifier (e.g. 'rice_bacterial_leaf_blight')
  final String conditionId;

  /// Common agronomic condition name (e.g. 'Bacterial Leaf Blight')
  final String conditionName;

  /// Scientific or pathogen name (e.g. 'Xanthomonas oryzae pv. oryzae')
  final String scientificName;

  /// Associated crop identifier (e.g. 'rice')
  final String cropId;

  /// Associated crop display name (e.g. 'Rice')
  final String cropName;

  /// Broad problem category
  final ProblemCategory category;

  /// Observable evidence points corroborating this condition
  final List<String> matchedEvidence;

  /// Unresolved or unobserved symptoms from the condition's verified profile (for Step 4 targeting)
  final List<String> missingEvidence;

  /// Transparent explanation of why this candidate was retrieved
  final String retrievalBasis;

  /// Deterministic retrieval rank (1 = strongest evidence match)
  final int retrievalRank;

  /// Authoritative scientific or database source reference
  final String sourceInformation;

  /// Verification status of the record in the agronomic repository
  final VerificationStatus verificationStatus;

  const DiseaseCandidate({
    required this.conditionId,
    required this.conditionName,
    this.scientificName = '',
    required this.cropId,
    required this.cropName,
    this.category = ProblemCategory.disease,
    this.matchedEvidence = const [],
    this.missingEvidence = const [],
    required this.retrievalBasis,
    required this.retrievalRank,
    required this.sourceInformation,
    this.verificationStatus = VerificationStatus.verified,
  });

  /// Bridge to NormalizedCandidate to preserve downstream pipeline compatibility
  NormalizedCandidate toNormalizedCandidate() {
    return NormalizedCandidate(
      rawName: conditionName,
      canonicalConditionId: conditionId,
      cropId: cropId,
      commonName: conditionName,
      scientificName: scientificName,
      category: category,
      verificationStatus: verificationStatus,
      isMapped: true,
    );
  }

  Map<String, dynamic> toJson() => {
    'conditionId': conditionId,
    'conditionName': conditionName,
    'scientificName': scientificName,
    'cropId': cropId,
    'cropName': cropName,
    'category': category.name,
    'matchedEvidence': matchedEvidence,
    'missingEvidence': missingEvidence,
    'retrievalBasis': retrievalBasis,
    'retrievalRank': retrievalRank,
    'sourceInformation': sourceInformation,
    'verificationStatus': verificationStatus.name,
  };

  @override
  String toString() => 'DiseaseCandidate(rank: $retrievalRank, id: $conditionId, name: $conditionName, crop: $cropId, matches: ${matchedEvidence.length})';
}

/// The structured candidate set returned by Step 3
class DiseaseCandidateSet {
  /// Resulting status of the retrieval operation
  final DiseaseRetrievalStatus status;

  /// Established crop ID (if known)
  final String? cropId;

  /// Established crop display name (if known)
  final String? cropName;

  /// Ordered list of candidate conditions (empty if failure or no match)
  final List<DiseaseCandidate> candidates;

  /// Descriptive diagnostic message or reason for failure
  final String? message;

  const DiseaseCandidateSet({
    required this.status,
    this.cropId,
    this.cropName,
    this.candidates = const [],
    this.message,
  });

  /// Factory for insufficient crop context
  factory DiseaseCandidateSet.insufficientCropContext({String? message}) {
    return DiseaseCandidateSet(
      status: DiseaseRetrievalStatus.insufficientCropContext,
      message: message ?? 'Insufficient crop context to establish crop-specific conditions.',
    );
  }

  /// Factory for no matching conditions
  factory DiseaseCandidateSet.noMatchingConditions({
    required String cropId,
    String? cropName,
    String? message,
  }) {
    return DiseaseCandidateSet(
      status: DiseaseRetrievalStatus.noMatchingConditions,
      cropId: cropId,
      cropName: cropName,
      message: message ?? 'No matching conditions found in verified knowledge base for crop: $cropId.',
    );
  }

  /// Factory for knowledge source unavailability
  factory DiseaseCandidateSet.knowledgeSourceUnavailable({
    String? cropId,
    String? message,
  }) {
    return DiseaseCandidateSet(
      status: DiseaseRetrievalStatus.knowledgeSourceUnavailable,
      cropId: cropId,
      message: message ?? 'Agricultural knowledge base is temporarily unreachable or offline.',
    );
  }

  /// Factory for general retrieval error
  factory DiseaseCandidateSet.retrievalError({
    String? cropId,
    required String error,
  }) {
    return DiseaseCandidateSet(
      status: DiseaseRetrievalStatus.retrievalError,
      cropId: cropId,
      message: 'Database query error during knowledge retrieval: $error',
    );
  }

  bool get isSuccess => status == DiseaseRetrievalStatus.success;
  bool get isEmpty => candidates.isEmpty;
  bool get isNotEmpty => candidates.isNotEmpty;

  Map<String, dynamic> toJson() => {
    'status': status.name,
    'cropId': cropId,
    'cropName': cropName,
    'candidates': candidates.map((c) => c.toJson()).toList(),
    'message': message,
  };

  @override
  String toString() => 'DiseaseCandidateSet(status: ${status.name}, crop: $cropId, count: ${candidates.length})';
}
