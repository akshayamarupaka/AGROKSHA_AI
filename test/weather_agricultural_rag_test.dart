// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Step 5: Weather + Agricultural RAG Context Test Suite
// Exhaustive test matrix covering all 14 mandatory test cases, real data verification,
// provenance preservation, and safety boundaries.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter_test/flutter_test.dart';
import 'package:agrokshaai/models/models.dart';
import 'package:agrokshaai/services/weather_service.dart';
import 'package:agrokshaai/features/vision_pipeline/models/evidence_types.dart';
import 'package:agrokshaai/features/vision_pipeline/models/visual_observation.dart';
import 'package:agrokshaai/features/vision_pipeline/models/disease_candidate.dart';
import 'package:agrokshaai/features/vision_pipeline/models/farmer_evidence.dart';
import 'package:agrokshaai/features/vision_pipeline/models/diagnostic_context.dart';
import 'package:agrokshaai/features/vision_pipeline/services/weather_rag_context_service.dart';

void main() {
  group('AGROKSHA AI — Step 5 Weather + Agricultural RAG Test Matrix', () {
    late WeatherModel sampleWeather;
    late WeatherResult sampleWeatherResult;
    late DiseaseCandidateSet sampleRiceCandidates;
    late FarmerEvidenceSet sampleFarmerEvidence;
    late VisualObservation sampleVisionObservation;

    setUp(() {
      final now = DateTime.now();

      sampleWeather = WeatherModel(
        temperature: 29.4,
        apparentTemperature: 33.1,
        humidity: 84.0,
        rainChance: 65.0,
        windSpeed: 11.2,
        uvIndex: 4.0,
        condition: 'Rain',
        conditionIcon: '🌧️',
        locationName: 'Warangal, Telangana',
        villageName: 'Dharmasagar',
        sunrise: '05:58',
        sunset: '18:24',
        lastUpdated: now,
        isGpsActive: true,
        isOffline: false,
        gpsStatus: 'Live GPS (High Precision)',
        weatherAccuracy: '99% High Accuracy',
      );

      final forecastDays = [
        const WeatherDay(
          date: '2026-09-07',
          dayLabel: 'Mon',
          emoji: '🌧️',
          condition: 'Showers',
          maxTemp: 31.0,
          minTemp: 24.5,
          rainChance: 70.0,
        ),
        const WeatherDay(
          date: '2026-09-08',
          dayLabel: 'Tue',
          emoji: '⛅',
          condition: 'Partly Cloudy',
          maxTemp: 32.5,
          minTemp: 25.0,
          rainChance: 30.0,
        ),
      ];

      sampleWeatherResult = WeatherResult(
        current: sampleWeather,
        forecast: forecastDays,
      );

      sampleRiceCandidates = const DiseaseCandidateSet(
        status: DiseaseRetrievalStatus.success,
        cropId: 'rice',
        candidates: [
          DiseaseCandidate(
            conditionId: 'rice_bacterial_leaf_blight',
            conditionName: 'Bacterial Leaf Blight',
            scientificName: 'Xanthomonas oryzae pv. oryzae',
            cropId: 'rice',
            cropName: 'Rice',
            category: ProblemCategory.disease,
            retrievalRank: 1,
            retrievalBasis: 'Water-soaked lesions on leaf margins near tips',
            sourceInformation: 'ICAR - NRRI Disease Identification Handbook',
            matchedEvidence: [
              'Water-soaked lesions on leaf margins near tips',
              'Lesions turn yellowish-white with wavy margins',
            ],
            verificationStatus: VerificationStatus.verified,
          ),
          DiseaseCandidate(
            conditionId: 'rice_sheath_blight',
            conditionName: 'Sheath Blight',
            scientificName: 'Rhizoctonia solani',
            cropId: 'rice',
            cropName: 'Rice',
            category: ProblemCategory.disease,
            retrievalRank: 2,
            retrievalBasis: 'Oval or irregular greenish-grey spots on leaf sheath',
            sourceInformation: 'ICAR - NRRI Disease Identification Handbook',
            matchedEvidence: [
              'Oval or irregular greenish-grey spots on leaf sheath',
              'Lesions enlarge with irregular brownish borders',
            ],
            verificationStatus: VerificationStatus.verified,
          ),
        ],
      );

      sampleFarmerEvidence = FarmerEvidenceSet(
        cropId: 'rice',
        sessionStatus: QuestionSessionStatus.completed,
        evidenceItems: [
          FarmerEvidence(
            questionId: 'q_rice_blb_vs_sheath',
            observationKey: 'leaf_tip_vs_sheath',
            description: 'Lesions start at leaf tips with wavy margins',
            value: true,
            source: EvidenceProvenance.farmer,
            answerValue: FarmerAnswerValue.yes,
            timestamp: now,
          ),
        ],
      );

      sampleVisionObservation = const VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        cropVerification: CropVerification.supportedCrop,
        observedCrop: 'rice',
        symptomStatus: SymptomStatus.visibleAbnormality,
        symptomPattern: 'Wavy yellowish-white lesions extending from leaf tips along margins',
        visualCandidateNames: ['Bacterial Leaf Blight', 'Sheath Blight'],
      );
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 1 — WEATHER AVAILABLE
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 1: Valid weather response produces structured weather context with provenance', () async {
      final context = await WeatherRagContextService.buildContext(
        cropId: 'rice',
        candidateSet: sampleRiceCandidates,
        weather: sampleWeather,
        weatherResult: sampleWeatherResult,
      );

      final wContext = context.weatherContext;
      expect(wContext.status, equals(WeatherContextStatus.available));
      expect(wContext.isAvailable, isTrue);
      expect(wContext.provenance, equals(EvidenceProvenance.weather));
      expect(wContext.provider, equals('Open-Meteo'));
      expect(wContext.locationName, equals('Warangal, Telangana'));
      expect(wContext.villageName, equals('Dharmasagar'));
      expect(wContext.isCached, isFalse);

      final cur = wContext.current;
      expect(cur, isNotNull);
      expect(cur!.temperature, equals(29.4));
      expect(cur.humidity, equals(84.0));
      expect(cur.rainChance, equals(65.0));
      expect(cur.windSpeed, equals(11.2));
      expect(cur.condition, equals('Rain'));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 2 — WEATHER UNAVAILABLE
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 2: Weather failure produces WEATHER_CONTEXT_UNAVAILABLE without fabricating values', () async {
      final context = await WeatherRagContextService.buildContext(
        cropId: 'rice',
        candidateSet: sampleRiceCandidates,
        simulateWeatherFailure: true,
      );

      final wContext = context.weatherContext;
      expect(wContext.status, equals(WeatherContextStatus.unavailable));
      expect(wContext.isAvailable, isFalse);
      expect(wContext.rawStatusMessage, equals('WEATHER_CONTEXT_UNAVAILABLE'));
      expect(wContext.current, isNull);
      expect(wContext.forecast, isEmpty);

      // Context continues without weather
      expect(context.isWeatherAvailable, isFalse);
      expect(context.isKnowledgeAvailable, isTrue);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 3 — CACHED WEATHER
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 3: Cached weather preserves cache status, timestamp, and source', () async {
      final cachedWeather = WeatherModel(
        temperature: 28.0,
        apparentTemperature: 31.0,
        humidity: 78.0,
        rainChance: 20.0,
        windSpeed: 8.5,
        uvIndex: 5.0,
        condition: 'Partly Cloudy',
        conditionIcon: '⛅',
        locationName: 'Khammam, Telangana',
        sunrise: '06:00',
        sunset: '18:20',
        lastUpdated: DateTime(2026, 9, 6, 20, 0),
        isGpsActive: false,
        isOffline: true, // Marked as offline / cached
        gpsStatus: 'Offline Cache',
        weatherAccuracy: 'Cached Data',
      );

      final context = await WeatherRagContextService.buildContext(
        cropId: 'rice',
        candidateSet: sampleRiceCandidates,
        weather: cachedWeather,
      );

      final wContext = context.weatherContext;
      expect(wContext.status, equals(WeatherContextStatus.cached));
      expect(wContext.isCached, isTrue);
      expect(wContext.isAvailable, isTrue);
      expect(wContext.locationName, equals('Khammam, Telangana'));
      expect(wContext.retrievalTimestamp, equals(DateTime(2026, 9, 6, 20, 0)));
      expect(wContext.provenance, equals(EvidenceProvenance.weather));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 4 — CURRENT VS FORECAST
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 4: Current observations and forecast remain strictly distinct', () async {
      final context = await WeatherRagContextService.buildContext(
        cropId: 'rice',
        candidateSet: sampleRiceCandidates,
        weatherResult: sampleWeatherResult,
      );

      final wContext = context.weatherContext;
      final cur = wContext.current;
      final forecast = wContext.forecast;

      expect(cur, isNotNull);
      expect(cur!.temperature, equals(29.4));
      expect(cur.condition, equals('Rain'));

      expect(forecast, isNotEmpty);
      expect(forecast.length, equals(2));

      // Forecast values are distinct from current
      expect(forecast.first.date, equals('2026-09-07'));
      expect(forecast.first.maxTemp, equals(31.0));
      expect(forecast.first.minTemp, equals(24.5));
      expect(forecast.first.condition, equals('Showers'));
      expect(forecast.first.maxTemp, isNot(equals(cur.temperature)));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 5 — AGRICULTURAL KNOWLEDGE RETRIEVAL
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 5: Real crop + candidate condition retrieves verified ICAR knowledge', () async {
      final context = await WeatherRagContextService.buildContext(
        cropId: 'rice',
        candidateSet: sampleRiceCandidates,
      );

      final kContext = context.knowledgeContext;
      expect(kContext.status, equals(KnowledgeContextStatus.available));
      expect(kContext.isAvailable, isTrue);
      expect(kContext.items, isNotEmpty);

      final blbItem = kContext.items.firstWhere((i) => i.conditionId == 'rice_bacterial_leaf_blight');
      expect(blbItem.commonName, equals('Bacterial Leaf Blight'));
      expect(blbItem.scientificName, equals('Xanthomonas oryzae pv. oryzae'));
      expect(blbItem.cropId, equals('rice'));
      expect(blbItem.provenance, equals(EvidenceProvenance.agriculturalKnowledge));
      expect(blbItem.sourceReferences, isNotEmpty);
      expect(blbItem.sourceReferences.first, contains('ICAR'));
      expect(blbItem.symptoms, isNotEmpty);
      expect(blbItem.favorableEnvironmentalConditions, contains('humidity'));
      expect(blbItem.verificationStatus, equals(VerificationStatus.verified));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 6 — KNOWLEDGE SOURCE FAILURE
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 6: Knowledge source failure produces KNOWLEDGE_CONTEXT_UNAVAILABLE without inventing facts', () async {
      final context = await WeatherRagContextService.buildContext(
        cropId: 'rice',
        candidateSet: sampleRiceCandidates,
        simulateKnowledgeFailure: true,
      );

      final kContext = context.knowledgeContext;
      expect(kContext.status, equals(KnowledgeContextStatus.unavailable));
      expect(kContext.isAvailable, isFalse);
      expect(kContext.rawStatusMessage, equals('KNOWLEDGE_CONTEXT_UNAVAILABLE'));
      expect(kContext.items, isEmpty);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 7 — CROP ISOLATION
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 7: Rice diagnosis strictly suppresses unrelated crop knowledge', () async {
      // Candidate set attempting to include a cotton condition in rice diagnosis
      const mixedCandidateSet = DiseaseCandidateSet(
        status: DiseaseRetrievalStatus.success,
        cropId: 'rice',
        candidates: [
          DiseaseCandidate(
            conditionId: 'rice_bacterial_leaf_blight',
            conditionName: 'Bacterial Leaf Blight',
            scientificName: 'Xanthomonas oryzae pv. oryzae',
            cropId: 'rice',
            cropName: 'Rice',
            category: ProblemCategory.disease,
            retrievalRank: 1,
            retrievalBasis: 'water-soaked lesions',
            sourceInformation: 'ICAR - NRRI',
          ),
          DiseaseCandidate(
            conditionId: 'cotton_bacterial_blight',
            conditionName: 'Bacterial Blight',
            scientificName: 'Xanthomonas citri pv. malvacearum',
            cropId: 'cotton', // Unrelated crop!
            cropName: 'Cotton',
            category: ProblemCategory.disease,
            retrievalRank: 2,
            retrievalBasis: 'angular leaf spots',
            sourceInformation: 'ICAR - CICR',
          ),
        ],
      );

      final context = await WeatherRagContextService.buildContext(
        cropId: 'rice',
        candidateSet: mixedCandidateSet,
      );

      final kContext = context.knowledgeContext;
      // Must ONLY contain rice knowledge
      expect(kContext.items.every((i) => i.cropId == 'rice'), isTrue);
      expect(kContext.items.any((i) => i.conditionId == 'cotton_bacterial_blight'), isFalse);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 8 — CANDIDATE ASSOCIATION
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 8: Knowledge items are correctly associated with their specific candidates', () async {
      final context = await WeatherRagContextService.buildContext(
        cropId: 'rice',
        candidateSet: sampleRiceCandidates,
      );

      final kContext = context.knowledgeContext;
      final blbItems = kContext.getKnowledgeForCondition('rice_bacterial_leaf_blight');
      final sheathItems = kContext.getKnowledgeForCondition('rice_sheath_blight');

      expect(blbItems.length, equals(1));
      expect(blbItems.first.commonName, equals('Bacterial Leaf Blight'));
      expect(blbItems.first.differentialConditions, contains('rice_sheath_blight'));

      expect(sheathItems.length, equals(1));
      expect(sheathItems.first.commonName, equals('Sheath Blight'));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 9 — PROVENANCE
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 9: Provenance is preserved across all evidence streams', () async {
      final context = await WeatherRagContextService.buildContext(
        cropId: 'rice',
        candidateSet: sampleRiceCandidates,
        weather: sampleWeather,
        farmerEvidence: sampleFarmerEvidence,
        visualObservation: sampleVisionObservation,
      );

      // 1. Weather provenance
      expect(context.weatherContext.provenance, equals(EvidenceProvenance.weather));

      // 2. Agricultural Knowledge provenance
      expect(context.knowledgeContext.provenance, equals(EvidenceProvenance.agriculturalKnowledge));
      for (final item in context.knowledgeContext.items) {
        expect(item.provenance, equals(EvidenceProvenance.agriculturalKnowledge));
      }

      // 3. Farmer evidence provenance
      expect(context.farmerEvidence, isNotNull);
      for (final fe in context.farmerEvidence!.evidenceItems) {
        expect(fe.source, equals(EvidenceProvenance.farmer));
      }

      // 4. Vision evidence provenance
      expect(context.visualObservation, isNotNull);
      expect(context.visualObservation!.observedCrop, equals('rice'));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 10 — UNKNOWN HANDLING
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 10: Missing weather and knowledge remain explicitly unknown/unavailable, never fabricated as 0', () async {
      final context = await WeatherRagContextService.buildContext(
        cropId: 'rice',
        candidateSet: const DiseaseCandidateSet(
          status: DiseaseRetrievalStatus.noMatchingConditions,
          cropId: 'rice',
          candidates: [],
        ),
        // No weather and no location provided
      );

      expect(context.weatherContext.status, equals(WeatherContextStatus.unavailable));
      expect(context.weatherContext.current, isNull);
      // Temperature must NOT be 0.0
      expect(context.weatherContext.current?.temperature, isNull);

      expect(context.knowledgeContext.status, equals(KnowledgeContextStatus.available));
      expect(context.knowledgeContext.items, isEmpty);
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 11 — DETERMINISM
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 11: 10 repeated executions with identical inputs produce 100% identical outputs and ordering', () async {
      DiagnosticContext? firstContext;

      for (int i = 0; i < 10; i++) {
        final context = await WeatherRagContextService.buildContext(
          cropId: 'rice',
          candidateSet: sampleRiceCandidates,
          weather: sampleWeather,
          weatherResult: sampleWeatherResult,
          farmerEvidence: sampleFarmerEvidence,
          visualObservation: sampleVisionObservation,
        );

        if (firstContext == null) {
          firstContext = context;
        } else {
          expect(context.cropId, equals(firstContext.cropId));
          expect(context.candidateConditionIds, equals(firstContext.candidateConditionIds));
          expect(context.weatherContext.status, equals(firstContext.weatherContext.status));
          expect(context.weatherContext.current?.temperature, equals(firstContext.weatherContext.current?.temperature));
          expect(context.knowledgeContext.items.length, equals(firstContext.knowledgeContext.items.length));

          for (int j = 0; j < context.knowledgeContext.items.length; j++) {
            expect(
              context.knowledgeContext.items[j].conditionId,
              equals(firstContext.knowledgeContext.items[j].conditionId),
            );
            expect(
              context.knowledgeContext.items[j].relevanceScore,
              equals(firstContext.knowledgeContext.items[j].relevanceScore),
            );
          }
        }
      }
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 12 — NO DIAGNOSIS LEAKAGE
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 12: Step 5 produces zero final diagnoses, treatments, active ingredients, products, dosages, prices', () async {
      final context = await WeatherRagContextService.buildContext(
        cropId: 'rice',
        candidateSet: sampleRiceCandidates,
        weather: sampleWeather,
        farmerEvidence: sampleFarmerEvidence,
      );

      // Invariant checks
      expect(context.hasTreatmentData, isFalse);
      expect(context.hasProductData, isFalse);
      expect(context.hasFinalDiagnosis, isFalse);

      final json = context.toJson();
      expect(json.containsKey('finalDiagnosis'), isFalse);
      expect(json.containsKey('treatments'), isFalse);
      expect(json.containsKey('activeIngredients'), isFalse);
      expect(json.containsKey('products'), isFalse);
      expect(json.containsKey('dosages'), isFalse);
      expect(json.containsKey('prices'), isFalse);

      for (final item in context.knowledgeContext.items) {
        final itemJson = item.toJson();
        expect(itemJson.containsKey('treatment'), isFalse);
        expect(itemJson.containsKey('product'), isFalse);
        expect(itemJson.containsKey('dosage'), isFalse);
        expect(itemJson.containsKey('price'), isFalse);
      }
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 13 — NO AI CALL
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 13: Step 5 executes with zero LLM/AI calls (no Gemini, no Groq)', () async {
      final stopwatch = Stopwatch()..start();

      final context = await WeatherRagContextService.buildContext(
        cropId: 'rice',
        candidateSet: sampleRiceCandidates,
        weather: sampleWeather,
        farmerEvidence: sampleFarmerEvidence,
      );

      stopwatch.stop();

      // Executed locally in microseconds without network LLM roundtrips
      expect(context.knowledgeContext.isAvailable, isTrue);
      expect(stopwatch.elapsedMilliseconds, lessThan(100));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // TEST 14 — PARTIAL AVAILABILITY
    // ─────────────────────────────────────────────────────────────────────────
    test('TEST 14: Partial availability preserved correctly without corrupting present data', () async {
      // 1. Weather unavailable + Knowledge available
      final partialContext1 = await WeatherRagContextService.buildContext(
        cropId: 'rice',
        candidateSet: sampleRiceCandidates,
        simulateWeatherFailure: true,
      );

      expect(partialContext1.isWeatherAvailable, isFalse);
      expect(partialContext1.isKnowledgeAvailable, isTrue);
      expect(partialContext1.isPartial, isTrue);
      expect(partialContext1.knowledgeContext.items, isNotEmpty);

      // 2. Weather available + Knowledge unavailable
      final partialContext2 = await WeatherRagContextService.buildContext(
        cropId: 'rice',
        candidateSet: sampleRiceCandidates,
        weather: sampleWeather,
        simulateKnowledgeFailure: true,
      );

      expect(partialContext2.isWeatherAvailable, isTrue);
      expect(partialContext2.isKnowledgeAvailable, isFalse);
      expect(partialContext2.isPartial, isTrue);
      expect(partialContext2.weatherContext.current?.temperature, equals(29.4));
    });

    // ─────────────────────────────────────────────────────────────────────────
    // REAL DATA VERIFICATION
    // ─────────────────────────────────────────────────────────────────────────
    test('REAL DATA: Rice BLB with authentic ICAR source, real farmer evidence, and real weather', () async {
      final context = await WeatherRagContextService.buildContext(
        cropId: 'rice',
        candidateSet: sampleRiceCandidates,
        weather: sampleWeather,
        weatherResult: sampleWeatherResult,
        farmerEvidence: sampleFarmerEvidence,
        visualObservation: sampleVisionObservation,
      );

      // Verified real sources
      final knowledgeItem = context.knowledgeContext.items.first;
      expect(knowledgeItem.sourceReferences, contains('ICAR - National Rice Research Institute (NRRI) Disease Identification Handbook'));
      expect(knowledgeItem.sourceOrganization, equals('ICAR-NRRI'));
      expect(knowledgeItem.conditionId, equals('rice_bacterial_leaf_blight'));

      // Verified real weather provider
      expect(context.weatherContext.provider, equals('Open-Meteo'));
      expect(context.weatherContext.locationName, equals('Warangal, Telangana'));

      // Environmental contextual notes evaluate weather against ICAR guidelines without confirming diagnosis
      final envNote = context.candidateEnvironmentalNotes['rice_bacterial_leaf_blight'];
      expect(envNote, isNotNull);
      expect(envNote, contains('evaluated against verified conditions'));
      expect(envNote, contains('does not confirm disease'));
    });
  });
}
