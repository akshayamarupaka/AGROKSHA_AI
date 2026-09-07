// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Canonical Condition Registry
// Single source of truth for Core-8 crop conditions (diseases, pests, healthy).
// ─────────────────────────────────────────────────────────────────────────────

enum ConditionCategory {
  disease,
  pest,
  healthy,
}

enum MappingStatus {
  verified,
  pendingMapping,
}

class CanonicalCondition {
  final String id;
  final String cropId;
  final ConditionCategory category;
  final String commonName;
  final String scientificName;
  final String symptomsSummary;

  const CanonicalCondition({
    required this.id,
    required this.cropId,
    required this.category,
    required this.commonName,
    this.scientificName = '',
    this.symptomsSummary = '',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'cropId': cropId,
    'category': category.name,
    'commonName': commonName,
    'scientificName': scientificName,
    'symptomsSummary': symptomsSummary,
  };
}

class CanonicalConditionRegistry {
  CanonicalConditionRegistry._();

  static const List<String> supportedCrops = [
    'rice',
    'cotton',
    'chilli',
    'groundnut',
    'maize',
    'tomato',
    'potato',
    'soybean',
  ];

  static const Map<String, CanonicalCondition> _conditions = {
    // ═══════════════════════════════════════════════════════════════════════════
    // 1. RICE (PADDY)
    // ═══════════════════════════════════════════════════════════════════════════
    'rice_bacterial_leaf_blight': CanonicalCondition(
      id: 'rice_bacterial_leaf_blight',
      cropId: 'rice',
      category: ConditionCategory.disease,
      commonName: 'Bacterial Leaf Blight',
      scientificName: 'Xanthomonas oryzae pv. oryzae',
      symptomsSummary: 'Water-soaked to yellowish-white lesions with wavy margins along leaf tips and edges.',
    ),
    'rice_bacterial_leaf_streak': CanonicalCondition(
      id: 'rice_bacterial_leaf_streak',
      cropId: 'rice',
      category: ConditionCategory.disease,
      commonName: 'Bacterial Leaf Streak',
      scientificName: 'Xanthomonas oryzae pv. oryzicola',
      symptomsSummary: 'Narrow, linear elongated interveinal streaks confined between leaf veins, turning yellow-orange to dark brown with bacterial ooze.',
    ),
    'rice_brown_spot': CanonicalCondition(
      id: 'rice_brown_spot',
      cropId: 'rice',
      category: ConditionCategory.disease,
      commonName: 'Brown Spot',
      scientificName: 'Bipolaris oryzae',
      symptomsSummary: 'Oval or circular brown lesions with yellow halo on leaves and glumes.',
    ),
    'rice_false_smut': CanonicalCondition(
      id: 'rice_false_smut',
      cropId: 'rice',
      category: ConditionCategory.disease,
      commonName: 'False Smut',
      scientificName: 'Ustilaginoidea virens',
      symptomsSummary: 'Individual grains transformed into large velvety yellowish-green to black smut balls.',
    ),
    'rice_sheath_blight': CanonicalCondition(
      id: 'rice_sheath_blight',
      cropId: 'rice',
      category: ConditionCategory.disease,
      commonName: 'Sheath Blight',
      scientificName: 'Rhizoctonia solani',
      symptomsSummary: 'Oval or irregular greenish-grey spots with dark reddish-brown borders on leaf sheaths.',
    ),
    'rice_leaf_folder': CanonicalCondition(
      id: 'rice_leaf_folder',
      cropId: 'rice',
      category: ConditionCategory.pest,
      commonName: 'Leaf Folder',
      scientificName: 'Cnaphalocrocis medinalis',
      symptomsSummary: 'Leaves folded longitudinally with scraped green tissue leaving white longitudinal streaks.',
    ),
    'rice_rice_skipper': CanonicalCondition(
      id: 'rice_rice_skipper',
      cropId: 'rice',
      category: ConditionCategory.pest,
      commonName: 'Rice Skipper',
      scientificName: 'Pelopidas mathias',
      symptomsSummary: 'Leaf edges rolled or fastened together by larvae; defoliation from margin inwards.',
    ),
    'rice_white_stem_borer': CanonicalCondition(
      id: 'rice_white_stem_borer',
      cropId: 'rice',
      category: ConditionCategory.pest,
      commonName: 'White Stem Borer',
      scientificName: 'Scirpophaga innotata',
      symptomsSummary: 'Dead heart in vegetative stage; white chaffy panicles at reproductive stage.',
    ),
    'rice_yellow_stem_borer': CanonicalCondition(
      id: 'rice_yellow_stem_borer',
      cropId: 'rice',
      category: ConditionCategory.pest,
      commonName: 'Yellow Stem Borer',
      scientificName: 'Scirpophaga incertulas',
      symptomsSummary: 'Dead heart in tillering stage and white ears at heading stage.',
    ),
    'rice_healthy': CanonicalCondition(
      id: 'rice_healthy',
      cropId: 'rice',
      category: ConditionCategory.healthy,
      commonName: 'Healthy Rice',
      symptomsSummary: 'Uniform green foliage without foliar lesions, folds, or bore holes.',
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // 2. MAIZE (CORN)
    // ═══════════════════════════════════════════════════════════════════════════
    'maize_maydis_leaf_blight': CanonicalCondition(
      id: 'maize_maydis_leaf_blight',
      cropId: 'maize',
      category: ConditionCategory.disease,
      commonName: 'Maydis Leaf Blight',
      scientificName: 'Bipolaris maydis',
      symptomsSummary: 'Small diamond-shaped to elongated elliptical tan lesions bounded by leaf veins.',
    ),
    'maize_turcicum_leaf_blight': CanonicalCondition(
      id: 'maize_turcicum_leaf_blight',
      cropId: 'maize',
      category: ConditionCategory.disease,
      commonName: 'Turcicum Leaf Blight',
      scientificName: 'Exserohilum turcicum',
      symptomsSummary: 'Long spindle-shaped or cigar-shaped greyish-green to tan necrotic lesions.',
    ),
    'maize_curvularia_leaf_spot': CanonicalCondition(
      id: 'maize_curvularia_leaf_spot',
      cropId: 'maize',
      category: ConditionCategory.disease,
      commonName: 'Curvularia Leaf Spot',
      scientificName: 'Curvularia lunata',
      symptomsSummary: 'Small circular to oval scattered brown spots with light center and dark brown margin.',
    ),
    'maize_sorghum_downy_mildew': CanonicalCondition(
      id: 'maize_sorghum_downy_mildew',
      cropId: 'maize',
      category: ConditionCategory.disease,
      commonName: 'Sorghum Downy Mildew',
      scientificName: 'Peronosclerospora sorghi',
      symptomsSummary: 'Chlorotic striping on leaves with white downy growth on lower leaf surfaces.',
    ),
    'maize_banded_leaf_sheath_blight': CanonicalCondition(
      id: 'maize_banded_leaf_sheath_blight',
      cropId: 'maize',
      category: ConditionCategory.disease,
      commonName: 'Banded Leaf and Sheath Blight',
      scientificName: 'Rhizoctonia solani f. sp. sasakii',
      symptomsSummary: 'Large bleached irregular banded spots on lower sheaths with dark borders.',
    ),
    'maize_aphid': CanonicalCondition(
      id: 'maize_aphid',
      cropId: 'maize',
      category: ConditionCategory.pest,
      commonName: 'Corn Leaf Aphid',
      scientificName: 'Rhopalosiphum maidis',
      symptomsSummary: 'Colonies of dark bluish-green aphids in whorls causing yellowing and sooty mold.',
    ),
    'maize_fall_armyworm': CanonicalCondition(
      id: 'maize_fall_armyworm',
      cropId: 'maize',
      category: ConditionCategory.pest,
      commonName: 'Fall Armyworm',
      scientificName: 'Spodoptera frugiperda',
      symptomsSummary: 'Ragged defoliation, large irregular holes in leaves, and heavy frass in whorl.',
    ),
    'maize_faw_symptoms': CanonicalCondition(
      id: 'maize_faw_symptoms',
      cropId: 'maize',
      category: ConditionCategory.pest,
      commonName: 'Fall Armyworm Symptoms',
      scientificName: 'Spodoptera frugiperda',
      symptomsSummary: 'Window-paned foliage with characteristic sawdust-like frass pellets in central whorl.',
    ),
    'maize_pink_stem_borer': CanonicalCondition(
      id: 'maize_pink_stem_borer',
      cropId: 'maize',
      category: ConditionCategory.pest,
      commonName: 'Pink Stem Borer',
      scientificName: 'Sesamia inferens',
      symptomsSummary: 'Central dead heart shoot, shot holes in leaves, and bore exit holes on stems.',
    ),
    'maize_shoot_fly': CanonicalCondition(
      id: 'maize_shoot_fly',
      cropId: 'maize',
      category: ConditionCategory.pest,
      commonName: 'Shoot Fly',
      scientificName: 'Atherigona soccata',
      symptomsSummary: 'Drying of central seedling whorl (dead heart) easily pulled out with rotten odor.',
    ),
    'maize_healthy': CanonicalCondition(
      id: 'maize_healthy',
      cropId: 'maize',
      category: ConditionCategory.healthy,
      commonName: 'Healthy Maize',
      symptomsSummary: 'Broad green vigorous leaves, upright whorl without feeding tears or fungal lesions.',
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // 3. COTTON
    // ═══════════════════════════════════════════════════════════════════════════
    'cotton_bacterial_blight': CanonicalCondition(
      id: 'cotton_bacterial_blight',
      cropId: 'cotton',
      category: ConditionCategory.disease,
      commonName: 'Bacterial Blight / Angular Leaf Spot',
      scientificName: 'Xanthomonas citri pv. malvacearum',
      symptomsSummary: 'Angular dark brown water-soaked lesions bounded by veins; black arm on stems.',
    ),
    'cotton_grey_mildew': CanonicalCondition(
      id: 'cotton_grey_mildew',
      cropId: 'cotton',
      category: ConditionCategory.disease,
      commonName: 'Grey Mildew (Dahiya)',
      scientificName: 'Ramularia areola',
      symptomsSummary: 'Angular frosty white powdery patches on lower leaf surfaces delimited by veinlets.',
    ),
    'cotton_alternaria_leaf_spot': CanonicalCondition(
      id: 'cotton_alternaria_leaf_spot',
      cropId: 'cotton',
      category: ConditionCategory.disease,
      commonName: 'Alternaria Leaf Spot',
      scientificName: 'Alternaria macrospora',
      symptomsSummary: 'Circular to irregular brown spots with concentric zones on leaves and bracts.',
    ),
    'cotton_pink_bollworm': CanonicalCondition(
      id: 'cotton_pink_bollworm',
      cropId: 'cotton',
      category: ConditionCategory.pest,
      commonName: 'Pink Bollworm',
      scientificName: 'Pectinophora gossypiella',
      symptomsSummary: 'Rosetted flowers, bored green bolls with plugged holes, stained lint, and double seeds.',
    ),
    'cotton_whitefly': CanonicalCondition(
      id: 'cotton_whitefly',
      cropId: 'cotton',
      category: ConditionCategory.pest,
      commonName: 'Cotton Whitefly',
      scientificName: 'Bemisia tabaci',
      symptomsSummary: 'Chlorotic yellow speckling, sticky honeydew, black sooty mold, and leaf curl transmission.',
    ),
    'cotton_aphid': CanonicalCondition(
      id: 'cotton_aphid',
      cropId: 'cotton',
      category: ConditionCategory.pest,
      commonName: 'Cotton Aphid',
      scientificName: 'Aphis gossypii',
      symptomsSummary: 'Downward cupping of leaves, stunting, and sticky sooty mold on foliage.',
    ),
    'cotton_healthy': CanonicalCondition(
      id: 'cotton_healthy',
      cropId: 'cotton',
      category: ConditionCategory.healthy,
      commonName: 'Healthy Cotton',
      symptomsSummary: 'Dark green lobed leaves, intact squares and bolls without sucking pest curling.',
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // 4. CHILLI
    // ═══════════════════════════════════════════════════════════════════════════
    'chilli_anthracnose': CanonicalCondition(
      id: 'chilli_anthracnose',
      cropId: 'chilli',
      category: ConditionCategory.disease,
      commonName: 'Anthracnose / Fruit Rot / Dieback',
      scientificName: 'Colletotrichum capsici',
      symptomsSummary: 'Sunken circular spots with concentric rings on ripe fruits; dieback drying of twigs.',
    ),
    'chilli_leaf_curl_virus': CanonicalCondition(
      id: 'chilli_leaf_curl_virus',
      cropId: 'chilli',
      category: ConditionCategory.disease,
      commonName: 'Chilli Leaf Curl Virus',
      scientificName: 'Chilli leaf curl virus (ChiLCV)',
      symptomsSummary: 'Upward curling of leaves, thickening of veins, shortened internodes, and severe stunting.',
    ),
    'chilli_bacterial_leaf_spot': CanonicalCondition(
      id: 'chilli_bacterial_leaf_spot',
      cropId: 'chilli',
      category: ConditionCategory.disease,
      commonName: 'Bacterial Leaf Spot',
      scientificName: 'Xanthomonas campestris pv. vesicatoria',
      symptomsSummary: 'Small circular water-soaked dark brown spots with raised blister-like margins.',
    ),
    'chilli_thrips': CanonicalCondition(
      id: 'chilli_thrips',
      cropId: 'chilli',
      category: ConditionCategory.pest,
      commonName: 'Chilli Thrips',
      scientificName: 'Scirtothrips dorsalis',
      symptomsSummary: 'Upward leaf curling (boat-shaped), silvery ventral scarring, and crinkling.',
    ),
    'chilli_mites': CanonicalCondition(
      id: 'chilli_mites',
      cropId: 'chilli',
      category: ConditionCategory.pest,
      commonName: 'Yellow Mite',
      scientificName: 'Polyphagotarsonemus latus',
      symptomsSummary: 'Downward curling of leaves (inverted boat shape) with thickened bronzed brittle foliage.',
    ),
    'chilli_healthy': CanonicalCondition(
      id: 'chilli_healthy',
      cropId: 'chilli',
      category: ConditionCategory.healthy,
      commonName: 'Healthy Chilli',
      symptomsSummary: 'Vibrant green smooth leaves, healthy white blossoms, and firm unblemished pods.',
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // 5. GROUNDNUT (PEANUT)
    // ═══════════════════════════════════════════════════════════════════════════
    'groundnut_early_leaf_spot': CanonicalCondition(
      id: 'groundnut_early_leaf_spot',
      cropId: 'groundnut',
      category: ConditionCategory.disease,
      commonName: 'Early Leaf Spot (Tikka)',
      scientificName: 'Cercospora arachidicola',
      symptomsSummary: 'Circular dark brown spots with prominent bright yellow halo on upper leaf surface.',
    ),
    'groundnut_late_leaf_spot': CanonicalCondition(
      id: 'groundnut_late_leaf_spot',
      cropId: 'groundnut',
      category: ConditionCategory.disease,
      commonName: 'Late Leaf Spot (Tikka)',
      scientificName: 'Phaeoisariopsis personata',
      symptomsSummary: 'Circular carbon-black spots on lower leaf surface with indistinct or no yellow halo.',
    ),
    'groundnut_rust': CanonicalCondition(
      id: 'groundnut_rust',
      cropId: 'groundnut',
      category: ConditionCategory.disease,
      commonName: 'Groundnut Rust',
      scientificName: 'Puccinia arachidis',
      symptomsSummary: 'Orange-brown powdery pustules (uredinia) on the lower surface of leaves.',
    ),
    'groundnut_stem_rot': CanonicalCondition(
      id: 'groundnut_stem_rot',
      cropId: 'groundnut',
      category: ConditionCategory.disease,
      commonName: 'Stem Rot / Collar Rot',
      scientificName: 'Sclerotium rolfsii',
      symptomsSummary: 'White fan-like mycelial growth on collar region with mustard-seed-like brown sclerotia.',
    ),
    'groundnut_leaf_miner': CanonicalCondition(
      id: 'groundnut_leaf_miner',
      cropId: 'groundnut',
      category: ConditionCategory.pest,
      commonName: 'Groundnut Leaf Miner',
      scientificName: 'Aproaerema modicella',
      symptomsSummary: 'Blotch mines on leaflets; leaves webbed together with defoliation.',
    ),
    'groundnut_healthy': CanonicalCondition(
      id: 'groundnut_healthy',
      cropId: 'groundnut',
      category: ConditionCategory.healthy,
      commonName: 'Healthy Groundnut',
      symptomsSummary: 'Dense four-foliolate green canopy without necrotic tikka spotting or collar rot.',
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // 6. TOMATO
    // ═══════════════════════════════════════════════════════════════════════════
    'tomato_early_blight': CanonicalCondition(
      id: 'tomato_early_blight',
      cropId: 'tomato',
      category: ConditionCategory.disease,
      commonName: 'Early Blight',
      scientificName: 'Alternaria solani',
      symptomsSummary: 'Dark brown spots with concentric target-board rings on older foliage and stem cankers.',
    ),
    'tomato_late_blight': CanonicalCondition(
      id: 'tomato_late_blight',
      cropId: 'tomato',
      category: ConditionCategory.disease,
      commonName: 'Late Blight',
      scientificName: 'Phytophthora infestans',
      symptomsSummary: 'Rapidly spreading water-soaked dark purplish lesions with white fungal down on leaf undersides.',
    ),
    'tomato_leaf_curl_virus': CanonicalCondition(
      id: 'tomato_leaf_curl_virus',
      cropId: 'tomato',
      category: ConditionCategory.disease,
      commonName: 'Tomato Leaf Curl Virus',
      scientificName: 'Tomato leaf curl New Delhi virus (ToLCNDV)',
      symptomsSummary: 'Severe upward curling, puckering, reduction in leaf size, and bushy stunted habit.',
    ),
    'tomato_bacterial_wilt': CanonicalCondition(
      id: 'tomato_bacterial_wilt',
      cropId: 'tomato',
      category: ConditionCategory.disease,
      commonName: 'Bacterial Wilt',
      scientificName: 'Ralstonia solanacearum',
      symptomsSummary: 'Rapid wilting of entire green plant without prior yellowing; vascular browning and bacterial ooze.',
    ),
    'tomato_fruit_borer': CanonicalCondition(
      id: 'tomato_fruit_borer',
      cropId: 'tomato',
      category: ConditionCategory.pest,
      commonName: 'Tomato Fruit Borer',
      scientificName: 'Helicoverpa armigera',
      symptomsSummary: 'Circular bore holes on developing and ripe fruits with caterpillar body half inside.',
    ),
    'tomato_healthy': CanonicalCondition(
      id: 'tomato_healthy',
      cropId: 'tomato',
      category: ConditionCategory.healthy,
      commonName: 'Healthy Tomato',
      symptomsSummary: 'Lush green compound foliage, erect stems, abundant yellow blossoms, and clean fruits.',
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // 7. POTATO
    // ═══════════════════════════════════════════════════════════════════════════
    'potato_late_blight': CanonicalCondition(
      id: 'potato_late_blight',
      cropId: 'potato',
      category: ConditionCategory.disease,
      commonName: 'Late Blight',
      scientificName: 'Phytophthora infestans',
      symptomsSummary: 'Water-soaked purplish lesions on leaf margins with white downy growth and brown tuber rot.',
    ),
    'potato_early_blight': CanonicalCondition(
      id: 'potato_early_blight',
      cropId: 'potato',
      category: ConditionCategory.disease,
      commonName: 'Early Blight',
      scientificName: 'Alternaria solani',
      symptomsSummary: 'Concentric ringed brown lesions on foliage starting on mature lower leaves.',
    ),
    'potato_apical_leaf_curl': CanonicalCondition(
      id: 'potato_apical_leaf_curl',
      cropId: 'potato',
      category: ConditionCategory.disease,
      commonName: 'Potato Apical Leaf Curl Virus',
      scientificName: 'Potato apical leaf curl virus (PALCV)',
      symptomsSummary: 'Curling and crinkling of apical leaves with chlorosis and dwarfing.',
    ),
    'potato_tuber_moth': CanonicalCondition(
      id: 'potato_tuber_moth',
      cropId: 'potato',
      category: ConditionCategory.pest,
      commonName: 'Potato Tuber Moth',
      scientificName: 'Phthorimaea operculella',
      symptomsSummary: 'Blotch mining on foliage; deep larval tunnels in stored and field tubers with dark frass.',
    ),
    'potato_healthy': CanonicalCondition(
      id: 'potato_healthy',
      cropId: 'potato',
      category: ConditionCategory.healthy,
      commonName: 'Healthy Potato',
      symptomsSummary: 'Vigorous green leafy canopy without tip blight, virus puckering, or tuber rot.',
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // 8. SOYBEAN
    // ═══════════════════════════════════════════════════════════════════════════
    'soybean_rust': CanonicalCondition(
      id: 'soybean_rust',
      cropId: 'soybean',
      category: ConditionCategory.disease,
      commonName: 'Asian Soybean Rust',
      scientificName: 'Phakopsora pachyrhizi',
      symptomsSummary: 'Tiny raised tan to brown volcanic pustules on lower leaf surfaces causing early defoliation.',
    ),
    'soybean_yellow_mosaic_virus': CanonicalCondition(
      id: 'soybean_yellow_mosaic_virus',
      cropId: 'soybean',
      category: ConditionCategory.disease,
      commonName: 'Yellow Mosaic Virus',
      scientificName: 'Mungbean yellow mosaic India virus (MYMIV)',
      symptomsSummary: 'Bright yellow mosaic patches interspersed with green on leaflets, transmitted by whiteflies.',
    ),
    'soybean_anthracnose': CanonicalCondition(
      id: 'soybean_anthracnose',
      cropId: 'soybean',
      category: ConditionCategory.disease,
      commonName: 'Anthracnose and Pod Blight',
      scientificName: 'Colletotrichum truncatum',
      symptomsSummary: 'Dark brown sunken lesions on stems and pods with minute black setae (bristles).',
    ),
    'soybean_girdle_beetle': CanonicalCondition(
      id: 'soybean_girdle_beetle',
      cropId: 'soybean',
      category: ConditionCategory.pest,
      commonName: 'Girdle Beetle',
      scientificName: 'Obereopsis brevis',
      symptomsSummary: 'Two parallel ring cuts around petiole/stem with withered hanging top foliage.',
    ),
    'soybean_semilooper': CanonicalCondition(
      id: 'soybean_semilooper',
      cropId: 'soybean',
      category: ConditionCategory.pest,
      commonName: 'Semilooper',
      scientificName: 'Chrysodeixis acuta',
      symptomsSummary: 'Green looping caterpillars feeding on leaves creating large scalloped feeding margins.',
    ),
    'soybean_healthy': CanonicalCondition(
      id: 'soybean_healthy',
      cropId: 'soybean',
      category: ConditionCategory.healthy,
      commonName: 'Healthy Soybean',
      symptomsSummary: 'Trifoliolate dark green healthy leaves without mosaic yellowing or stem girdling.',
    ),
  };

  /// Returns all canonical condition records
  static List<CanonicalCondition> get allConditions => _conditions.values.toList();

  /// Returns true if the crop ID is in Core-8 crops
  static bool isValidCrop(String cropId) {
    return supportedCrops.contains(cropId.toLowerCase());
  }

  /// Returns true if the condition exists and matches the specified crop
  static bool isValidCondition(String cropId, String conditionId) {
    final cond = _conditions[conditionId];
    if (cond == null) return false;
    return cond.cropId.toLowerCase() == cropId.toLowerCase();
  }

  /// Look up a condition by its canonical ID
  static CanonicalCondition? getCondition(String conditionId) {
    return _conditions[conditionId];
  }

  /// Get all registered conditions for a given crop
  static List<CanonicalCondition> getConditionsForCrop(String cropId) {
    return _conditions.values
        .where((c) => c.cropId.toLowerCase() == cropId.toLowerCase())
        .toList();
  }

  /// Get total registered conditions count
  static int get totalRegisteredConditions => _conditions.length;
}
