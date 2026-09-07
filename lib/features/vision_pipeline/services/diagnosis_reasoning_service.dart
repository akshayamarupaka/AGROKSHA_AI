// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Diagnosis Reasoning Service (Groq LLM Reasoning)
// Fast, grounded agricultural reasoning integrating visual perception, farmer
// questionnaire, live weather, and RAG knowledge.
// STRICT INVARIANTS:
// 1. Groq is the structured reasoning engine, NOT a fallback API.
// 2. Groq suggests candidate active ingredients, but AI output NEVER becomes a verified
//    treatment directly; all suggestions are strictly validated by TreatmentValidationService.
// 3. Management guidance and precautions are grounded in scientific agronomy.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../config/env_config.dart';
import '../../../models/models.dart';
import '../models/visual_observation.dart';

class DiagnosisReasoningResult {
  final String? candidateActiveIngredient;
  final String managementGuidance;
  final String precautions;
  final List<String> whyIdentifiedPoints;
  final String? weatherRelevance;

  const DiagnosisReasoningResult({
    this.candidateActiveIngredient,
    required this.managementGuidance,
    required this.precautions,
    this.whyIdentifiedPoints = const [],
    this.weatherRelevance,
  });
}

class DiagnosisReasoningService {
  DiagnosisReasoningService._();

  static const String _groqUrl = 'https://api.groq.com/openai/v1/chat/completions';
  static const String _model = 'llama-3.3-70b-versatile';

  /// Execute structured reasoning on field evidence
  static Future<DiagnosisReasoningResult> reasonOnEvidence({
    required String cropName,
    required String conditionName,
    required VisualObservation observation,
    required String ragContext,
    WeatherModel? weather,
    Map<String, String>? farmerAnswers,
  }) async {
    final apiKey = EnvConfig.groqApiKey;

    // Fallback baseline in case API is unavailable or offline
    final defaultResult = _buildBaselineReasoning(
      cropName: cropName,
      conditionName: conditionName,
      observation: observation,
      weather: weather,
      farmerAnswers: farmerAnswers,
    );

    if (apiKey.isEmpty || apiKey.startsWith('placeholder')) {
      return defaultResult;
    }

    try {
      final prompt = '''
You are the AGROKSHA AI Agronomic Reasoning Engine.
Analyze the following multi-factor field diagnostic evidence and provide structured agricultural management reasoning.

CROP: $cropName
RESOLVED CONDITION: $conditionName

VISUAL OBSERVATION FROM FIELD PHOTO:
- Symptom pattern: ${observation.symptomPattern}
- Lesion shape: ${observation.lesionShape}
- Lesion color: ${observation.lesionColor}
- Visible pest markers: ${observation.pestMarkers.join(', ')}

FARMER QUESTIONNAIRE CONFIRMATIONS:
${farmerAnswers != null && farmerAnswers.isNotEmpty ? farmerAnswers.entries.map((e) => '• Question ${e.key}: Answer ${e.value}').join('\n') : '• No additional farmer answers'}

WEATHER CONTEXT:
${weather != null ? '• Temp: ${weather.temperature}°C, Humidity: ${weather.humidity}%, Rain Chance: ${weather.rainChance}%' : '• Weather context unavailable'}

VERIFIED RAG AGRONOMIC EVIDENCE:
$ragContext

INSTRUCTIONS:
1. Suggest 1 primary standard recommended active ingredient / chemical molecule for this condition based ONLY on authoritative Indian agronomic recommendations (e.g. "Tricyclazole 75% WP", "Chlorantraniliprole 18.5% SC", "Mancozeb 75% WP", "Hexaconazole 5% SC"). Do NOT include commercial product brand names.
2. Provide practical, sustainable agricultural management guidance (cultural, biological, and preventive practices).
3. Provide essential safety precautions for handling and field application.
4. Summarize 2-3 concise bullet points on why this condition was identified based on visual symptoms and farmer evidence.
5. If weather is relevant (high humidity, rain, temperature), explain its agronomic relevance concisely.

Return ONLY a valid JSON object matching this schema:
{
  "candidate_active_ingredient": "standard active ingredient or null",
  "management_guidance": "actionable agronomic and cultural guidance",
  "precautions": "field application safety precautions",
  "why_identified_points": ["bullet 1", "bullet 2"],
  "weather_relevance": "weather comment or null"
}
''';

      final response = await http.post(
        Uri.parse(_groqUrl),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': _model,
          'messages': [
            {'role': 'user', 'content': prompt},
          ],
          'temperature': 0.1,
          'response_format': {'type': 'json_object'},
        }),
      ).timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices']?[0]?['message']?['content'];
        if (content != null) {
          final parsed = jsonDecode(content) as Map<String, dynamic>;

          final active = parsed['candidate_active_ingredient']?.toString();
          final guidance = parsed['management_guidance']?.toString();
          final safety = parsed['precautions']?.toString();
          final points = (parsed['why_identified_points'] as List?)
                  ?.map((e) => e.toString())
                  .toList() ??
              defaultResult.whyIdentifiedPoints;
          final weatherRel = parsed['weather_relevance']?.toString();

          return DiagnosisReasoningResult(
            candidateActiveIngredient: (active != null && active.isNotEmpty && active != 'null') ? active : defaultResult.candidateActiveIngredient,
            managementGuidance: (guidance != null && guidance.isNotEmpty) ? guidance : defaultResult.managementGuidance,
            precautions: (safety != null && safety.isNotEmpty) ? safety : defaultResult.precautions,
            whyIdentifiedPoints: points.isNotEmpty ? points : defaultResult.whyIdentifiedPoints,
            weatherRelevance: weatherRel ?? defaultResult.weatherRelevance,
          );
        }
      }
    } catch (_) {}

    return defaultResult;
  }

  static DiagnosisReasoningResult _buildBaselineReasoning({
    required String cropName,
    required String conditionName,
    required VisualObservation observation,
    WeatherModel? weather,
    Map<String, String>? farmerAnswers,
  }) {
    final points = <String>[];
    if (observation.symptomPattern.isNotEmpty) {
      points.add('Visual observation revealed ${observation.symptomPattern.toLowerCase()}.');
    }
    if (observation.lesionShape.isNotEmpty && observation.lesionShape != 'none') {
      points.add('Lesion morphology indicated ${observation.lesionShape} discoloration.');
    }
    if (farmerAnswers != null && farmerAnswers.isNotEmpty) {
      points.add('Farmer questionnaire corroborated active field symptoms.');
    }

    String? weatherRel;
    if (weather != null && weather.humidity > 80) {
      weatherRel = 'High ambient humidity (${weather.humidity.toStringAsFixed(0)}%) creates favorable conditions for fungal/bacterial spread.';
    }

    return DiagnosisReasoningResult(
      candidateActiveIngredient: null,
      managementGuidance: 'Ensure proper field sanitation, remove diseased plant debris, optimize irrigation to avoid standing water, and monitor adjacent plants.',
      precautions: 'Wear protective gear during application. Avoid spraying during midday heat or windy periods. Follow pre-harvest interval recommendations.',
      whyIdentifiedPoints: points.isNotEmpty ? points : ['Visual abnormalities matched diagnostic criteria for $conditionName.'],
      weatherRelevance: weatherRel,
    );
  }
}
