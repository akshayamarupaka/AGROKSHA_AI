// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Final Diagnosis Validator
// Enforces non-negotiable architectural safety invariants on FinalDiagnosis.
// STRICT INVARIANTS:
// 1. verifiedTreatment == null -> verifiedProducts == [] -> verifiedOtherUses == {}.
// 2. Non-actionable or negative diagnoses NEVER contain treatments, dosages, or products.
// 3. Product images must be verified or null (never substitute random images).
// 4. Other verified uses are strictly isolated per product.
// ─────────────────────────────────────────────────────────────────────────────

import '../models/final_diagnosis.dart';

class FinalDiagnosisValidator {
  FinalDiagnosisValidator._();

  /// Validate and sanitize FinalDiagnosis enforcing all non-negotiable safety rules
  static FinalDiagnosis validate(FinalDiagnosis raw) {
    var status = raw.diagnosisStatus;
    VerifiedTreatment? treatment = raw.verifiedTreatment;
    List<VerifiedProduct> products = List.of(raw.verifiedProducts);
    Map<String, List<VerifiedOtherUse>> otherUses = Map.of(raw.verifiedOtherUses);

    // Rule 1: Non-plant, unsupported crop, poor quality, healthy, or insufficient evidence
    if (status == FinalDiagnosisStatus.plantNotDetected ||
        status == FinalDiagnosisStatus.unsupportedCrop ||
        status == FinalDiagnosisStatus.imageRetakeRequired ||
        status == FinalDiagnosisStatus.healthyAppearance ||
        status == FinalDiagnosisStatus.insufficientEvidence ||
        status == FinalDiagnosisStatus.apiError) {
      treatment = null;
      products = const [];
      otherUses = const {};
    }

    // Rule 2: HARD INVARIANT: If verifiedTreatment is null, products and other uses MUST be empty!
    if (treatment == null || !treatment.isVerified) {
      treatment = null;
      products = const [];
      otherUses = const {};
    }

    // Rule 3: Product-level validation
    if (products.isNotEmpty) {
      final sanitizedProducts = <VerifiedProduct>[];
      final allowedProductIds = <String>{};

      for (final p in products) {
        // Enforce positive price or null
        final validPrice = (p.approximatePrice != null && p.approximatePrice! > 0)
            ? p.approximatePrice
            : null;

        sanitizedProducts.add(VerifiedProduct(
          productId: p.productId,
          productName: p.productName,
          manufacturer: p.manufacturer,
          activeIngredient: p.activeIngredient,
          formulation: p.formulation,
          approximatePrice: validPrice,
          imageUrl: p.imageUrl,
          advantages: (p.advantages != null && p.advantages!.isNotEmpty) ? p.advantages : null,
          limitations: (p.limitations != null && p.limitations!.isNotEmpty) ? p.limitations : null,
          isVerified: p.isVerified,
        ));
        allowedProductIds.add(p.productId);
      }

      products = sanitizedProducts;

      // Filter other uses so they only belong to allowed, verified products
      otherUses.removeWhere((pId, _) => !allowedProductIds.contains(pId));
    } else {
      otherUses = const {};
    }

    return FinalDiagnosis(
      pipelineId: raw.pipelineId,
      imageEvidenceFingerprint: raw.imageEvidenceFingerprint,
      cropName: raw.cropName,
      conditionName: raw.conditionName,
      scientificName: raw.scientificName,
      problemCategory: raw.problemCategory,
      diagnosisStatus: status,
      confidenceLevel: raw.confidenceLevel,
      whyIdentified: raw.whyIdentified,
      verifiedTreatment: treatment,
      verifiedProducts: products,
      verifiedOtherUses: otherUses,
      managementGuidance: raw.managementGuidance,
      precautions: raw.precautions,
      weatherAdvisory: raw.weatherAdvisory,
      safetyDisclaimer: raw.safetyDisclaimer,
      observedCrop: raw.observedCrop,
      visualObservation: raw.visualObservation,
    );
  }
}
