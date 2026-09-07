// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Agricultural Knowledge Repository (Type B)
// Authoritative agronomic knowledge about Core-8 crops, diseases, pests, differential
// characteristics, epidemiology, and environmental context.
// STRICT INVARIANT:
// Agricultural claims MUST be traceable to verified scientific sources (ICAR, SAUs).
// Never generate synthetic or AI-hallucinated agronomic facts.
// ─────────────────────────────────────────────────────────────────────────────

import '../../vision_pipeline/models/evidence_types.dart';
import '../../dataset_engineering/canonical_condition_registry.dart';

class AgronomicConditionKnowledge {
  final String conditionId;
  final String cropId;
  final String commonName;
  final String scientificName;
  final ConditionCategory category;
  final List<String> symptoms;
  final List<String> affectedOrgans;
  final String visualCharacteristics;
  final List<String> differentialConditions;
  final String epidemiology;
  final String favorableEnvironmentalConditions;
  final List<String> sourceReferences;
  final VerificationStatus verificationStatus;
  final String version;
  final String effectiveFrom;

  const AgronomicConditionKnowledge({
    required this.conditionId,
    required this.cropId,
    required this.commonName,
    this.scientificName = '',
    required this.category,
    required this.symptoms,
    required this.affectedOrgans,
    required this.visualCharacteristics,
    this.differentialConditions = const [],
    this.epidemiology = '',
    this.favorableEnvironmentalConditions = '',
    required this.sourceReferences,
    required this.verificationStatus,
    this.version = '1.0.0',
    this.effectiveFrom = '2026-01-01',
  });

  Map<String, dynamic> toJson() => {
    'conditionId': conditionId,
    'cropId': cropId,
    'commonName': commonName,
    'scientificName': scientificName,
    'category': category.name,
    'symptoms': symptoms,
    'affectedOrgans': affectedOrgans,
    'visualCharacteristics': visualCharacteristics,
    'differentialConditions': differentialConditions,
    'epidemiology': epidemiology,
    'favorableEnvironmentalConditions': favorableEnvironmentalConditions,
    'sourceReferences': sourceReferences,
    'verificationStatus': verificationStatus.name,
    'version': version,
    'effectiveFrom': effectiveFrom,
  };
}

class AgriculturalKnowledgeRepository {
  AgriculturalKnowledgeRepository._();

  static final Map<String, AgronomicConditionKnowledge> _records = {
    // ═══════════════════════════════════════════════════════════════════════════
    // 1. RICE (PADDY)
    // ═══════════════════════════════════════════════════════════════════════════
    'rice_bacterial_leaf_blight': const AgronomicConditionKnowledge(
      conditionId: 'rice_bacterial_leaf_blight',
      cropId: 'rice',
      commonName: 'Bacterial Leaf Blight',
      scientificName: 'Xanthomonas oryzae pv. oryzae',
      category: ConditionCategory.disease,
      symptoms: [
        'Water-soaked lesions on leaf margins near tips',
        'Lesions enlarge and turn yellowish-white with wavy margins',
        'Bacterial ooze droplets visible in early morning dew',
        'Severe infection leads to leaf drying and kresek phase',
      ],
      affectedOrgans: ['leaves', 'leaf sheaths'],
      visualCharacteristics: 'Elongated straw-colored to whitish drying along leaf borders with distinct wavy margins.',
      differentialConditions: ['rice_sheath_blight', 'rice_leaf_folder'],
      epidemiology: 'Bacterial pathogen entering through hydathodes or mechanical wounds; favored by typhoons and flood irrigation.',
      favorableEnvironmentalConditions: 'High relative humidity (>70%) and temperatures between 25-34°C with overcast skies.',
      sourceReferences: [
        'ICAR - National Rice Research Institute (NRRI) Disease Identification Handbook',
        'TNAU Agritech Portal: Crop Protection Rice Diseases',
      ],
      verificationStatus: VerificationStatus.verified,
    ),
    'rice_bacterial_leaf_streak': const AgronomicConditionKnowledge(
      conditionId: 'rice_bacterial_leaf_streak',
      cropId: 'rice',
      commonName: 'Bacterial Leaf Streak',
      scientificName: 'Xanthomonas oryzae pv. oryzicola',
      category: ConditionCategory.disease,
      symptoms: [
        'Narrow, linear elongated interveinal lesions strictly delimited by leaf veins',
        'Streaks start water-soaked, turning yellow-orange to dark brown or straw-colored',
        'Amber or yellow droplets of bacterial exudate or ooze on leaf surface',
        'Lesions coalesce in severe cases causing leaves to turn yellowish-brown and dry out',
      ],
      affectedOrgans: ['leaves'],
      visualCharacteristics: 'Elongated narrow parallel stripes between leaf veins, straw to reddish brown in color, with bacterial beads.',
      differentialConditions: ['rice_bacterial_leaf_blight', 'rice_brown_spot'],
      epidemiology: 'Bacterial pathogen entering through stomata or mechanical injuries during high winds and heavy rainfall.',
      favorableEnvironmentalConditions: 'High temperature (28-32°C) and high relative humidity (>80%) with stormy weather.',
      sourceReferences: [
        'ICAR - National Rice Research Institute (NRRI) Disease Identification Handbook',
        'IRRI Rice Knowledge Bank: Bacterial Leaf Streak',
      ],
      verificationStatus: VerificationStatus.verified,
    ),
    'rice_brown_spot': const AgronomicConditionKnowledge(
      conditionId: 'rice_brown_spot',
      cropId: 'rice',
      commonName: 'Brown Spot',
      scientificName: 'Bipolaris oryzae',
      category: ConditionCategory.disease,
      symptoms: [
        'Small circular to oval brown spots on leaf blades',
        'Mature spots have light grey or brownish center with dark brown margin and yellow halo',
        'Glume discoloration and grain spotting',
      ],
      affectedOrgans: ['leaves', 'glumes', 'seeds'],
      visualCharacteristics: 'Scattered oval brown lesions with characteristic concentric halo on foliage.',
      differentialConditions: ['rice_bacterial_leaf_blight'],
      epidemiology: 'Fungal pathogen favored by nutrient-deficient soils, especially low potassium and silicon.',
      favorableEnvironmentalConditions: 'Temperatures of 25-30°C with high relative humidity and cloudy weather.',
      sourceReferences: [
        'ICAR - Indian Institute of Rice Research (IIRR) Technical Bulletin No. 42',
      ],
      verificationStatus: VerificationStatus.verified,
    ),
    'rice_false_smut': const AgronomicConditionKnowledge(
      conditionId: 'rice_false_smut',
      cropId: 'rice',
      commonName: 'False Smut',
      scientificName: 'Ustilaginoidea virens',
      category: ConditionCategory.disease,
      symptoms: [
        'Individual grains transformed into large velvety greenish smut balls',
        'Yellowish-orange interior turning dark olive-green to black at maturity',
      ],
      affectedOrgans: ['panicles', 'grains'],
      visualCharacteristics: 'Large velvety yellow-green to dark olive-green powdery balls replacing individual spikelets.',
      differentialConditions: [],
      epidemiology: 'Airborne fungal spores infecting ovaries during flowering stage; stimulated by heavy nitrogen fertilization.',
      favorableEnvironmentalConditions: 'High relative humidity (>90%) and moderate temperatures (25-30°C) with rainfall during flowering.',
      sourceReferences: [
        'ICAR - Indian Institute of Rice Research (IIRR) Compendium of Rice Diseases',
      ],
      verificationStatus: VerificationStatus.verified,
    ),
    'rice_sheath_blight': const AgronomicConditionKnowledge(
      conditionId: 'rice_sheath_blight',
      cropId: 'rice',
      commonName: 'Sheath Blight',
      scientificName: 'Rhizoctonia solani',
      category: ConditionCategory.disease,
      symptoms: [
        'Oval or irregular greenish-grey water-soaked spots on leaf sheaths near water level',
        'Lesions enlarge with dark reddish-brown borders and greyish-white centers (snake-skin pattern)',
      ],
      affectedOrgans: ['leaf sheaths', 'culms', 'leaves'],
      visualCharacteristics: 'Irregular banded lesions with dark brown margins on sheaths forming characteristic snake-skin appearance.',
      differentialConditions: ['rice_bacterial_leaf_blight'],
      epidemiology: 'Soil-borne sclerotia floating on irrigation water infecting lower leaf sheaths.',
      favorableEnvironmentalConditions: 'High relative humidity (85-100%) and temperatures between 28-32°C in dense canopies.',
      sourceReferences: [
        'ICAR - NRRI Rice Pathology Manual (2022)',
      ],
      verificationStatus: VerificationStatus.verified,
    ),
    'rice_leaf_folder': const AgronomicConditionKnowledge(
      conditionId: 'rice_leaf_folder',
      cropId: 'rice',
      commonName: 'Leaf Folder',
      scientificName: 'Cnaphalocrocis medinalis',
      category: ConditionCategory.pest,
      symptoms: [
        'Leaves folded longitudinally and stitched with silk threads',
        'Scraped green chlorophyll tissue inside folded leaf',
        'White longitudinal translucent papery streaks on leaf blade',
        'Presence of green caterpillars or dark frass pellets inside leaf folds',
      ],
      affectedOrgans: ['leaves'],
      visualCharacteristics: 'Longitudinally folded leaf margins containing transparent scraped streaks and larval frass.',
      differentialConditions: ['rice_bacterial_leaf_blight', 'rice_rice_hispa'],
      epidemiology: 'Lepidopteran pest larvae feed inside rolled leaves; heavily stimulated by excessive nitrogen application.',
      favorableEnvironmentalConditions: 'High humidity, shaded canopy, cloudy weather, and lush vegetative growth.',
      sourceReferences: [
        'ICAR - Directorate of Rice Research (DRR) Pest Management Manual',
        'ICAR - NBAIR Extension Folder 14: Biological Control of Rice Pests',
      ],
      verificationStatus: VerificationStatus.verified,
    ),
    'rice_yellow_stem_borer': const AgronomicConditionKnowledge(
      conditionId: 'rice_yellow_stem_borer',
      cropId: 'rice',
      commonName: 'Yellow Stem Borer',
      scientificName: 'Scirpophaga incertulas',
      category: ConditionCategory.pest,
      symptoms: [
        'Dead heart: Central shoot drying during vegetative stage',
        'White earhead: Completely chaffy erect white panicle during reproductive stage',
        'Bore holes on stems with yellowish frass',
      ],
      affectedOrgans: ['tillers', 'stems', 'panicles'],
      visualCharacteristics: 'Drying central shoots (dead heart) easily pulled out, or completely bleached white panicles.',
      differentialConditions: ['rice_white_stem_borer'],
      epidemiology: 'Monophagous pest on rice; larvae bore into central tiller pith.',
      favorableEnvironmentalConditions: 'Moderate temperatures and high humidity.',
      sourceReferences: [
        'ICAR - IIRR Insect Pest Management Compendium (2023)',
      ],
      verificationStatus: VerificationStatus.verified,
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // 2. MAIZE (CORN)
    // ═══════════════════════════════════════════════════════════════════════════
    'maize_maydis_leaf_blight': const AgronomicConditionKnowledge(
      conditionId: 'maize_maydis_leaf_blight',
      cropId: 'maize',
      commonName: 'Maydis Leaf Blight',
      scientificName: 'Bipolaris maydis',
      category: ConditionCategory.disease,
      symptoms: [
        'Small diamond-shaped to elongated elliptical lesions on lower leaves',
        'Lesions have tan to light brown centers with reddish-brown borders delimited by veins',
      ],
      affectedOrgans: ['leaves', 'sheaths', 'husks'],
      visualCharacteristics: 'Rectangular or elliptical tan lesions restricted between leaf veins on maize foliage.',
      differentialConditions: ['maize_turcicum_leaf_blight'],
      epidemiology: 'Fungal spores splashing from crop residue onto lower leaves during warm rainy periods.',
      favorableEnvironmentalConditions: 'Warm temperatures (26-32°C) and high relative humidity.',
      sourceReferences: [
        'ICAR - Indian Institute of Maize Research (IIMR) Maize Pathology Handbook',
      ],
      verificationStatus: VerificationStatus.verified,
    ),
    'maize_turcicum_leaf_blight': const AgronomicConditionKnowledge(
      conditionId: 'maize_turcicum_leaf_blight',
      cropId: 'maize',
      commonName: 'Turcicum Leaf Blight',
      scientificName: 'Exserohilum turcicum',
      category: ConditionCategory.disease,
      symptoms: [
        'Large elliptical or cigar-shaped greenish-grey or tan lesions on leaves',
        'Lesions can coalesce to cause extensive leaf blighting',
      ],
      affectedOrgans: ['leaves'],
      visualCharacteristics: 'Large elongated spindle or cigar-shaped tan blighted lesions up to 15 cm long.',
      differentialConditions: ['maize_maydis_leaf_blight'],
      epidemiology: 'Favored by moderate temperatures and prolonged dew periods in hill and winter maize.',
      favorableEnvironmentalConditions: 'Temperatures between 18-27°C with heavy morning dew.',
      sourceReferences: [
        'ICAR - Indian Institute of Maize Research (IIMR) Technical Advisory Bulletin',
      ],
      verificationStatus: VerificationStatus.verified,
    ),
    'maize_fall_armyworm': const AgronomicConditionKnowledge(
      conditionId: 'maize_fall_armyworm',
      cropId: 'maize',
      commonName: 'Fall Armyworm',
      scientificName: 'Spodoptera frugiperda',
      category: ConditionCategory.pest,
      symptoms: [
        'Ragged pinhole feeding on leaves expanding to large irregular holes',
        'Heavy sawdust-like frass accumulated inside whorl',
        'Central whorl defoliation leading to "dead heart" appearance',
      ],
      affectedOrgans: ['whorl leaves', 'cobs', 'tassels'],
      visualCharacteristics: 'Extensive window-pane feeding and heavy dark frass in maize whorl.',
      differentialConditions: ['maize_pink_stem_borer'],
      epidemiology: 'Invasive polyphagous noctuid pest with rapid migratory flight capability.',
      favorableEnvironmentalConditions: 'Warm temperatures (22-30°C) with dry or moderate rainfall periods.',
      sourceReferences: [
        'ICAR - Indian Institute of Maize Research (IIMR) Technical Advisory on FAW',
        'ICAR - NBAIR Fall Armyworm Integrated Management Protocol (2021)',
      ],
      verificationStatus: VerificationStatus.verified,
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // 3. COTTON
    // ═══════════════════════════════════════════════════════════════════════════
    'cotton_bacterial_blight': const AgronomicConditionKnowledge(
      conditionId: 'cotton_bacterial_blight',
      cropId: 'cotton',
      commonName: 'Bacterial Blight / Angular Leaf Spot',
      scientificName: 'Xanthomonas citri pv. malvacearum',
      category: ConditionCategory.disease,
      symptoms: [
        'Angular water-soaked spots on leaves delimited by small veins',
        'Lesions turn dark brown to black (black arm phase on stems and branches)',
        'Water-soaked sunken circular spots on bolls (boll rot phase)',
      ],
      affectedOrgans: ['leaves', 'stems', 'bolls'],
      visualCharacteristics: 'Distinct angular polygonal dark brown spots bounded strictly by leaf veinlets.',
      differentialConditions: ['cotton_alternaria_leaf_spot'],
      epidemiology: 'Seed-borne and debris-borne bacterium; spread by rain splashes and sprinkler irrigation.',
      favorableEnvironmentalConditions: 'High humidity (>80%) and warm temperatures (28-35°C).',
      sourceReferences: [
        'ICAR - Central Institute for Cotton Research (CICR) Cotton Disease Compendium (2022)',
      ],
      verificationStatus: VerificationStatus.verified,
    ),
    'cotton_pink_bollworm': const AgronomicConditionKnowledge(
      conditionId: 'cotton_pink_bollworm',
      cropId: 'cotton',
      commonName: 'Pink Bollworm',
      scientificName: 'Pectinophora gossypiella',
      category: ConditionCategory.pest,
      symptoms: [
        'Rosetted flowers: Petals twisted and tied together preventing opening',
        'Small entrance bore holes on developing green bolls plugged with excreta',
        'Stained lint and double seed formation inside damaged bolls',
      ],
      affectedOrgans: ['squares', 'flowers', 'bolls', 'seeds'],
      visualCharacteristics: 'Rosetted flower buds and internal burrowing inside developing cotton bolls.',
      differentialConditions: [],
      epidemiology: 'Monophagous bollworm pest; larvae feed exclusively inside reproductive structures.',
      favorableEnvironmentalConditions: 'Warm, humid weather coinciding with boll development stage.',
      sourceReferences: [
        'ICAR - CICR Pink Bollworm Strategy & Advisory Bulletin (2023)',
      ],
      verificationStatus: VerificationStatus.verified,
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // 4. CHILLI
    // ═══════════════════════════════════════════════════════════════════════════
    'chilli_anthracnose': const AgronomicConditionKnowledge(
      conditionId: 'chilli_anthracnose',
      cropId: 'chilli',
      commonName: 'Anthracnose / Fruit Rot / Dieback',
      scientificName: 'Colletotrichum capsici',
      category: ConditionCategory.disease,
      symptoms: [
        'Dieback: Necrosis and drying of twigs from top downwards',
        'Fruit rot: Circular to oblong sunken spots on ripe fruits with concentric rings of acervuli',
        'Straw-colored mummified fruits remaining hanging on plants',
      ],
      affectedOrgans: ['twigs', 'leaves', 'ripe fruits'],
      visualCharacteristics: 'Sunken circular lesions with concentric black dots on red chilli pods, and downward twig drying.',
      differentialConditions: ['chilli_bacterial_leaf_spot'],
      epidemiology: 'Seed-borne and air-borne fungus; spreads rapidly during post-monsoon fruit ripening.',
      favorableEnvironmentalConditions: 'High relative humidity (>80%) and temperatures between 28-30°C.',
      sourceReferences: [
        'ICAR - Indian Institute of Horticultural Research (IIHR) Extension Bulletin on Chilli Protection',
      ],
      verificationStatus: VerificationStatus.verified,
    ),
    'chilli_thrips': const AgronomicConditionKnowledge(
      conditionId: 'chilli_thrips',
      cropId: 'chilli',
      commonName: 'Chilli Thrips',
      scientificName: 'Scirtothrips dorsalis',
      category: ConditionCategory.pest,
      symptoms: [
        'Upward curling of leaf margins (boat-shaped leaf appearance)',
        'Silvery or brownish scarring and crinkling on underside of leaves',
        'Stunted plant growth and flower drop',
      ],
      affectedOrgans: ['young leaves', 'growing tips', 'flowers'],
      visualCharacteristics: 'Upward cupping of leaves with silvery ventral scarring and bronzing.',
      differentialConditions: ['chilli_mites'],
      epidemiology: 'Sucking pest multiplying rapidly during dry dry spells; vector of virus diseases.',
      favorableEnvironmentalConditions: 'Warm, dry weather with low relative humidity.',
      sourceReferences: [
        'TNAU Agritech Portal: Crop Protection Chilli Pests',
      ],
      verificationStatus: VerificationStatus.verified,
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // 5. GROUNDNUT (PEANUT)
    // ═══════════════════════════════════════════════════════════════════════════
    'groundnut_early_leaf_spot': const AgronomicConditionKnowledge(
      conditionId: 'groundnut_early_leaf_spot',
      cropId: 'groundnut',
      commonName: 'Early Leaf Spot (Tikka)',
      scientificName: 'Cercospora arachidicola',
      category: ConditionCategory.disease,
      symptoms: [
        'Subcircular dark brown spots on upper leaf surface with prominent yellow halo',
        'Appears 3-4 weeks after sowing on lower leaves',
        'Premature defoliation in severe infections',
      ],
      affectedOrgans: ['leaves', 'petioles', 'stems'],
      visualCharacteristics: 'Circular brown spots with conspicuous bright yellow halos on upper leaf surfaces.',
      differentialConditions: ['groundnut_late_leaf_spot', 'groundnut_rust'],
      epidemiology: 'Soil-borne conidia and crop residues initiating primary infection.',
      favorableEnvironmentalConditions: 'Prolonged high humidity with temperatures around 25-30°C.',
      sourceReferences: [
        'ICAR - Directorate of Groundnut Research (DGR) Tikka Disease Advisory',
      ],
      verificationStatus: VerificationStatus.verified,
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // 6. TOMATO
    // ═══════════════════════════════════════════════════════════════════════════
    'tomato_early_blight': const AgronomicConditionKnowledge(
      conditionId: 'tomato_early_blight',
      cropId: 'tomato',
      commonName: 'Early Blight',
      scientificName: 'Alternaria solani',
      category: ConditionCategory.disease,
      symptoms: [
        'Dark brown to black spots with concentric rings on foliage (target-board effect)',
        'Yellowing of tissue surrounding concentric lesions',
        'Stem cankers and dark sunken leathery rot on fruit stem end',
      ],
      affectedOrgans: ['leaves', 'stems', 'fruits'],
      visualCharacteristics: 'Distinct target-like concentric rings on foliar lesions starting from older lower leaves.',
      differentialConditions: ['tomato_late_blight'],
      epidemiology: 'Fungal pathogen surviving in solanaceous crop residues and weeds.',
      favorableEnvironmentalConditions: 'Warm temperatures (24-29°C) alternating with wet and dry periods.',
      sourceReferences: [
        'ICAR - Indian Institute of Vegetable Research (IIVR) Tomato Protection Bulletin',
      ],
      verificationStatus: VerificationStatus.verified,
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // 7. POTATO
    // ═══════════════════════════════════════════════════════════════════════════
    'potato_late_blight': const AgronomicConditionKnowledge(
      conditionId: 'potato_late_blight',
      cropId: 'potato',
      commonName: 'Late Blight',
      scientificName: 'Phytophthora infestans',
      category: ConditionCategory.disease,
      symptoms: [
        'Water-soaked dark green to purplish-black irregular lesions on leaf tips and margins',
        'White cottony downy fungal growth on underside of lesions during humid mornings',
        'Rapid rotting of entire foliage and brown dry rot on tubers',
      ],
      affectedOrgans: ['leaves', 'stems', 'tubers'],
      visualCharacteristics: 'Rapidly expanding water-soaked purplish lesions with white mildew on lower leaf surface.',
      differentialConditions: ['potato_early_blight'],
      epidemiology: 'Devastating oomycete pathogen spreading through sporangia in cool humid weather.',
      favorableEnvironmentalConditions: 'Temperatures between 12-20°C with relative humidity >90% and continuous rain/fog.',
      sourceReferences: [
        'ICAR - Central Potato Research Institute (CPRI) Late Blight Advisory Bulletin (2022)',
      ],
      verificationStatus: VerificationStatus.verified,
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // 8. SOYBEAN
    // ═══════════════════════════════════════════════════════════════════════════
    'soybean_rust': const AgronomicConditionKnowledge(
      conditionId: 'soybean_rust',
      cropId: 'soybean',
      commonName: 'Asian Soybean Rust',
      scientificName: 'Phakopsora pachyrhizi',
      category: ConditionCategory.disease,
      symptoms: [
        'Small water-soaked polygonal lesions on lower leaf surfaces',
        'Lesions turn tan to dark brown with raised powdery pustules (uredinia)',
        'Premature yellowing, defoliation, and early crop senescence',
      ],
      affectedOrgans: ['leaves', 'petioles', 'stems', 'pods'],
      visualCharacteristics: 'Tiny volcanic-like raised brown pustules on the ventral surface of leaves causing rapid drying.',
      differentialConditions: ['soybean_anthracnose'],
      epidemiology: 'Obligate biotrophic fungus spread by long-distance wind-blown urediniospores.',
      favorableEnvironmentalConditions: 'Moderate temperatures (18-26°C) with prolonged leaf wetness (>6 hours).',
      sourceReferences: [
        'ICAR - Indian Institute of Soybean Research (IISR) Technical Bulletin No. 56',
      ],
      verificationStatus: VerificationStatus.verified,
    ),
  };

  static AgronomicConditionKnowledge? getKnowledge(String conditionId) {
    if (_records.containsKey(conditionId)) return _records[conditionId];
    final clean = conditionId.toLowerCase().trim();
    for (final entry in _records.entries) {
      if (entry.key.endsWith(clean) ||
          entry.key.replaceAll(RegExp(r'^[a-z]+_'), '') == clean ||
          entry.value.commonName.toLowerCase() == clean.replaceAll('_', ' ')) {
        return entry.value;
      }
    }
    return null;
  }

  static List<AgronomicConditionKnowledge> getAllKnowledge() => _records.values.toList();
}
