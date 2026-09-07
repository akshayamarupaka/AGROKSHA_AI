// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Management Knowledge Repository (Type C)
// Authoritative agronomic management records with end-to-end source provenance.
// STRICT INVARIANT:
// Every dosage, PHI, ETL, and precaution is bound to its verified source authority.
// Missing values MUST remain NULL / NOT_AVAILABLE. Never invent or estimate.
// ─────────────────────────────────────────────────────────────────────────────

import '../../vision_pipeline/models/evidence_types.dart';
import '../../vision_pipeline/models/pipeline_assessment.dart';

enum ManagementType {
  chemical,
  biological,
  cultural,
}

class AuthoritativeTreatmentRecord {
  final String treatmentId;
  final String conditionId;
  final String cropId;
  final ManagementType managementType;
  final String activeIngredient;
  final String biologicalAgent;
  final String formulation;
  final String? sourceStatedDose;
  final String? calculatedDose;
  final String? waterVolume;
  final String applicationMethod;
  final String applicationTiming;
  final String? etlSpecification;
  final int? phiDays;
  final String precautions;
  final String restrictions;
  final AgronomicSource agronomicSource;
  final VerificationStatus verificationStatus;
  final String version;

  const AuthoritativeTreatmentRecord({
    required this.treatmentId,
    required this.conditionId,
    required this.cropId,
    required this.managementType,
    this.activeIngredient = '',
    this.biologicalAgent = '',
    this.formulation = '',
    this.sourceStatedDose,
    this.calculatedDose,
    this.waterVolume,
    this.applicationMethod = '',
    this.applicationTiming = '',
    this.etlSpecification,
    this.phiDays,
    this.precautions = '',
    this.restrictions = '',
    required this.agronomicSource,
    required this.verificationStatus,
    this.version = '1.0.0',
  });

  Map<String, dynamic> toJson() => {
    'treatmentId': treatmentId,
    'conditionId': conditionId,
    'cropId': cropId,
    'managementType': managementType.name,
    'activeIngredient': activeIngredient,
    'biologicalAgent': biologicalAgent,
    'formulation': formulation,
    'sourceStatedDose': sourceStatedDose,
    'calculatedDose': calculatedDose,
    'waterVolume': waterVolume,
    'applicationMethod': applicationMethod,
    'applicationTiming': applicationTiming,
    'etlSpecification': etlSpecification,
    'phiDays': phiDays,
    'precautions': precautions,
    'restrictions': restrictions,
    'agronomicSource': agronomicSource.toJson(),
    'verificationStatus': verificationStatus.name,
    'version': version,
  };
}

class ManagementRepository {
  ManagementRepository._();

  static final Map<String, List<AuthoritativeTreatmentRecord>> _treatmentsByCondition = {
    // ═══════════════════════════════════════════════════════════════════════════
    // RICE
    // ═══════════════════════════════════════════════════════════════════════════
    'rice_blast': [
      const AuthoritativeTreatmentRecord(
        treatmentId: 'rice_blast_tricyclazole',
        conditionId: 'rice_blast',
        cropId: 'rice',
        managementType: ManagementType.chemical,
        activeIngredient: 'Tricyclazole',
        formulation: '75% WP',
        sourceStatedDose: '300-400 g/ha (0.6 g/L)',
        calculatedDose: '0.6 g/L',
        waterVolume: '500 L/ha',
        applicationMethod: 'Foliar Spray',
        applicationTiming: 'At first appearance of spindle-shaped lesions or at panicle emergence',
        etlSpecification: '1-2% leaf area damaged or 1-2 lesions per leaf',
        phiDays: 30,
        precautions: 'Ensure thorough spray coverage of upper and lower canopy foliage.',
        restrictions: 'Avoid spraying when rain is expected within 1 hour.',
        agronomicSource: AgronomicSource(
          sourceId: 'cibrc_label_claim_rice_blast_tricyclazole',
          sourceTitle: 'CIB&RC Major Uses of Pesticides (Fungicides) — Rice (Paddy) Blast',
          sourceOrganization: 'Central Insecticides Board & Registration Committee (CIB&RC)',
          sourceType: 'CIB&RC Authoritative Label Claim',
          verificationStatus: VerificationStatus.verified,
        ),
        verificationStatus: VerificationStatus.verified,
      ),
    ],

    'rice_leaf_folder': [
      const AuthoritativeTreatmentRecord(
        treatmentId: 'rice_leaf_folder_chlorantraniliprole',
        conditionId: 'rice_leaf_folder',
        cropId: 'rice',
        managementType: ManagementType.chemical,
        activeIngredient: 'Chlorantraniliprole',
        formulation: '18.5% SC',
        sourceStatedDose: '150 ml/ha',
        calculatedDose: '0.3 ml/L',
        waterVolume: '500 L/ha',
        applicationMethod: 'Foliar Spray',
        applicationTiming: 'At ETL (1-2 damaged folded leaves per hill at vegetative stage)',
        etlSpecification: '1-2 damaged folded leaves per hill',
        phiDays: 14,
        precautions: 'Do not apply more than twice per crop season to prevent resistance buildup.',
        restrictions: 'Avoid application during peak honeybee foraging hours.',
        agronomicSource: AgronomicSource(
          sourceId: 'icar_rice_pop_2023_chlorantraniliprole',
          sourceTitle: 'ICAR-NRRI Package of Practices for Rice Pest Management (2023 Edition)',
          sourceOrganization: 'Indian Council of Agricultural Research - National Rice Research Institute',
          sourceType: 'ICAR Package of Practices',
          verificationStatus: VerificationStatus.verified,
        ),
        verificationStatus: VerificationStatus.verified,
      ),
      const AuthoritativeTreatmentRecord(
        treatmentId: 'rice_leaf_folder_flubendiamide',
        conditionId: 'rice_leaf_folder',
        cropId: 'rice',
        managementType: ManagementType.chemical,
        activeIngredient: 'Flubendiamide',
        formulation: '39.35% SC',
        sourceStatedDose: '50 ml/ha',
        calculatedDose: '0.1 ml/L',
        waterVolume: '500 L/ha',
        applicationMethod: 'Foliar Spray',
        applicationTiming: 'At initial leaf folding symptom onset',
        etlSpecification: '2 folded leaves per hill with live larvae',
        phiDays: 11,
        precautions: 'Maintain uniform spray coverage using hollow-cone nozzle.',
        restrictions: 'Do not tank-mix with strong alkaline formulations.',
        agronomicSource: AgronomicSource(
          sourceId: 'icar_rice_pop_2023_flubendiamide',
          sourceTitle: 'ICAR-IIRR Rice Pest Advisory Bulletin (Table 4.2: Foliar Lepidoptera)',
          sourceOrganization: 'Indian Council of Agricultural Research - IIRR',
          sourceType: 'ICAR Advisory Bulletin',
          verificationStatus: VerificationStatus.verified,
        ),
        verificationStatus: VerificationStatus.verified,
      ),
      const AuthoritativeTreatmentRecord(
        treatmentId: 'rice_leaf_folder_trichogramma',
        conditionId: 'rice_leaf_folder',
        cropId: 'rice',
        managementType: ManagementType.biological,
        biologicalAgent: 'Trichogramma japonicum',
        applicationMethod: 'Inundative Field Release (Egg Parasitoid Cards)',
        applicationTiming: 'Release at 30 and 37 days after transplanting (DAT)',
        precautions: 'Do not apply broad-spectrum chemical insecticides within 7 days before or after parasitoid release.',
        agronomicSource: AgronomicSource(
          sourceId: 'icar_nbair_tricho_rice_2022',
          sourceTitle: 'ICAR - NBAIR Extension Folder 14: Biological Control of Rice Pests',
          sourceOrganization: 'Indian Council of Agricultural Research - NBAIR',
          sourceType: 'ICAR Extension Bulletin',
          verificationStatus: VerificationStatus.verified,
        ),
        verificationStatus: VerificationStatus.verified,
      ),
    ],

    'rice_bacterial_leaf_blight': [
      const AuthoritativeTreatmentRecord(
        treatmentId: 'rice_blb_copper_hydroxide',
        conditionId: 'rice_bacterial_leaf_blight',
        cropId: 'rice',
        managementType: ManagementType.chemical,
        activeIngredient: 'Copper Hydroxide',
        formulation: '77% WP',
        sourceStatedDose: '2.0 - 2.5 g/L',
        calculatedDose: '2.0 g/L',
        waterVolume: '500 L/ha',
        applicationMethod: 'Foliar Spray',
        applicationTiming: 'At first appearance of water-soaked lesions',
        precautions: 'Do not spray during intense direct sunlight or hot afternoon hours.',
        agronomicSource: AgronomicSource(
          sourceId: 'icar_iirr_blb_advisory_2023',
          sourceTitle: 'ICAR-IIRR Compendium of Rice Diseases & Verified Management Options',
          sourceOrganization: 'Indian Council of Agricultural Research - IIRR',
          sourceType: 'ICAR Compendium',
          verificationStatus: VerificationStatus.verified,
        ),
        verificationStatus: VerificationStatus.verified,
      ),
    ],
    'rice_bacterial_leaf_streak': [
      const AuthoritativeTreatmentRecord(
        treatmentId: 'rice_bls_copper_oxychloride',
        conditionId: 'rice_bacterial_leaf_streak',
        cropId: 'rice',
        managementType: ManagementType.chemical,
        activeIngredient: 'Copper Oxychloride',
        formulation: '50% WP',
        sourceStatedDose: '1250 - 1500 g/ha (2.5 - 3.0 g/L)',
        calculatedDose: '2.5 g/L',
        waterVolume: '500 L/ha',
        applicationMethod: 'Foliar Spray',
        applicationTiming: 'At first appearance of translucent or yellow-orange linear streaks between leaf veins',
        precautions: 'Ensure uniform foliage spray coverage. Avoid excess nitrogen top dressing.',
        restrictions: 'Do not tank mix with acidic products or organophosphate insecticides.',
        agronomicSource: AgronomicSource(
          sourceId: 'cibrc_label_claim_rice_bls_copper',
          sourceTitle: 'CIB&RC Major Uses of Pesticides (Bactericides/Fungicides) — Rice Bacterial Diseases',
          sourceOrganization: 'Central Insecticides Board & Registration Committee (CIB&RC)',
          sourceType: 'CIB&RC Authoritative Label Claim',
          verificationStatus: VerificationStatus.verified,
        ),
        verificationStatus: VerificationStatus.verified,
      ),
      const AuthoritativeTreatmentRecord(
        treatmentId: 'rice_bls_copper_hydroxide',
        conditionId: 'rice_bacterial_leaf_streak',
        cropId: 'rice',
        managementType: ManagementType.chemical,
        activeIngredient: 'Copper Hydroxide',
        formulation: '77% WP',
        sourceStatedDose: '1000 g/ha (2.0 g/L)',
        calculatedDose: '2.0 g/L',
        waterVolume: '500 L/ha',
        applicationMethod: 'Foliar Spray',
        applicationTiming: 'At early symptom manifestation or warning alert',
        precautions: 'Spray thoroughly on upper and lower canopy leaves. Apply during clear weather.',
        restrictions: 'Do not repeat more than twice consecutively.',
        agronomicSource: AgronomicSource(
          sourceId: 'icar_nrri_pop_rice_bls_2023',
          sourceTitle: 'ICAR-NRRI Rice Crop Protection Package of Practices',
          sourceOrganization: 'ICAR - National Rice Research Institute',
          sourceType: 'ICAR Package of Practices',
          verificationStatus: VerificationStatus.verified,
        ),
        verificationStatus: VerificationStatus.verified,
      ),
    ],
    'rice_brown_spot': [
      const AuthoritativeTreatmentRecord(
        treatmentId: 'rice_brown_spot_mancozeb',
        conditionId: 'rice_brown_spot',
        cropId: 'rice',
        managementType: ManagementType.chemical,
        activeIngredient: 'Mancozeb',
        formulation: '75% WP',
        sourceStatedDose: '2.0 g/L (1000-1500 g/ha)',
        calculatedDose: '2.0 g/L',
        waterVolume: '500 L/ha',
        applicationMethod: 'Foliar Spray',
        applicationTiming: 'At first appearance of brown spots on leaves',
        etlSpecification: '1-2% leaf area covered with brown lesions',
        phiDays: 15,
        precautions: 'Ensure full coverage of both upper and lower leaf surfaces. Avoid spraying during rain.',
        restrictions: 'Do not spray during strong winds.',
        agronomicSource: AgronomicSource(
          sourceId: 'cibrc_label_claim_rice_brown_spot_mancozeb',
          sourceTitle: 'CIB&RC Major Uses of Pesticides (Fungicides) — Rice Brown Spot',
          sourceOrganization: 'Central Insecticides Board & Registration Committee (CIB&RC)',
          sourceType: 'CIB&RC Authoritative Label Claim',
          verificationStatus: VerificationStatus.verified,
        ),
        verificationStatus: VerificationStatus.verified,
      ),
      const AuthoritativeTreatmentRecord(
        treatmentId: 'rice_brown_spot_propiconazole',
        conditionId: 'rice_brown_spot',
        cropId: 'rice',
        managementType: ManagementType.chemical,
        activeIngredient: 'Propiconazole',
        formulation: '25% EC',
        sourceStatedDose: '1.0 ml/L (500 ml/ha)',
        calculatedDose: '1.0 ml/L',
        waterVolume: '500 L/ha',
        applicationMethod: 'Foliar Spray',
        applicationTiming: 'At booting stage or on initial appearance of spots',
        etlSpecification: '2-3 lesions per leaf at tillering',
        phiDays: 30,
        precautions: 'Do not exceed recommended dose. Follow pre-harvest interval.',
        restrictions: 'Do not spray when rain is imminent.',
        agronomicSource: AgronomicSource(
          sourceId: 'cibrc_label_claim_rice_brown_spot_propiconazole',
          sourceTitle: 'CIB&RC Major Uses of Pesticides (Fungicides) — Rice Brown Spot',
          sourceOrganization: 'Central Insecticides Board & Registration Committee (CIB&RC)',
          sourceType: 'CIB&RC Authoritative Label Claim',
          verificationStatus: VerificationStatus.verified,
        ),
        verificationStatus: VerificationStatus.verified,
      ),
    ],

    'rice_sheath_blight': [
      const AuthoritativeTreatmentRecord(
        treatmentId: 'rice_sheath_hexaconazole',
        conditionId: 'rice_sheath_blight',
        cropId: 'rice',
        managementType: ManagementType.chemical,
        activeIngredient: 'Hexaconazole',
        formulation: '5% SC',
        sourceStatedDose: '2.0 ml/L (1000 ml/ha)',
        calculatedDose: '2.0 ml/L',
        waterVolume: '500 L/ha',
        applicationMethod: 'Foliar Spray',
        applicationTiming: 'Direct spray towards base and sheath of hills at symptom onset',
        etlSpecification: '5-10% infected hills',
        phiDays: 30,
        precautions: 'Direct spray at the plant base where sheath blight lesions originate.',
        agronomicSource: AgronomicSource(
          sourceId: 'cibrc_label_claim_rice_sheath_hexaconazole',
          sourceTitle: 'CIB&RC Major Uses of Pesticides — Rice Sheath Blight',
          sourceOrganization: 'Central Insecticides Board & Registration Committee (CIB&RC)',
          sourceType: 'CIB&RC Authoritative Label Claim',
          verificationStatus: VerificationStatus.verified,
        ),
        verificationStatus: VerificationStatus.verified,
      ),
      const AuthoritativeTreatmentRecord(
        treatmentId: 'rice_sheath_azoxystrobin_difenoconazole',
        conditionId: 'rice_sheath_blight',
        cropId: 'rice',
        managementType: ManagementType.chemical,
        activeIngredient: 'Azoxystrobin + Difenoconazole',
        formulation: '29.6% SC',
        sourceStatedDose: '1.0 ml/L (500 ml/ha)',
        calculatedDose: '1.0 ml/L',
        waterVolume: '500 L/ha',
        applicationMethod: 'Foliar Spray',
        applicationTiming: 'At initiation of sheath lesions at tillering stage',
        etlSpecification: '5% infected hills',
        phiDays: 30,
        precautions: 'Ensure thorough coverage of tillers and sheaths.',
        agronomicSource: AgronomicSource(
          sourceId: 'cibrc_label_claim_rice_sheath_amistar',
          sourceTitle: 'CIB&RC Major Uses of Pesticides — Rice Sheath Blight',
          sourceOrganization: 'Central Insecticides Board & Registration Committee (CIB&RC)',
          sourceType: 'CIB&RC Authoritative Label Claim',
          verificationStatus: VerificationStatus.verified,
        ),
        verificationStatus: VerificationStatus.verified,
      ),
    ],

    'rice_false_smut': [
      const AuthoritativeTreatmentRecord(
        treatmentId: 'rice_false_smut_propiconazole',
        conditionId: 'rice_false_smut',
        cropId: 'rice',
        managementType: ManagementType.chemical,
        activeIngredient: 'Propiconazole',
        formulation: '25% EC',
        sourceStatedDose: '1.0 ml/L (500 ml/ha)',
        calculatedDose: '1.0 ml/L',
        waterVolume: '500 L/ha',
        applicationMethod: 'Foliar Spray',
        applicationTiming: 'At boot leaf stage before panicle emergence (prophylactic)',
        etlSpecification: 'Prophylactic application in endemic areas',
        phiDays: 30,
        precautions: 'Apply at boot leaf stage. Application after smut ball appearance is ineffective.',
        agronomicSource: AgronomicSource(
          sourceId: 'cibrc_label_claim_rice_false_smut_propiconazole',
          sourceTitle: 'CIB&RC Major Uses of Pesticides — Rice False Smut',
          sourceOrganization: 'Central Insecticides Board & Registration Committee (CIB&RC)',
          sourceType: 'CIB&RC Authoritative Label Claim',
          verificationStatus: VerificationStatus.verified,
        ),
        verificationStatus: VerificationStatus.verified,
      ),
    ],

    // ═══════════════════════════════════════════════════════════════════════════
    // COTTON
    // ═══════════════════════════════════════════════════════════════════════════
    'cotton_bacterial_blight': [
      const AuthoritativeTreatmentRecord(
        treatmentId: 'cotton_bb_copper_oxychloride',
        conditionId: 'cotton_bacterial_blight',
        cropId: 'cotton',
        managementType: ManagementType.chemical,
        activeIngredient: 'Copper Oxychloride',
        formulation: '50% WP',
        sourceStatedDose: '1250 - 1500 g/ha',
        calculatedDose: '2.5 - 3.0 g/L',
        waterVolume: '500 L/ha',
        applicationMethod: 'Foliar Spray',
        applicationTiming: 'At first appearance of angular water-soaked leaf spots',
        precautions: 'Ensure thorough coverage of both upper and lower leaf surfaces.',
        agronomicSource: AgronomicSource(
          sourceId: 'icar_cicr_pop_cotton_2023',
          sourceTitle: 'ICAR-CICR Package of Practices for Cotton Crop Protection',
          sourceOrganization: 'Indian Council of Agricultural Research - CICR',
          sourceType: 'ICAR Package of Practices',
          verificationStatus: VerificationStatus.verified,
        ),
        verificationStatus: VerificationStatus.verified,
      ),
    ],

    'cotton_alternaria_leaf_spot': [
      const AuthoritativeTreatmentRecord(
        treatmentId: 'cotton_alternaria_propiconazole',
        conditionId: 'cotton_alternaria_leaf_spot',
        cropId: 'cotton',
        managementType: ManagementType.chemical,
        activeIngredient: 'Propiconazole',
        formulation: '25% EC',
        sourceStatedDose: '500 ml/ha (1.0 ml/L)',
        calculatedDose: '1.0 ml/L',
        waterVolume: '500 L/ha',
        applicationMethod: 'Foliar Spray',
        applicationTiming: 'At early stage of brown necrotic circular leaf spots; repeat at 15-day intervals if required',
        phiDays: 30,
        precautions: 'Ensure uniform foliage spray coverage. Avoid application under scorching sun.',
        agronomicSource: AgronomicSource(
          sourceId: 'cibrc_label_cotton_alternaria_propiconazole',
          sourceTitle: 'CIB&RC Major Uses of Pesticides — Cotton Alternaria Leaf Spot',
          sourceOrganization: 'Central Insecticides Board & Registration Committee (CIB&RC)',
          sourceType: 'CIB&RC Authoritative Label Claim',
          verificationStatus: VerificationStatus.verified,
        ),
        verificationStatus: VerificationStatus.verified,
      ),
      const AuthoritativeTreatmentRecord(
        treatmentId: 'cotton_alternaria_mancozeb',
        conditionId: 'cotton_alternaria_leaf_spot',
        cropId: 'cotton',
        managementType: ManagementType.chemical,
        activeIngredient: 'Mancozeb',
        formulation: '75% WP',
        sourceStatedDose: '1000 - 1250 g/ha (2.0 - 2.5 g/L)',
        calculatedDose: '2.0 g/L',
        waterVolume: '500 L/ha',
        applicationMethod: 'Foliar Spray',
        applicationTiming: 'Apply prophylactically or at first symptom sighting',
        phiDays: 30,
        precautions: 'Do not tank mix with strongly alkaline sprays.',
        agronomicSource: AgronomicSource(
          sourceId: 'icar_cicr_pop_cotton_2023',
          sourceTitle: 'ICAR-CICR Package of Practices for Cotton Crop Protection',
          sourceOrganization: 'Indian Council of Agricultural Research - CICR',
          sourceType: 'ICAR Package of Practices',
          verificationStatus: VerificationStatus.verified,
        ),
        verificationStatus: VerificationStatus.verified,
      ),
    ],

    'cotton_pink_bollworm': [
      const AuthoritativeTreatmentRecord(
        treatmentId: 'cotton_pbw_chlorantraniliprole',
        conditionId: 'cotton_pink_bollworm',
        cropId: 'cotton',
        managementType: ManagementType.chemical,
        activeIngredient: 'Chlorantraniliprole',
        formulation: '18.5% SC',
        sourceStatedDose: '150 ml/ha (0.3 ml/L)',
        calculatedDose: '0.3 ml/L',
        waterVolume: '500 L/ha',
        applicationMethod: 'Foliar Spray',
        applicationTiming: 'At ETL (8-10 moths/trap/night for 3 consecutive days or 10% damaged rosette flowers/bolls)',
        etlSpecification: '10% damaged rosette flowers or 8 moths/trap/night',
        phiDays: 20,
        precautions: 'Target bolls and flowers directly. Alternate chemical classes to prevent resistance.',
        agronomicSource: AgronomicSource(
          sourceId: 'cibrc_label_cotton_pbw_coragen',
          sourceTitle: 'CIB&RC Major Uses of Insecticides — Cotton Pink Bollworm',
          sourceOrganization: 'Central Insecticides Board & Registration Committee (CIB&RC)',
          sourceType: 'CIB&RC Authoritative Label Claim',
          verificationStatus: VerificationStatus.verified,
        ),
        verificationStatus: VerificationStatus.verified,
      ),
    ],

    // ═══════════════════════════════════════════════════════════════════════════
    // CHILLI
    // ═══════════════════════════════════════════════════════════════════════════
    'chilli_anthracnose': [
      const AuthoritativeTreatmentRecord(
        treatmentId: 'chilli_anthracnose_azoxystrobin',
        conditionId: 'chilli_anthracnose',
        cropId: 'chilli',
        managementType: ManagementType.chemical,
        activeIngredient: 'Azoxystrobin',
        formulation: '23% SC',
        sourceStatedDose: '500 ml/ha',
        calculatedDose: '1.0 ml/L',
        waterVolume: '500 L/ha',
        applicationMethod: 'Foliar Spray',
        applicationTiming: 'Initiate spray at flowering / fruit formation stage',
        phiDays: 3,
        precautions: 'Do not make more than 2 sequential applications of strobilurin fungicides.',
        agronomicSource: AgronomicSource(
          sourceId: 'icar_iihr_chilli_pop_2022',
          sourceTitle: 'ICAR-IIHR Package of Practices for Chilli Production & Protection',
          sourceOrganization: 'Indian Council of Agricultural Research - IIHR',
          sourceType: 'ICAR Extension Bulletin',
          verificationStatus: VerificationStatus.verified,
        ),
        verificationStatus: VerificationStatus.verified,
      ),
    ],

    // ═══════════════════════════════════════════════════════════════════════════
    // POTATO
    // ═══════════════════════════════════════════════════════════════════════════
    'potato_late_blight': [
      const AuthoritativeTreatmentRecord(
        treatmentId: 'potato_lb_mancozeb',
        conditionId: 'potato_late_blight',
        cropId: 'potato',
        managementType: ManagementType.chemical,
        activeIngredient: 'Mancozeb',
        formulation: '75% WP',
        sourceStatedDose: '1500 - 2000 g/ha',
        calculatedDose: '2.0 - 2.5 g/L',
        waterVolume: '750 - 1000 L/ha',
        applicationMethod: 'Foliar Spray',
        applicationTiming: 'Prophylactic spray before disease appearance or at forecast alert',
        phiDays: 7,
        precautions: 'Apply as protective spray before continuous overcast/rainy weather.',
        agronomicSource: AgronomicSource(
          sourceId: 'icar_cpri_late_blight_advisory_2022',
          sourceTitle: 'ICAR-CPRI Technical Advisory Bulletin on Potato Late Blight Management',
          sourceOrganization: 'Indian Council of Agricultural Research - CPRI',
          sourceType: 'ICAR Advisory Bulletin',
          verificationStatus: VerificationStatus.verified,
        ),
        verificationStatus: VerificationStatus.verified,
      ),
    ],
  };

  static List<AuthoritativeTreatmentRecord> getTreatmentsForCondition(String conditionId) {
    if (_treatmentsByCondition.containsKey(conditionId)) {
      return _treatmentsByCondition[conditionId]!;
    }
    final clean = conditionId.toLowerCase().trim();
    for (final entry in _treatmentsByCondition.entries) {
      if (entry.key.endsWith(clean) ||
          entry.key.replaceAll(RegExp(r'^[a-z]+_'), '') == clean) {
        return entry.value;
      }
    }
    return const [];
  }
}
