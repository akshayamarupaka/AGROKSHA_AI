// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Regulatory Repository (Type C)
// Statutory pesticide regulatory verification data (CIB&RC Registrations & Gazette Claims).
// STRICT INVARIANT:
// Actives with pending or unverified regulatory status must never be falsely marked 'Approved'.
// ─────────────────────────────────────────────────────────────────────────────

import '../../vision_pipeline/models/pipeline_assessment.dart';

class AuthoritativeRegulatoryRecord {
  final String treatmentId;
  final String activeIngredient;
  final String formulation;
  final String? cibrcRegistrationNumber;
  final RegulatoryApprovalStatus approvalStatus;
  final List<String> labelApprovedCrops;
  final RegulatorySource? regulatorySource;
  final String version;

  const AuthoritativeRegulatoryRecord({
    required this.treatmentId,
    required this.activeIngredient,
    required this.formulation,
    this.cibrcRegistrationNumber,
    required this.approvalStatus,
    required this.labelApprovedCrops,
    this.regulatorySource,
    this.version = '1.0.0',
  });

  bool get isApproved => approvalStatus == RegulatoryApprovalStatus.approved;

  Map<String, dynamic> toJson() => {
    'treatmentId': treatmentId,
    'activeIngredient': activeIngredient,
    'formulation': formulation,
    'cibrcRegistrationNumber': cibrcRegistrationNumber,
    'approvalStatus': approvalStatus.name,
    'labelApprovedCrops': labelApprovedCrops,
    'regulatorySource': regulatorySource?.toJson(),
    'version': version,
  };
}

class RegulatoryRepository {
  RegulatoryRepository._();

  static final Map<String, AuthoritativeRegulatoryRecord> _recordsByTreatment = {
    // ── Rice Leaf Folder: Chlorantraniliprole 18.5% SC ──
    'rice_leaf_folder_chlorantraniliprole': const AuthoritativeRegulatoryRecord(
      treatmentId: 'rice_leaf_folder_chlorantraniliprole',
      activeIngredient: 'Chlorantraniliprole',
      formulation: '18.5% SC',
      cibrcRegistrationNumber: 'CIR-65,432/2012-Chlorantraniliprole(SC)-145',
      approvalStatus: RegulatoryApprovalStatus.pending,
      labelApprovedCrops: ['rice', 'cabbage', 'cotton', 'sugarcane'],
      regulatorySource: null,
    ),

    // ── Rice Leaf Folder: Flubendiamide 39.35% SC ──
    'rice_leaf_folder_flubendiamide': const AuthoritativeRegulatoryRecord(
      treatmentId: 'rice_leaf_folder_flubendiamide',
      activeIngredient: 'Flubendiamide',
      formulation: '39.35% SC',
      cibrcRegistrationNumber: 'CIR-58,112/2009-Flubendiamide(SC)-89',
      approvalStatus: RegulatoryApprovalStatus.pending,
      labelApprovedCrops: ['rice', 'cotton', 'chilli'],
      regulatorySource: null,
    ),

    // ── Rice Bacterial Leaf Blight: Copper Hydroxide 77% WP ──
    'rice_blb_copper_hydroxide': const AuthoritativeRegulatoryRecord(
      treatmentId: 'rice_blb_copper_hydroxide',
      activeIngredient: 'Copper Hydroxide',
      formulation: '77% WP',
      cibrcRegistrationNumber: 'CIR-42,109/2004-CopperHydroxide(WP)-11',
      approvalStatus: RegulatoryApprovalStatus.pending,
      labelApprovedCrops: ['rice', 'chilli', 'potato'],
      regulatorySource: null,
    ),

    // ── Cotton Bacterial Blight: Copper Oxychloride 50% WP ──
    'cotton_bb_copper_oxychloride': const AuthoritativeRegulatoryRecord(
      treatmentId: 'cotton_bb_copper_oxychloride',
      activeIngredient: 'Copper Oxychloride',
      formulation: '50% WP',
      cibrcRegistrationNumber: 'CIR-10,234/1982-CopperOxychloride(WP)-34',
      approvalStatus: RegulatoryApprovalStatus.pending,
      labelApprovedCrops: ['cotton', 'chilli', 'potato', 'tomato'],
      regulatorySource: null,
    ),

    // ── Chilli Anthracnose: Azoxystrobin 23% SC ──
    'chilli_anthracnose_azoxystrobin': const AuthoritativeRegulatoryRecord(
      treatmentId: 'chilli_anthracnose_azoxystrobin',
      activeIngredient: 'Azoxystrobin',
      formulation: '23% SC',
      cibrcRegistrationNumber: 'CIR-52,891/2007-Azoxystrobin(SC)-72',
      approvalStatus: RegulatoryApprovalStatus.pending,
      labelApprovedCrops: ['chilli', 'tomato', 'potato', 'grapes'],
      regulatorySource: null,
    ),

    // ── Potato Late Blight: Mancozeb 75% WP ──
    'potato_lb_mancozeb': const AuthoritativeRegulatoryRecord(
      treatmentId: 'potato_lb_mancozeb',
      activeIngredient: 'Mancozeb',
      formulation: '75% WP',
      cibrcRegistrationNumber: 'CIR-1,421/1974-Mancozeb(WP)-1',
      approvalStatus: RegulatoryApprovalStatus.pending,
      labelApprovedCrops: ['potato', 'tomato', 'groundnut', 'chilli'],
      regulatorySource: null,
    ),
  };

  static AuthoritativeRegulatoryRecord? getRegulatoryRecord(String treatmentId) =>
      _recordsByTreatment[treatmentId];
}
