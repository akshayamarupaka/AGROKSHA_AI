// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Dataset License Validator
// Enforces dataset license governance and role eligibility before deployment.
// ─────────────────────────────────────────────────────────────────────────────

import '../models/dataset_license.dart';
import '../models/dataset_manifest.dart';

class LicenseValidationResult {
  final bool isValid;
  final List<String> violations;
  final List<String> warnings;

  const LicenseValidationResult({
    required this.isValid,
    this.violations = const [],
    this.warnings = const [],
  });
}

class DatasetLicenseValidator {
  DatasetLicenseValidator._();

  static LicenseValidationResult validate(DatasetManifest manifest) {
    final violations = <String>[];
    final warnings = <String>[];

    // Invariant: Not eligible datasets cannot be marked ready
    if (manifest.license.status == LicenseStatus.notEligible &&
        manifest.ingestionStatus == IngestionStatus.ready) {
      violations.add('Dataset ${manifest.datasetId} is NOT_ELIGIBLE but marked as READY.');
    }

    // Invariant: Production use requires verified license and permitted use
    if (manifest.roles.contains(DatasetRole.visionTraining) &&
        manifest.license.status == LicenseStatus.unknown) {
      violations.add('Training role requires known license; status is UNKNOWN.');
    }

    // Invariant: Academic-only license cannot be claimed for unconstrained production
    if (manifest.license.permittedUse.contains('academic') &&
        manifest.license.commercialAllowed) {
      warnings.add('Dataset has academic permitted use but commercialAllowed is flagged true.');
    }

    // Invariant: Missing license text warning
    if (manifest.license.licenseText.isEmpty &&
        manifest.license.status != LicenseStatus.unknown) {
      warnings.add('License text is empty for dataset ${manifest.datasetId}.');
    }

    return LicenseValidationResult(
      isValid: violations.isEmpty,
      violations: violations,
      warnings: warnings,
    );
  }
}
