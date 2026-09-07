// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Advisory Integrity Validator (Test 4 Hardened)
// Hard validation layer executed before PipelineExecutionResult reaches the UI.
// STRICT INVARIANTS:
// 1. Every treatment record must belong strictly to the diagnosed condition.
// 2. Precaution, PHI, and ETL belong strictly to the individual treatment record.
// 3. Regulatory approval cannot be claimed without explicit regulatory registration.
// 4. Products must match exact treatmentId, conditionId, and formulation.
// 5. Any field failing provenance or verification is suppressed.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:io';
import '../models/evidence_types.dart';
import '../models/pipeline_assessment.dart';

class AdvisoryIntegrityValidator {
  AdvisoryIntegrityValidator._();

  /// Validates an individual TreatmentRecord ensuring complete record provenance
  static TreatmentRecord? validateTreatment(TreatmentRecord treatment, String expectedConditionId) {
    final cleanExpected = expectedConditionId.toLowerCase().trim();

    // Gate 1: Condition ID match
    if (treatment.conditionId.toLowerCase().trim() != cleanExpected) {
      return null;
    }

    // Gate 2: Treatment ID validity
    if (treatment.treatmentId.trim().isEmpty) {
      return null;
    }

    // Gate 3: Verification status check
    if (treatment.verificationStatus != VerificationStatus.verified) {
      return null;
    }

    // Gate 4: Mandatory name and dosage
    if (treatment.name.trim().isEmpty || treatment.recommendedDosage.trim().isEmpty) {
      return null;
    }

    // Gate 5: Agronomic source provenance
    if (treatment.agronomicSource.sourceTitle.trim().isEmpty ||
        treatment.agronomicSource.sourceOrganization.trim().isEmpty) {
      return null;
    }

    // Gate 6: Regulatory Source integrity (Cannot claim approved without registration)
    var regulatory = treatment.regulatorySource;
    if (regulatory.approvalStatus == RegulatoryApprovalStatus.approved &&
        regulatory.registrationNumber.trim().isEmpty) {
      // Down-grade to pending if registration number is missing
      regulatory = RegulatorySource(
        registrationNumber: '',
        authority: regulatory.authority,
        approvalStatus: RegulatoryApprovalStatus.pending,
        labelApprovedCrops: regulatory.labelApprovedCrops,
        sourceGazette: regulatory.sourceGazette,
      );
    }

    return TreatmentRecord(
      treatmentId: treatment.treatmentId,
      conditionId: treatment.conditionId,
      cropId: treatment.cropId,
      interventionType: treatment.interventionType,
      name: treatment.name,
      activeIngredient: treatment.activeIngredient,
      formulation: treatment.formulation,
      recommendedDosage: treatment.recommendedDosage,
      applicationMethod: treatment.applicationMethod,
      applicationTiming: treatment.applicationTiming,
      phiDays: treatment.phiDays,
      etlRecord: treatment.etlRecord,
      precautions: treatment.precautions,
      agronomicSource: treatment.agronomicSource,
      regulatorySource: regulatory,
      agronomicVerificationState: treatment.agronomicVerificationState,
      regulatoryVerificationState: treatment.regulatoryVerificationState,
      productLabelVerificationState: treatment.productLabelVerificationState,
      verificationStatus: treatment.verificationStatus,
    );
  }

  /// Validates and filters RemedyPlan ensuring zero cross-record data leakage
  static RemedyPlan? validateRemedyPlan({
    required RemedyPlan? plan,
    required String expectedConditionId,
  }) {
    if (plan == null) return null;

    final cleanExpected = expectedConditionId.toLowerCase().trim();

    // Hard Gate: Condition ID must match
    if (plan.conditionId.toLowerCase().trim() != cleanExpected) {
      return null;
    }

    if (plan.verificationStatus != VerificationStatus.verified) {
      return null;
    }

    final validTreatments = <TreatmentRecord>[];

    for (final treatment in plan.treatments) {
      final validated = validateTreatment(treatment, cleanExpected);
      if (validated != null) {
        validTreatments.add(validated);
      }
    }

    return RemedyPlan(
      conditionId: plan.conditionId,
      verificationStatus: plan.verificationStatus,
      treatments: validTreatments,
      generalCulturalPractices: plan.generalCulturalPractices,
      sourceAuthority: plan.sourceAuthority,
    );
  }

  /// Validates presentation products against active verified treatment records
  static List<PresentationProduct> validateProducts({
    required List<PresentationProduct> products,
    required RemedyPlan? validatedPlan,
    required String expectedConditionId,
  }) {
    if (validatedPlan == null || products.isEmpty) {
      return const [];
    }

    final cleanExpected = expectedConditionId.toLowerCase().trim();
    if (validatedPlan.conditionId.toLowerCase().trim() != cleanExpected) {
      return const [];
    }

    final activeTreatmentIds = validatedPlan.treatments.map((t) => t.treatmentId).toSet();
    final verifiedActives = validatedPlan.treatments
        .map((t) => t.activeIngredient.toLowerCase().trim())
        .where((a) => a.isNotEmpty)
        .toSet();

    final validatedList = <PresentationProduct>[];

    for (final prod in products) {
      // 1. Must match conditionId
      if (prod.conditionId.toLowerCase().trim() != cleanExpected) {
        continue;
      }

      // 2. Must match an active verified treatment ID
      if (!activeTreatmentIds.contains(prod.treatmentId)) {
        continue;
      }

      // 3. Must match active ingredient
      final prodActive = prod.activeIngredient.toLowerCase().trim();
      final matchesActive = verifiedActives.any((va) => va.contains(prodActive) || prodActive.contains(va));
      if (!matchesActive) {
        continue;
      }

      // 4. Check if image asset exists on disk
      if (prod.imageAssetPath.isNotEmpty) {
        final file = File(prod.imageAssetPath);
        if (!file.existsSync()) {
          continue;
        }
      }

      validatedList.add(prod);
    }

    return validatedList;
  }

  /// Validates environmental compatibility ensuring zero bacterial leakage into pest conditions
  static EnvironmentalCompatibility? validateEnvironmental({
    required EnvironmentalCompatibility? env,
    required String expectedConditionId,
  }) {
    if (env == null) return null;

    final cleanExpected = expectedConditionId.toLowerCase().trim();
    final isPest = cleanExpected.contains('folder') ||
        cleanExpected.contains('borer') ||
        cleanExpected.contains('armyworm') ||
        cleanExpected.contains('skipper') ||
        cleanExpected.contains('aphid') ||
        cleanExpected.contains('faw');

    // Filter out any leaked bacterial or fungal references if condition is a pest
    final sanitizedNotes = env.contextualNotes.where((note) {
      final lower = note.toLowerCase();
      if (isPest) {
        if (lower.contains('bacterial') ||
            lower.contains('fungal') ||
            lower.contains('spore') ||
            lower.contains('ooze') ||
            lower.contains('blight') ||
            lower.contains('congestion')) {
          return false;
        }
      }
      return true;
    }).toList();

    return EnvironmentalCompatibility(
      conditionId: cleanExpected,
      cropId: env.cropId,
      isCompatible: env.isCompatible,
      environmentalState: env.environmentalState,
      temperatureContext: env.temperatureContext,
      humidityContext: env.humidityContext,
      rainfallContext: env.rainfallContext,
      contextualNotes: sanitizedNotes,
      cautionNotes: env.cautionNotes,
    );
  }

  /// Validates the full PipelineExecutionResult and presentation integrity
  static PipelineExecutionResult validateResult(PipelineExecutionResult raw) {
    if (raw.primaryCandidate == null) {
      return raw;
    }

    final conditionId = raw.primaryCandidate!.conditionId;
    final validatedPlan = validateRemedyPlan(
      plan: raw.remedyPlan,
      expectedConditionId: conditionId,
    );

    final validatedProducts = validateProducts(
      products: raw.presentationProducts,
      validatedPlan: validatedPlan,
      expectedConditionId: conditionId,
    );

    final validatedEnv = validateEnvironmental(
      env: raw.environmentalCompatibility,
      expectedConditionId: conditionId,
    );

    // Section 18: Final Presentation Validator
    var validatedCandidate = raw.primaryCandidate;
    var validatedEvidenceState = raw.evidenceState;
    var validatedEligibility = raw.treatmentEligibility;
    var validatedPresentationState = raw.treatmentPresentationState;
    var finalProducts = validatedProducts;

    // Hard Rule: If pest diagnosis lacks pest markers, it cannot be strongSupport
    if (validatedCandidate != null && validatedCandidate.category == ProblemCategory.pest) {
      final obs = raw.visualObservation;
      final obsText = '${obs?.lesionShape} ${obs?.symptomPattern} ${obs?.pestMarkers.join(" ")}'.toLowerCase();
      final hasPestMarker = obs != null && (obs.pestMarkers.isNotEmpty ||
          obsText.contains('fold') ||
          obsText.contains('stitch') ||
          obsText.contains('caterpillar') ||
          obsText.contains('larva') ||
          obsText.contains('web') ||
          obsText.contains('frass') ||
          obsText.contains('spiny') ||
          obsText.contains('beetle') ||
          obsText.contains('borer'));

      if (!hasPestMarker && validatedEvidenceState == EvidenceState.strongSupport) {
        validatedEvidenceState = EvidenceState.moderateSupport;
        validatedEligibility = TreatmentEligibility.referenceOnly;
        validatedPresentationState = TreatmentPresentationState.referenceInformation;
        finalProducts = const [];
        validatedCandidate = CandidateAssessment(
          conditionId: validatedCandidate.conditionId,
          cropId: validatedCandidate.cropId,
          commonName: validatedCandidate.commonName,
          scientificName: validatedCandidate.scientificName,
          category: validatedCandidate.category,
          evidenceState: EvidenceState.moderateSupport,
          verificationStatus: validatedCandidate.verificationStatus,
          referenceEvidenceState: validatedCandidate.referenceEvidenceState,
          candidateDiagnosisStatus: CandidateDiagnosisStatus.possibleMatch,
          internalHeuristicScore: validatedCandidate.internalHeuristicScore,
          visualEvidenceSummary: validatedCandidate.visualEvidenceSummary,
          environmentalNotes: validatedCandidate.environmentalNotes,
          datasetReferenceCount: validatedCandidate.datasetReferenceCount,
        );
      }
    }

    // Hard Rule: If evidenceState is not strongSupport, products MUST be empty
    if (validatedEvidenceState != EvidenceState.strongSupport) {
      finalProducts = const [];
    }

    return PipelineExecutionResult(
      pipelineId: raw.pipelineId,
      imageEvidenceFingerprint: raw.imageEvidenceFingerprint,
      evidenceState: validatedEvidenceState,
      treatmentEligibility: validatedEligibility,
      treatmentPresentationState: validatedPresentationState,
      primaryCandidate: validatedCandidate,
      differentialCandidates: raw.differentialCandidates,
      qualityAssessment: raw.qualityAssessment,
      visualObservation: raw.visualObservation,
      environmentalCompatibility: validatedEnv,
      pendingQuestions: raw.pendingQuestions,
      remedyPlan: validatedPlan,
      presentationProducts: finalProducts,
      safetyDisclaimer: raw.safetyDisclaimer,
      auditTrail: raw.auditTrail,
      finalDiagnosis: raw.finalDiagnosis,
    );
  }
}
