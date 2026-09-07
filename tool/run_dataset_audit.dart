// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Developer Dataset Audit & Coverage Matrix Command
// Standalone developer tool to audit dataset manifests, integrity, licenses,
// splits, and generate the Core-8 Coverage Matrix.
// Usage: dart run tool/run_dataset_audit.dart
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:convert';
import 'dart:io';
import 'package:agrokshaai/features/dataset_intelligence/services/coverage_matrix_service.dart';
import 'package:agrokshaai/features/dataset_intelligence/services/dataset_audit_service.dart';
import 'package:agrokshaai/features/dataset_intelligence/services/dataset_registry_service.dart';
import 'package:agrokshaai/features/dataset_intelligence/validators/dataset_license_validator.dart';

void main() async {
  stdout.writeln('============================================================');
  stdout.writeln('AGROKSHA AI — DATASET INTELLIGENCE & COVERAGE MATRIX AUDIT');
  stdout.writeln('============================================================\n');

  final datasets = DatasetRegistryService.listDatasets();
  stdout.writeln('Registered Datasets: ${datasets.length}');

  int totalIngestedImages = 0;
  int ingestedDatasetsCount = 0;
  int uningestedDatasetsCount = 0;

  for (final dataset in datasets) {
    stdout.writeln('\n------------------------------------------------------------');
    stdout.writeln('DATASET: ${dataset.name} (${dataset.datasetId})');
    stdout.writeln('Version: ${dataset.version}');
    stdout.writeln('Provider: ${dataset.provider}');
    stdout.writeln('License: ${dataset.license.licenseName} (${dataset.license.status.name})');
    stdout.writeln('Ingestion Status: ${dataset.ingestionStatus.name}');
    stdout.writeln('Collection Context: ${dataset.collectionContext.name}');
    stdout.writeln('Crop Coverage: ${dataset.cropCoverage.join(", ")}');
    stdout.writeln('Condition Coverage: ${dataset.conditionCoverage.length} conditions');
    stdout.writeln('Total Images in Manifest: ${dataset.imageCount}');

    if (dataset.isReadyForUse) {
      ingestedDatasetsCount++;
    } else {
      uningestedDatasetsCount++;
    }

    final licenseValidation = DatasetLicenseValidator.validate(dataset);
    stdout.writeln('License Valid: ${licenseValidation.isValid}');
    if (licenseValidation.violations.isNotEmpty) {
      stdout.writeln('  Violations: ${licenseValidation.violations.join("; ")}');
    }

    if (dataset.localPath.isNotEmpty && File(dataset.localPath).existsSync()) {
      final auditReport = await DatasetAuditService.generateAuditForManifest(
        datasetId: dataset.datasetId,
        manifestPath: dataset.localPath,
      );
      totalIngestedImages += auditReport.totalImages;
      stdout.writeln('Verified Parsed Images: ${auditReport.totalImages}');
      stdout.writeln('Duplicate Groups: ${auditReport.duplicateGroupsCount} (${auditReport.duplicateImagesCount} images)');
      stdout.writeln('Unmapped Labels: ${auditReport.unmappedLabelsCount}');
      stdout.writeln('Split Summary: ${auditReport.splitSummary}');
    }
  }

  // ── Generate Coverage Matrix ──
  stdout.writeln('\n============================================================');
  stdout.writeln('CORE-8 DATASET COVERAGE MATRIX');
  stdout.writeln('============================================================\n');

  final matrix = CoverageMatrixService.generateMatrix();
  stdout.writeln('Total Core-8 Crops: ${matrix.totalCore8Crops}');
  stdout.writeln('Total Canonical Conditions: ${matrix.totalConditions}');
  stdout.writeln('Vision Supported Conditions: ${matrix.visionSupportedConditions}');
  stdout.writeln('Knowledge Supported Conditions: ${matrix.knowledgeSupportedConditions}');
  stdout.writeln('Management Supported Conditions: ${matrix.managementSupportedConditions}');
  stdout.writeln('Regulatory Approved Conditions: ${matrix.regulatoryApprovedConditions}');
  stdout.writeln('Production Diagnosis Eligible: ${matrix.productionDiagnosisEligibleConditions}');
  stdout.writeln('Production Treatment Eligible: ${matrix.productionTreatmentEligibleConditions}\n');

  stdout.writeln('Condition Breakdown:');
  for (final entry in matrix.entries) {
    stdout.writeln(
      '• [${entry.cropId.toUpperCase()}] ${entry.commonName} (${entry.conditionId}) '
      '| Vision: ${entry.hasVisionSupport ? "YES" : "NO"} '
      '| Knowledge: ${entry.hasKnowledgeSupport ? "YES" : "NO"} '
      '| Mgmt: ${entry.hasManagementSupport ? "YES" : "NO"} '
      '| Reg: ${entry.hasRegulatorySupport ? "YES" : "NO"} '
      '| DiagEligible: ${entry.isProductionDiagnosisEligible ? "YES" : "NO"} '
      '| TreatEligible: ${entry.isProductionTreatmentEligible ? "YES" : "NO"}',
    );
  }

  // Save coverage matrix JSON to assets/data/
  final matrixFile = File('assets/data/coverage_matrix.json');
  await matrixFile.writeAsString(const JsonEncoder.withIndent('  ').convert(matrix.toJson()));
  stdout.writeln('\nCoverage matrix saved to: ${matrixFile.path}');

  stdout.writeln('\n============================================================');
  stdout.writeln('AUDIT SUMMARY');
  stdout.writeln('============================================================');
  stdout.writeln('Datasets Discovered: ${datasets.length}');
  stdout.writeln('Datasets Ingested: $ingestedDatasetsCount');
  stdout.writeln('Datasets Not Ingested: $uningestedDatasetsCount');
  stdout.writeln('Total Verified Ingested Images: $totalIngestedImages');
  stdout.writeln('Audit Completed Successfully.');
}
