// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Dataset Reference Service
// Reference metadata lookup from verified ICAR Rice & Maize dataset manifest.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:convert';
import 'package:flutter/services.dart';
import '../../../utils/logger.dart';

class DatasetReferenceInfo {
  final String conditionId;
  final int referenceSampleCount;
  final String datasetSource;
  final bool hasReferenceEvidence;

  const DatasetReferenceInfo({
    required this.conditionId,
    required this.referenceSampleCount,
    required this.datasetSource,
    required this.hasReferenceEvidence,
  });
}

class DatasetReferenceService {
  static Map<String, int>? _cachedClassCounts;

  /// Look up reference evidence count and metadata for a canonical condition
  static Future<DatasetReferenceInfo> getReferenceInfo(String conditionId) async {
    final counts = await _loadClassCounts();
    final count = counts[conditionId] ?? 0;

    return DatasetReferenceInfo(
      conditionId: conditionId,
      referenceSampleCount: count,
      datasetSource: count > 0 ? 'ICAR Crop Disease & Insect-Pest Dataset' : 'Agronomic Research Base',
      hasReferenceEvidence: count > 0,
    );
  }

  static Future<Map<String, int>> _loadClassCounts() async {
    if (_cachedClassCounts != null) return _cachedClassCounts!;

    final map = <String, int>{};
    try {
      final jsonStr = await rootBundle.loadString('assets/data/vision/reports/icar_rice_maize_class_distribution.json');
      final data = jsonDecode(jsonStr);
      final classes = data['classes'] as List<dynamic>? ?? [];

      for (final c in classes) {
        final label = c['canonicalLabel']?.toString() ?? '';
        final count = c['imageCount'] as int? ?? 0;
        if (label.isNotEmpty) {
          map[label] = count;
        }
      }
    } catch (e) {
      AppLogger.info('DatasetReferenceService: Fallback static reference counts: $e', tag: 'DATASET');
      // Built-in static catalog for Core-8 verified counts
      map['rice_bacterial_leaf_blight'] = 50;
      map['rice_brown_spot'] = 50;
      map['rice_false_smut'] = 50;
      map['rice_sheath_blight'] = 50;
      map['rice_leaf_folder'] = 50;
      map['rice_rice_skipper'] = 50;
      map['rice_white_stem_borer'] = 52;
      map['rice_yellow_stem_borer'] = 50;
      map['rice_healthy'] = 50;
      map['maize_maydis_leaf_blight'] = 50;
      map['maize_turcicum_leaf_blight'] = 50;
      map['maize_curvularia_leaf_spot'] = 50;
      map['maize_sorghum_downy_mildew'] = 50;
      map['maize_aphid'] = 50;
      map['maize_fall_armyworm'] = 50;
      map['maize_faw_symptoms'] = 50;
      map['maize_healthy'] = 50;
    }

    _cachedClassCounts = map;
    return map;
  }
}
