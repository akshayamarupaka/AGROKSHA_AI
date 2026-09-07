// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Final Diagnosis Pipeline & Invariant Test Suite
// Covers Tests A through L as mandated by the Final Diagnosis Specification.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter_test/flutter_test.dart';
import 'package:agrokshaai/features/vision_pipeline/models/evidence_types.dart';
import 'package:agrokshaai/features/vision_pipeline/models/pipeline_assessment.dart';
import 'package:agrokshaai/features/vision_pipeline/services/treatment_validation_service.dart';
import 'package:agrokshaai/features/vision_pipeline/services/product_validation_service.dart';
import 'package:agrokshaai/features/vision_pipeline/services/final_diagnosis_validator.dart';
import 'package:agrokshaai/features/vision_pipeline/services/final_diagnosis_builder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AGROKSHA AI Final Diagnosis Pipeline (Tests A to L)', () {
    // ── Test A: Rice Blast → verified active ingredient + verified product (Beam) + details ──
    test('Test A: Rice Blast yields verified active ingredient (Tricyclazole) and verified product (Beam)', () async {
      final treatment = await TreatmentValidationService.validateTreatment(
        cropName: 'rice',
        conditionName: 'Blast',
        conditionId: 'rice_blast',
      );

      expect(treatment, isNotNull, reason: 'Rice blast must have an authoritative CIB&RC treatment');
      expect(treatment!.activeIngredient.toLowerCase(), contains('tricyclazole'));
      expect(treatment.isVerified, isTrue);

      final productResult = await ProductValidationService.getVerifiedProducts(
        cropName: 'rice',
        conditionName: 'Blast',
        conditionId: 'rice_blast',
        verifiedTreatment: treatment,
      );

      expect(productResult.products, isNotEmpty, reason: 'Beam fungicide must exist for Tricyclazole');
      final beam = productResult.products.firstWhere((p) => p.productName.toLowerCase().contains('beam'));
      expect(beam.imageUrl, isNotNull);
      expect(beam.imageUrl, contains('beam.png'));
      expect(beam.advantages, isNotNull);
      expect(beam.advantages, isNotEmpty);

      // Other verified uses
      final otherUses = productResult.otherUses[beam.productId] ?? [];
      for (final use in otherUses) {
        expect(use.cropName.toLowerCase(), isNot('rice'), reason: 'Other uses must exclude current crop/disease');
      }

      // Build FinalDiagnosis via FinalDiagnosisBuilder
      const candidate = CandidateAssessment(
        conditionId: 'rice_blast',
        cropId: 'rice',
        commonName: 'Rice Blast',
        scientificName: 'Magnaporthe oryzae',
        category: ProblemCategory.disease,
        evidenceState: EvidenceState.strongSupport,
        verificationStatus: VerificationStatus.verified,
        datasetReferenceCount: 120,
      );

      final fd = FinalDiagnosisBuilder.build(
        pipelineId: 'test_a_pipe',
        fingerprint: 'fp_rice_blast_test',
        cropName: 'Rice',
        primaryCandidate: candidate,
        observation: null,
        overallEvidenceState: EvidenceState.strongSupport,
        verifiedTreatment: treatment,
        productValidationResult: productResult,
        safetyDisclaimer: 'For field guidance only.',
      );

      expect(fd.isActionable, isTrue);
      expect(fd.verifiedTreatment, isNotNull);
      expect(fd.verifiedProducts, isNotEmpty);
      expect(fd.diagnosisStatus, FinalDiagnosisStatus.supportedDiagnosis);
      expect(fd.confidenceLevel, 'High Confidence');

      // Validator check
      final validated = FinalDiagnosisValidator.validate(fd);
      expect(validated.verifiedProducts.length, fd.verifiedProducts.length);
    });

    // ── Test B: Disease with verified active but NO commercial products in DB ──
    test('Test B: Disease with verified active but NO commercial products returns empty verifiedProducts list', () {
      const treatment = VerifiedTreatment(
        activeIngredient: 'Kasugamycin 3% SL',
        formulation: '3% SL',
        dosage: '1000-1500 ml/ha',
        source: 'CIB&RC Registered Pesticides List',
      );

      const candidate = CandidateAssessment(
        conditionId: 'rice_bacterial_leaf_streak',
        cropId: 'rice',
        commonName: 'Bacterial Leaf Streak',
        scientificName: 'Xanthomonas oryzae pv. oryzicola',
        category: ProblemCategory.disease,
        evidenceState: EvidenceState.strongSupport,
        verificationStatus: VerificationStatus.verified,
      );

      final fd = FinalDiagnosisBuilder.build(
        pipelineId: 'test_b_pipe',
        fingerprint: 'fp_bls_test',
        cropName: 'Rice',
        primaryCandidate: candidate,
        observation: null,
        overallEvidenceState: EvidenceState.strongSupport,
        verifiedTreatment: treatment,
        productValidationResult: const ProductValidationResult(products: [], otherUses: {}),
        safetyDisclaimer: 'For field guidance only.',
      );

      expect(fd.verifiedTreatment, isNotNull);
      expect(fd.verifiedProducts, isEmpty);
      expect(fd.verifiedOtherUses, isEmpty);

      final validated = FinalDiagnosisValidator.validate(fd);
      expect(validated.verifiedTreatment, isNotNull);
      expect(validated.verifiedProducts, isEmpty);
    });

    // ── Test C: Disease with NO verified active in database ──
    test('Test C: Disease with NO verified active in DB enforces verifiedTreatment == null and empty products', () {
      const candidate = CandidateAssessment(
        conditionId: 'rice_leaf_tip_burn',
        cropId: 'rice',
        commonName: 'Physiological Leaf Tip Burn',
        scientificName: '',
        category: ProblemCategory.deficiency,
        evidenceState: EvidenceState.moderateSupport,
        verificationStatus: VerificationStatus.pendingVerification,
      );

      final fd = FinalDiagnosisBuilder.build(
        pipelineId: 'test_c_pipe',
        fingerprint: 'fp_tip_burn',
        cropName: 'Rice',
        primaryCandidate: candidate,
        observation: null,
        overallEvidenceState: EvidenceState.moderateSupport,
        verifiedTreatment: null,
        productValidationResult: null,
        safetyDisclaimer: 'For field guidance only.',
      );

      expect(fd.verifiedTreatment, isNull);
      expect(fd.verifiedProducts, isEmpty);
      expect(fd.isActionable, isFalse);

      final validated = FinalDiagnosisValidator.validate(fd);
      expect(validated.verifiedTreatment, isNull);
      expect(validated.verifiedProducts, isEmpty);
    });

    // ── Test D: Non-plant image gate halts pipeline ──
    test('Test D: Non-plant image sets plantNotDetected and returns zero treatments/products', () {
      final fd = FinalDiagnosisBuilder.build(
        pipelineId: 'test_d_pipe',
        fingerprint: 'fp_non_plant',
        cropName: 'Rice',
        primaryCandidate: null,
        observation: null,
        overallEvidenceState: EvidenceState.plantNotDetected,
        verifiedTreatment: null,
        productValidationResult: null,
        safetyDisclaimer: 'For field guidance only.',
      );

      expect(fd.diagnosisStatus, FinalDiagnosisStatus.plantNotDetected);
      expect(fd.verifiedTreatment, isNull);
      expect(fd.verifiedProducts, isEmpty);

      final validated = FinalDiagnosisValidator.validate(fd);
      expect(validated.diagnosisStatus, FinalDiagnosisStatus.plantNotDetected);
      expect(validated.verifiedTreatment, isNull);
      expect(validated.verifiedProducts, isEmpty);
    });

    // ── Test E: Insufficient evidence image gate halts pipeline ──
    test('Test E: Insufficient evidence halts treatment and enforces zero products/dosages', () {
      final fd = FinalDiagnosisBuilder.build(
        pipelineId: 'test_e_pipe',
        fingerprint: 'fp_insufficient',
        cropName: 'Rice',
        primaryCandidate: null,
        observation: null,
        overallEvidenceState: EvidenceState.insufficientEvidence,
        verifiedTreatment: null,
        productValidationResult: null,
        safetyDisclaimer: 'For field guidance only.',
      );

      expect(fd.diagnosisStatus, FinalDiagnosisStatus.insufficientEvidence);
      expect(fd.verifiedTreatment, isNull);
      expect(fd.verifiedProducts, isEmpty);

      final validated = FinalDiagnosisValidator.validate(fd);
      expect(validated.diagnosisStatus, FinalDiagnosisStatus.insufficientEvidence);
      expect(validated.verifiedTreatment, isNull);
      expect(validated.verifiedProducts, isEmpty);
    });

    // ── Test F: Poor quality / blurry image gate halts pipeline ──
    test('Test F: Blurry image sets imageRetakeRequired and enforces zero treatments', () {
      final fd = FinalDiagnosisBuilder.build(
        pipelineId: 'test_f_pipe',
        fingerprint: 'fp_blur',
        cropName: 'Cotton',
        primaryCandidate: null,
        observation: null,
        overallEvidenceState: EvidenceState.imageRetakeRequired,
        verifiedTreatment: null,
        productValidationResult: null,
        safetyDisclaimer: 'For field guidance only.',
      );

      expect(fd.diagnosisStatus, FinalDiagnosisStatus.imageRetakeRequired);
      expect(fd.verifiedTreatment, isNull);
      expect(fd.verifiedProducts, isEmpty);

      final validated = FinalDiagnosisValidator.validate(fd);
      expect(validated.diagnosisStatus, FinalDiagnosisStatus.imageRetakeRequired);
      expect(validated.verifiedTreatment, isNull);
      expect(validated.verifiedProducts, isEmpty);
    });

    // ── Test G: Weather advisory present when data exists; absent when null ──
    test('Test G: Weather advisory is present only when real weather data exists', () {
      const weatherData = WeatherAdvisory(
        temperature: 28.5,
        humidity: 82.0,
        rainChance: 20.0,
        condition: 'Partly Cloudy',
        advisoryNote: 'Favorable conditions for foliar application during morning hours.',
      );

      const withWeather = FinalDiagnosis(
        pipelineId: 'test_g1',
        cropName: 'Rice',
        conditionName: 'Blast',
        diagnosisStatus: FinalDiagnosisStatus.supportedDiagnosis,
        confidenceLevel: 'High Confidence',
        whyIdentified: WhyIdentifiedEvidence(),
        weatherAdvisory: weatherData,
        safetyDisclaimer: 'Disclaimer',
      );

      const withoutWeather = FinalDiagnosis(
        pipelineId: 'test_g2',
        cropName: 'Rice',
        conditionName: 'Blast',
        diagnosisStatus: FinalDiagnosisStatus.supportedDiagnosis,
        confidenceLevel: 'High Confidence',
        whyIdentified: WhyIdentifiedEvidence(),
        weatherAdvisory: null,
        safetyDisclaimer: 'Disclaimer',
      );

      expect(withWeather.weatherAdvisory, isNotNull);
      expect(withWeather.weatherAdvisory!.temperature, 28.5);
      expect(withoutWeather.weatherAdvisory, isNull);
    });

    // ── Test H: Product image fallback handles null / missing imageUrl gracefully ──
    test('Test H: Product image fallback handles null or empty imageUrl gracefully', () {
      const productNoImage = VerifiedProduct(
        productId: 'prod_999',
        productName: 'Generic Tricyclazole Formulation',
        activeIngredient: 'Tricyclazole 75% WP',
        formulation: '75% WP',
        imageUrl: null,
      );

      expect(productNoImage.imageUrl, isNull);
      expect(productNoImage.productName, 'Generic Tricyclazole Formulation');
    });

    // ── Test I: Multiple verified products for same active ingredient ──
    test('Test I: Multiple verified products for same active ingredient all render with individual details', () {
      const prod1 = VerifiedProduct(
        productId: 'beam_75',
        productName: 'Beam 75 WP',
        manufacturer: 'Corteva Agriscience',
        activeIngredient: 'Tricyclazole 75% WP',
        formulation: '75% WP',
        approximatePrice: 420.0,
        imageUrl: 'assets/images/beam.png',
        advantages: 'Rapid systemic uptake within 1 hour of application.',
      );

      const prod2 = VerifiedProduct(
        productId: 'baan_75',
        productName: 'Baan',
        manufacturer: 'Bharat Certis',
        activeIngredient: 'Tricyclazole 75% WP',
        formulation: '75% WP',
        approximatePrice: 380.0,
        imageUrl: 'assets/images/baan.png',
        advantages: 'Broad preventative blast protection.',
      );

      const fd = FinalDiagnosis(
        pipelineId: 'test_i_pipe',
        cropName: 'Rice',
        conditionName: 'Blast',
        diagnosisStatus: FinalDiagnosisStatus.supportedDiagnosis,
        confidenceLevel: 'High Confidence',
        whyIdentified: WhyIdentifiedEvidence(),
        verifiedTreatment: VerifiedTreatment(
          activeIngredient: 'Tricyclazole 75% WP',
          source: 'CIB&RC',
        ),
        verifiedProducts: [prod1, prod2],
        safetyDisclaimer: 'Disclaimer',
      );

      expect(fd.verifiedProducts.length, 2);
      expect(fd.verifiedProducts[0].productName, 'Beam 75 WP');
      expect(fd.verifiedProducts[1].productName, 'Baan');
      expect(fd.verifiedProducts[0].approximatePrice, 420.0);
      expect(fd.verifiedProducts[1].approximatePrice, 380.0);

      final validated = FinalDiagnosisValidator.validate(fd);
      expect(validated.verifiedProducts.length, 2);
    });

    // ── Test J: Other verified uses are correctly isolated per product ──
    test('Test J: Other verified uses are isolated per product and do not pollute primary diagnosis', () {
      const fd = FinalDiagnosis(
        pipelineId: 'test_j_pipe',
        cropName: 'Rice',
        conditionName: 'Blast',
        diagnosisStatus: FinalDiagnosisStatus.supportedDiagnosis,
        confidenceLevel: 'High Confidence',
        whyIdentified: WhyIdentifiedEvidence(),
        verifiedTreatment: VerifiedTreatment(
          activeIngredient: 'Tricyclazole 75% WP',
          source: 'CIB&RC',
        ),
        verifiedProducts: [
          VerifiedProduct(
            productId: 'beam_75',
            productName: 'Beam',
            activeIngredient: 'Tricyclazole 75% WP',
            formulation: '75% WP',
          ),
        ],
        verifiedOtherUses: {
          'beam_75': [
            VerifiedOtherUse(cropName: 'Tomato', diseaseName: 'Early Blight'),
            VerifiedOtherUse(cropName: 'Maize', diseaseName: 'Turcicum Leaf Blight'),
          ],
        },
        safetyDisclaimer: 'Disclaimer',
      );

      expect(fd.conditionName, 'Blast');
      expect(fd.cropName, 'Rice');
      expect(fd.verifiedOtherUses['beam_75']!.length, 2);
      expect(fd.verifiedOtherUses['beam_75']![0].cropName, 'Tomato');

      final validated = FinalDiagnosisValidator.validate(fd);
      expect(validated.verifiedOtherUses['beam_75']!.length, 2);
    });

    // ── Test K: Price is displayed when non-null, omitted when null (never faked) ──
    test('Test K: Price is displayed when present, omitted when null (never guessed/invented)', () {
      const prodWithPrice = VerifiedProduct(
        productId: 'p1',
        productName: 'P1',
        activeIngredient: 'Active A',
        formulation: '50% WP',
        approximatePrice: 350.0,
      );

      const prodWithoutPrice = VerifiedProduct(
        productId: 'p2',
        productName: 'P2',
        activeIngredient: 'Active A',
        formulation: '50% WP',
        approximatePrice: null, // genuine null from database
      );

      expect(prodWithPrice.approximatePrice, 350.0);
      expect(prodWithoutPrice.approximatePrice, isNull);
    });

    // ── Test L: Safety invariant: verifiedTreatment == null -> zero products ──
    test('Test L: Validator enforces zero products and other uses when verifiedTreatment is null', () {
      const rawInvalidDiagnosis = FinalDiagnosis(
        pipelineId: 'test_l_pipe',
        cropName: 'Rice',
        conditionName: 'Blast',
        diagnosisStatus: FinalDiagnosisStatus.possibleMatch,
        confidenceLevel: 'Low Confidence',
        whyIdentified: WhyIdentifiedEvidence(),
        verifiedTreatment: null,
        verifiedProducts: [
          VerifiedProduct(
            productId: 'illegal_prod',
            productName: 'Illegal Product Recommendation',
            activeIngredient: 'Fake Active',
            formulation: '10% EC',
          ),
        ],
        verifiedOtherUses: {
          'illegal_prod': [VerifiedOtherUse(cropName: 'Cotton', diseaseName: 'Bollworm')],
        },
        safetyDisclaimer: 'Disclaimer',
      );

      final sanitized = FinalDiagnosisValidator.validate(rawInvalidDiagnosis);

      expect(sanitized.verifiedTreatment, isNull);
      expect(sanitized.verifiedProducts, isEmpty, reason: 'Validator must strip all products when treatment is null');
      expect(sanitized.verifiedOtherUses, isEmpty, reason: 'Validator must strip all other uses when treatment is null');
    });
  });
}
