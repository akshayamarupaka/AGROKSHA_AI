import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:agrokshaai/features/dataset_engineering/canonical_condition_registry.dart';
import 'package:agrokshaai/features/dataset_engineering/dataset_label_normalizer.dart';
import 'package:agrokshaai/features/dataset_engineering/dataset_pipeline.dart';

void main() {
  const datasetPath = r'C:\Users\saipr\OneDrive\Desktop\AGROKSHA\datasets\ICAR_Rice_Maize\extracted\dataset';
  late File manifestFile;
  late File duplicateReportFile;
  late File distributionFile;
  late File splitsFile;
  late File auditDocFile;
  late Map<String, dynamic> manifestJson;
  late List<dynamic> manifestRecords;
  late Map<String, dynamic> duplicateReportJson;
  late Map<String, dynamic> distributionJson;
  late Map<String, dynamic> splitsJson;
  late String auditDocMarkdown;

  setUpAll(() async {
    manifestFile = File('assets/data/vision/datasets/icar_rice_maize_manifest.json');
    duplicateReportFile = File('assets/data/vision/reports/icar_rice_maize_duplicate_report.json');
    distributionFile = File('assets/data/vision/reports/icar_rice_maize_class_distribution.json');
    splitsFile = File('assets/data/vision/datasets/icar_rice_maize_splits.json');
    auditDocFile = File('docs/AGROKSHA_ICAR_RICE_MAIZE_DATASET_AUDIT.md');

    // If files do not exist, run pipeline once to generate them
    if (!manifestFile.existsSync()) {
      await DatasetPipeline.run(
        datasetDir: Directory(datasetPath),
        outputBaseDir: Directory.current,
        datasetId: 'icar_rice_maize',
      );
    }

    manifestJson = jsonDecode(await manifestFile.readAsString());
    manifestRecords = manifestJson['records'] as List<dynamic>;
    duplicateReportJson = jsonDecode(await duplicateReportFile.readAsString());
    distributionJson = jsonDecode(await distributionFile.readAsString());
    splitsJson = jsonDecode(await splitsFile.readAsString());
    auditDocMarkdown = await auditDocFile.readAsString();
  });

  group('AGROKSHA AI — ICAR Dataset Engineering Verification', () {
    // 1. Total image count = 852
    test('1. Total image count equals exactly 852', () {
      expect(manifestRecords.length, equals(852));
      expect(manifestJson['totalImages'], equals(852));
      expect(duplicateReportJson['totalImages'], equals(852));
      expect(distributionJson['totalImages'], equals(852));
    });

    // 2. Rice count = 452
    test('2. Total Rice image count equals exactly 452', () {
      final riceRecords = manifestRecords.where((r) => r['cropId'] == 'rice').toList();
      expect(riceRecords.length, equals(452));
      expect(distributionJson['summaryByCrop']['rice'], equals(452));
    });

    // 3. Maize count = 400
    test('3. Total Maize image count equals exactly 400', () {
      final maizeRecords = manifestRecords.where((r) => r['cropId'] == 'maize').toList();
      expect(maizeRecords.length, equals(400));
      expect(distributionJson['summaryByCrop']['maize'], equals(400));
    });

    // 4. White stem borer count = 52
    test('4. White stem borer count equals exactly 52', () {
      final wsbRecords = manifestRecords
          .where((r) => r['canonicalConditionId'] == 'rice_white_stem_borer')
          .toList();
      expect(wsbRecords.length, equals(52));
    });

    // 5. All other known classes have expected counts (50 each for the remaining 16 classes)
    test('5. All 16 other known classes have exactly 50 images each', () {
      final expected50Classes = [
        'rice_bacterial_leaf_blight',
        'rice_brown_spot',
        'rice_false_smut',
        'rice_sheath_blight',
        'rice_leaf_folder',
        'rice_rice_skipper',
        'rice_yellow_stem_borer',
        'rice_healthy',
        'maize_maydis_leaf_blight',
        'maize_turcicum_leaf_blight',
        'maize_curvularia_leaf_spot',
        'maize_sorghum_downy_mildew',
        'maize_aphid',
        'maize_fall_armyworm',
        'maize_faw_symptoms',
        'maize_healthy',
      ];

      for (final conditionId in expected50Classes) {
        final count = manifestRecords
            .where((r) => r['canonicalConditionId'] == conditionId)
            .length;
        expect(count, equals(50), reason: 'Class $conditionId must have 50 images');
      }
    });

    // 6. No unsupported crop (strictly rice and maize in this dataset)
    test('6. No unsupported crops present in records', () {
      for (final r in manifestRecords) {
        final cropId = r['cropId'] as String;
        expect(cropId, anyOf('rice', 'maize'));
        expect(CanonicalConditionRegistry.isValidCrop(cropId), isTrue);
      }
    });

    // 7. No cross-crop mappings (e.g. rice condition on maize or vice versa)
    test('7. No cross-crop mappings exist', () {
      for (final r in manifestRecords) {
        final cropId = r['cropId'] as String;
        final conditionId = r['canonicalConditionId'] as String;
        expect(
          CanonicalConditionRegistry.isValidCondition(cropId, conditionId),
          isTrue,
          reason: 'Condition $conditionId must belong to crop $cropId',
        );
      }
    });

    // 8. No silently invented canonical condition (all verified in registry)
    test('8. No silently invented canonical conditions', () {
      for (final r in manifestRecords) {
        final conditionId = r['canonicalConditionId'] as String;
        final condition = CanonicalConditionRegistry.getCondition(conditionId);
        expect(condition, isNotNull, reason: 'Condition $conditionId must exist in registry');
      }
    });

    // 9. Manifest schema validity
    test('9. Manifest records satisfy strict JSON schema', () {
      for (final r in manifestRecords) {
        expect(r['datasetId'], equals('icar_rice_maize'));
        expect(r['sourcePath'], isNotEmpty);
        expect(r['filename'], isNotEmpty);
        expect(r['cropId'], isIn(['rice', 'maize']));
        expect(r['category'], isIn(['disease', 'pest', 'healthy']));
        expect(r['originalLabel'], isNotEmpty);
        expect(r['canonicalConditionId'], isNotEmpty);
        expect(r['mappingStatus'], equals('VERIFIED'));
        expect(r['extension'], equals('.jpg'));
        expect(r['fileSizeBytes'], isPositive);
        expect((r['sha256'] as String).length, equals(64));
      }
    });

    // 10. SHA-256 presence and validity
    test('10. SHA-256 is present, valid hex string of 64 chars for all records', () {
      final hexRegex = RegExp(r'^[a-f0-9]{64}$');
      for (final r in manifestRecords) {
        final hash = r['sha256'] as String;
        expect(hexRegex.hasMatch(hash), isTrue);
      }
    });

    // 11. Duplicate detection works (17 duplicate groups identified)
    test('11. Duplicate detection accurately identifies 17 duplicate hash groups', () {
      final duplicateGroups = duplicateReportJson['duplicateGroups'] as List<dynamic>;
      expect(duplicateGroups.length, equals(17));
      expect(duplicateReportJson['duplicateGroupCount'], equals(17));
      expect(duplicateReportJson['duplicateImageCount'], equals(34));
      expect(duplicateReportJson['uniqueHashes'], equals(835));

      // Each duplicate group has exactly 2 duplicate files
      for (final g in duplicateGroups) {
        expect(g['count'], equals(2));
        expect((g['filenames'] as List).length, equals(2));
      }
    });

    // 12. Deterministic split works with zero duplicate leakage across partitions
    test('12. Deterministic split isolates partitions and prevents duplicate leakage', () {
      final summary = splitsJson['summary'];
      final trainCount = summary['trainCount'] as int;
      final valCount = summary['valCount'] as int;
      final testCount = summary['testCount'] as int;

      expect(trainCount + valCount + testCount, equals(852));
      expect(summary['trainPercentage'], greaterThanOrEqualTo(69.0));
      expect(summary['trainPercentage'], lessThanOrEqualTo(71.0));

      // Group records by SHA-256 to ensure no hash is in multiple splits
      final Map<String, Set<String>> hashSplits = {};
      for (final r in manifestRecords) {
        final hash = r['sha256'] as String;
        final split = r['split'] as String;
        hashSplits.putIfAbsent(hash, () => {}).add(split);
      }

      for (final entry in hashSplits.entries) {
        expect(
          entry.value.length,
          equals(1),
          reason: 'Hash ${entry.key} leaked into multiple splits: ${entry.value}',
        );
      }
    });

    // 13. Original dataset is not modified (verify directory still intact with 852 files)
    test('13. Original dataset is intact and was not modified or deleted', () {
      final originalDir = Directory(datasetPath);
      expect(originalDir.existsSync(), isTrue);

      final files = originalDir.listSync(recursive: true).whereType<File>().toList();
      expect(files.length, equals(852));
    });

    // 14. License status is strictly marked as review required and not commercial
    test('14. License status is explicitly ICAR_DATA_USE_LICENSE_REVIEW_REQUIRED', () {
      expect(manifestJson['licenseStatus'], equals('ICAR_DATA_USE_LICENSE_REVIEW_REQUIRED'));
      expect(auditDocMarkdown, contains('ICAR_DATA_USE_LICENSE_REVIEW_REQUIRED'));
      expect(auditDocMarkdown.toLowerCase(), isNot(contains('commercial license')));
    });

    // 15. Pending mappings are explicitly handled and represented when unmapped
    test('15. DatasetLabelNormalizer explicitly flags unmapped conditions as pendingMapping', () {
      final unmapped = DatasetLabelNormalizer.normalize(
        rawCrop: 'rice',
        rawFolder: '99_unknown_future_disease',
        rawCategory: 'disease',
      );
      expect(unmapped.mappingStatus, equals(MappingStatus.pendingMapping));
      expect(unmapped.canonicalConditionId, equals('rice_99_unknown_future_disease'));
    });
  });
}
