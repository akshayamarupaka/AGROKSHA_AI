// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Final Diagnosis Domain Models
// Single source of truth for the farmer-facing diagnosis result report.
// STRICT INVARIANTS:
// 1. UI is strictly a consumer of FinalDiagnosis; contains zero business logic.
// 2. verifiedTreatment == null -> verifiedProducts == [] -> verifiedOtherUses == {}.
// 3. Products contain only verified database values (no fabricated claims).
// 4. Active ingredient is distinct from commercial brand names.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:agrokshaai/features/vision_pipeline/models/evidence_types.dart';
import 'package:agrokshaai/features/vision_pipeline/models/visual_observation.dart';

enum FinalDiagnosisStatus {
  supportedDiagnosis,
  possibleMatch,
  insufficientEvidence,
  plantNotDetected,
  unsupportedCrop,
  apiError,
  imageRetakeRequired,
  healthyAppearance;

  String get displayName {
    switch (this) {
      case FinalDiagnosisStatus.supportedDiagnosis:
        return 'Supported Diagnosis';
      case FinalDiagnosisStatus.possibleMatch:
        return 'Possible Visual Match';
      case FinalDiagnosisStatus.insufficientEvidence:
        return 'Insufficient Evidence';
      case FinalDiagnosisStatus.plantNotDetected:
        return 'Plant Not Detected';
      case FinalDiagnosisStatus.unsupportedCrop:
        return 'Unsupported Crop';
      case FinalDiagnosisStatus.apiError:
        return 'Analysis Unavailable';
      case FinalDiagnosisStatus.imageRetakeRequired:
        return 'Photo Not Clear Enough';
      case FinalDiagnosisStatus.healthyAppearance:
        return 'Healthy Crop Appearance';
    }
  }

  String get teDisplayName {
    switch (this) {
      case FinalDiagnosisStatus.supportedDiagnosis:
        return 'నిర్ధారించబడిన సమస్య';
      case FinalDiagnosisStatus.possibleMatch:
        return 'సాధ్యమైన పోలిక';
      case FinalDiagnosisStatus.insufficientEvidence:
        return 'సరిపోని ఆధారాలు';
      case FinalDiagnosisStatus.plantNotDetected:
        return 'మొక్క గుర్తించబడలేదు';
      case FinalDiagnosisStatus.unsupportedCrop:
        return 'మద్దతు లేని పంట';
      case FinalDiagnosisStatus.apiError:
        return 'సేవ అందుబాటులో లేదు';
      case FinalDiagnosisStatus.imageRetakeRequired:
        return 'ఫోటో సరిగ్గా లేదు';
      case FinalDiagnosisStatus.healthyAppearance:
        return 'ఆరోగ్యకరమైన పంట';
    }
  }

  String get hiDisplayName {
    switch (this) {
      case FinalDiagnosisStatus.supportedDiagnosis:
        return 'पुष्टीकृत निदान';
      case FinalDiagnosisStatus.possibleMatch:
        return 'संभावित दृश्य मिलान';
      case FinalDiagnosisStatus.insufficientEvidence:
        return 'अपर्याप्त साक्ष्य';
      case FinalDiagnosisStatus.plantNotDetected:
        return 'पौधा नहीं मिला';
      case FinalDiagnosisStatus.unsupportedCrop:
        return 'असमर्थित फसल';
      case FinalDiagnosisStatus.apiError:
        return 'सेवा अनुपलब्ध';
      case FinalDiagnosisStatus.imageRetakeRequired:
        return 'फोटो स्पष्ट नहीं है';
      case FinalDiagnosisStatus.healthyAppearance:
        return 'स्वस्थ फसल';
    }
  }
}

class WhyIdentifiedEvidence {
  final List<String> visualObservations;
  final List<String> farmerObservations;
  final List<String> supportingAgriculturalEvidence;
  final String? weatherRelevance;
  final String? uncertaintyNotes;

  const WhyIdentifiedEvidence({
    this.visualObservations = const [],
    this.farmerObservations = const [],
    this.supportingAgriculturalEvidence = const [],
    this.weatherRelevance,
    this.uncertaintyNotes,
  });

  Map<String, dynamic> toJson() => {
    'visualObservations': visualObservations,
    'farmerObservations': farmerObservations,
    'supportingAgriculturalEvidence': supportingAgriculturalEvidence,
    'weatherRelevance': weatherRelevance,
    'uncertaintyNotes': uncertaintyNotes,
  };
}

class VerifiedTreatment {
  final String activeIngredient;
  final String? formulation;
  final String? dosage;
  final String? applicationMethod;
  final String? applicationTiming;
  final int? preharvestIntervalDays;
  final String source;
  final String? remarks;
  final bool isVerified;

  const VerifiedTreatment({
    required this.activeIngredient,
    this.formulation,
    this.dosage,
    this.applicationMethod,
    this.applicationTiming,
    this.preharvestIntervalDays,
    required this.source,
    this.remarks,
    this.isVerified = true,
  });

  Map<String, dynamic> toJson() => {
    'activeIngredient': activeIngredient,
    'formulation': formulation,
    'dosage': dosage,
    'applicationMethod': applicationMethod,
    'applicationTiming': applicationTiming,
    'preharvestIntervalDays': preharvestIntervalDays,
    'source': source,
    'remarks': remarks,
    'isVerified': isVerified,
  };
}

class VerifiedProduct {
  final String productId;
  final String productName;
  final String? manufacturer;
  final String activeIngredient;
  final String formulation;
  final double? approximatePrice;
  final String? imageUrl;
  final String? advantages;
  final String? limitations;
  final bool isVerified;

  const VerifiedProduct({
    required this.productId,
    required this.productName,
    this.manufacturer,
    required this.activeIngredient,
    required this.formulation,
    this.approximatePrice,
    this.imageUrl,
    this.advantages,
    this.limitations,
    this.isVerified = true,
  });

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'manufacturer': manufacturer,
    'activeIngredient': activeIngredient,
    'formulation': formulation,
    'approximatePrice': approximatePrice,
    'imageUrl': imageUrl,
    'advantages': advantages,
    'limitations': limitations,
    'isVerified': isVerified,
  };
}

class VerifiedOtherUse {
  final String cropName;
  final String diseaseName;

  const VerifiedOtherUse({
    required this.cropName,
    required this.diseaseName,
  });

  Map<String, dynamic> toJson() => {
    'cropName': cropName,
    'diseaseName': diseaseName,
  };
}

class WeatherAdvisory {
  final double temperature;
  final double humidity;
  final double rainChance;
  final String condition;
  final String advisoryNote;

  const WeatherAdvisory({
    required this.temperature,
    required this.humidity,
    required this.rainChance,
    required this.condition,
    required this.advisoryNote,
  });

  Map<String, dynamic> toJson() => {
    'temperature': temperature,
    'humidity': humidity,
    'rainChance': rainChance,
    'condition': condition,
    'advisoryNote': advisoryNote,
  };
}

class FinalDiagnosis {
  final String pipelineId;
  final String imageEvidenceFingerprint;
  final String cropName;
  final String conditionName;
  final String? scientificName;
  final ProblemCategory problemCategory;
  final FinalDiagnosisStatus diagnosisStatus;
  final String confidenceLevel; // e.g. "High Confidence", "Medium Confidence", "Low Confidence"
  final WhyIdentifiedEvidence whyIdentified;
  final VerifiedTreatment? verifiedTreatment;
  final List<VerifiedProduct> verifiedProducts;
  final Map<String, List<VerifiedOtherUse>> verifiedOtherUses; // mapped per productId
  final String? managementGuidance;
  final String? precautions;
  final WeatherAdvisory? weatherAdvisory;
  final String safetyDisclaimer;
  final String observedCrop;
  final VisualObservation? visualObservation;

  const FinalDiagnosis({
    required this.pipelineId,
    this.imageEvidenceFingerprint = '',
    required this.cropName,
    required this.conditionName,
    this.scientificName,
    this.problemCategory = ProblemCategory.unknown,
    required this.diagnosisStatus,
    required this.confidenceLevel,
    required this.whyIdentified,
    this.verifiedTreatment,
    this.verifiedProducts = const [],
    this.verifiedOtherUses = const {},
    this.managementGuidance,
    this.precautions,
    this.weatherAdvisory,
    required this.safetyDisclaimer,
    this.observedCrop = '',
    this.visualObservation,
  });

  bool get isActionable =>
      diagnosisStatus == FinalDiagnosisStatus.supportedDiagnosis &&
      verifiedTreatment != null;

  Map<String, dynamic> toJson() => {
    'pipelineId': pipelineId,
    'imageEvidenceFingerprint': imageEvidenceFingerprint,
    'cropName': cropName,
    'conditionName': conditionName,
    'scientificName': scientificName,
    'problemCategory': problemCategory.name,
    'diagnosisStatus': diagnosisStatus.name,
    'confidenceLevel': confidenceLevel,
    'whyIdentified': whyIdentified.toJson(),
    'verifiedTreatment': verifiedTreatment?.toJson(),
    'verifiedProducts': verifiedProducts.map((p) => p.toJson()).toList(),
    'verifiedOtherUses': verifiedOtherUses.map(
      (k, v) => MapEntry(k, v.map((u) => u.toJson()).toList()),
    ),
    'managementGuidance': managementGuidance,
    'precautions': precautions,
    'weatherAdvisory': weatherAdvisory?.toJson(),
    'safetyDisclaimer': safetyDisclaimer,
    'observedCrop': observedCrop,
    'visualObservation': visualObservation?.toJson(),
  };
}
