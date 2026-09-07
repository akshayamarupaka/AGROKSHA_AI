// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Dataset Image Record Model
// Cryptographically verified metadata for individual dataset images.
// ─────────────────────────────────────────────────────────────────────────────

class DatasetImageRecord {
  final String imageId;
  final String datasetId;
  final String relativePath;
  final String sha256;
  final int width;
  final int height;
  final String format;
  final String originalLabel;
  final String cropId;
  final String canonicalConditionId;
  final String? split; // train, validation, test
  final String qualityStatus; // verified, flag_duplicate, flag_low_quality
  final int fileSizeBytes;
  final List<String> auditFlags;

  const DatasetImageRecord({
    required this.imageId,
    required this.datasetId,
    required this.relativePath,
    required this.sha256,
    this.width = 0,
    this.height = 0,
    this.format = 'jpg',
    required this.originalLabel,
    required this.cropId,
    required this.canonicalConditionId,
    this.split,
    this.qualityStatus = 'verified',
    this.fileSizeBytes = 0,
    this.auditFlags = const [],
  });

  Map<String, dynamic> toJson() => {
    'imageId': imageId,
    'datasetId': datasetId,
    'relativePath': relativePath,
    'sha256': sha256,
    'width': width,
    'height': height,
    'format': format,
    'originalLabel': originalLabel,
    'cropId': cropId,
    'canonicalConditionId': canonicalConditionId,
    if (split != null) 'split': split,
    'qualityStatus': qualityStatus,
    'fileSizeBytes': fileSizeBytes,
    if (auditFlags.isNotEmpty) 'auditFlags': auditFlags,
  };

  factory DatasetImageRecord.fromJson(Map<String, dynamic> json) {
    return DatasetImageRecord(
      imageId: json['imageId'] as String? ?? '',
      datasetId: json['datasetId'] as String? ?? 'icar_rice_maize',
      relativePath: json['relativePath'] as String? ?? json['sourcePath'] as String? ?? '',
      sha256: json['sha256'] as String? ?? '',
      width: json['width'] as int? ?? 0,
      height: json['height'] as int? ?? 0,
      format: json['format'] as String? ?? json['extension'] as String? ?? 'jpg',
      originalLabel: json['originalLabel'] as String? ?? '',
      cropId: json['cropId'] as String? ?? '',
      canonicalConditionId: json['canonicalConditionId'] as String? ?? '',
      split: json['split'] as String?,
      qualityStatus: json['qualityStatus'] as String? ?? 'verified',
      fileSizeBytes: json['fileSizeBytes'] as int? ?? 0,
      auditFlags: (json['auditFlags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }
}
