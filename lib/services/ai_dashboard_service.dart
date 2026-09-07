import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/env_config.dart';
import '../models/models.dart';

class AIDashboardService {
  static Future<String?> _fetchFromGroq(String prompt) async {
    final apiKey = EnvConfig.groqApiKey;
    if (apiKey.isEmpty) return null;
    
    try {
      final response = await http.post(
        Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'groq/compound-mini',
          'messages': [
            {'role': 'system', 'content': 'You are an agricultural AI. Always respond strictly with valid JSON.'},
            {'role': 'user', 'content': prompt}
          ],
          'temperature': 0.3,
          'response_format': {'type': 'json_object'},
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data['choices']?[0]?['message']?['content']?.toString().trim();
      } else {
        debugPrint('Groq API Error: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Groq Exception: $e');
      return null;
    }
  }

  static Future<List<CropRiskModel>> fetchCropRisks({
    required String location,
    required String currentCrop,
    required WeatherModel? weather,
  }) async {
    final temp = weather?.temperature.toStringAsFixed(1) ?? '30';
    final hum = weather?.humidity.toStringAsFixed(0) ?? '70';
    final cond = weather?.condition ?? 'Normal';

    final prompt = '''
Analyze crop disease/pest risks in India for location: $location.
Current primary crop is $currentCrop. Current weather temperature is ${temp}°C, humidity is ${hum}%, condition is $cond.
Provide risk level assessments for 5 major Indian crops: Paddy, Cotton, Maize, Groundnut, Chilli.
Respond with a valid JSON object matching this schema:
{
  "data": [
    {
      "crop_name": "Crop Name (e.g. Paddy)",
      "crop_emoji": "Crop Emoji (e.g. 🌾)",
      "risk_level": "High | Medium | Low | None",
      "risk_percentage": 20,
      "description": "Short explanation of the specific risk based on weather"
    }
  ]
}
''';

    final text = await _fetchFromGroq(prompt);
    if (text == null || text.isEmpty) return [];

    try {
      final decoded = jsonDecode(text);
      final List<dynamic> list = decoded['data'] ?? [];
      return list.map((item) {
        final riskStr = (item['risk_level'] ?? 'Low').toString().toLowerCase();
        RiskLevel rLevel = RiskLevel.low;
        if (riskStr.contains('high') || riskStr.contains('critical')) rLevel = RiskLevel.high;
        else if (riskStr.contains('med') || riskStr.contains('mod')) rLevel = RiskLevel.medium;
        else if (riskStr.contains('none')) rLevel = RiskLevel.none;

        return CropRiskModel(
          cropName: item['crop_name']?.toString() ?? 'Paddy',
          cropEmoji: item['crop_emoji']?.toString() ?? '🌾',
          riskLevel: rLevel,
          riskPercentage: (item['risk_percentage'] as num? ?? 20).toDouble(),
          description: item['description']?.toString() ?? '',
        );
      }).toList();
    } catch (e) {
      debugPrint('AIDashboardService: fetchCropRisks error: $e');
      return [];
    }
  }
  
  static Future<FarmerSuggestion?> fetchAiSuggestion({
    required String location,
    required String currentCrop,
    required WeatherModel? weather,
  }) async {
    final temp = weather?.temperature.toStringAsFixed(1) ?? '30';
    final hum = weather?.humidity.toStringAsFixed(0) ?? '70';
    final rain = weather?.rainChance.toStringAsFixed(0) ?? '0';

    final prompt = '''
Provide a personalized smart suggestion or action warning for a farmer in India.
Location: $location. Crop: $currentCrop. Temperature: ${temp}°C. Humidity: ${hum}%. Rain chance: ${rain}%.
Respond with a valid JSON object matching this schema:
{
  "type": "sowing | irrigation | pesticide | harvest | weather | market",
  "title_en": "Short suggestion title in English",
  "title_te": "Suggestion title in Telugu script",
  "title_hi": "Suggestion title in Hindi script",
  "description_en": "Brief description in English",
  "description_te": "Brief description in Telugu script",
  "description_hi": "Brief description in Hindi script"
}
''';

    final text = await _fetchFromGroq(prompt);
    if (text == null || text.isEmpty) return null;

    try {
      final decoded = jsonDecode(text);
      final typeStr = (decoded['type'] ?? 'weather').toString().toLowerCase();
      SuggestionType sType = SuggestionType.weather;
      if (typeStr.contains('sow')) sType = SuggestionType.sowing;
      else if (typeStr.contains('irrig')) sType = SuggestionType.irrigation;
      else if (typeStr.contains('pest')) sType = SuggestionType.pesticide;
      else if (typeStr.contains('harv')) sType = SuggestionType.harvest;
      else if (typeStr.contains('mark')) sType = SuggestionType.market;

      return FarmerSuggestion(
        titleEn: decoded['title_en']?.toString() ?? 'Agri suggestion',
        titleTe: decoded['title_te']?.toString() ?? '',
        titleHi: decoded['title_hi']?.toString() ?? '',
        descriptionEn: decoded['description_en']?.toString() ?? '',
        descriptionTe: decoded['description_te']?.toString() ?? '',
        descriptionHi: decoded['description_hi']?.toString() ?? '',
        type: sType,
      );
    } catch (e) {
      debugPrint('AIDashboardService: fetchAiSuggestion error: $e');
      return null;
    }
  }

  static Future<DailyCareTip?> fetchAiCareTip({
    required String location,
    required String currentCrop,
    required WeatherModel? weather,
  }) async {
    final temp = weather?.temperature.toStringAsFixed(1) ?? '30';
    final cond = weather?.condition ?? 'Normal';

    final prompt = '''
Provide a daily care tip or best practice advice for an Indian farmer.
Location: $location. Crop: $currentCrop. Weather: ${temp}°C and $cond.
Respond with a valid JSON object matching this schema:
{
  "emoji": "Single emoji suited for this tip",
  "title": "Short title in English",
  "message": "Care tip message in English (1-2 sentences)",
  "category": "watering | fertilizer | pest | weather | harvest"
}
''';

    final text = await _fetchFromGroq(prompt);
    if (text == null || text.isEmpty) return null;

    try {
      final decoded = jsonDecode(text);
      return DailyCareTip(
        emoji: decoded['emoji']?.toString() ?? '🌱',
        title: decoded['title']?.toString() ?? 'Care Tip',
        message: decoded['message']?.toString() ?? '',
        category: decoded['category']?.toString() ?? 'weather',
      );
    } catch (e) {
      debugPrint('AIDashboardService: fetchAiCareTip error: $e');
      return null;
    }
  }

  static Future<List<CropRecommendation>> fetchCropRecommendations({
    required String soilType,
    required String season,
  }) async {
    final prompt = '''
Recommend 3 highly suitable crops for cultivation in India.
Soil Type: $soilType. Season: $season.
Respond with a valid JSON object matching this schema:
{
  "data": [
    {
      "crop_name": "Crop Name (e.g. Wheat)",
      "crop_emoji": "Crop Emoji (e.g. 🌾)",
      "risk_level": "High | Medium | Low | None",
      "risk_percentage": 20,
      "suitability_note": "Detailed reason why this crop is highly suited",
      "benefits": ["Benefit 1", "Benefit 2", "Benefit 3"]
    }
  ]
}
''';

    final text = await _fetchFromGroq(prompt);
    if (text == null || text.isEmpty) return [];

    try {
      final decoded = jsonDecode(text);
      final List<dynamic> list = decoded['data'] ?? [];
      return list.map((item) {
        final riskStr = (item['risk_level'] ?? 'Low').toString().toLowerCase();
        RiskLevel rLevel = RiskLevel.low;
        if (riskStr.contains('high') || riskStr.contains('critical')) rLevel = RiskLevel.high;
        else if (riskStr.contains('med') || riskStr.contains('mod')) rLevel = RiskLevel.medium;
        else if (riskStr.contains('none')) rLevel = RiskLevel.none;

        return CropRecommendation(
          cropName: item['crop_name']?.toString() ?? 'Rice',
          cropEmoji: item['crop_emoji']?.toString() ?? '🌾',
          riskLevel: rLevel,
          riskPercentage: (item['risk_percentage'] as num? ?? 20).toDouble(),
          suitabilityNote: item['suitability_note']?.toString() ?? '',
          benefits: (item['benefits'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
        );
      }).toList();
    } catch (e) {
      debugPrint('AIDashboardService: fetchCropRecommendations error: $e');
      return [];
    }
  }
}
