// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Dataset Manifest Record
// Standard machine-readable representation of an audited dataset image record.
// ─────────────────────────────────────────────────────────────────────────────

class DatasetManifestRecord {
  final String datasetId;
  final String sourcePath;
  final String filename;
  final String cropId;
  final String category;
  final String originalLabel;
  final String canonicalConditionId;
  final String mappingStatus;
  final String extension;
  final int fileSizeBytes;
  final String sha256;
  final String? split;
  final List<String> auditFlags;

  const DatasetManifestRecord({
    required this.datasetId,
    required this.sourcePath,
    required this.filename,
    required this.cropId,
    required this.category,
    required this.originalLabel,
    required this.canonicalConditionId,
    required this.mappingStatus,
    required this.extension,
    required this.fileSizeBytes,
    required this.sha256,
    this.split,
    this.auditFlags = const [],
  });

  DatasetManifestRecord copyWith({
    String? split,
    List<String> auditFlags = const [],
  }) {
    return DatasetManifestRecord(
      datasetId: datasetId,
      sourcePath: sourcePath,
      filename: filename,
      cropId: cropId,
      category: category,
      originalLabel: originalLabel,
      canonicalConditionId: canonicalConditionId,
      mappingStatus: mappingStatus,
      extension: extension,
      fileSizeBytes: fileSizeBytes,
      sha256: sha256,
      split: split ?? this.split,
      auditFlags: auditFlags.isNotEmpty ? auditFlags : this.auditFlags,
    );
  }

  Map<String, dynamic> toJson() => {
    'datasetId': datasetId,
    'sourcePath': sourcePath,
    'filename': filename,
    'cropId': cropId,
    'category': category,
    'originalLabel': originalLabel,
    'canonicalConditionId': canonicalConditionId,
    'mappingStatus': mappingStatus,
    'extension': extension,
    'fileSizeBytes': fileSizeBytes,
    'sha256': sha256,
    if (split != null) 'split': split,
    if (auditFlags.isNotEmpty) 'auditFlags': auditFlags,
  };

  factory DatasetManifestRecord.fromJson(Map<String, dynamic> json) {
    return DatasetManifestRecord(
      datasetId: json['datasetId'] as String? ?? 'icar_rice_maize',
      sourcePath: json['sourcePath'] as String? ?? '',
      filename: json['filename'] as String? ?? '',
      cropId: json['cropId'] as String? ?? '',
      category: json['category'] as String? ?? '',
      originalLabel: json['originalLabel'] as String? ?? '',
      canonicalConditionId: json['canonicalConditionId'] as String? ?? '',
      mappingStatus: json['mappingStatus'] as String? ?? 'PENDING_MAPPING',
      extension: json['extension'] as String? ?? '',
      fileSizeBytes: json['fileSizeBytes'] as int? ?? 0,
      sha256: json['sha256'] as String? ?? '',
      split: json['split'] as String?,
      auditFlags: (json['auditFlags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }
}
