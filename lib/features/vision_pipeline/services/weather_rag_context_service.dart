// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Step 5: Weather + Agricultural RAG Context Service
// Provides contextual evidence by integrating real weather data and verified ICAR/SAU
// agricultural knowledge without diagnosing or recommending treatments.
// STRICT INVARIANTS:
// 1. STEP 5 DOES NOT DIAGNOSE OR DECIDE THE DISEASE.
// 2. STEP 5 NEVER RECOMMENDS CHEMICALS, PRODUCTS, ACTIVE INGREDIENTS, DOSAGE, OR PRICES.
// 3. Complete provenance preservation for all evidence streams.
// 4. Missing weather or knowledge remains explicitly UNKNOWN / UNAVAILABLE, never fabricated.
// 5. Strict crop isolation: zero cross-crop knowledge leakage.
// 6. Zero AI / LLM calls (no Gemini, no Groq).
// ─────────────────────────────────────────────────────────────────────────────

import '../../../models/models.dart';
import '../../../services/weather_service.dart';
import '../../../services/storage_service.dart';
import '../../../utils/logger.dart';
import '../../dataset_intelligence/repositories/agricultural_knowledge_repository.dart';
import '../knowledge/disease_knowledge_repository.dart';
import '../models/diagnostic_context.dart';
import '../models/disease_candidate.dart';
import '../models/farmer_evidence.dart';
import '../models/visual_observation.dart';

class WeatherRagContextService {
  WeatherRagContextService._();

  static IDiseaseKnowledgeRepository _defaultKnowledgeRepo = DiseaseKnowledgeRepository();

  /// Inject custom knowledge repository (for testing)
  static void setKnowledgeRepository(IDiseaseKnowledgeRepository repository) {
    _defaultKnowledgeRepo = repository;
  }

  /// Reset to default knowledge repository
  static void resetKnowledgeRepository() {
    _defaultKnowledgeRepo = DiseaseKnowledgeRepository();
  }

  /// Primary Step 5 Pipeline Entrypoint:
  /// Takes Step 3 candidate set, Step 4 farmer evidence, weather, and location,
  /// and constructs the contextual evidence package.
  static Future<DiagnosticContext> buildContext({
    required String cropId,
    required DiseaseCandidateSet candidateSet,
    FarmerEvidenceSet? farmerEvidence,
    VisualObservation? visualObservation,
    WeatherModel? weather,
    WeatherResult? weatherResult,
    FarmerLocation? location,
    StorageService? storage,
    IDiseaseKnowledgeRepository? knowledgeRepository,
    bool simulateWeatherFailure = false,
    bool simulateKnowledgeFailure = false,
  }) async {
    final cleanCrop = cropId.toLowerCase().trim();
    final timestamp = DateTime.now();

    AppLogger.info('Step 5: Building Contextual Evidence for crop: $cleanCrop', tag: 'STEP_5_CONTEXT');

    // ─────────────────────────────────────────────────────────────────────────
    // 1. Resolve Weather Context (Provider: Open-Meteo)
    // ─────────────────────────────────────────────────────────────────────────
    final weatherContext = await buildWeatherContext(
      weather: weather,
      weatherResult: weatherResult,
      location: location,
      storage: storage,
      simulateWeatherFailure: simulateWeatherFailure,
    );

    // ─────────────────────────────────────────────────────────────────────────
    // 2. Resolve Agricultural Knowledge / RAG (ICAR / SAU Sources)
    // ─────────────────────────────────────────────────────────────────────────
    final knowledgeContext = await buildAgriculturalKnowledgeContext(
      cropId: cleanCrop,
      candidateSet: candidateSet,
      repository: knowledgeRepository ?? _defaultKnowledgeRepo,
      simulateKnowledgeFailure: simulateKnowledgeFailure,
    );

    // ─────────────────────────────────────────────────────────────────────────
    // 3. Build Environmental Context Notes (Strictly Supporting, Non-Diagnostic)
    // ─────────────────────────────────────────────────────────────────────────
    final envNotes = <String, String>{};
    for (final item in knowledgeContext.items) {
      if (weatherContext.isAvailable && weatherContext.current != null) {
        final cur = weatherContext.current!;
        final tempStr = cur.temperature != null ? '${cur.temperature!.round()}°C' : 'Unknown temp';
        final humStr = cur.humidity != null ? '${cur.humidity!.round()}%' : 'Unknown RH';
        final rainStr = cur.rainChance != null ? '${cur.rainChance!.round()}%' : 'Unknown rain chance';

        envNotes[item.conditionId] =
            'Current weather ($tempStr, $humStr, $rainStr rain chance) evaluated against verified conditions: "${item.favorableEnvironmentalConditions}". Supporting context only; does not confirm disease.';
      } else {
        envNotes[item.conditionId] =
            'Weather data unavailable. Analysis proceeds with visual, farmer, and verified agricultural knowledge evidence.';
      }
    }

    return DiagnosticContext(
      cropId: cleanCrop,
      candidateConditionIds: candidateSet.candidates.map((c) => c.conditionId).toList(),
      weatherContext: weatherContext,
      knowledgeContext: knowledgeContext,
      farmerEvidence: farmerEvidence,
      visualObservation: visualObservation,
      retrievalTimestamp: timestamp,
      candidateEnvironmentalNotes: envNotes,
    );
  }

  /// Resolve Weather Context with strict validation and failure handling
  static Future<WeatherContext> buildWeatherContext({
    WeatherModel? weather,
    WeatherResult? weatherResult,
    FarmerLocation? location,
    StorageService? storage,
    bool simulateWeatherFailure = false,
  }) async {
    final now = DateTime.now();

    if (simulateWeatherFailure) {
      AppLogger.warning('Step 5: Simulated weather provider failure', tag: 'STEP_5_CONTEXT');
      return WeatherContext.unavailable(
        reason: 'WEATHER_CONTEXT_UNAVAILABLE',
        timestamp: now,
      );
    }

    // 1. Direct WeatherModel provided
    if (weather != null) {
      final isOffline = weather.isOffline;
      final status = isOffline ? WeatherContextStatus.cached : WeatherContextStatus.available;

      final current = CurrentWeatherObservation(
        temperature: weather.temperature,
        apparentTemperature: weather.apparentTemperature,
        humidity: weather.humidity,
        rainChance: weather.rainChance,
        windSpeed: weather.windSpeed,
        uvIndex: weather.uvIndex,
        condition: weather.condition,
        conditionIcon: weather.conditionIcon,
        observationTime: weather.lastUpdated,
      );

      final forecast = weatherResult != null
          ? weatherResult.forecast
              .map((d) => WeatherDayForecast(
                    date: d.date,
                    dayLabel: d.dayLabel,
                    emoji: d.emoji,
                    condition: d.condition,
                    maxTemp: d.maxTemp,
                    minTemp: d.minTemp,
                    rainChance: d.rainChance,
                  ))
              .toList()
          : <WeatherDayForecast>[];

      return WeatherContext(
        status: status,
        provenance: EvidenceProvenance.weather,
        provider: 'Open-Meteo',
        locationName: weather.locationName,
        villageName: weather.villageName,
        isCached: isOffline,
        retrievalTimestamp: weather.lastUpdated,
        current: current,
        forecast: forecast,
        rawStatusMessage: status.displayName,
      );
    }

    // 2. WeatherResult provided
    if (weatherResult != null) {
      final cur = weatherResult.current;
      final isOffline = cur.isOffline;
      final status = isOffline ? WeatherContextStatus.cached : WeatherContextStatus.available;

      return WeatherContext(
        status: status,
        provenance: EvidenceProvenance.weather,
        provider: 'Open-Meteo',
        locationName: cur.locationName,
        villageName: cur.villageName,
        isCached: isOffline,
        retrievalTimestamp: cur.lastUpdated,
        current: CurrentWeatherObservation(
          temperature: cur.temperature,
          apparentTemperature: cur.apparentTemperature,
          humidity: cur.humidity,
          rainChance: cur.rainChance,
          windSpeed: cur.windSpeed,
          uvIndex: cur.uvIndex,
          condition: cur.condition,
          conditionIcon: cur.conditionIcon,
          observationTime: cur.lastUpdated,
        ),
        forecast: weatherResult.forecast
            .map((d) => WeatherDayForecast(
                  date: d.date,
                  dayLabel: d.dayLabel,
                  emoji: d.emoji,
                  condition: d.condition,
                  maxTemp: d.maxTemp,
                  minTemp: d.minTemp,
                  rainChance: d.rainChance,
                ))
            .toList(),
        rawStatusMessage: status.displayName,
      );
    }

    // 3. Live fetch via location if available
    if (location != null) {
      try {
        final result = await WeatherService.fetchWeather(
          lat: location.lat,
          lon: location.lon,
          locationName: location.displayShort,
          villageName: location.village,
          storage: storage,
        );

        final cur = result.current;
        final isOffline = cur.isOffline;
        final status = isOffline ? WeatherContextStatus.cached : WeatherContextStatus.available;

        return WeatherContext(
          status: status,
          provenance: EvidenceProvenance.weather,
          provider: 'Open-Meteo',
          locationName: cur.locationName,
          villageName: cur.villageName,
          latitude: location.lat,
          longitude: location.lon,
          isCached: isOffline,
          retrievalTimestamp: cur.lastUpdated,
          current: CurrentWeatherObservation(
            temperature: cur.temperature,
            apparentTemperature: cur.apparentTemperature,
            humidity: cur.humidity,
            rainChance: cur.rainChance,
            windSpeed: cur.windSpeed,
            uvIndex: cur.uvIndex,
            condition: cur.condition,
            conditionIcon: cur.conditionIcon,
            observationTime: cur.lastUpdated,
          ),
          forecast: result.forecast
              .map((d) => WeatherDayForecast(
                    date: d.date,
                    dayLabel: d.dayLabel,
                    emoji: d.emoji,
                    condition: d.condition,
                    maxTemp: d.maxTemp,
                    minTemp: d.minTemp,
                    rainChance: d.rainChance,
                  ))
              .toList(),
          rawStatusMessage: status.displayName,
        );
      } catch (e) {
        AppLogger.warning('Step 5: Live weather fetch failed: $e', tag: 'STEP_5_CONTEXT');
        return WeatherContext.unavailable(
          reason: 'WEATHER_CONTEXT_UNAVAILABLE',
          timestamp: now,
        );
      }
    }

    // 4. No weather and no location -> UNAVAILABLE (never fabricated)
    AppLogger.info('Step 5: No weather or location provided -> WEATHER_CONTEXT_UNAVAILABLE', tag: 'STEP_5_CONTEXT');
    return WeatherContext.unavailable(
      reason: 'WEATHER_CONTEXT_UNAVAILABLE',
      timestamp: now,
    );
  }

  /// Resolve Agricultural Knowledge / RAG strictly for candidates from Step 3
  static Future<AgriculturalKnowledgeContext> buildAgriculturalKnowledgeContext({
    required String cropId,
    required DiseaseCandidateSet candidateSet,
    required IDiseaseKnowledgeRepository repository,
    bool simulateKnowledgeFailure = false,
  }) async {
    final now = DateTime.now();
    final cleanCrop = cropId.toLowerCase().trim();
    final candidateIds = candidateSet.candidates.map((c) => c.conditionId).toList();

    if (simulateKnowledgeFailure) {
      AppLogger.warning('Step 5: Simulated knowledge repository failure', tag: 'STEP_5_CONTEXT');
      return AgriculturalKnowledgeContext.unavailable(
        cropId: cleanCrop,
        candidateIds: candidateIds,
        reason: 'KNOWLEDGE_CONTEXT_UNAVAILABLE',
        timestamp: now,
      );
    }

    if (candidateSet.status == DiseaseRetrievalStatus.knowledgeSourceUnavailable ||
        candidateSet.status == DiseaseRetrievalStatus.retrievalError) {
      AppLogger.warning('Step 5: Candidate set indicates knowledge source failure', tag: 'STEP_5_CONTEXT');
      return AgriculturalKnowledgeContext.unavailable(
        cropId: cleanCrop,
        candidateIds: candidateIds,
        reason: 'KNOWLEDGE_CONTEXT_UNAVAILABLE',
        timestamp: now,
      );
    }

    if (candidateSet.candidates.isEmpty) {
      return AgriculturalKnowledgeContext(
        status: KnowledgeContextStatus.available,
        items: const [],
        cropId: cleanCrop,
        queriedCandidateIds: const [],
        retrievalTimestamp: now,
      );
    }

    final items = <AgriculturalKnowledgeItem>[];

    try {
      for (final candidate in candidateSet.candidates) {
        AgronomicConditionKnowledge? knowledge;

        try {
          knowledge = await repository.getConditionKnowledge(candidate.conditionId);
        } catch (_) {
          // Fall back to direct local repository
          knowledge = AgriculturalKnowledgeRepository.getKnowledge(candidate.conditionId);
        }

        knowledge ??= AgriculturalKnowledgeRepository.getKnowledge(candidate.conditionId);

        if (knowledge != null) {
          // ─────────────────────────────────────────────────────────────────
          // STRICT CROP ISOLATION: Never include knowledge from another crop
          // ─────────────────────────────────────────────────────────────────
          if (knowledge.cropId.toLowerCase().trim() != cleanCrop) {
            AppLogger.warning(
              'Step 5 Crop Isolation: Suppressed knowledge for ${knowledge.conditionId} (${knowledge.cropId}) during $cleanCrop diagnosis',
              tag: 'STEP_5_CONTEXT',
            );
            continue;
          }

          // Parse primary source and organization
          final sourceTitle = knowledge.sourceReferences.isNotEmpty
              ? knowledge.sourceReferences.first
              : 'ICAR Package of Practices';

          String sourceOrg = 'ICAR';
          if (sourceTitle.contains('TNAU')) sourceOrg = 'TNAU';
          if (sourceTitle.contains('NRRI')) sourceOrg = 'ICAR-NRRI';
          if (sourceTitle.contains('CICR')) sourceOrg = 'ICAR-CICR';
          if (sourceTitle.contains('CRIDA')) sourceOrg = 'ICAR-CRIDA';
          if (sourceTitle.contains('IIHR')) sourceOrg = 'ICAR-IIHR';

          items.add(
            AgriculturalKnowledgeItem(
              provenance: EvidenceProvenance.agriculturalKnowledge,
              sourceTitle: sourceTitle,
              sourceOrganization: sourceOrg,
              sourceReferences: List.unmodifiable(knowledge.sourceReferences),
              conditionId: knowledge.conditionId,
              cropId: knowledge.cropId,
              commonName: knowledge.commonName,
              scientificName: knowledge.scientificName,
              symptoms: List.unmodifiable(knowledge.symptoms),
              affectedOrgans: List.unmodifiable(knowledge.affectedOrgans),
              visualCharacteristics: knowledge.visualCharacteristics,
              epidemiology: knowledge.epidemiology,
              favorableEnvironmentalConditions: knowledge.favorableEnvironmentalConditions,
              differentialConditions: List.unmodifiable(knowledge.differentialConditions),
              verificationStatus: knowledge.verificationStatus,
              relevanceScore: 1.0 / candidate.retrievalRank.toDouble(),
            ),
          );
        }
      }

      // Deterministic ordering: relevance score descending, then conditionId ascending
      items.sort((a, b) {
        final scoreComp = b.relevanceScore.compareTo(a.relevanceScore);
        if (scoreComp != 0) return scoreComp;
        return a.conditionId.compareTo(b.conditionId);
      });

      return AgriculturalKnowledgeContext(
        status: KnowledgeContextStatus.available,
        items: List.unmodifiable(items),
        cropId: cleanCrop,
        queriedCandidateIds: candidateIds,
        retrievalTimestamp: now,
      );
    } catch (e) {
      AppLogger.error('Step 5: Error retrieving agricultural knowledge: $e', error: e, tag: 'STEP_5_CONTEXT');
      return AgriculturalKnowledgeContext.unavailable(
        cropId: cleanCrop,
        candidateIds: candidateIds,
        reason: 'KNOWLEDGE_CONTEXT_UNAVAILABLE',
        timestamp: now,
      );
    }
  }
}
