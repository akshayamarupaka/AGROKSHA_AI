// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Step 5: Diagnostic Context & Contextual Evidence Models
// Contains contextual evidence from real weather providers and verified ICAR/SAU
// agricultural knowledge repositories.
// STRICT INVARIANTS:
// 1. STEP 5 DOES NOT DIAGNOSE OR CONFIRM DISEASES.
// 2. STEP 5 DOES NOT RECOMMEND TREATMENTS, ACTIVE INGREDIENTS, OR PRODUCTS.
// 3. Complete provenance preservation: weather, agriculturalKnowledge, farmer, vision.
// 4. Missing data remains explicitly UNKNOWN / UNAVAILABLE, never fabricated as 0.
// 5. Current weather and forecast remain strictly distinct.
// 6. Strict crop isolation: no cross-crop knowledge leakage.
// ─────────────────────────────────────────────────────────────────────────────

import 'evidence_types.dart';
import 'farmer_evidence.dart';
import 'visual_observation.dart';

/// Status of weather context retrieval
enum WeatherContextStatus {
  available,
  cached,
  unavailable;

  String get displayName {
    switch (this) {
      case WeatherContextStatus.available:
        return 'Weather Context Available';
      case WeatherContextStatus.cached:
        return 'Cached Weather Context';
      case WeatherContextStatus.unavailable:
        return 'WEATHER_CONTEXT_UNAVAILABLE';
    }
  }
}

/// Status of agricultural knowledge retrieval
enum KnowledgeContextStatus {
  available,
  unavailable;

  String get displayName {
    switch (this) {
      case KnowledgeContextStatus.available:
        return 'Agricultural Knowledge Available';
      case KnowledgeContextStatus.unavailable:
        return 'KNOWLEDGE_CONTEXT_UNAVAILABLE';
    }
  }
}

/// Structured current weather observation strictly preserving real provider fields
class CurrentWeatherObservation {
  final double? temperature;
  final double? apparentTemperature;
  final double? humidity;
  final double? rainChance;
  final double? windSpeed;
  final double? uvIndex;
  final String? condition;
  final String? conditionIcon;
  final DateTime? observationTime;

  const CurrentWeatherObservation({
    this.temperature,
    this.apparentTemperature,
    this.humidity,
    this.rainChance,
    this.windSpeed,
    this.uvIndex,
    this.condition,
    this.conditionIcon,
    this.observationTime,
  });

  Map<String, dynamic> toJson() => {
    'temperature': temperature,
    'apparentTemperature': apparentTemperature,
    'humidity': humidity,
    'rainChance': rainChance,
    'windSpeed': windSpeed,
    'uvIndex': uvIndex,
    'condition': condition,
    'conditionIcon': conditionIcon,
    'observationTime': observationTime?.toIso8601String(),
  };
}

/// Single forecast day strictly distinct from current weather observations
class WeatherDayForecast {
  final String date;
  final String dayLabel;
  final String emoji;
  final String condition;
  final double? maxTemp;
  final double? minTemp;
  final double? rainChance;

  const WeatherDayForecast({
    required this.date,
    this.dayLabel = '',
    this.emoji = '⛅',
    this.condition = 'Unknown',
    this.maxTemp,
    this.minTemp,
    this.rainChance,
  });

  Map<String, dynamic> toJson() => {
    'date': date,
    'dayLabel': dayLabel,
    'emoji': emoji,
    'condition': condition,
    'maxTemp': maxTemp,
    'minTemp': minTemp,
    'rainChance': rainChance,
  };
}

/// Immutable contextual weather evidence
class WeatherContext {
  final WeatherContextStatus status;
  final EvidenceProvenance provenance;
  final String provider;
  final String locationName;
  final String? villageName;
  final double? latitude;
  final double? longitude;
  final bool isCached;
  final DateTime retrievalTimestamp;
  final CurrentWeatherObservation? current;
  final List<WeatherDayForecast> forecast;
  final String rawStatusMessage;

  const WeatherContext({
    required this.status,
    this.provenance = EvidenceProvenance.weather,
    this.provider = 'Open-Meteo',
    this.locationName = '',
    this.villageName,
    this.latitude,
    this.longitude,
    this.isCached = false,
    required this.retrievalTimestamp,
    this.current,
    this.forecast = const [],
    this.rawStatusMessage = '',
  });

  bool get isAvailable => status == WeatherContextStatus.available || status == WeatherContextStatus.cached;

  factory WeatherContext.unavailable({
    String reason = 'WEATHER_CONTEXT_UNAVAILABLE',
    DateTime? timestamp,
  }) {
    return WeatherContext(
      status: WeatherContextStatus.unavailable,
      retrievalTimestamp: timestamp ?? DateTime.now(),
      rawStatusMessage: reason,
      current: null,
      forecast: const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'status': status.name,
    'provenance': provenance.name,
    'provider': provider,
    'locationName': locationName,
    'villageName': villageName,
    'latitude': latitude,
    'longitude': longitude,
    'isCached': isCached,
    'retrievalTimestamp': retrievalTimestamp.toIso8601String(),
    'current': current?.toJson(),
    'forecast': forecast.map((f) => f.toJson()).toList(),
    'rawStatusMessage': rawStatusMessage,
  };
}

/// Source-backed agricultural knowledge item from ICAR or SAU guidelines
class AgriculturalKnowledgeItem {
  final EvidenceProvenance provenance;
  final String sourceTitle;
  final String sourceOrganization;
  final List<String> sourceReferences;
  final String conditionId;
  final String cropId;
  final String commonName;
  final String scientificName;
  final List<String> symptoms;
  final List<String> affectedOrgans;
  final String visualCharacteristics;
  final String epidemiology;
  final String favorableEnvironmentalConditions;
  final List<String> differentialConditions;
  final VerificationStatus verificationStatus;
  final double relevanceScore;

  const AgriculturalKnowledgeItem({
    this.provenance = EvidenceProvenance.agriculturalKnowledge,
    required this.sourceTitle,
    required this.sourceOrganization,
    this.sourceReferences = const [],
    required this.conditionId,
    required this.cropId,
    required this.commonName,
    this.scientificName = '',
    this.symptoms = const [],
    this.affectedOrgans = const [],
    this.visualCharacteristics = '',
    this.epidemiology = '',
    this.favorableEnvironmentalConditions = '',
    this.differentialConditions = const [],
    this.verificationStatus = VerificationStatus.verified,
    this.relevanceScore = 1.0,
  });

  Map<String, dynamic> toJson() => {
    'provenance': provenance.name,
    'sourceTitle': sourceTitle,
    'sourceOrganization': sourceOrganization,
    'sourceReferences': sourceReferences,
    'conditionId': conditionId,
    'cropId': cropId,
    'commonName': commonName,
    'scientificName': scientificName,
    'symptoms': symptoms,
    'affectedOrgans': affectedOrgans,
    'visualCharacteristics': visualCharacteristics,
    'epidemiology': epidemiology,
    'favorableEnvironmentalConditions': favorableEnvironmentalConditions,
    'differentialConditions': differentialConditions,
    'verificationStatus': verificationStatus.name,
    'relevanceScore': relevanceScore,
  };
}

/// Immutable agricultural knowledge contextual package
class AgriculturalKnowledgeContext {
  final KnowledgeContextStatus status;
  final EvidenceProvenance provenance;
  final List<AgriculturalKnowledgeItem> items;
  final String cropId;
  final List<String> queriedCandidateIds;
  final DateTime retrievalTimestamp;
  final String rawStatusMessage;

  const AgriculturalKnowledgeContext({
    required this.status,
    this.provenance = EvidenceProvenance.agriculturalKnowledge,
    this.items = const [],
    this.cropId = '',
    this.queriedCandidateIds = const [],
    required this.retrievalTimestamp,
    this.rawStatusMessage = '',
  });

  bool get isAvailable => status == KnowledgeContextStatus.available;

  factory AgriculturalKnowledgeContext.unavailable({
    String cropId = '',
    List<String> candidateIds = const [],
    String reason = 'KNOWLEDGE_CONTEXT_UNAVAILABLE',
    DateTime? timestamp,
  }) {
    return AgriculturalKnowledgeContext(
      status: KnowledgeContextStatus.unavailable,
      cropId: cropId,
      queriedCandidateIds: candidateIds,
      retrievalTimestamp: timestamp ?? DateTime.now(),
      rawStatusMessage: reason,
      items: const [],
    );
  }

  List<AgriculturalKnowledgeItem> getKnowledgeForCondition(String conditionId) {
    final clean = conditionId.toLowerCase().trim();
    return items.where((i) => i.conditionId.toLowerCase().trim() == clean).toList();
  }

  Map<String, dynamic> toJson() => {
    'status': status.name,
    'provenance': provenance.name,
    'items': items.map((i) => i.toJson()).toList(),
    'cropId': cropId,
    'queriedCandidateIds': queriedCandidateIds,
    'retrievalTimestamp': retrievalTimestamp.toIso8601String(),
    'rawStatusMessage': rawStatusMessage,
  };
}

/// Unified Step 5 Diagnostic Context
/// Provides contextual evidence to downstream reasoning while strictly enforcing
/// safety boundaries (zero treatments, zero products, zero final diagnosis).
class DiagnosticContext {
  final String cropId;
  final List<String> candidateConditionIds;
  final WeatherContext weatherContext;
  final AgriculturalKnowledgeContext knowledgeContext;
  final FarmerEvidenceSet? farmerEvidence;
  final VisualObservation? visualObservation;
  final DateTime retrievalTimestamp;
  final Map<String, String> candidateEnvironmentalNotes;

  const DiagnosticContext({
    required this.cropId,
    this.candidateConditionIds = const [],
    required this.weatherContext,
    required this.knowledgeContext,
    this.farmerEvidence,
    this.visualObservation,
    required this.retrievalTimestamp,
    this.candidateEnvironmentalNotes = const {},
  });

  bool get isWeatherAvailable => weatherContext.isAvailable;
  bool get isKnowledgeAvailable => knowledgeContext.isAvailable;
  bool get isPartial => isWeatherAvailable != isKnowledgeAvailable;

  // STRICT INVARIANT ENFORCEMENT:
  // Step 5 NEVER contains diagnosis, treatments, active ingredients, products, dosages, prices.
  bool get hasTreatmentData => false;
  bool get hasProductData => false;
  bool get hasFinalDiagnosis => false;

  Map<String, dynamic> toJson() => {
    'cropId': cropId,
    'candidateConditionIds': candidateConditionIds,
    'weatherContext': weatherContext.toJson(),
    'knowledgeContext': knowledgeContext.toJson(),
    'farmerEvidence': farmerEvidence?.toJson(),
    'visualObservation': visualObservation?.toJson(),
    'retrievalTimestamp': retrievalTimestamp.toIso8601String(),
    'candidateEnvironmentalNotes': candidateEnvironmentalNotes,
    'isWeatherAvailable': isWeatherAvailable,
    'isKnowledgeAvailable': isKnowledgeAvailable,
    'isPartial': isPartial,
    'hasTreatmentData': hasTreatmentData,
    'hasProductData': hasProductData,
    'hasFinalDiagnosis': hasFinalDiagnosis,
  };
}
