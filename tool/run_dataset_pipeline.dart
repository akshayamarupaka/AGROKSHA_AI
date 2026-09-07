// ignore_for_file: avoid_print

import 'dart:io';
import 'package:agrokshaai/features/dataset_engineering/dataset_pipeline.dart';

void main(List<String> args) async {
  const defaultDatasetPath = r'C:\Users\saipr\OneDrive\Desktop\AGROKSHA\datasets\ICAR_Rice_Maize\extracted\dataset';
  final datasetPath = args.isNotEmpty ? args[0] : defaultDatasetPath;
  final datasetDir = Directory(datasetPath);
  final projectDir = Directory(Directory.current.path);

  print('====================================================');
  print('AGROKSHA AI — DATASET ENGINEERING PIPELINE');
  print('====================================================');
  print('Dataset Directory: ${datasetDir.path}');
  print('Project Directory: ${projectDir.path}');
  print('Starting execution...');

  final stopwatch = Stopwatch()..start();
  final result = await DatasetPipeline.run(
    datasetDir: datasetDir,
    outputBaseDir: projectDir,
    datasetId: 'icar_rice_maize',
    splitSeed: 42,
  );
  stopwatch.stop();

  print('\n>>> PIPELINE EXECUTION COMPLETED (${stopwatch.elapsedMilliseconds} ms) <<<');
  print('Total Scanned Images : ${result.manifest.length}');
  print('Rice Images Count    : ${result.classDistribution.summaryByCrop['rice']}');
  print('Maize Images Count   : ${result.classDistribution.summaryByCrop['maize']}');
  print('Unique Hashes        : ${result.duplicateReport.uniqueHashes}');
  print('Duplicate Groups     : ${result.duplicateReport.duplicateGroupCount}');
  print('Corrupt/Invalid Files: ${result.duplicateReport.totalImages - result.manifest.length}');
  print('Train Set Split      : ${result.splitResult.summary.trainCount} (${result.splitResult.summary.trainPercentage}%)');
  print('Validation Set Split : ${result.splitResult.summary.valCount} (${result.splitResult.summary.valPercentage}%)');
  print('Test Set Split       : ${result.splitResult.summary.testCount} (${result.splitResult.summary.testPercentage}%)');
  print('License Status       : ${DatasetPipeline.licenseStatus}');
  print('\nGenerated Output Files:');
  print('  - assets/data/vision/datasets/icar_rice_maize_manifest.json');
  print('  - assets/data/vision/reports/icar_rice_maize_duplicate_report.json');
  print('  - assets/data/vision/reports/icar_rice_maize_class_distribution.json');
  print('  - assets/data/vision/datasets/icar_rice_maize_splits.json');
  print('  - docs/AGROKSHA_ICAR_RICE_MAIZE_DATASET_AUDIT.md');
}
