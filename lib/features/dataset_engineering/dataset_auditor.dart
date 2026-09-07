// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Dataset Auditors & Distribution Reporter
// Compiles duplicate hash reports, quality reports, and class distributions.
// ─────────────────────────────────────────────────────────────────────────────

import 'dataset_manifest_record.dart';

class DuplicateGroup {
  final String sha256;
  final int count;
  final List<String> filenames;
  final List<String> paths;

  const DuplicateGroup({
    required this.sha256,
    required this.count,
    required this.filenames,
    required this.paths,
  });

  Map<String, dynamic> toJson() => {
    'sha256': sha256,
    'count': count,
    'filenames': filenames,
    'paths': paths,
  };
}

class DuplicateReport {
  final String datasetId;
  final int totalImages;
  final int uniqueHashes;
  final int duplicateGroupCount;
  final int duplicateImageCount;
  final List<DuplicateGroup> duplicateGroups;
  final List<String> duplicateFilenames;
  final List<String> duplicatePaths;

  const DuplicateReport({
    required this.datasetId,
    required this.totalImages,
    required this.uniqueHashes,
    required this.duplicateGroupCount,
    required this.duplicateImageCount,
    required this.duplicateGroups,
    required this.duplicateFilenames,
    required this.duplicatePaths,
  });

  Map<String, dynamic> toJson() => {
    'datasetId': datasetId,
    'totalImages': totalImages,
    'uniqueHashes': uniqueHashes,
    'duplicateGroupCount': duplicateGroupCount,
    'duplicateImageCount': duplicateImageCount,
    'duplicateGroups': duplicateGroups.map((e) => e.toJson()).toList(),
    'duplicateFilenames': duplicateFilenames,
    'duplicatePaths': duplicatePaths,
  };
}

class ClassDistributionItem {
  final String crop;
  final String category;
  final String originalLabel;
  final String canonicalLabel;
  final int imageCount;
  final String mappingStatus;

  const ClassDistributionItem({
    required this.crop,
    required this.category,
    required this.originalLabel,
    required this.canonicalLabel,
    required this.imageCount,
    required this.mappingStatus,
  });

  Map<String, dynamic> toJson() => {
    'crop': crop,
    'category': category,
    'originalLabel': originalLabel,
    'canonicalLabel': canonicalLabel,
    'imageCount': imageCount,
    'mappingStatus': mappingStatus,
  };
}

class ClassDistributionReport {
  final String datasetId;
  final int totalImages;
  final Map<String, int> summaryByCrop;
  final Map<String, int> summaryByCategory;
  final List<ClassDistributionItem> classes;

  const ClassDistributionReport({
    required this.datasetId,
    required this.totalImages,
    required this.summaryByCrop,
    required this.summaryByCategory,
    required this.classes,
  });

  Map<String, dynamic> toJson() => {
    'datasetId': datasetId,
    'totalImages': totalImages,
    'summaryByCrop': summaryByCrop,
    'summaryByCategory': summaryByCategory,
    'classes': classes.map((e) => e.toJson()).toList(),
  };
}

class DatasetAuditor {
  DatasetAuditor._();

  /// Build comprehensive duplicate report
  static DuplicateReport auditDuplicates(
    List<DatasetManifestRecord> records, {
    String datasetId = 'icar_rice_maize',
  }) {
    final Map<String, List<DatasetManifestRecord>> hashMap = {};
    for (final r in records) {
      hashMap.putIfAbsent(r.sha256, () => []).add(r);
    }

    final duplicateGroups = <DuplicateGroup>[];
    final duplicateFilenames = <String>[];
    final duplicatePaths = <String>[];
    int duplicateImageCount = 0;

    for (final entry in hashMap.entries) {
      if (entry.value.length > 1) {
        duplicateImageCount += entry.value.length;
        final fnames = entry.value.map((e) => e.filename).toList();
        final paths = entry.value.map((e) => e.sourcePath).toList();
        duplicateFilenames.addAll(fnames);
        duplicatePaths.addAll(paths);

        duplicateGroups.add(DuplicateGroup(
          sha256: entry.key,
          count: entry.value.length,
          filenames: fnames,
          paths: paths,
        ));
      }
    }

    return DuplicateReport(
      datasetId: datasetId,
      totalImages: records.length,
      uniqueHashes: hashMap.length,
      duplicateGroupCount: duplicateGroups.length,
      duplicateImageCount: duplicateImageCount,
      duplicateGroups: duplicateGroups,
      duplicateFilenames: duplicateFilenames,
      duplicatePaths: duplicatePaths,
    );
  }

  /// Build class distribution report
  static ClassDistributionReport auditClassDistribution(
    List<DatasetManifestRecord> records, {
    String datasetId = 'icar_rice_maize',
  }) {
    final Map<String, int> cropCounts = {};
    final Map<String, int> categoryCounts = {};
    final Map<String, List<DatasetManifestRecord>> classGroups = {};

    for (final r in records) {
      cropCounts[r.cropId] = (cropCounts[r.cropId] ?? 0) + 1;
      categoryCounts[r.category] = (categoryCounts[r.category] ?? 0) + 1;

      final key = '${r.cropId}|${r.category}|${r.originalLabel}|${r.canonicalConditionId}|${r.mappingStatus}';
      classGroups.putIfAbsent(key, () => []).add(r);
    }

    final classes = <ClassDistributionItem>[];
    final sortedKeys = classGroups.keys.toList()..sort();

    for (final k in sortedKeys) {
      final parts = k.split('|');
      final groupRecords = classGroups[k]!;
      classes.add(ClassDistributionItem(
        crop: parts[0],
        category: parts[1],
        originalLabel: parts[2],
        canonicalLabel: parts[3],
        imageCount: groupRecords.length,
        mappingStatus: parts[4],
      ));
    }

    return ClassDistributionReport(
      datasetId: datasetId,
      totalImages: records.length,
      summaryByCrop: cropCounts,
      summaryByCategory: categoryCounts,
      classes: classes,
    );
  }
}
