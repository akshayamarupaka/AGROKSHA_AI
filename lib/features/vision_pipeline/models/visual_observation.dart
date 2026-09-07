// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Visual Observation Model
// Pure visual observations extracted by the vision perception engine.
// ─────────────────────────────────────────────────────────────────────────────

import 'evidence_types.dart';

class VisualObservation {
  final PlantPresence plantPresence;
  final String detectedSubject;
  final CropVerification cropVerification;
  final String observedCrop;
  final SymptomStatus symptomStatus;
  final PlantOrgan plantOrgan;
  final String lesionShape;
  final String lesionColor;
  final String lesionDistribution;
  final List<String> pestMarkers;
  final String symptomPattern;
  final List<String> visualCandidateNames;
  final String imageQualityNotes;
  final String uncertaintyNotes;
  final bool hasVisualDamage;
  final bool isApiSuccess;
  final String? apiErrorMessage;

  const VisualObservation({
    this.plantPresence = PlantPresence.uncertain,
    this.detectedSubject = '',
    this.cropVerification = CropVerification.uncertainCrop,
    this.observedCrop = '',
    this.symptomStatus = SymptomStatus.uncertain,
    this.plantOrgan = PlantOrgan.unknown,
    this.lesionShape = '',
    this.lesionColor = '',
    this.lesionDistribution = '',
    this.pestMarkers = const [],
    this.symptomPattern = '',
    this.visualCandidateNames = const [],
    this.imageQualityNotes = '',
    this.uncertaintyNotes = '',
    this.hasVisualDamage = false,
    this.isApiSuccess = true,
    this.apiErrorMessage,
  });

  static const Set<String> core8Crops = {
    'rice', 'cotton', 'chilli', 'groundnut', 'maize', 'tomato', 'potato', 'soybean'
  };

  bool get isCore8 => core8Crops.contains(observedCrop.toLowerCase().trim());

  Map<String, dynamic> toJson() => {
    'plantPresence': plantPresence.name,
    'detectedSubject': detectedSubject,
    'cropVerification': cropVerification.name,
    'observedCrop': observedCrop,
    'symptomStatus': symptomStatus.name,
    'plantOrgan': plantOrgan.name,
    'lesionShape': lesionShape,
    'lesionColor': lesionColor,
    'lesionDistribution': lesionDistribution,
    'pestMarkers': pestMarkers,
    'symptomPattern': symptomPattern,
    'visualCandidateNames': visualCandidateNames,
    'imageQualityNotes': imageQualityNotes,
    'uncertaintyNotes': uncertaintyNotes,
    'hasVisualDamage': hasVisualDamage,
    'isApiSuccess': isApiSuccess,
    'apiErrorMessage': apiErrorMessage,
  };

  factory VisualObservation.fromJson(Map<String, dynamic> json) {
    // 1. Plant Presence (Safely defaults to uncertain if missing)
    final rawPlant = json['plant_presence'] ?? json['plantPresence'];
    PlantPresence presence = PlantPresence.uncertain;
    if (rawPlant != null) {
      final s = rawPlant.toString().toLowerCase();
      if (s.contains('not') || s.contains('none') || s.contains('false')) {
        presence = PlantPresence.plantNotDetected;
      } else if (s.contains('present') || s.contains('yes') || s.contains('true')) {
        presence = PlantPresence.plantPresent;
      } else if (s.contains('uncertain')) {
        presence = PlantPresence.uncertain;
      }
    } else if (json['is_plant'] == false || json['isPlant'] == false) {
      presence = PlantPresence.plantNotDetected;
    } else if (json['is_plant'] == true || json['isPlant'] == true) {
      presence = PlantPresence.plantPresent;
    }

    // 2. Crop
    final rawCrop = json['observed_crop'] ?? json['observedCrop'] ?? json['detectedCrop'] ?? json['crop'];
    final cropStr = (rawCrop is String) ? rawCrop.toLowerCase().trim() : '';
    
    // 3. Crop Verification (Core-8 deterministic validation takes absolute precedence)
    final rawCropVer = json['crop_verification'] ?? json['cropVerification'];
    CropVerification cropVer = CropVerification.uncertainCrop;
    if (cropStr.isNotEmpty && !core8Crops.contains(cropStr) && cropStr != 'unknown' && cropStr != 'none') {
      cropVer = CropVerification.unsupportedCrop;
    } else if (rawCropVer != null) {
      final s = rawCropVer.toString().toLowerCase();
      if (s.contains('unsupported')) {
        cropVer = CropVerification.unsupportedCrop;
      } else if (s.contains('uncertain')) {
        cropVer = CropVerification.uncertainCrop;
      } else if (s.contains('supported')) {
        cropVer = (core8Crops.contains(cropStr) || cropStr.isEmpty || cropStr == 'unknown')
            ? CropVerification.supportedCrop
            : CropVerification.unsupportedCrop;
      }
    } else if (core8Crops.contains(cropStr)) {
      cropVer = CropVerification.supportedCrop;
    }

    // 4. Symptom Status (Safely defaults to uncertain if missing)
    final rawSymptom = json['symptom_status'] ?? json['symptomStatus'];
    SymptomStatus sympStatus = SymptomStatus.uncertain;
    if (rawSymptom != null) {
      final s = rawSymptom.toString().toLowerCase();
      if (s.contains('healthy')) {
        sympStatus = SymptomStatus.healthyAppearance;
      } else if (s.contains('abnormal') || s.contains('visible') || s.contains('symptom') || s.contains('disease') || s.contains('damage')) {
        sympStatus = SymptomStatus.visibleAbnormality;
      } else if (s.contains('uncertain')) {
        sympStatus = SymptomStatus.uncertain;
      }
    } else if (json['has_visual_damage'] == false || json['hasVisualDamage'] == false) {
      sympStatus = SymptomStatus.healthyAppearance;
    } else if (json['has_visual_damage'] == true || json['hasVisualDamage'] == true) {
      sympStatus = SymptomStatus.visibleAbnormality;
    }

    return VisualObservation(
      plantPresence: presence,
      detectedSubject: (json['detected_subject'] ?? json['detectedSubject'] ?? '').toString(),
      cropVerification: cropVer,
      observedCrop: cropStr,
      symptomStatus: sympStatus,
      plantOrgan: PlantOrgan.fromString(json['plant_organ']?.toString() ?? json['plantOrgan']?.toString() ?? json['organ']?.toString()),
      lesionShape: (json['lesion_shape'] ?? json['lesionShape'] ?? json['shape'] ?? '').toString(),
      lesionColor: (json['lesion_color'] ?? json['lesionColor'] ?? json['color'] ?? '').toString(),
      lesionDistribution: (json['lesion_distribution'] ?? json['lesionDistribution'] ?? json['distribution'] ?? '').toString(),
      pestMarkers: _parseStringList(json['pest_markers'] ?? json['pestMarkers']),
      symptomPattern: (json['symptom_pattern'] ?? json['symptomPattern'] ?? json['symptoms'] ?? '').toString(),
      visualCandidateNames: _parseStringList(json['possible_conditions'] ?? json['visualCandidateNames'] ?? json['possibleConditions']),
      imageQualityNotes: (json['image_quality_notes'] ?? json['imageQualityNotes'] ?? json['quality'] ?? '').toString(),
      uncertaintyNotes: (json['uncertainty_notes'] ?? json['uncertaintyNotes'] ?? json['uncertainty'] ?? '').toString(),
      hasVisualDamage: sympStatus == SymptomStatus.visibleAbnormality,
      isApiSuccess: json['isApiSuccess'] as bool? ?? true,
      apiErrorMessage: json['apiErrorMessage']?.toString(),
    );
  }

  static List<String> _parseStringList(dynamic raw) {
    if (raw is List) {
      return raw.map((e) => e.toString().trim()).where((s) => s.isNotEmpty).toList();
    }
    return const [];
  }
}
