// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Dataset Split Manager
// Deterministic stratified 70/15/15 split with zero-duplicate leakage guarantee.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:math';
import 'dataset_manifest_record.dart';

class SplitSummary {
  final int trainCount;
  final int valCount;
  final int testCount;
  final int totalCount;
  final double trainPercentage;
  final double valPercentage;
  final double testPercentage;
  final Map<String, Map<String, int>> perClassCounts;

  const SplitSummary({
    required this.trainCount,
    required this.valCount,
    required this.testCount,
    required this.totalCount,
    required this.trainPercentage,
    required this.valPercentage,
    required this.testPercentage,
    required this.perClassCounts,
  });

  Map<String, dynamic> toJson() => {
    'trainCount': trainCount,
    'valCount': valCount,
    'testCount': testCount,
    'totalCount': totalCount,
    'trainPercentage': double.parse(trainPercentage.toStringAsFixed(2)),
    'valPercentage': double.parse(valPercentage.toStringAsFixed(2)),
    'testPercentage': double.parse(testPercentage.toStringAsFixed(2)),
    'perClassCounts': perClassCounts,
  };
}

class DatasetSplitResult {
  final List<DatasetManifestRecord> recordsWithSplits;
  final SplitSummary summary;

  const DatasetSplitResult({
    required this.recordsWithSplits,
    required this.summary,
  });

  Map<String, dynamic> toJson() => {
    'summary': summary.toJson(),
    'splits': {
      'train': recordsWithSplits.where((r) => r.split == 'train').map((r) => r.sourcePath).toList(),
      'validation': recordsWithSplits.where((r) => r.split == 'validation').map((r) => r.sourcePath).toList(),
      'test': recordsWithSplits.where((r) => r.split == 'test').map((r) => r.sourcePath).toList(),
    },
  };
}

class DatasetSplitManager {
  DatasetSplitManager._();

  /// Deterministically split records into train (70%), validation (15%), test (15%)
  /// with guaranteed zero duplicate leakage across splits.
  static DatasetSplitResult splitDataset(
    List<DatasetManifestRecord> records, {
    int seed = 42,
    double trainRatio = 0.70,
    double valRatio = 0.15,
  }) {
    // 1. Group records by class -> sha256 -> list of records
    final Map<String, Map<String, List<DatasetManifestRecord>>> classHashGroups = {};

    for (final r in records) {
      final classKey = '${r.cropId}:${r.canonicalConditionId}';
      classHashGroups.putIfAbsent(classKey, () => {});
      classHashGroups[classKey]!.putIfAbsent(r.sha256, () => []).add(r);
    }

    final random = Random(seed);
    final List<DatasetManifestRecord> splitRecords = [];
    final Map<String, Map<String, int>> perClassCounts = {};

    int totalTrain = 0;
    int totalVal = 0;
    int totalTest = 0;

    final sortedClassKeys = classHashGroups.keys.toList()..sort();

    for (final classKey in sortedClassKeys) {
      final hashMap = classHashGroups[classKey]!;
      final groups = hashMap.values.toList();

      // Sort deterministically before shuffling
      groups.sort((a, b) => a.first.sourcePath.compareTo(b.first.sourcePath));
      _shuffle(groups, random);

      final totalClassImages = groups.fold<int>(0, (sum, g) => sum + g.length);
      final targetTrain = (totalClassImages * trainRatio).round();
      final targetVal = (totalClassImages * valRatio).round();

      int curTrain = 0;
      int curVal = 0;
      int curTest = 0;

      for (final group in groups) {
        String assignedSplit;

        if (curTrain + group.length <= targetTrain || (curTrain < targetTrain && curVal >= targetVal)) {
          assignedSplit = 'train';
          curTrain += group.length;
          totalTrain += group.length;
        } else if (curVal + group.length <= targetVal || curVal < targetVal) {
          assignedSplit = 'validation';
          curVal += group.length;
          totalVal += group.length;
        } else {
          assignedSplit = 'test';
          curTest += group.length;
          totalTest += group.length;
        }

        for (final rec in group) {
          splitRecords.add(rec.copyWith(split: assignedSplit));
        }
      }

      perClassCounts[classKey] = {
        'train': curTrain,
        'validation': curVal,
        'test': curTest,
        'total': totalClassImages,
      };
    }

    // Sort split records deterministically by source path
    splitRecords.sort((a, b) => a.sourcePath.compareTo(b.sourcePath));

    final total = splitRecords.length;
    final summary = SplitSummary(
      trainCount: totalTrain,
      valCount: totalVal,
      testCount: totalTest,
      totalCount: total,
      trainPercentage: total > 0 ? (totalTrain / total) * 100 : 0,
      valPercentage: total > 0 ? (totalVal / total) * 100 : 0,
      testPercentage: total > 0 ? (totalTest / total) * 100 : 0,
      perClassCounts: perClassCounts,
    );

    return DatasetSplitResult(
      recordsWithSplits: splitRecords,
      summary: summary,
    );
  }

  static void _shuffle<T>(List<T> list, Random random) {
    for (var i = list.length - 1; i > 0; i--) {
      var n = random.nextInt(i + 1);
      var temp = list[i];
      list[i] = list[n];
      list[n] = temp;
    }
  }
}
