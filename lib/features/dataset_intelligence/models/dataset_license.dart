// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Dataset License Governance Model
// Strict license taxonomy and compliance tracking for dataset assets.
// STRICT INVARIANT:
// Never assume open access or GitHub hosting implies commercial or redistribution rights.
// ─────────────────────────────────────────────────────────────────────────────

enum LicenseStatus {
  licenseVerified,
  licensePending,
  licenseRestricted,
  notEligible,
  unknown,
}

class DatasetLicense {
  final String licenseName;
  final LicenseStatus status;
  final String licenseText;
  final String permittedUse;
  final bool requiresAttribution;
  final bool commercialAllowed;
  final bool redistributionAllowed;
  final String sourceUrl;

  const DatasetLicense({
    required this.licenseName,
    required this.status,
    this.licenseText = '',
    this.permittedUse = '',
    this.requiresAttribution = true,
    this.commercialAllowed = false,
    this.redistributionAllowed = false,
    this.sourceUrl = '',
  });

  bool get isEligibleForResearch =>
      status == LicenseStatus.licenseVerified || status == LicenseStatus.licensePending;

  bool get isEligibleForProduction =>
      status == LicenseStatus.licenseVerified && (commercialAllowed || permittedUse.contains('production'));

  Map<String, dynamic> toJson() => {
    'licenseName': licenseName,
    'status': status.name,
    'licenseText': licenseText,
    'permittedUse': permittedUse,
    'requiresAttribution': requiresAttribution,
    'commercialAllowed': commercialAllowed,
    'redistributionAllowed': redistributionAllowed,
    'sourceUrl': sourceUrl,
  };

  factory DatasetLicense.fromJson(Map<String, dynamic> json) {
    return DatasetLicense(
      licenseName: json['licenseName'] as String? ?? 'UNKNOWN',
      status: LicenseStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => LicenseStatus.unknown,
      ),
      licenseText: json['licenseText'] as String? ?? '',
      permittedUse: json['permittedUse'] as String? ?? '',
      requiresAttribution: json['requiresAttribution'] as bool? ?? true,
      commercialAllowed: json['commercialAllowed'] as bool? ?? false,
      redistributionAllowed: json['redistributionAllowed'] as bool? ?? false,
      sourceUrl: json['sourceUrl'] as String? ?? '',
    );
  }
}
