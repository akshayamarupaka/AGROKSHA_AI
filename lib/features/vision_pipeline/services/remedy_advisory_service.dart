// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Remedy Advisory Service (Phase 16D Hardened)
// Generates agronomic treatment protocols strictly sourced from VerifiedKnowledgeService.
// STRICT INVARIANT: Never outputs chemical treatments for unverified, unknown,
// healthy, unsupported, or low-evidence states.
// ─────────────────────────────────────────────────────────────────────────────

import '../models/evidence_types.dart';
import '../models/pipeline_assessment.dart';
import 'verified_knowledge_service.dart';

class RemedyAdvisoryService {
  RemedyAdvisoryService._();

  /// Retrieve treatment protocol for the diagnosed candidate with hard gating
  static RemedyPlan getAdvisoryForCandidate(CandidateAssessment candidate) {
    final state = candidate.evidenceState;
    final isActionable = state == EvidenceState.strongSupport || state == EvidenceState.moderateSupport;

    if (!isActionable || candidate.verificationStatus != VerificationStatus.verified) {
      return RemedyPlan(
        conditionId: candidate.conditionId,
        verificationStatus: VerificationStatus.pendingVerification,
        treatments: const [],
        generalCulturalPractices: const [
          'Inspect the field closely and isolate affected plant parts if possible.',
          'Take a fresh, representative plant sample to your nearest Krishi Vigyan Kendra (KVK) or local Agriculture Officer.',
          'Avoid applying unverified chemical sprays which may cause crop toxicity or unnecessary expense.',
        ],
        sourceAuthority: 'KVK Agronomy Escalation Protocol',
      );
    }

    return VerifiedKnowledgeService.getRemedyPlan(candidate.conditionId);
  }
}
