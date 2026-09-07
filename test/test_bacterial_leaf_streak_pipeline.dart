// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Bacterial Leaf Streak Pipeline Unit Test
// Verifies:
// 1. Bacterial Leaf Streak retrieval with interveinal linear parallel streaks.
// 2. Bactericide treatment validation (Copper Oxychloride 50% WP).
// 3. Recommended verified products (Blitox 50 WP, Blue Copper).
// 4. Strict chemical congruence: no Mancozeb/Tilt leaking into BLS treatment.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter_test/flutter_test.dart';
import 'package:agrokshaai/features/vision_pipeline/models/evidence_types.dart';
import 'package:agrokshaai/features/vision_pipeline/models/visual_observation.dart';
import 'package:agrokshaai/features/vision_pipeline/models/disease_candidate.dart';
import 'package:agrokshaai/features/vision_pipeline/services/disease_knowledge_retrieval_service.dart';
import 'package:agrokshaai/features/vision_pipeline/services/treatment_validation_service.dart';
import 'package:agrokshaai/features/vision_pipeline/services/product_validation_service.dart';
import 'package:agrokshaai/features/dataset_intelligence/repositories/agricultural_knowledge_repository.dart';
import 'package:agrokshaai/features/dataset_intelligence/repositories/management_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Rice Bacterial Leaf Streak (BLS) Pipeline Tests', () {
    test('1. Step 3 retrieves rice_bacterial_leaf_streak when interveinal linear streaks are observed', () async {
      const observation = VisualObservation(
        plantPresence: PlantPresence.plantPresent,
        observedCrop: 'rice',
        cropVerification: CropVerification.supportedCrop,
        symptomStatus: SymptomStatus.visibleAbnormality,
        plantOrgan: PlantOrgan.leaf,
        lesionShape: 'narrow linear interveinal parallel streaks',
        lesionColor: 'straw-yellow to dark reddish-brown',
        symptomPattern: 'interveinal linear lesions strictly confined between leaf veins with amber droplets',
        pestMarkers: [],
        visualCandidateNames: ['Bacterial Leaf Streak'],
      );

      final result = await DiseaseKnowledgeRetrievalService.retrieveCandidates(
        observation: observation,
        selectedCrop: 'rice',
      );

      expect(result.status, equals(DiseaseRetrievalStatus.success));
      expect(result.candidates, isNotEmpty);

      final top = result.candidates.first;
      expect(top.conditionId, equals('rice_bacterial_leaf_streak'));
      expect(top.conditionName, equals('Bacterial Leaf Streak'));
      expect(top.scientificName, equals('Xanthomonas oryzae pv. oryzicola'));
      expect(top.category, equals(ProblemCategory.disease));
      expect(top.matchedEvidence, isNotEmpty);
    });

    test('2. Treatment validation retrieves Copper Oxychloride bactericide for BLS', () async {
      final treatment = await TreatmentValidationService.validateTreatment(
        cropName: 'Rice',
        conditionName: 'Bacterial Leaf Streak',
        conditionId: 'rice_bacterial_leaf_streak',
      );

      expect(treatment, isNotNull);
      expect(treatment!.activeIngredient, contains('Copper Oxychloride'));
      expect(treatment.formulation, equals('50% WP'));
      expect(treatment.dosage, contains('2.5'));
      expect(treatment.source, contains('CIB&RC'));
      // Ensure Mancozeb is NOT recommended for BLS
      expect(treatment.activeIngredient, isNot(contains('Mancozeb')));
    });

    test('3. Product validation returns Blitox and Blue Copper matching Copper Oxychloride', () async {
      final treatment = await TreatmentValidationService.validateTreatment(
        cropName: 'Rice',
        conditionName: 'Bacterial Leaf Streak',
        conditionId: 'rice_bacterial_leaf_streak',
      );

      expect(treatment, isNotNull);

      final productResult = await ProductValidationService.getVerifiedProducts(
        cropName: 'Rice',
        conditionName: 'Bacterial Leaf Streak',
        conditionId: 'rice_bacterial_leaf_streak',
        verifiedTreatment: treatment!,
      );

      expect(productResult.products, isNotEmpty);

      // Verify all products are Copper Oxychloride based
      for (final prod in productResult.products) {
        expect(prod.activeIngredient.toLowerCase(), contains('copper oxychloride'));
        expect(prod.isVerified, isTrue);
        expect(prod.approximatePrice, isNotNull);
        expect(prod.approximatePrice! > 0, isTrue);
        expect(prod.advantages, isNotNull);
        expect(prod.limitations, isNotNull);
      }

      final productNames = productResult.products.map((p) => p.productName.toLowerCase()).toList();
      expect(productNames.any((n) => n.contains('blitox')), isTrue);
      expect(productNames.any((n) => n.contains('blue copper')), isTrue);

      // Verify no fungicides (Mancozeb, Tilt) leak into BLS recommendations
      expect(productNames.any((n) => n.contains('m-45') || n.contains('tilt') || n.contains('beam')), isFalse);
    });

    test('4. Agricultural knowledge and management repositories have authentic BLS data', () {
      final kn = AgriculturalKnowledgeRepository.getKnowledge('rice_bacterial_leaf_streak');
      expect(kn, isNotNull);
      expect(kn!.scientificName, equals('Xanthomonas oryzae pv. oryzicola'));
      expect(kn.symptoms, isNotEmpty);
      expect(kn.symptoms.any((s) => s.contains('interveinal')), isTrue);

      final treatments = ManagementRepository.getTreatmentsForCondition('rice_bacterial_leaf_streak');
      expect(treatments, isNotEmpty);
      final chem = treatments.firstWhere((t) => t.managementType == ManagementType.chemical);
      expect(chem.activeIngredient, equals('Copper Oxychloride'));
      expect(chem.formulation, equals('50% WP'));
    });
  });
}
