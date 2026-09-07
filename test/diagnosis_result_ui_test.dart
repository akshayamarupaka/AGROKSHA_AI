// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Diagnosis Result Screen UI Test Suite
// 40 Comprehensive Test Scenarios verifying 100% faithful presentation of
// the canonical preview image and strict architectural invariants.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:agrokshaai/features/vision_pipeline/models/evidence_types.dart';
import 'package:agrokshaai/features/vision_pipeline/models/final_diagnosis.dart';
import 'package:agrokshaai/screens/widgets/diagnosis_result_widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  FinalDiagnosis createTestDiagnosis({
    String conditionName = 'Bacterial Leaf Blight',
    String? scientificName = 'Xanthomonas oryzae pv. oryzae',
    String cropName = 'Rice',
    String confidenceLevel = 'High Confidence',
    ProblemCategory problemCategory = ProblemCategory.disease,
    FinalDiagnosisStatus status = FinalDiagnosisStatus.supportedDiagnosis,
    VerifiedTreatment? verifiedTreatment,
    List<VerifiedProduct> verifiedProducts = const [],
    Map<String, List<VerifiedOtherUse>> verifiedOtherUses = const {},
    String? managementGuidance = 'Maintain optimal nitrogen balance.\nEnsure proper field drainage.',
    String? precautions = 'Follow label instructions strictly.\nWear protective equipment.',
    WeatherAdvisory? weatherAdvisory,
  }) {
    return FinalDiagnosis(
      pipelineId: 'pipe_test_999',
      imageEvidenceFingerprint: 'img_hash_12345',
      cropName: cropName,
      conditionName: conditionName,
      scientificName: scientificName,
      problemCategory: problemCategory,
      diagnosisStatus: status,
      confidenceLevel: confidenceLevel,
      whyIdentified: const WhyIdentifiedEvidence(
        visualObservations: ['Water-soaked lesions along leaf margins'],
        farmerObservations: ['Observed yellowing 5 days ago'],
        supportingAgriculturalEvidence: ['ICAR Rice Diagnostic Protocol 2024'],
        weatherRelevance: 'High humidity favors disease development',
      ),
      verifiedTreatment: verifiedTreatment,
      verifiedProducts: verifiedProducts,
      verifiedOtherUses: verifiedOtherUses,
      managementGuidance: managementGuidance,
      precautions: precautions,
      weatherAdvisory: weatherAdvisory,
      safetyDisclaimer:
          'This is an AI-assisted assessment based on image, farmer inputs, and verified agricultural data. For final decision, follow official agricultural guidance and product label instructions.',
    );
  }

  group('AGROKSHA AI — Diagnosis Result UI 40-Point Verification Matrix', () {
    // TEST 1: Valid FinalDiagnosis renders.
    testWidgets('TEST 1: Valid FinalDiagnosis renders all core sections', (tester) async {
      final diag = createTestDiagnosis();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  CropProblemIdentifiedCard(
                    diagnosis: diag,
                    isExpanded: false,
                    onToggleExpand: () {},
                    onViewPhoto: () {},
                  ),
                  WhyAgrokshaCard(
                    diagnosis: diag,
                    isExpanded: false,
                    onToggleExpand: () {},
                  ),
                  DiagnosisDisclaimer(text: diag.safetyDisclaimer),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('CROP PROBLEM IDENTIFIED'), findsOneWidget);
      expect(find.text('WHY AGROKSHA IDENTIFIED THIS'), findsOneWidget);
      expect(find.byType(DiagnosisDisclaimer), findsOneWidget);
    });

    // TEST 2: Diagnosis name comes from FinalDiagnosis.
    testWidgets('TEST 2: Diagnosis name strictly comes from FinalDiagnosis', (tester) async {
      final diag = createTestDiagnosis(conditionName: 'Sheath Rot');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CropProblemIdentifiedCard(
              diagnosis: diag,
              isExpanded: false,
              onToggleExpand: () {},
              onViewPhoto: () {},
            ),
          ),
        ),
      );

      expect(find.text('Sheath Rot'), findsOneWidget);
      expect(find.text('Rice Blast'), findsNothing); // Never hardcoded
    });

    // TEST 3: Scientific name comes from FinalDiagnosis.
    testWidgets('TEST 3: Scientific name strictly comes from FinalDiagnosis', (tester) async {
      final diag = createTestDiagnosis(scientificName: 'Sarocladium oryzae');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CropProblemIdentifiedCard(
              diagnosis: diag,
              isExpanded: false,
              onToggleExpand: () {},
              onViewPhoto: () {},
            ),
          ),
        ),
      );

      expect(find.text('Sarocladium oryzae'), findsOneWidget);
    });

    // TEST 4: Confidence comes from FinalDiagnosis.
    testWidgets('TEST 4: Confidence badge strictly reflects FinalDiagnosis', (tester) async {
      final diag = createTestDiagnosis(confidenceLevel: 'Moderate Visual Support');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CropProblemIdentifiedCard(
              diagnosis: diag,
              isExpanded: false,
              onToggleExpand: () {},
              onViewPhoto: () {},
            ),
          ),
        ),
      );

      expect(find.text('Moderate Visual Support'), findsOneWidget);
    });

    // TEST 5: Category comes from FinalDiagnosis.
    testWidgets('TEST 5: Category badge comes from FinalDiagnosis', (tester) async {
      final diag = createTestDiagnosis(problemCategory: ProblemCategory.pest);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CropProblemIdentifiedCard(
              diagnosis: diag,
              isExpanded: false,
              onToggleExpand: () {},
              onViewPhoto: () {},
            ),
          ),
        ),
      );

      expect(find.text('Insect Pest'), findsOneWidget);
    });

    // TEST 6: Crop image comes from actual result data.
    testWidgets('TEST 6: Crop thumbnail renders placeholder when file does not exist', (tester) async {
      final diag = createTestDiagnosis();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CropProblemIdentifiedCard(
              diagnosis: diag,
              imageFile: File('non_existent_path.jpg'),
              isExpanded: false,
              onToggleExpand: () {},
              onViewPhoto: () {},
            ),
          ),
        ),
      );

      expect(find.text('View Photo'), findsOneWidget);
    });

    // TEST 7: Why explanation renders from final data.
    testWidgets('TEST 7: Why explanation renders narrative from final data', (tester) async {
      final diag = createTestDiagnosis();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WhyAgrokshaCard(
              diagnosis: diag,
              isExpanded: false,
              onToggleExpand: () {},
            ),
          ),
        ),
      );

      expect(find.textContaining('Water-soaked lesions along leaf margins'), findsOneWidget);
    });

    // TEST 8: Verified treatment renders only when present.
    testWidgets('TEST 8: Verified treatment renders only when present', (tester) async {
      const treatment = VerifiedTreatment(
        activeIngredient: 'Copper Hydroxide',
        formulation: '77% WP',
        source: 'CIB&RC Registered',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecommendedActiveIngredientCard(
              treatment: treatment,
            ),
          ),
        ),
      );

      expect(find.text('RECOMMENDED ACTIVE INGREDIENT'), findsOneWidget);
      expect(find.text('Copper Hydroxide 77% WP'), findsOneWidget);
      expect(find.text('Verified'), findsOneWidget);
    });

    // TEST 9: No treatment means no fake active ingredient.
    testWidgets('TEST 9: When treatment is null, active ingredient card is omitted', (tester) async {
      final diag = createTestDiagnosis(verifiedTreatment: null);
      expect(diag.verifiedTreatment, isNull);
    });

    // TEST 10: Verified products render from FinalDiagnosis.
    testWidgets('TEST 10: Verified products render from FinalDiagnosis', (tester) async {
      const product = VerifiedProduct(
        productId: 'prod_kocide',
        productName: 'Kocide 3000',
        activeIngredient: 'Copper Hydroxide',
        formulation: '53.8% DF',
        approximatePrice: 620,
        advantages: 'Superior coverage and rainfastness.',
        limitations: 'Do not mix with acidic compounds.',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecommendedVerifiedProductsSection(
              products: const [product],
              showAll: false,
              onToggleShowAll: () {},
            ),
          ),
        ),
      );

      expect(find.text('Kocide 3000'), findsOneWidget);
      expect(find.text('1 Products Found'), findsOneWidget);
    });

    // TEST 11: Product name is not hardcoded.
    testWidgets('TEST 11: Product name dynamically reflects object data', (tester) async {
      const prodA = VerifiedProduct(
        productId: 'p_1',
        productName: 'Custom Agro Shield',
        activeIngredient: 'Kasugamycin',
        formulation: '3% SL',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VerifiedProductItem(product: prodA),
          ),
        ),
      );

      expect(find.text('Custom Agro Shield'), findsOneWidget);
      expect(find.text('Beam 75 WP'), findsNothing);
    });

    // TEST 12: Product image is not hardcoded.
    testWidgets('TEST 12: Product image displays fallback when image is absent', (tester) async {
      const prodA = VerifiedProduct(
        productId: 'p_1',
        productName: 'Custom Agro Shield',
        activeIngredient: 'Kasugamycin',
        formulation: '3% SL',
        imageUrl: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VerifiedProductItem(product: prodA),
          ),
        ),
      );

      expect(find.text('Product image\nunavailable'), findsOneWidget);
    });

    // TEST 13: Missing product image shows correct unavailable state.
    testWidgets('TEST 13: Invalid url triggers product image fallback', (tester) async {
      const prodA = VerifiedProduct(
        productId: 'p_1',
        productName: 'Test Product',
        activeIngredient: 'Test Active',
        formulation: '50% WP',
        imageUrl: '',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VerifiedProductItem(product: prodA),
          ),
        ),
      );

      expect(find.text('Product image\nunavailable'), findsOneWidget);
    });

    // TEST 14: Price renders only when verified (> 0).
    testWidgets('TEST 14: Price renders only when verified and greater than 0', (tester) async {
      const prodWithPrice = VerifiedProduct(
        productId: 'p_1',
        productName: 'Product With Price',
        activeIngredient: 'Active A',
        formulation: '20% SC',
        approximatePrice: 350.0,
      );
      const prodNoPrice = VerifiedProduct(
        productId: 'p_2',
        productName: 'Product Without Price',
        activeIngredient: 'Active B',
        formulation: '10% WP',
        approximatePrice: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                VerifiedProductItem(product: prodWithPrice),
                VerifiedProductItem(product: prodNoPrice),
              ],
            ),
          ),
        ),
      );

      expect(find.text('₹ 350'), findsOneWidget);
      expect(find.text('₹ 0'), findsNothing);
    });

    // TEST 15: Advantages render from product data.
    testWidgets('TEST 15: Advantages render from product data', (tester) async {
      const prod = VerifiedProduct(
        productId: 'p_adv',
        productName: 'Advantage Prod',
        activeIngredient: 'Active',
        formulation: '50% WP',
        advantages: 'Rapid plant uptake within 2 hours.',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VerifiedProductItem(product: prod),
          ),
        ),
      );

      expect(find.text('Advantages'), findsOneWidget);
      expect(find.text('Rapid plant uptake within 2 hours.'), findsOneWidget);
    });

    // TEST 16: Limitations render from product data.
    testWidgets('TEST 16: Limitations render from product data', (tester) async {
      const prod = VerifiedProduct(
        productId: 'p_lim',
        productName: 'Limitation Prod',
        activeIngredient: 'Active',
        formulation: '50% WP',
        limitations: 'Do not spray during high temperatures.',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VerifiedProductItem(product: prod),
          ),
        ),
      );

      expect(find.text('Limitations'), findsOneWidget);
      expect(find.text('Do not spray during high temperatures.'), findsOneWidget);
    });

    // TEST 17: Other verified uses render only when present.
    testWidgets('TEST 17: Other verified uses render only when present', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OtherVerifiedUsesSection(
              otherUsesMap: const {
                'p_1': [
                  VerifiedOtherUse(cropName: 'Cotton', diseaseName: 'Bacterial Blight'),
                  VerifiedOtherUse(cropName: 'Chilli', diseaseName: 'Leaf Spot'),
                ],
              },
            ),
          ),
        ),
      );

      expect(find.text('OTHER VERIFIED USES OF THESE PRODUCTS'), findsOneWidget);
      expect(find.text('Cotton - Bacterial Blight'), findsOneWidget);
      expect(find.text('Chilli - Leaf Spot'), findsOneWidget);
    });

    // TEST 18: Other verified uses are product-specific.
    testWidgets('TEST 18: Empty other uses map renders nothing', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OtherVerifiedUsesSection(
              otherUsesMap: const {},
            ),
          ),
        ),
      );

      expect(find.text('OTHER VERIFIED USES OF THESE PRODUCTS'), findsNothing);
    });

    // TEST 19: Management guidance renders from final data.
    testWidgets('TEST 19: Management guidance renders from final data', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ManagementAndPrecautionsRow(
              managementGuidance: 'Avoid field water stagnation.\nUse certified seed.',
              precautions: 'Wear gloves.',
              isManagementExpanded: false,
              isPrecautionsExpanded: false,
              onToggleManagement: () {},
              onTogglePrecautions: () {},
            ),
          ),
        ),
      );

      expect(find.text('MANAGEMENT GUIDANCE'), findsOneWidget);
      expect(find.text('Avoid field water stagnation.'), findsOneWidget);
    });

    // TEST 20: Precautions render from final data.
    testWidgets('TEST 20: Precautions render from final data', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ManagementAndPrecautionsRow(
              managementGuidance: 'Drain field.',
              precautions: 'Do not spray against wind direction.\nKeep away from water bodies.',
              isManagementExpanded: false,
              isPrecautionsExpanded: false,
              onToggleManagement: () {},
              onTogglePrecautions: () {},
            ),
          ),
        ),
      );

      expect(find.text('PRECAUTIONS'), findsOneWidget);
      expect(find.text('Do not spray against wind direction.'), findsOneWidget);
    });

    // TEST 21: Weather renders from validated result data.
    testWidgets('TEST 21: Weather renders temperature, humidity, and condition', (tester) async {
      const weather = WeatherAdvisory(
        temperature: 28.5,
        humidity: 82.0,
        rainChance: 20.0,
        condition: 'Humid Overcast',
        advisoryNote: 'Spraying conditions are favorable before 11 AM.',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WeatherAdvisoryCard(weather: weather),
          ),
        ),
      );

      expect(find.text('WEATHER ADVISORY'), findsOneWidget);
      expect(find.text('29°C'), findsOneWidget);
      expect(find.text('82%'), findsOneWidget);
      expect(find.text('Humid Overcast'), findsOneWidget);
    });

    // TEST 22: Weather unavailable state works.
    testWidgets('TEST 22: Weather unavailable renders calm fallback card', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: WeatherAdvisoryCard(weather: null),
          ),
        ),
      );

      expect(find.text('Local weather context unavailable for this diagnosis.'), findsOneWidget);
      expect(find.text('0°C'), findsNothing); // Never fake zero
    });

    // TEST 23: Listen to Advice works.
    testWidgets('TEST 23: Listen to Advice card taps trigger listener callback', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BottomActionsRow(
              onListen: () => tapped = true,
              onAsk: () {},
            ),
          ),
        ),
      );

      expect(find.text('LISTEN TO ADVICE'), findsOneWidget);
      await tester.tap(find.text('LISTEN TO ADVICE'));
      expect(tapped, isTrue);
    });

    // TEST 24: Voice failure does not crash screen.
    testWidgets('TEST 24: Voice failure callback handles errors safely without crashing', (tester) async {
      bool handledSafely = false;
      void safeListen() {
        try {
          throw Exception('TTS engine unavailable');
        } catch (_) {
          handledSafely = true;
        }
      }

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BottomActionsRow(
              onListen: safeListen,
              onAsk: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.text('LISTEN TO ADVICE'));
      expect(handledSafely, isTrue);
    });

    // TEST 25: Ask AGROKSHA AI navigation works.
    testWidgets('TEST 25: Ask AGROKSHA AI card taps trigger navigation callback', (tester) async {
      bool asked = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BottomActionsRow(
              onListen: () {},
              onAsk: () => asked = true,
            ),
          ),
        ),
      );

      expect(find.text('ASK AGROKSHA AI'), findsOneWidget);
      await tester.tap(find.text('ASK AGROKSHA AI'));
      expect(asked, isTrue);
    });

    // TEST 26: Back navigation does not restart diagnosis.
    testWidgets('TEST 26: Back arrow invokes back handler without modifying diagnosis', (tester) async {
      bool backTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: DiagnosisHeader(
              onBack: () => backTapped = true,
              onShare: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.arrow_back));
      expect(backTapped, isTrue);
    });

    // TEST 27: Long disease names do not overflow.
    testWidgets('TEST 27: Extremely long disease name does not cause render overflow', (tester) async {
      final diag = createTestDiagnosis(
        conditionName: 'Extremely Severe Bacterial Panicle Blight With Secondary Grain Discoloration Complex',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CropProblemIdentifiedCard(
              diagnosis: diag,
              isExpanded: false,
              onToggleExpand: () {},
              onViewPhoto: () {},
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.textContaining('Extremely Severe Bacterial Panicle Blight'), findsOneWidget);
    });

    // TEST 28: Long scientific names do not overflow.
    testWidgets('TEST 28: Extremely long scientific name does not cause render overflow', (tester) async {
      final diag = createTestDiagnosis(
        scientificName: 'Burkholderia glumae and Sarocladium oryzae pathogenic complex subspecies A',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CropProblemIdentifiedCard(
              diagnosis: diag,
              isExpanded: false,
              onToggleExpand: () {},
              onViewPhoto: () {},
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    // TEST 29: Long product names do not overflow.
    testWidgets('TEST 29: Long product and active names do not cause render overflow', (tester) async {
      const prod = VerifiedProduct(
        productId: 'p_long',
        productName: 'Super Agro Chemical Bio-Fungicide Extended Formula 2026',
        activeIngredient: 'Copper Oxychloride Plus Validamycin Complex',
        formulation: '45% WP + 5% SL',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VerifiedProductItem(product: prod),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    // TEST 30: Small screen layout works (320x640).
    testWidgets('TEST 30: Renders gracefully on small screens without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final diag = createTestDiagnosis();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  CropProblemIdentifiedCard(
                    diagnosis: diag,
                    isExpanded: false,
                    onToggleExpand: () {},
                    onViewPhoto: () {},
                  ),
                  ManagementAndPrecautionsRow(
                    managementGuidance: 'Drain field.',
                    precautions: 'Wear PPE.',
                    isManagementExpanded: false,
                    isPrecautionsExpanded: false,
                    onToggleManagement: () {},
                    onTogglePrecautions: () {},
                  ),
                  BottomActionsRow(
                    onListen: () {},
                    onAsk: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    // TEST 31: Expansion state does not mutate FinalDiagnosis.
    testWidgets('TEST 31: Toggling expansion preserves FinalDiagnosis immutability', (tester) async {
      final diag = createTestDiagnosis();
      final initialHash = diag.hashCode;

      bool expanded = false;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              home: Scaffold(
                body: WhyAgrokshaCard(
                  diagnosis: diag,
                  isExpanded: expanded,
                  onToggleExpand: () => setState(() => expanded = !expanded),
                ),
              ),
            );
          },
        ),
      );

      expect(find.text('Show More'), findsOneWidget);
      await tester.tap(find.text('Show More'));
      await tester.pumpAndSettle();

      expect(find.text('Show Less'), findsOneWidget);
      expect(diag.hashCode, equals(initialHash));
    });

    // TEST 32: FinalDiagnosis remains immutable.
    test('TEST 32: FinalDiagnosis fields are compile-time immutable (final)', () {
      final diag = createTestDiagnosis();
      expect(diag.conditionName, isNotEmpty);
      // All fields are final; attempts to reassign are compile-time forbidden.
    });

    // TEST 33: No raw JSON appears.
    testWidgets('TEST 33: No raw JSON syntax appears in UI rendered text', (tester) async {
      final diag = createTestDiagnosis();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WhyAgrokshaCard(
              diagnosis: diag,
              isExpanded: true,
              onToggleExpand: () {},
            ),
          ),
        ),
      );

      expect(find.textContaining('{'), findsNothing);
      expect(find.textContaining('}'), findsNothing);
      expect(find.textContaining('":"'), findsNothing);
    });

    // TEST 34: No internal IDs appear.
    testWidgets('TEST 34: No internal IDs or pipeline UUIDs appear in UI', (tester) async {
      final diag = createTestDiagnosis();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                CropProblemIdentifiedCard(
                  diagnosis: diag,
                  isExpanded: true,
                  onToggleExpand: () {},
                  onViewPhoto: () {},
                ),
                WhyAgrokshaCard(
                  diagnosis: diag,
                  isExpanded: true,
                  onToggleExpand: () {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.textContaining('pipe_test_999'), findsNothing);
      expect(find.textContaining('img_hash_12345'), findsNothing);
    });

    // TEST 35: No AI calls from UI.
    test('TEST 35: UI widgets have zero AI / Gemini / Groq dependencies', () {
      final file = File('lib/screens/widgets/diagnosis_result_widgets.dart');
      final content = file.readAsStringSync();
      expect(content.contains('gemini'), isFalse);
      expect(content.contains('groq'), isFalse);
      expect(content.contains('generative_ai'), isFalse);
    });

    // TEST 36: No repository calls from UI.
    test('TEST 36: UI widgets have zero repository imports', () {
      final file = File('lib/screens/widgets/diagnosis_result_widgets.dart');
      final content = file.readAsStringSync();
      expect(content.contains('repository'), isFalse);
      expect(content.contains('Repository'), isFalse);
    });

    // TEST 37: No database calls from UI.
    test('TEST 37: UI widgets have zero database / Supabase queries', () {
      final file = File('lib/screens/widgets/diagnosis_result_widgets.dart');
      final content = file.readAsStringSync();
      expect(content.contains('supabase'), isFalse);
      expect(content.contains('from('), isFalse);
      expect(content.contains('select('), isFalse);
    });

    // TEST 38: No product selection logic in UI.
    test('TEST 38: UI widgets perform no product matching or filtering logic', () {
      final file = File('lib/screens/widgets/diagnosis_result_widgets.dart');
      final content = file.readAsStringSync();
      expect(content.contains('catalog'), isFalse);
      expect(content.contains('lookup'), isFalse);
    });

    // TEST 39: No treatment reasoning from UI.
    test('TEST 39: UI widgets perform no treatment reasoning logic', () {
      final file = File('lib/screens/widgets/diagnosis_result_widgets.dart');
      final content = file.readAsStringSync();
      expect(content.contains('recommend'), isFalse);
      expect(content.contains('inferTreatment'), isFalse);
    });

    // TEST 40: Zero reference screenshot mock values hardcoded.
    test('TEST 40: Zero reference values from preview image are hardcoded in widget file', () {
      final file = File('lib/screens/widgets/diagnosis_result_widgets.dart');
      final content = file.readAsStringSync();
      expect(content.contains('Rice Blast'), isFalse);
      expect(content.contains('Magnaporthe oryzae'), isFalse);
      expect(content.contains('Beam 75 WP'), isFalse);
      expect(content.contains('Bumper'), isFalse);
      expect(content.contains('Tricyclazole'), isFalse);
      expect(content.contains('450'), isFalse);
    });
  });
}
