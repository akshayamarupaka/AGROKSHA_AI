// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Evidence Assessment & Pipeline Enums
// Discrete, scientifically honest evidence states and domain categorizations.
// ─────────────────────────────────────────────────────────────────────────────

enum PlantPresence {
  plantPresent,
  plantNotDetected,
  uncertain;

  String get displayName {
    switch (this) {
      case PlantPresence.plantPresent:
        return 'Plant Present';
      case PlantPresence.plantNotDetected:
        return 'No Plant Detected';
      case PlantPresence.uncertain:
        return 'Uncertain Plant Presence';
    }
  }
}

enum CropVerification {
  supportedCrop,
  unsupportedCrop,
  uncertainCrop;

  String get displayName {
    switch (this) {
      case CropVerification.supportedCrop:
        return 'Core-8 Supported Crop';
      case CropVerification.unsupportedCrop:
        return 'Unsupported Crop';
      case CropVerification.uncertainCrop:
        return 'Uncertain Crop Identification';
    }
  }
}

enum SymptomStatus {
  healthyAppearance,
  visibleAbnormality,
  uncertain;

  String get displayName {
    switch (this) {
      case SymptomStatus.healthyAppearance:
        return 'Healthy Appearance';
      case SymptomStatus.visibleAbnormality:
        return 'Visible Abnormality / Symptoms';
      case SymptomStatus.uncertain:
        return 'Uncertain Symptoms';
    }
  }
}

enum EvidenceState {
  strongSupport,
  moderateSupport,
  weakSupport,
  conflict,
  insufficientEvidence,
  imageRetakeRequired,
  expertReviewRecommended,
  plantNotDetected,
  unsupportedCrop,
  healthyAppearance,
  apiError,
  unknown;

  String get displayName {
    switch (this) {
      case EvidenceState.strongSupport:
        return 'Supported Diagnosis';
      case EvidenceState.moderateSupport:
        return 'Moderate Supporting Evidence';
      case EvidenceState.weakSupport:
        return 'Weak / Tentative Evidence';
      case EvidenceState.conflict:
        return 'Conflicting Evidence Detected';
      case EvidenceState.insufficientEvidence:
        return 'Insufficient Evidence';
      case EvidenceState.imageRetakeRequired:
        return 'Image Retake Required';
      case EvidenceState.expertReviewRecommended:
        return 'Expert Review Recommended';
      case EvidenceState.plantNotDetected:
        return 'Plant / Crop Not Detected';
      case EvidenceState.unsupportedCrop:
        return 'Crop Not Supported';
      case EvidenceState.healthyAppearance:
        return 'Healthy Plant Detected';
      case EvidenceState.apiError:
        return 'Analysis Service Unavailable';
      case EvidenceState.unknown:
        return 'Unknown / Inconclusive';
    }
  }

  String get teDisplayName {
    switch (this) {
      case EvidenceState.strongSupport:
        return 'సహాయక నిర్ధారణ';
      case EvidenceState.moderateSupport:
        return 'మితమైన ఆధారాలు ఉన్నాయి';
      case EvidenceState.weakSupport:
        return 'పాక్షిక ఆధారాలు';
      case EvidenceState.conflict:
        return 'పరస్పర విరుద్ధ ఆధారాలు';
      case EvidenceState.insufficientEvidence:
        return 'సరిపడా ఆధారాలు లేవు';
      case EvidenceState.imageRetakeRequired:
        return 'మరో స్పష్టమైన ఫోటో తీయండి';
      case EvidenceState.expertReviewRecommended:
        return 'వ్యవసాయ అధికారి సలహా అవసరం';
      case EvidenceState.plantNotDetected:
        return 'మొక్క లేదా పంట కనిపించలేదు';
      case EvidenceState.unsupportedCrop:
        return 'ఈ పంటకు ప్రస్తుతం మద్దతు లేదు';
      case EvidenceState.healthyAppearance:
        return 'ఆరోగ్యకరమైన పంట';
      case EvidenceState.apiError:
        return 'సేవ అందుబాటులో లేదు';
      case EvidenceState.unknown:
        return 'తెలియని పరిస్థితి / అసంపూర్ణ ఆధారాలు';
    }
  }

  String get hiDisplayName {
    switch (this) {
      case EvidenceState.strongSupport:
        return 'समर्थित निदान';
      case EvidenceState.moderateSupport:
        return 'मध्यम सहायक साक्ष्य';
      case EvidenceState.weakSupport:
        return 'कमजोर साक्ष्य';
      case EvidenceState.conflict:
        return 'परस्पर विरोधी साक्ष्य';
      case EvidenceState.insufficientEvidence:
        return 'अपर्याप्त साक्ष्य';
      case EvidenceState.imageRetakeRequired:
        return 'कृपया स्पष्ट फोटो दोबारा लें';
      case EvidenceState.expertReviewRecommended:
        return 'कृषि विशेषज्ञ की सलाह लें';
      case EvidenceState.plantNotDetected:
        return 'पौधा या फसल नहीं मिली';
      case EvidenceState.unsupportedCrop:
        return 'यह फसल समर्थित नहीं है';
      case EvidenceState.healthyAppearance:
        return 'पौधा स्वस्थ दिख रहा है';
      case EvidenceState.apiError:
        return 'विश्लेषण सेवा अनुपलब्ध है';
      case EvidenceState.unknown:
        return 'अज्ञात / अनिर्णायक';
    }
  }

  bool get isActionable =>
      this == EvidenceState.strongSupport || this == EvidenceState.moderateSupport;
}

enum VerificationStatus {
  verified,
  pendingVerification;

  String get label => this == VerificationStatus.verified
      ? 'ICAR / CIB&RC Verified'
      : 'Pending Verification';
}

enum PlantOrgan {
  leaf,
  stem,
  fruit,
  panicleEar,
  rootCollar,
  wholePlant,
  unknown;

  static PlantOrgan fromString(String? val) {
    if (val == null) return PlantOrgan.unknown;
    final lower = val.toLowerCase().trim();
    if (lower.contains('leaf') || lower.contains('foliage')) return PlantOrgan.leaf;
    if (lower.contains('stem') || lower.contains('stalk') || lower.contains('sheath')) return PlantOrgan.stem;
    if (lower.contains('fruit') || lower.contains('pod') || lower.contains('boll')) return PlantOrgan.fruit;
    if (lower.contains('panicle') || lower.contains('ear') || lower.contains('grain') || lower.contains('head')) {
      return PlantOrgan.panicleEar;
    }
    if (lower.contains('root') || lower.contains('collar') || lower.contains('tuber')) return PlantOrgan.rootCollar;
    if (lower.contains('whole') || lower.contains('plant') || lower.contains('canopy')) return PlantOrgan.wholePlant;
    return PlantOrgan.unknown;
  }
}

enum ProblemCategory {
  disease,
  pest,
  deficiency,
  healthy,
  unknown;

  String get displayName {
    switch (this) {
      case ProblemCategory.disease:
        return 'Disease';
      case ProblemCategory.pest:
        return 'Insect Pest';
      case ProblemCategory.deficiency:
        return 'Nutrient Deficiency';
      case ProblemCategory.healthy:
        return 'Healthy';
      case ProblemCategory.unknown:
        return 'Field Issue';
    }
  }

  static ProblemCategory fromString(String? val) {
    if (val == null) return ProblemCategory.unknown;
    final lower = val.toLowerCase().trim();
    if (lower.contains('disease') || lower.contains('fung') || lower.contains('bacteri') || lower.contains('virus')) {
      return ProblemCategory.disease;
    }
    if (lower.contains('pest') || lower.contains('insect') || lower.contains('worm') || lower.contains('borer') || lower.contains('aphid')) {
      return ProblemCategory.pest;
    }
    if (lower.contains('deficiency') || lower.contains('nutrient')) return ProblemCategory.deficiency;
    if (lower.contains('healthy')) return ProblemCategory.healthy;
    return ProblemCategory.unknown;
  }
}
