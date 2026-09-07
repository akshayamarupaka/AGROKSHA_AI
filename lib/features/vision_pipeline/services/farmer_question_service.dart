// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Farmer Question Service (Phase 18 Calibrated)
// Generates targeted, candidate-specific discriminating questions ONLY when
// two or more genuinely competing candidates exist in the active differential.
// STRICT INVARIANTS:
// 1. Every question requires candidateA != candidateB, and BOTH must be in the active differential.
// 2. Never show insect/pest questions when the active differential contains only diseases.
// 3. Maximum 2 questions (prefer 1 high-value question).
// 4. "I'm not sure" options have zero evidence weight (strictly neutral).
// ─────────────────────────────────────────────────────────────────────────────

import '../models/evidence_types.dart';
import '../models/pipeline_assessment.dart';
import '../models/visual_observation.dart';
import '../models/disease_candidate.dart';
import '../models/farmer_evidence.dart';
import '../knowledge/disease_knowledge_repository.dart';

class RegisteredCandidateQuestion {
  final String questionId;
  final String cropId;
  final String candidateA;
  final String candidateB;
  final String discriminatingFeature;
  final PlantOrgan targetOrgan;
  final String questionEn;
  final String questionTe;
  final String questionHi;
  final List<QuestionOption> options;

  const RegisteredCandidateQuestion({
    required this.questionId,
    required this.cropId,
    required this.candidateA,
    required this.candidateB,
    required this.discriminatingFeature,
    this.targetOrgan = PlantOrgan.unknown,
    required this.questionEn,
    required this.questionTe,
    required this.questionHi,
    required this.options,
  });
}

class FarmerQuestionService {
  FarmerQuestionService._();

  static const List<RegisteredCandidateQuestion> _questionRegistry = [
    // ═══════════════════════════════════════════════════════════════════════════
    // 1. RICE (PADDY)
    // ═══════════════════════════════════════════════════════════════════════════
    RegisteredCandidateQuestion(
      questionId: 'rice_blight_vs_sheath',
      cropId: 'rice',
      candidateA: 'rice_bacterial_leaf_blight',
      candidateB: 'rice_sheath_blight',
      discriminatingFeature: 'Foliar leaf-tip progression vs water-line sheath lesion origin',
      targetOrgan: PlantOrgan.leaf,
      questionEn: 'Where on the plant did the lesions first start developing?',
      questionTe: 'మొక్కపై మచ్చలు మొదట ఎక్కడ ప్రారంభమయ్యాయి?',
      questionHi: 'पौधे पर धब्बे सबसे पहले कहाँ दिखाई दिए?',
      options: [
        QuestionOption(
          id: 'leaf_tips_downwards',
          icon: '🍃',
          textEn: 'Starting from leaf tips and margins, drying downwards with wavy edges',
          textTe: 'ఆకు చివర్ల మరియు అంచుల నుండి అలల ఆకారంలో కిందికి ఎండుతోంది',
          textHi: 'पत्ती के सिरों और किनारों से शुरू होकर नीचे की ओर सूख रहा है',
          candidateWeights: {
            'rice_bacterial_leaf_blight': 0.25,
            'rice_sheath_blight': -0.15,
          },
        ),
        QuestionOption(
          id: 'sheath_water_level',
          icon: '🌱',
          textEn: 'Starting near water-level lower leaf sheaths with greenish-grey oval spots',
          textTe: 'నీటి మట్టం వద్ద కాండం తొడుగులపై ఆకుపచ్చ-బూడిద మచ్చలతో మొదలైంది',
          textHi: 'पानी के स्तर के पास तने के निचले हिस्से पर हरे-धूसर धब्बों से शुरू हुआ',
          candidateWeights: {
            'rice_sheath_blight': 0.25,
            'rice_bacterial_leaf_blight': -0.15,
          },
        ),
        QuestionOption(
          id: 'not_sure',
          icon: '❓',
          textEn: "I'm not sure",
          textTe: 'నాకు ఖచ్చితంగా తెలియదు',
          textHi: 'मुझे ठीक से नहीं पता',
          candidateWeights: {},
          isNeutralUnsure: true,
        ),
      ],
    ),

    RegisteredCandidateQuestion(
      questionId: 'rice_blight_vs_brown_spot',
      cropId: 'rice',
      candidateA: 'rice_bacterial_leaf_blight',
      candidateB: 'rice_brown_spot',
      discriminatingFeature: 'Longitudinal leaf drying vs isolated circular/oval brown spots with yellow halos',
      targetOrgan: PlantOrgan.leaf,
      questionEn: 'What is the visual pattern of the spots across the leaf?',
      questionTe: 'ఆకుపై మచ్చల అమరిక ఏ విధంగా ఉంది?',
      questionHi: 'पत्ती पर धब्बों का फैलाव कैसा दिखता है?',
      options: [
        QuestionOption(
          id: 'linear_blight_stripes',
          icon: '📏',
          textEn: 'Continuous straw-colored stripes along leaf margins',
          textTe: 'ఆకు అంచుల వెంబడి నిలువుగా పసుపు/గోధుమ రంగు ఎండిన చారలు',
          textHi: 'पत्ती के किनारों पर लगातार पीली-भूरे रंग की धारियां',
          candidateWeights: {
            'rice_bacterial_leaf_blight': 0.25,
            'rice_brown_spot': -0.15,
          },
        ),
        QuestionOption(
          id: 'scattered_oval_spots',
          icon: '🟤',
          textEn: 'Numerous scattered small oval/circular brown spots with yellow halo',
          textTe: 'పసుపు వలయంతో కూడిన అనేక చిన్న గుండ్రని గోధుమ మచ్చలు',
          textHi: 'पीले छल्ले के साथ कई छोटे अंडाकार भूरे धब्बे',
          candidateWeights: {
            'rice_brown_spot': 0.25,
            'rice_bacterial_leaf_blight': -0.15,
          },
        ),
        QuestionOption(
          id: 'not_sure',
          icon: '❓',
          textEn: "I'm not sure",
          textTe: 'నాకు ఖచ్చితంగా తెలియదు',
          textHi: 'मुझे ठीक से नहीं पता',
          candidateWeights: {},
          isNeutralUnsure: true,
        ),
      ],
    ),

    RegisteredCandidateQuestion(
      questionId: 'rice_bls_vs_brown_spot',
      cropId: 'rice',
      candidateA: 'rice_bacterial_leaf_streak',
      candidateB: 'rice_brown_spot',
      discriminatingFeature: 'Narrow interveinal parallel linear streaks vs scattered oval/circular spots crossing veins',
      targetOrgan: PlantOrgan.leaf,
      questionEn: 'How are the lesions shaped and distributed across the leaf blade?',
      questionTe: 'ఆకుపై మచ్చల ఆకారం మరియు అమరిక ఏ విధంగా ఉంది?',
      questionHi: 'पत्ती पर धब्बों का आकार और फैलाव कैसा है?',
      options: [
        QuestionOption(
          id: 'interveinal_linear_streaks',
          icon: '📏',
          textEn: 'Narrow, linear reddish-brown streaks confined strictly between leaf veins (parallel stripes)',
          textTe: 'ఈనెల మధ్య మాత్రమే పరిమితమైన సన్నని, పొడవైన ఎరుపు-గోధుమ చారలు',
          textHi: 'पत्ती की नसों के बीच सीमित संकीर्ण, लंबी लाल-भूरे रंग की धारियां',
          candidateWeights: {
            'rice_bacterial_leaf_streak': 0.35,
            'rice_brown_spot': -0.20,
          },
        ),
        QuestionOption(
          id: 'isolated_oval_spots',
          icon: '🟤',
          textEn: 'Discrete oval or circular sesame-seed shaped spots crossing veins with dark borders and grey centers',
          textTe: 'ఈనెలను దాటి వ్యాపించిన వివిక్త గుండ్రని లేదా నువ్వుల గింజల ఆకారపు మచ్చలు',
          textHi: 'नसों को पार करते हुए अलग-थलग अंडाकार या तिल के आकार के भूरे धब्बे',
          candidateWeights: {
            'rice_brown_spot': 0.35,
            'rice_bacterial_leaf_streak': -0.20,
          },
        ),
        QuestionOption(
          id: 'not_sure',
          icon: '❓',
          textEn: "I'm not sure",
          textTe: 'నాకు ఖచ్చితంగా తెలియదు',
          textHi: 'मुझे ठीक से नहीं पता',
          candidateWeights: {},
          isNeutralUnsure: true,
        ),
      ],
    ),

    RegisteredCandidateQuestion(
      questionId: 'rice_bls_vs_blight',
      cropId: 'rice',
      candidateA: 'rice_bacterial_leaf_streak',
      candidateB: 'rice_bacterial_leaf_blight',
      discriminatingFeature: 'Linear interveinal parallel streaks vs leaf-tip wavy margin drying',
      targetOrgan: PlantOrgan.leaf,
      questionEn: 'How do the bacterial lesions appear on the leaf?',
      questionTe: 'ఆకుపై బాక్టీరియల్ మచ్చలు ఎలా కనిపిస్తున్నాయి?',
      questionHi: 'पत्ती पर जीवाणु के लक्षण कैसे दिखाई दे रहे हैं?',
      options: [
        QuestionOption(
          id: 'interveinal_streaks_amber_ooze',
          icon: '📏',
          textEn: 'Fine interveinal parallel streaks along leaf veins, often with tiny amber/yellow beads',
          textTe: 'ఆకు ఈనెల వెంబడి సమాంతర చారలు, పసుపు జిగురు బిందువులు',
          textHi: 'पत्ती की नसों के साथ समानांतर धारियां और पीले गोंद जैसी बूंदें',
          candidateWeights: {
            'rice_bacterial_leaf_streak': 0.30,
            'rice_bacterial_leaf_blight': -0.15,
          },
        ),
        QuestionOption(
          id: 'tip_wavy_margin_blight',
          icon: '🍃',
          textEn: 'Starts at leaf tip/edges with wavy margins, drying the whole blade downwards',
          textTe: 'ఆకు చివరల నుండి అలల అంచులతో మొదలై కిందికి ఎండిపోవడం',
          textHi: 'पत्ती के सिरे से लहरदार किनारों के साथ शुरू होकर पूरी पत्ती का सूखना',
          candidateWeights: {
            'rice_bacterial_leaf_blight': 0.30,
            'rice_bacterial_leaf_streak': -0.15,
          },
        ),
        QuestionOption(
          id: 'not_sure',
          icon: '❓',
          textEn: "I'm not sure",
          textTe: 'నాకు ఖచ్చితంగా తెలియదు',
          textHi: 'मुझे ठीक से नहीं पता',
          candidateWeights: {},
          isNeutralUnsure: true,
        ),
      ],
    ),

    RegisteredCandidateQuestion(
      questionId: 'rice_stem_borer_vs_leaf_folder',
      cropId: 'rice',
      candidateA: 'rice_yellow_stem_borer',
      candidateB: 'rice_leaf_folder',
      discriminatingFeature: 'Dead heart / white ear shoot destruction vs longitudinal tubular leaf roll folding',
      targetOrgan: PlantOrgan.stem,
      questionEn: 'What specific type of insect damage is visible?',
      questionTe: 'ఎలాంటి కీటక నష్టం స్పష్టంగా కనిపిస్తోంది?',
      questionHi: 'किस प्रकार का कीट नुकसान स्पष्ट दिखाई दे रहा है?',
      options: [
        QuestionOption(
          id: 'folded_leaf_tubes',
          icon: '🌿',
          textEn: 'Leaves stitched longitudinally into tubes with white transparent scraped patches',
          textTe: 'ఆకులు పొడవుగా మడతపెట్టబడి తెల్లటి గీతలు గీకినట్లు ఉన్నాయి',
          textHi: 'पत्तियां लंबाई में मुड़ी हुई हैं और खुरचे हुए सफेद निशान हैं',
          candidateWeights: {
            'rice_leaf_folder': 0.25,
            'rice_yellow_stem_borer': -0.15,
          },
        ),
        QuestionOption(
          id: 'dead_heart_shoot',
          icon: '🌾',
          textEn: 'Central shoot dried/easily pulled out (Dead Heart) or empty white panicle (White Ear)',
          textTe: 'మధ్య సుడి ఎండి సులువుగా ఊడి రావడం (డెడ్‌హార్ట్) లేదా తెల్ల వెన్నులు ఉన్నాయి',
          textHi: 'बीच की गोभ सूख गई है और आसानी से खिंच जाती है (डेड हार्ट) या सफेद बालियां हैं',
          candidateWeights: {
            'rice_yellow_stem_borer': 0.25,
            'rice_leaf_folder': -0.15,
          },
        ),
        QuestionOption(
          id: 'not_sure',
          icon: '❓',
          textEn: "I'm not sure",
          textTe: 'నాకు ఖచ్చితంగా తెలియదు',
          textHi: 'मुझे ठीक से नहीं पता',
          candidateWeights: {},
          isNeutralUnsure: true,
        ),
      ],
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // 2. MAIZE (CORN)
    // ═══════════════════════════════════════════════════════════════════════════
    RegisteredCandidateQuestion(
      questionId: 'maize_turcicum_vs_maydis',
      cropId: 'maize',
      candidateA: 'maize_turcicum_leaf_blight',
      candidateB: 'maize_maydis_leaf_blight',
      discriminatingFeature: 'Long cigar-shaped elliptical lesions vs small vein-bounded rectangular lesions',
      targetOrgan: PlantOrgan.leaf,
      questionEn: 'What is the shape and size of the leaf spots?',
      questionTe: 'ఆకులపై మచ్చల ఆకారం మరియు పరిమాణం ఎలా ఉంది?',
      questionHi: 'पत्तियों पर धब्बों का आकार कैसा है?',
      options: [
        QuestionOption(
          id: 'long_cigar_lesions',
          icon: '📏',
          textEn: 'Long, large cigar-shaped elliptical lesions (2.5 to 15 cm long)',
          textTe: 'పొడవైన, పెద్ద సిగార్ ఆకారపు మచ్చలు (2.5 నుండి 15 సెం.మీ పొడవు)',
          textHi: 'लंबे सिगार के आकार के बड़े धब्बे (2.5 से 15 सेमी लंबे)',
          candidateWeights: {
            'maize_turcicum_leaf_blight': 0.25,
            'maize_maydis_leaf_blight': -0.15,
          },
        ),
        QuestionOption(
          id: 'rectangular_vein_bounded',
          icon: '🔶',
          textEn: 'Smaller rectangular or diamond lesions restricted between leaf veins (1 to 3 cm)',
          textTe: 'ఈనెల మధ్య పరిమితమైన చిన్న దీర్ఘచతురస్రాకార మచ్చలు (1 నుండి 3 సెం.మీ)',
          textHi: 'नसों के बीच सीमित छोटे आयताकार धब्बे (1 से 3 सेमी)',
          candidateWeights: {
            'maize_maydis_leaf_blight': 0.25,
            'maize_turcicum_leaf_blight': -0.15,
          },
        ),
        QuestionOption(
          id: 'not_sure',
          icon: '❓',
          textEn: "I'm not sure",
          textTe: 'నాకు ఖచ్చితంగా తెలియదు',
          textHi: 'मुझे ठीक से नहीं पता',
          candidateWeights: {},
          isNeutralUnsure: true,
        ),
      ],
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // 3. TOMATO
    // ═══════════════════════════════════════════════════════════════════════════
    RegisteredCandidateQuestion(
      questionId: 'tomato_early_vs_late_blight',
      cropId: 'tomato',
      candidateA: 'tomato_early_blight',
      candidateB: 'tomato_late_blight',
      discriminatingFeature: 'Concentric target-board rings on older foliage vs rapidly spreading water-soaked dark rot with white fungal growth',
      targetOrgan: PlantOrgan.leaf,
      questionEn: 'What pattern is visible on the affected leaves?',
      questionTe: 'ప్రభావిత ఆకులపై మచ్చల అమరిక ఎలా ఉంది?',
      questionHi: 'प्रभावित पत्तियों पर धब्बों का पैटर्न कैसा है?',
      options: [
        QuestionOption(
          id: 'concentric_target_rings',
          icon: '🎯',
          textEn: 'Dark brown spots with concentric target-board rings starting on older lower leaves',
          textTe: 'కింది పాత ఆకులపై వలయాల రూపంలో ఉన్న గోధుమ మచ్చలు',
          textHi: 'निचली पुरानी पत्तियों पर चक्राकार रिंग वाले गहरे भूरे धब्बे',
          candidateWeights: {
            'tomato_early_blight': 0.25,
            'tomato_late_blight': -0.15,
          },
        ),
        QuestionOption(
          id: 'water_soaked_white_down',
          icon: '💧',
          textEn: 'Rapidly spreading dark water-soaked rot with white downy growth on underside',
          textTe: 'ఆకు అడుగు భాగంలో తెల్లటి బూజుతో కూడిన వేగంగా వ్యాపించే ముదురు కుళ్లు',
          textHi: 'पत्ती के नीचे सफेद फफूंद के साथ तेजी से फैलने वाला गीला सड़ांध',
          candidateWeights: {
            'tomato_late_blight': 0.25,
            'tomato_early_blight': -0.15,
          },
        ),
        QuestionOption(
          id: 'not_sure',
          icon: '❓',
          textEn: "I'm not sure",
          textTe: 'నాకు ఖచ్చితంగా తెలియదు',
          textHi: 'मुझे ठीक से नहीं पता',
          candidateWeights: {},
          isNeutralUnsure: true,
        ),
      ],
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // 4. GROUNDNUT
    // ═══════════════════════════════════════════════════════════════════════════
    RegisteredCandidateQuestion(
      questionId: 'groundnut_early_vs_late_tikka',
      cropId: 'groundnut',
      candidateA: 'groundnut_early_leaf_spot',
      candidateB: 'groundnut_late_leaf_spot',
      discriminatingFeature: 'Prominent bright yellow halo on upper leaf surface vs carbon-black spots on lower leaf surface without halo',
      targetOrgan: PlantOrgan.leaf,
      questionEn: 'Where are the spots located and what is their appearance?',
      questionTe: 'మచ్చలు ఆకుపై ఎక్కడ ఉన్నాయి మరియు వాటి రంగు ఎలా ఉంది?',
      questionHi: 'धब्बे कहाँ स्थित हैं और उनका रूप कैसा है?',
      options: [
        QuestionOption(
          id: 'upper_prominent_yellow_halo',
          icon: '🟡',
          textEn: 'Brown spots on upper leaf surface with a bright conspicuous yellow halo',
          textTe: 'ఆకు పైభాగంలో ప్రకాశవంతమైన పసుపు వలయంతో కూడిన గోధుమ మచ్చలు',
          textHi: 'पत्ती की ऊपरी सतह पर चमकदार पीले छल्ले के साथ भूरे धब्बे',
          candidateWeights: {
            'groundnut_early_leaf_spot': 0.25,
            'groundnut_late_leaf_spot': -0.15,
          },
        ),
        QuestionOption(
          id: 'lower_carbon_black_no_halo',
          icon: '⚫',
          textEn: 'Carbon-black spots on lower leaf surface with indistinct or no yellow halo',
          textTe: 'ఆకు అడుగు భాగంలో పసుపు వలయం లేని బొగ్గు నల్లని మచ్చలు',
          textHi: 'पत्ती की निचली सतह पर बिना पीले घेरे वाले गहरे काले धब्बे',
          candidateWeights: {
            'groundnut_late_leaf_spot': 0.25,
            'groundnut_early_leaf_spot': -0.15,
          },
        ),
        QuestionOption(
          id: 'not_sure',
          icon: '❓',
          textEn: "I'm not sure",
          textTe: 'నాకు ఖచ్చితంగా తెలియదు',
          textHi: 'मुझे ठीक से नहीं पता',
          candidateWeights: {},
          isNeutralUnsure: true,
        ),
      ],
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // 5. CHILLI
    // ═══════════════════════════════════════════════════════════════════════════
    RegisteredCandidateQuestion(
      questionId: 'chilli_thrips_vs_mites',
      cropId: 'chilli',
      candidateA: 'chilli_thrips',
      candidateB: 'chilli_mites',
      discriminatingFeature: 'Upward boat-shaped leaf cupping vs downward inverted-boat curling with bronzing',
      targetOrgan: PlantOrgan.leaf,
      questionEn: 'How are the young chilli leaves curling?',
      questionTe: 'లేత మిరప ఆకులు ఏ దిశలో ముడుచుకుంటున్నాయి?',
      questionHi: 'मिर्च की नई पत्तियां किस प्रकार मुड़ रही हैं?',
      options: [
        QuestionOption(
          id: 'upward_boat_cupping',
          icon: '⛵',
          textEn: 'Upward curling (boat-shaped) with silvery/brown scarring on lower surface',
          textTe: 'పైకి పడవ ఆకారంలో ముడుచుకోవడం మరియు ఆకు అడుగున వెండి రంగు గీతలు',
          textHi: 'ऊपर की ओर नाव के आकार में मुड़ना और निचली सतह पर चमकदार निशान',
          candidateWeights: {
            'chilli_thrips': 0.25,
            'chilli_mites': -0.15,
          },
        ),
        QuestionOption(
          id: 'downward_inverted_curling',
          icon: '🍂',
          textEn: 'Downward curling (inverted boat shape) with thickened bronzed brittle leaves',
          textTe: 'కిందికి బోర్లించిన పడవలా ముడుచుకోవడం మరియు మందమైన పెళుసైన ఆకులు',
          textHi: 'नीचे की ओर उलटी नाव के आकार में मुड़ना और मोटी कड़क पत्तियां',
          candidateWeights: {
            'chilli_mites': 0.25,
            'chilli_thrips': -0.15,
          },
        ),
        QuestionOption(
          id: 'not_sure',
          icon: '❓',
          textEn: "I'm not sure",
          textTe: 'నాకు ఖచ్చితంగా తెలియదు',
          textHi: 'मुझे ठीक से नहीं पता',
          candidateWeights: {},
          isNeutralUnsure: true,
        ),
      ],
    ),
  ];

  /// Generates candidate-pair discriminating questions strictly enforcing validation:
  /// 1. Both candidateA and candidateB must exist in the active differential.
  /// 2. candidateA != candidateB.
  /// 3. Never show insect questions if the differential contains only diseases.
  /// 4. Maximum 2 questions (prefer 1).
  static List<FarmerQuestion> getClarifyingQuestions({
    required String cropId,
    required VisualObservation observation,
    required List<CandidateAssessment> candidates,
  }) {
    // Hard Gate 1: Plant must be present with visible abnormality
    if (observation.plantPresence != PlantPresence.plantPresent ||
        observation.cropVerification != CropVerification.supportedCrop ||
        observation.symptomStatus != SymptomStatus.visibleAbnormality) {
      return const [];
    }

    // Hard Gate 2: Must have at least 2 candidates
    if (candidates.length < 2) {
      return const [];
    }

    final activeIds = candidates.map((c) => c.conditionId.toLowerCase().trim()).toSet();
    final cleanCrop = cropId.toLowerCase().trim();
    final questions = <FarmerQuestion>[];

    // Check if differential has pests vs diseases
    final hasPestCandidate = candidates.any((c) => c.category == ProblemCategory.pest);

    for (final reg in _questionRegistry) {
      if (reg.cropId != cleanCrop) continue;

      final candA = reg.candidateA.toLowerCase().trim();
      final candB = reg.candidateB.toLowerCase().trim();

      // STRICT VALIDATION 1: Both candidate A and B must exist in the active differential
      final matchA = activeIds.contains(candA);
      final matchB = activeIds.contains(candB);

      if (!matchA || !matchB) continue;

      // STRICT VALIDATION 2: candidateA != candidateB
      if (candA == candB) continue;

      // STRICT VALIDATION 3: If question is pest-specific, requires active pest candidates
      final isPestQuestion = reg.questionId.contains('pest') ||
          reg.questionId.contains('borer') ||
          reg.questionId.contains('folder') ||
          reg.questionId.contains('faw') ||
          reg.questionId.contains('thrips') ||
          reg.questionId.contains('mites');
      if (isPestQuestion && !hasPestCandidate) {
        continue;
      }

      // Add verified question
      questions.add(FarmerQuestion(
        id: reg.questionId,
        candidateA: reg.candidateA,
        candidateB: reg.candidateB,
        discriminatingFeature: reg.discriminatingFeature,
        questionEn: reg.questionEn,
        questionTe: reg.questionTe,
        questionHi: reg.questionHi,
        options: reg.options,
        candidateConditionIds: [reg.candidateA, reg.candidateB],
        evidenceBeingTested: reg.discriminatingFeature,
      ));

      if (questions.length >= 2) break;
    }

    return questions;
  }

  /// ─────────────────────────────────────────────────────────────────────────
  /// Step 4 Entrypoint: Creates an intelligent FarmerQuestionSession from Step 3
  /// ─────────────────────────────────────────────────────────────────────────
  static Future<FarmerQuestionSession> createSession({
    required VisualObservation observation,
    required DiseaseCandidateSet candidateSet,
    IDiseaseKnowledgeRepository? repository,
  }) async {
    // 1. Knowledge source availability check if custom repository provided
    if (repository != null) {
      try {
        await repository.getConditionsForCrop(candidateSet.cropId ?? '');
      } on KnowledgeSourceUnavailableException catch (e) {
        return FarmerQuestionSession(
          candidateSet: candidateSet,
          questions: const [],
          status: QuestionSessionStatus.knowledgeUnavailable,
          message: e.message,
        );
      } on KnowledgeRetrievalException catch (e) {
        return FarmerQuestionSession(
          candidateSet: candidateSet,
          questions: const [],
          status: QuestionSessionStatus.error,
          message: e.message,
        );
      } catch (e) {
        return FarmerQuestionSession(
          candidateSet: candidateSet,
          questions: const [],
          status: QuestionSessionStatus.error,
          message: e.toString(),
        );
      }
    }

    // 2. CASE 1: No candidates from Step 3
    if (!candidateSet.isSuccess || candidateSet.candidates.isEmpty) {
      return FarmerQuestionSession(
        candidateSet: candidateSet,
        questions: const [],
        status: QuestionSessionStatus.noCandidatesForQuestioning,
        message: 'No candidates available for farmer questioning.',
      );
    }

    // 3. Single candidate differential: never produces clarifying questions
    if (candidateSet.candidates.length < 2) {
      return FarmerQuestionSession(
        candidateSet: candidateSet,
        questions: const [],
        status: QuestionSessionStatus.noAdditionalQuestionsRequired,
        message: 'Single candidate differential does not require clarifying questions.',
      );
    }

    // 4. Plant Gate & observation validation
    if (observation.plantPresence != PlantPresence.plantPresent ||
        observation.cropVerification != CropVerification.supportedCrop ||
        observation.symptomStatus != SymptomStatus.visibleAbnormality) {
      return FarmerQuestionSession(
        candidateSet: candidateSet,
        questions: const [],
        status: QuestionSessionStatus.noAdditionalQuestionsRequired,
        message: 'No visible plant abnormality requiring farmer questioning.',
      );
    }

    // 5. CASE 2: Candidates exist but all missing evidence is empty
    final hasAnyMissingEvidence = candidateSet.candidates.any((c) => c.missingEvidence.isNotEmpty);
    if (!hasAnyMissingEvidence) {
      return FarmerQuestionSession(
        candidateSet: candidateSet,
        questions: const [],
        status: QuestionSessionStatus.noAdditionalQuestionsRequired,
        message: 'All candidate evidence already satisfied by visual observation.',
      );
    }

    // 6. Select questions targeting missing evidence between differentials
    final selectedQuestions = selectQuestionsForCandidateSet(
      observation: observation,
      candidateSet: candidateSet,
    );

    if (selectedQuestions.isEmpty) {
      return FarmerQuestionSession(
        candidateSet: candidateSet,
        questions: const [],
        status: QuestionSessionStatus.noAdditionalQuestionsRequired,
        message: 'No additional clarifying questions required for the active differential.',
      );
    }

    return FarmerQuestionSession(
      candidateSet: candidateSet,
      questions: selectedQuestions,
      status: QuestionSessionStatus.active,
      message: 'Generated ${selectedQuestions.length} clarifying question(s).',
    );
  }

  /// Selects targeted, non-redundant questions based on Step 3 candidates & missing evidence
  static List<FarmerQuestion> selectQuestionsForCandidateSet({
    required VisualObservation observation,
    required DiseaseCandidateSet candidateSet,
  }) {
    if (candidateSet.candidates.length < 2) return const [];

    final cleanCrop = (candidateSet.cropId ?? '').toLowerCase().trim();
    final activeCandidates = candidateSet.candidates;
    final activeIds = activeCandidates.map((c) => c.conditionId.toLowerCase().trim()).toSet();
    final candidateMap = {for (var c in activeCandidates) c.conditionId.toLowerCase().trim(): c};

    final hasPestCandidate = activeCandidates.any((c) => c.category == ProblemCategory.pest);
    final questions = <FarmerQuestion>[];

    // Priority 1: Registered differential questions
    for (final reg in _questionRegistry) {
      if (reg.cropId != cleanCrop) continue;

      final candA = reg.candidateA.toLowerCase().trim();
      final candB = reg.candidateB.toLowerCase().trim();

      // Both candidates must be present in active differential
      if (!activeIds.contains(candA) || !activeIds.contains(candB)) continue;
      if (candA == candB) continue;

      // Pest questions require active pest candidate
      final isPestQuestion = reg.questionId.contains('pest') ||
          reg.questionId.contains('borer') ||
          reg.questionId.contains('folder') ||
          reg.questionId.contains('faw') ||
          reg.questionId.contains('thrips') ||
          reg.questionId.contains('mites');
      if (isPestQuestion && !hasPestCandidate) continue;

      // Redundancy check (TEST 5): If vision already observed the discriminating feature, skip
      if (_isFeatureAlreadyObserved(reg.discriminatingFeature, observation)) {
        continue;
      }

      // Missing evidence check: at least one candidate must have missing evidence
      final candAObj = candidateMap[candA];
      final candBObj = candidateMap[candB];
      final aHasMissing = candAObj != null && candAObj.missingEvidence.isNotEmpty;
      final bHasMissing = candBObj != null && candBObj.missingEvidence.isNotEmpty;
      if (!aHasMissing && !bHasMissing) continue;

      questions.add(FarmerQuestion(
        id: reg.questionId,
        candidateA: reg.candidateA,
        candidateB: reg.candidateB,
        discriminatingFeature: reg.discriminatingFeature,
        questionEn: reg.questionEn,
        questionTe: reg.questionTe,
        questionHi: reg.questionHi,
        options: reg.options,
        candidateConditionIds: [reg.candidateA, reg.candidateB],
        evidenceBeingTested: reg.discriminatingFeature,
      ));

      if (questions.length >= 2) break;
    }

    // Priority 2: Synthesize evidence question from verified missingEvidence if no registered pair matched
    if (questions.isEmpty && activeCandidates.length >= 2) {
      final cand1 = activeCandidates[0];
      final cand2 = activeCandidates[1];

      for (final missingSym in cand1.missingEvidence) {
        if (_isFeatureAlreadyObserved(missingSym, observation)) continue;

        questions.add(FarmerQuestion(
          id: '${cand1.conditionId}_vs_${cand2.conditionId}_ev1',
          candidateA: cand1.conditionId,
          candidateB: cand2.conditionId,
          discriminatingFeature: 'Presence of $missingSym',
          questionEn: 'Do you notice: $missingSym?',
          questionTe: 'మొక్కపై మీరు ఇది గమనించారా: $missingSym?',
          questionHi: 'क्या आप पौधे पर यह देखते हैं: $missingSym?',
          options: [
            QuestionOption(
              id: 'yes',
              icon: '✅',
              textEn: 'Yes, observed',
              textTe: 'అవును, గమనించాను',
              textHi: 'हाँ, देखा गया',
              candidateWeights: {cand1.conditionId: 0.25, cand2.conditionId: -0.15},
            ),
            QuestionOption(
              id: 'no',
              icon: '❌',
              textEn: 'No, not seen',
              textTe: 'లేదు, కనిపించలేదు',
              textHi: 'नहीं, नहीं दिखा',
              candidateWeights: {cand1.conditionId: -0.15, cand2.conditionId: 0.25},
            ),
            const QuestionOption(
              id: 'not_sure',
              icon: '❓',
              textEn: "I'm not sure",
              textTe: 'నాకు ఖచ్చితంగా తెలియదు',
              textHi: 'मुझे ठीक से नहीं पता',
              candidateWeights: {},
              isNeutralUnsure: true,
            ),
          ],
          candidateConditionIds: [cand1.conditionId, cand2.conditionId],
          evidenceBeingTested: missingSym,
        ));
        break;
      }
    }

    return questions;
  }

  /// Checks if a distinguishing feature was already established in visual observation
  static bool _isFeatureAlreadyObserved(String feature, VisualObservation observation) {
    if (feature.isEmpty) return false;
    final fLower = feature.toLowerCase();

    // 1. Check pestMarkers
    for (final marker in observation.pestMarkers) {
      if (_hasSignificantTokenOverlap(marker.toLowerCase(), fLower)) return true;
    }

    // 2. Check lesionShape
    if (observation.lesionShape.isNotEmpty && observation.lesionShape.toLowerCase() != 'none') {
      if (_hasSignificantTokenOverlap(observation.lesionShape.toLowerCase(), fLower)) return true;
    }

    // 3. Check symptomPattern
    if (observation.symptomPattern.isNotEmpty && observation.symptomPattern.toLowerCase() != 'none') {
      if (_hasSignificantTokenOverlap(observation.symptomPattern.toLowerCase(), fLower)) return true;
    }

    return false;
  }

  static bool _hasSignificantTokenOverlap(String textA, String textB) {
    final tokensA = textA
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((t) => t.length > 3 && !_stopWords.contains(t))
        .toSet();

    final tokensB = textB
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((t) => t.length > 3 && !_stopWords.contains(t))
        .toSet();

    if (tokensA.isEmpty || tokensB.isEmpty) return false;
    final common = tokensA.intersection(tokensB);
    return common.length >= 2 || (tokensA.length == 1 && common.isNotEmpty);
  }

  static const Set<String> _stopWords = {
    'with', 'from', 'this', 'that', 'have', 'were', 'been', 'plant', 'leaf', 'crop',
    'show', 'shows', 'some', 'versus', 'leaves', 'foliage', 'dark', 'spots', 'spot',
    'affected', 'visible', 'part', 'parts', 'across', 'appearance', 'older', 'younger'
  };
}
