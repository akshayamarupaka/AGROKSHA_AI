// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Dataset Registry Service
// Central coordinator for discovering, registering, and retrieving dataset manifests.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:convert';
import 'dart:io';
import '../models/dataset_manifest.dart';
import '../models/dataset_image_record.dart';
import '../repositories/vision_dataset_repository.dart';

class DatasetRegistryService {
  DatasetRegistryService._();

  static List<DatasetManifest> listDatasets() {
    return VisionDatasetRepository.getAllManifests();
  }

  static DatasetManifest? getDataset(String datasetId) {
    return VisionDatasetRepository.getManifest(datasetId);
  }

  /// Loads image records from a dataset manifest JSON file if available
  static Future<List<DatasetImageRecord>> loadRecords(String manifestPath) async {
    final file = File(manifestPath);
    if (!file.existsSync()) return [];

    try {
      final content = await file.readAsString();
      final data = jsonDecode(content);
      if (data is Map<String, dynamic> && data['records'] is List) {
        final recordsList = data['records'] as List;
        return recordsList
            .map((r) => DatasetImageRecord.fromJson(r as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      return [];
    }
    return [];
  }
}
