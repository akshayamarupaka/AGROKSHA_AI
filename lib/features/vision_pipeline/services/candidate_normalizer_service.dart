// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Candidate Normalizer Service
// Deterministically maps raw visual candidate names to CanonicalConditionRegistry.
// ─────────────────────────────────────────────────────────────────────────────

import '../../dataset_engineering/canonical_condition_registry.dart';
import '../models/evidence_types.dart';

class NormalizedCandidate {
  final String rawName;
  final String? canonicalConditionId;
  final String cropId;
  final String commonName;
  final String scientificName;
  final ProblemCategory category;
  final VerificationStatus verificationStatus;
  final bool isMapped;

  const NormalizedCandidate({
    required this.rawName,
    required this.canonicalConditionId,
    required this.cropId,
    required this.commonName,
    required this.scientificName,
    required this.category,
    required this.verificationStatus,
    required this.isMapped,
  });
}

class CandidateNormalizerService {
  CandidateNormalizerService._();

  static const Set<String> _genericTokens = {
    'rice', 'cotton', 'chilli', 'groundnut', 'maize', 'tomato', 'potato', 'soybean',
    'plant', 'crop', 'leaf', 'disease', 'pest', 'damage', 'unknown', 'none'
  };

  /// Maps a list of raw visual observation names to verified canonical conditions.
  static List<NormalizedCandidate> normalizeCandidates({
    required List<String> rawCandidateNames,
    required String cropId,
  }) {
    final cleanCrop = cropId.toLowerCase().trim();
    final results = <NormalizedCandidate>[];
    final seen = <String>{};

    for (final raw in rawCandidateNames) {
      final cleanRaw = raw.toLowerCase().trim();
      if (cleanRaw.isEmpty || _genericTokens.contains(cleanRaw) || cleanRaw.length < 3) {
        continue;
      }

      final match = _matchCondition(cleanCrop, cleanRaw);
      if (match != null) {
        if (seen.add(match.id)) {
          results.add(NormalizedCandidate(
            rawName: raw,
            canonicalConditionId: match.id,
            cropId: match.cropId,
            commonName: match.commonName,
            scientificName: match.scientificName,
            category: _mapCategory(match.category),
            verificationStatus: VerificationStatus.verified,
            isMapped: true,
          ));
        }
      } else {
        final pendingKey = '${cleanCrop}_unmapped_$cleanRaw';
        if (seen.add(pendingKey)) {
          results.add(NormalizedCandidate(
            rawName: raw,
            canonicalConditionId: null,
            cropId: cleanCrop,
            commonName: raw,
            scientificName: '',
            category: ProblemCategory.unknown,
            verificationStatus: VerificationStatus.pendingVerification,
            isMapped: false,
          ));
        }
      }
    }

    return results;
  }

  static CanonicalCondition? _matchCondition(String cropId, String raw) {
    final conditions = CanonicalConditionRegistry.getConditionsForCrop(cropId);
    if (conditions.isEmpty) return null;

    // 1. Exact ID or Common Name match
    for (final c in conditions) {
      if (c.id.toLowerCase() == raw || c.commonName.toLowerCase() == raw) {
        return c;
      }
    }

    // 2. Specific multi-word substring match (must match key distinguishing symptom word)
    for (final c in conditions) {
      final nameClean = c.commonName.toLowerCase();
      final idClean = c.id.toLowerCase().replaceAll('${cropId}_', '').replaceAll('_', ' ');

      // E.g. 'bacterial blight' in 'bacterial leaf blight'
      if (idClean.length > 4 && raw.contains(idClean)) {
        return c;
      }
      if (nameClean.length > 4 && raw.contains(nameClean)) {
        return c;
      }
      if (raw.length > 4 && (nameClean.contains(raw) || idClean.contains(raw))) {
        return c;
      }
    }

    return null;
  }

  static ProblemCategory _mapCategory(ConditionCategory cat) {
    switch (cat) {
      case ConditionCategory.disease:
        return ProblemCategory.disease;
      case ConditionCategory.pest:
        return ProblemCategory.pest;
      case ConditionCategory.healthy:
        return ProblemCategory.healthy;
    }
  }
}
