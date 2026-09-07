// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Vision Observer Service (Test 6 Deterministic)
// Pure visual symptom perception using Gemini Vision.
// STRICT INVARIANTS:
// 1. Deterministic perceptual snapshot: Same image SHA-256 + expected crop produces identical visual observation.
// 2. Temperature set to 0.0 for maximum consistency.
// 3. Pure physical observation only (color, shape, distribution, organ, visible markers).
// 4. Never asserts biological causation or mechanism in symptom_pattern.
// 5. Never invents chemical treatments, products, or dosages.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../config/env_config.dart';
import '../../../utils/logger.dart';
import '../models/evidence_types.dart';
import '../models/visual_observation.dart';

class VisionObserverService {
  final String? _apiKey;
  static final Map<String, VisualObservation> _perceptualCache = {};
  static const int _maxCacheEntries = 50;
  static const Duration requestTimeout = Duration(seconds: 60);

  VisionObserverService({String? apiKey}) : _apiKey = apiKey;

  String get _effectiveApiKey => _apiKey ?? EnvConfig.geminiApiKey;

  /// Clear in-memory perceptual cache (useful for testing or resetting session state)
  static void clearCache() => _perceptualCache.clear();

  /// Generate deterministic fingerprint for the image and expected crop
  static String computeFingerprint(List<int> bytes, String? expectedCrop) {
    final imageHash = sha256.convert(bytes).toString();
    final cropStr = expectedCrop?.toLowerCase().trim() ?? 'unknown';
    return '${imageHash}_$cropStr';
  }

  /// Analyze the image strictly for observable visual symptoms and botanical identification.
  Future<VisualObservation> observeImage({
    required File imageFile,
    String? expectedCrop,
  }) async {
    final key = _effectiveApiKey;
    if (key.isEmpty || key.startsWith('placeholder')) {
      AppLogger.warning('VisionObserverService: Gemini key not configured for live vision.', tag: 'VISION');
      return const VisualObservation(
        plantPresence: PlantPresence.uncertain,
        detectedSubject: 'Unknown (API Key Missing)',
        cropVerification: CropVerification.uncertainCrop,
        symptomStatus: SymptomStatus.uncertain,
        plantOrgan: PlantOrgan.unknown,
        isApiSuccess: false,
        apiErrorMessage: 'AI Vision perception service is not configured. Please verify your API credentials.',
        visualCandidateNames: [],
      );
    }

    try {
      final imageBytes = await imageFile.readAsBytes();
      final fingerprint = computeFingerprint(imageBytes, expectedCrop);

      // Deterministic Cache Hit
      if (_perceptualCache.containsKey(fingerprint)) {
        AppLogger.info('VisionObserverService: Perceptual snapshot cache hit for [$fingerprint]', tag: 'VISION');
        return _perceptualCache[fingerprint]!;
      }

      AppLogger.info('VISION image payload: ${imageBytes.length} bytes', tag: 'VISION');

      final mimeType = _getMimeType(imageFile.path);

      final promptText = '''
You are an objective, honest agricultural visual observer for Indian field crops.
Analyze the provided photo and extract ONLY what is physically visible.

CORE-8 SUPPORTED CROPS:
- Rice / Paddy
- Cotton
- Chilli
- Groundnut
- Maize
- Tomato
- Potato
- Soybean

USER CONTEXT:
The farmer selected the context: "${expectedCrop ?? 'Unknown'}".
NOTE: Use this ONLY as a hint. If the image is a person, animal, vehicle, food, landscape, building, or non-plant object, or a DIFFERENT crop (e.g. wheat, sugarcane, mango, rose), report the ACTUAL visible subject.

CRITICAL OBSERVATION INSTRUCTIONS:
1. Check if an agricultural plant or crop is visible. If the photo is a dog, cat, human, vehicle, room, street, dish, or non-botanical object, set "plant_presence": "PLANT_NOT_DETECTED", "is_plant": false, and "possible_conditions": [].
2. If a plant is present, determine if it is one of the CORE-8 crops listed above. If it is an unsupported crop or ornamental plant, set "crop_verification": "UNSUPPORTED_CROP" and "possible_conditions": [].
3. Check if the plant appears healthy. If leaves/stems look normal and green without disease spots or pest feeding, set "symptom_status": "HEALTHY_APPEARANCE", "has_visual_damage": false, and "possible_conditions": [].
4. If the symptoms or plant features are ambiguous or blurry, set "symptom_status": "UNCERTAIN" and "possible_conditions": [].
5. In "symptom_pattern", describe PURE PHYSICAL OBSERVATIONS (color, shape, margins, pattern, folding, streaks, spots, feeding marks) WITHOUT asserting biological causation or mechanism (e.g. describe as "Longitudinal translucent whitish streaks parallel to the leaf veins, consistent with surface scraping damage" instead of asserting "caused by scraping of chlorophyll").
6. ONLY if there are clear abnormal lesions, discoloration, rotting, wilting, or insect damage on a supported Core-8 crop, list 1-3 candidate condition names in "possible_conditions".
   DIFFERENTIAL DIAGNOSTIC GUIDANCE FOR RICE / PADDY:
   - Bacterial Leaf Streak (BLS): Interveinal linear parallel streaks strictly delimited between leaf veins; narrow elongated reddish-brown, yellow-brown or translucent stripes; amber/yellowish bacterial beads/exudate droplets may be visible. If lesions are parallel linear streaks confined between veins, prioritize "Bacterial Leaf Streak".
   - Brown Spot: Discrete circular, oval, or sesame-seed-shaped spots with dark reddish-brown margins and grayish/light-brown centers scattered across the leaf blade (spots cross veins, NOT parallel linear streaks).
   - Rice Blast: Spindle-shaped or diamond-shaped lesions with pointed tapering ends, greyish center, and brown margins.
   - Bacterial Leaf Blight (BLB): Lesions start at leaf tips or leaf margins with wavy/undulating margins, progressing downwards causing extensive blighting.
   - Sheath Blight: Snake-skin or banded irregular greenish-grey water-soaked patches on leaf sheaths near the waterline.
   - Rice Hispa / Leaf Folder: Whitish parallel scratch/scrape lines or longitudinal leaf rolling.
7. NEVER recommend any chemicals, pesticides, active ingredients, brand names, dosages, or application schedules. AGROKSHA downstream stages perform contextual reasoning and deterministic regulatory validation.

Return ONLY a JSON object with this exact schema:
{
  "is_plant": true/false,
  "plant_presence": "PLANT_PRESENT|PLANT_NOT_DETECTED|UNCERTAIN",
  "detected_subject": "e.g. dog, building, rice crop, cotton plant, wheat, tomato leaf",
  "observed_crop": "rice|cotton|chilli|groundnut|maize|tomato|potato|soybean|other|none|unknown",
  "crop_verification": "SUPPORTED_CROP|UNSUPPORTED_CROP|UNCERTAIN_CROP",
  "symptom_status": "HEALTHY_APPEARANCE|VISIBLE_ABNORMALITY|UNCERTAIN",
  "plant_organ": "leaf|stem|fruit|panicleEar|rootCollar|wholePlant|unknown",
  "lesion_shape": "description of lesions/streaks or 'none'",
  "lesion_color": "description of colors (e.g. whitish, straw-yellow) or 'none'",
  "lesion_distribution": "where symptoms appear or 'none'",
  "pest_markers": ["list of visible pests, folds, webs, frass, or empty list"],
  "symptom_pattern": "concise description of visible physical symptoms without asserting biological mechanism",
  "possible_conditions": ["list of candidate condition names ONLY IF visible abnormality on supported crop"],
  "image_quality_notes": "clarity, lighting, or focus remarks",
  "uncertainty_notes": "any ambiguities in the image",
  "has_visual_damage": true/false
}
''';

      final content = [
        Content.multi([
          TextPart(promptText),
          DataPart(mimeType, imageBytes),
        ]),
      ];

      String? text;
      const candidateModels = ['gemini-flash-latest', 'gemini-3.7-flash', 'gemini-3.5-flash'];
      for (final modelName in candidateModels) {
        try {
          AppLogger.info('VISION request started for model: $modelName', tag: 'VISION');
          final model = GenerativeModel(
            model: modelName,
            apiKey: key,
            generationConfig: GenerationConfig(
              responseMimeType: 'application/json',
              temperature: 0.0, // Strictly deterministic
            ),
          );
          final stopwatch = Stopwatch()..start();
          final response = await model.generateContent(content).timeout(
            requestTimeout,
            onTimeout: () {
              stopwatch.stop();
              AppLogger.warning(
                'VISION request timed out after ${stopwatch.elapsedMilliseconds} ms for $modelName',
                tag: 'VISION',
              );
              throw TimeoutException('AI Vision perception service timed out after 60 seconds.');
            },
          );
          stopwatch.stop();
          AppLogger.info(
            'VISION request completed in ${stopwatch.elapsedMilliseconds} ms for $modelName',
            tag: 'VISION',
          );
          text = response.text;
          if (text != null && text.trim().isNotEmpty) {
            break;
          }
        } catch (e) {
          AppLogger.warning('VisionObserverService failed on $modelName: $e', tag: 'VISION');
          if (modelName == candidateModels.last) {
            rethrow;
          }
        }
      }

      if (text == null || text.trim().isEmpty) {
        return const VisualObservation(
          plantPresence: PlantPresence.uncertain,
          detectedSubject: 'Empty AI Response',
          cropVerification: CropVerification.uncertainCrop,
          symptomStatus: SymptomStatus.uncertain,
          plantOrgan: PlantOrgan.unknown,
          isApiSuccess: false,
          apiErrorMessage: 'Unable to analyze image content. Please try again with a clearer photo.',
          visualCandidateNames: [],
        );
      }

      final Map<String, dynamic> jsonMap = jsonDecode(text);
      final obs = VisualObservation.fromJson(jsonMap);

      // Cache the deterministic observation with FIFO cap
      if (_perceptualCache.length >= _maxCacheEntries) {
        _perceptualCache.remove(_perceptualCache.keys.first);
      }
      _perceptualCache[fingerprint] = obs;
      return obs;
    } on TimeoutException catch (e) {
      AppLogger.warning('VisionObserverService timeout: $e', tag: 'VISION');
      return const VisualObservation(
        plantPresence: PlantPresence.uncertain,
        detectedSubject: 'Timeout / Analysis Error',
        cropVerification: CropVerification.uncertainCrop,
        symptomStatus: SymptomStatus.uncertain,
        plantOrgan: PlantOrgan.unknown,
        isApiSuccess: false,
        apiErrorMessage: 'The vision analysis timed out. Please check your network connection and try again.',
        visualCandidateNames: [],
      );
    } catch (e, stack) {
      final safeError = _sanitizeErrorMessage(e.toString(), key);
      AppLogger.warning('VisionObserverService error: $safeError', tag: 'VISION');
      AppLogger.error('Vision stack: $stack', tag: 'VISION');
      return const VisualObservation(
        plantPresence: PlantPresence.uncertain,
        detectedSubject: 'Network / Analysis Error',
        cropVerification: CropVerification.uncertainCrop,
        symptomStatus: SymptomStatus.uncertain,
        plantOrgan: PlantOrgan.unknown,
        isApiSuccess: false,
        apiErrorMessage: 'Could not connect to the vision analysis service. Please check your internet connection.',
        visualCandidateNames: [],
      );
    }
  }

  static String _sanitizeErrorMessage(String raw, String? key) {
    var sanitized = raw;
    if (key != null && key.isNotEmpty && key.length > 5) {
      sanitized = sanitized.replaceAll(key, '[REDACTED_API_KEY]');
    }
    sanitized = sanitized.replaceAll(RegExp(r'key=[a-zA-Z0-9_\-]+'), 'key=[REDACTED]');
    return sanitized;
  }

  static String _getMimeType(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }
}
