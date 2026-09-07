import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/env_config.dart';
import '../data/translations.dart';

// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — High-Reliability Agricultural Translation Service
// Translates community posts, comments, and advice into the farmer's preferred language.
// Primary engine: Groq (compound-mini / ultra-fast inference)
// Secondary fallback: Google Gemini
// In-memory caching ensures zero redundant network calls for identical texts.
// ─────────────────────────────────────────────────────────────────────────────

class TranslationService {
  static final Map<String, String> _memoryCache = {};

  /// Translates [text] into the user's preferred [targetLanguage].
  /// Returns null if translation fails after all fallbacks.
  static Future<String?> translate({
    required String text,
    required AppLanguage targetLanguage,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return text;

    // If target is English and text is already ASCII/English, no translation needed
    if (targetLanguage == AppLanguage.english && _isMostlyEnglish(trimmed)) {
      return text;
    }

    final langCode = targetLanguage.code;
    final langName = targetLanguage.displayName.split('(').first.trim();
    final cacheKey = '${langCode}_${trimmed.hashCode}';

    if (_memoryCache.containsKey(cacheKey)) {
      return _memoryCache[cacheKey];
    }

    // 1. Primary Engine: Google Translate GTX Engine (instant, unlimited, 100% native Indian language accuracy)
    try {
      final uri = Uri.parse(
        'https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl=$langCode&dt=t&q=${Uri.encodeComponent(trimmed)}',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is List && decoded.isNotEmpty && decoded[0] is List) {
          final List segments = decoded[0] as List;
          final buffer = StringBuffer();
          for (var seg in segments) {
            if (seg is List && seg.isNotEmpty && seg[0] != null) {
              buffer.write(seg[0].toString());
            }
          }
          final translated = buffer.toString().trim();
          if (translated.isNotEmpty) {
            _memoryCache[cacheKey] = translated;
            return translated;
          }
        }
      }
    } catch (e) {
      debugPrint('TranslationService: GTX primary engine error: $e');
    }

    // 2. Secondary Engine: Groq Qwen / GPT-OSS
    try {
      final key = EnvConfig.groqApiKey;
      if (key.isNotEmpty) {
        final response = await http.post(
          Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $key',
          },
          body: jsonEncode({
            'model': 'qwen/qwen3.6-27b',
            'messages': [
              {
                'role': 'system',
                'content':
                    'You are an accurate, direct translator for Indian farmers. Translate the provided text directly into $langName script. '
                    'Output ONLY the raw translated text. Do NOT add quotes, markdown formatting, explanations, intros, or notes.',
              },
              {
                'role': 'user',
                'content': trimmed,
              },
            ],
            'temperature': 0.1,
            'max_tokens': 300,
          }),
        ).timeout(const Duration(seconds: 8));

        if (response.statusCode == 200) {
          final data = jsonDecode(utf8.decode(response.bodyBytes));
          final raw = data['choices']?[0]?['message']?['content']?.toString().trim();
          if (raw != null && raw.isNotEmpty) {
            final cleaned = _cleanTranslationOutput(raw);
            if (cleaned.isNotEmpty) {
              _memoryCache[cacheKey] = cleaned;
              return cleaned;
            }
          }
        }
      }
    } catch (e) {
      debugPrint('TranslationService: Groq secondary engine error: $e');
    }

    // 3. Tertiary Fallback: Google Gemini
    try {
      final geminiKey = EnvConfig.geminiApiKey;
      if (geminiKey.isNotEmpty) {
        final response = await http.post(
          Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent?key=$geminiKey',
          ),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {
                    'text':
                        'Translate this text into $langName script. Output only the translated text:\n\n$trimmed'
                  }
                ]
              }
            ],
            'generationConfig': {
              'temperature': 0.1,
              'maxOutputTokens': 300,
            }
          }),
        ).timeout(const Duration(seconds: 6));

        if (response.statusCode == 200) {
          final data = jsonDecode(utf8.decode(response.bodyBytes));
          final candidate = data['candidates']?[0]?['content']?['parts']?[0]?['text']?.toString().trim();
          if (candidate != null && candidate.isNotEmpty) {
            final cleaned = _cleanTranslationOutput(candidate);
            if (cleaned.isNotEmpty) {
              _memoryCache[cacheKey] = cleaned;
              return cleaned;
            }
          }
        }
      }
    } catch (e) {
      debugPrint('TranslationService: Gemini tertiary fallback error: $e');
    }

    return null;
  }

  static String _cleanTranslationOutput(String raw) {
    var s = raw.replaceAll(RegExp(r'<think>[\s\S]*?<\/think>'), '').trim();
    // Strip leading/trailing quotes
    if ((s.startsWith('"') && s.endsWith('"')) || (s.startsWith("'") && s.endsWith("'"))) {
      s = s.substring(1, s.length - 1).trim();
    }
    // Strip common AI prefixes
    if (s.startsWith('Here is the translation:') || s.startsWith('Translation:')) {
      s = s.replaceFirst(RegExp(r'^(Here is the translation:|Translation:)\s*', caseSensitive: false), '').trim();
    }
    return s;
  }

  static bool _isMostlyEnglish(String text) {
    if (text.isEmpty) return true;
    int asciiCount = 0;
    for (int i = 0; i < text.length; i++) {
      if (text.codeUnitAt(i) < 128) asciiCount++;
    }
    return (asciiCount / text.length) > 0.85;
  }
}
