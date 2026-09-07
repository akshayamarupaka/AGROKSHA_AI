// ─────────────────────────────────────────────────────────────────────────────
import 'package:supabase_flutter/supabase_flutter.dart';



// AGROKSHA AI — App Assets



// Premium Unsplash images for Crops, Vegetables, and Fruits



// ─────────────────────────────────────────────────────────────────────────────







class AppAssets {



  static const _base = 'auto=format&fit=crop&w=400&q=80';







  /// Maps crop/vegetable/fruit names to professional Unsplash images



  static String getCropImage(String cropName) {



    final lower = cropName.toLowerCase();







    // ── CROPS ────────────────────────────────────────────────────────────────



    if (lower.contains('cotton')) {
      return 'assets/images/cotton.png';
    }
    if (lower.contains('paddy') || lower.contains('rice')) {
      return 'assets/images/paddy.png';
    }
    if (lower.contains('maize') || lower.contains('corn')) {
      return 'assets/images/maize.png';
    }
    if (lower.contains('chilli') || lower.contains('chili')) {
      return 'assets/images/chilli.png';
    }
    if (lower.contains('groundnut') || lower.contains('peanut')) {
      return 'assets/images/groundnut.png';
    }
    if (lower.contains('wheat')) {
      return 'assets/images/wheat.png';
    }
    if (lower.contains('soybean') || lower.contains('soya')) {
      return 'assets/images/soybean.png';
    }
    if (lower.contains('sunflower')) {
      return 'assets/images/sunflower.png';
    }
    if (lower.contains('turmeric')) {
      return 'assets/images/turmeric.png';
    }
    if (lower.contains('jowar') || lower.contains('sorghum')) {
      return 'assets/images/jowar.png';
    }
    if (lower.contains('bajra') || lower.contains('millet')) {
      return 'assets/images/bajra.png';
    }
    if (lower.contains('sugarcane')) {
      return 'assets/images/sugarcane.png';
    }







    // ── VEGETABLES ───────────────────────────────────────────────────────────



    if (lower.contains('tomato')) {



      return 'https://images.unsplash.com/photo-1524593166156-312f362cada0?$_base';



    }



    if (lower.contains('onion')) {



      return 'https://images.unsplash.com/photo-1518977822534-7049a61ee0c2?$_base';



    }



    if (lower.contains('potato')) {



      return 'https://images.unsplash.com/photo-1518977676405-d449f1a2b9a4?$_base';



    }



    if (lower.contains('brinjal') || lower.contains('eggplant')) {



      return 'https://images.unsplash.com/photo-1615485291109-9cb40e42a804?$_base';



    }



    if (lower.contains('okra') || lower.contains('bhindi')) {



      return 'https://images.unsplash.com/photo-1601575068890-4a4e04e7dfcc?$_base';



    }



    if (lower.contains('cabbage')) {



      return 'https://images.unsplash.com/photo-1564890369478-c89ca3d9cde9?$_base';



    }



    if (lower.contains('cauliflower')) {



      return 'https://images.unsplash.com/photo-1510627498534-cf7e9002facc?$_base';



    }



    if (lower.contains('carrot')) {



      return 'https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?$_base';



    }



    if (lower.contains('beans')) {



      return 'https://images.unsplash.com/photo-1567375698348-5d9d5ae99de0?$_base';



    }



    if (lower.contains('capsicum') || lower.contains('bell pepper')) {



      return 'https://images.unsplash.com/photo-1563565375-f3fdfdbefa83?$_base';



    }



    if (lower.contains('cucumber')) {



      return 'https://images.unsplash.com/photo-1568584711271-6c929fb49b60?$_base';



    }



    if (lower.contains('pumpkin')) {



      return 'https://images.unsplash.com/photo-1570586437263-ab629fccc818?$_base';



    }



    if (lower.contains('spinach')) {



      return 'https://images.unsplash.com/photo-1576045057995-568f588f82fb?$_base';



    }







    // ── FRUITS ───────────────────────────────────────────────────────────────



    if (lower.contains('mango')) {



      return 'https://images.unsplash.com/photo-1591073113125-e46713c829ed?$_base';



    }



    if (lower.contains('banana')) {



      return 'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?$_base';



    }



    if (lower.contains('apple')) {



      return 'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?$_base';



    }



    if (lower.contains('papaya')) {



      return 'https://images.unsplash.com/photo-1526318472351-c75fcf070305?$_base';



    }



    if (lower.contains('grape')) {



      return 'https://images.unsplash.com/photo-1537640538966-79f369143f8f?$_base';



    }



    if (lower.contains('orange') || lower.contains('sweet lime')) {



      return 'https://images.unsplash.com/photo-1547514701-42782101795e?$_base';



    }



    if (lower.contains('pomegranate')) {



      return 'https://images.unsplash.com/photo-1615485290382-441e4d049cb5?$_base';



    }



    if (lower.contains('guava')) {



      return 'https://images.unsplash.com/photo-1627308595229-7830a5c91f9f?$_base';



    }



    if (lower.contains('watermelon')) {



      return 'https://images.unsplash.com/photo-1563114773-84221bd62daa?$_base';



    }



    if (lower.contains('coconut')) {



      return 'https://images.unsplash.com/photo-1581375236434-c516a9f3afc5?$_base';



    }



    if (lower.contains('lemon')) {



      return 'https://images.unsplash.com/photo-1582287014914-1db2e7b8e61b?$_base';



    }



    if (lower.contains('pineapple')) {



      return 'https://images.unsplash.com/photo-1550258987-190a2d41a8ba?$_base';



    }







    // Generic agriculture placeholder



    return 'https://images.unsplash.com/photo-1605000797499-95a51c5269ae?$_base';



  }







  /// Maps crop names to emojis (used as fallback / in chips)



  static String getCropEmoji(String cropName) {



    final lower = cropName.toLowerCase();



    if (lower.contains('cotton')) return '🌿';



    if (lower.contains('paddy') || lower.contains('rice')) return '🌾';



    if (lower.contains('maize') || lower.contains('corn')) return '🌽';



    if (lower.contains('chilli')) return '🌶️';



    if (lower.contains('groundnut') || lower.contains('peanut')) return '🥜';



    if (lower.contains('wheat')) return '🌾';



    if (lower.contains('turmeric')) return '🟡';



    if (lower.contains('sugarcane')) return '🎋';



    if (lower.contains('tomato')) return '🍅';



    if (lower.contains('onion')) return '🧅';



    if (lower.contains('potato')) return '🥔';



    if (lower.contains('brinjal')) return '🍆';



    if (lower.contains('cabbage') || lower.contains('cauliflower')) return '🥦';



    if (lower.contains('carrot')) return '🥕';



    if (lower.contains('cucumber')) return '🥒';



    if (lower.contains('mango')) return '🥭';



    if (lower.contains('banana')) return '🍌';



    if (lower.contains('apple')) return '🍎';



    if (lower.contains('grape')) return '🍇';



    if (lower.contains('orange')) return '🍊';



    if (lower.contains('watermelon')) return '🍉';



    if (lower.contains('coconut')) return '🥥';



    if (lower.contains('lemon')) return '🍋';



    if (lower.contains('pineapple')) return '🍍';



    return '🌱';

  }

}

class ProductImageMapper {

  // ══════════════════════════════════════════════════════════════════════════
  //  CHEMICAL / SYNTHETIC PRODUCTS
  //  Priority: Specific brand name → Active ingredient → Disease category
  // ══════════════════════════════════════════════════════════════════════════
  static String getChemicalAsset(String remedyString) {
    final lower = remedyString.toLowerCase();

    // ─────────────────────────────────────────────────────────────────────
    // ██ FUNGICIDES — Contact / Protectant
    // ─────────────────────────────────────────────────────────────────────

    // Chlorothalonil — Kavach (Syngenta), Jatayu (Dhanuka), NACL Bravo
    if (lower.contains('jatayu')) {
      return 'assets/images/jatayu.png';
    }
    if (lower.contains('bravo')) {
      return 'assets/images/bravo.png';
    }
    if (lower.contains('kavach') || lower.contains('chlorothalonil')) {
      return 'assets/images/kavach.png';
    }

    // Mancozeb — Dithane M-45 (Rallis/Dow), Indofil M-45, Dhanuka M-45, Gromor Mancozeb, Nagarjuna Mancozeb, Bharat Mancozeb, Crystal Cryzene
    if (lower.contains('indofil') && lower.contains('m-45')) {
      return 'assets/images/indofil_m45.png';
    }
    if (lower.contains('dhanuka') && lower.contains('m-45')) {
      return 'assets/images/dhanuka_m45.png';
    }
    if (lower.contains('gromor') && lower.contains('mancozeb')) {
      return 'assets/images/gromor_mancozeb.png';
    }
    if (lower.contains('nagarjuna') && lower.contains('mancozeb')) {
      return 'assets/images/nagarjuna_mancozeb.png';
    }
    if (lower.contains('bharat') && lower.contains('mancozeb')) {
      return 'assets/images/bharat_mancozeb.png';
    }
    if (lower.contains('cryzene')) {
      return 'assets/images/cryzene.png';
    }
    if (lower.contains('dithane') || lower.contains('m-45') || lower.contains('mancozeb') || lower.contains('indofil')) {
      return 'assets/images/m45.png';
    }

    // Copper Oxychloride — Blitox (Rallis), Cobox, Dhanucop (Adama), Blue Copper, Heramba Cop, Srikar Copper, Meghmani Megacop, Crystal Blue Copper
    if (lower.contains('megacop')) {
      return 'assets/images/megacop.png';
    }
    if (lower.contains('cobox')) {
      return 'assets/images/cobox.png';
    }
    if (lower.contains('dhanucop')) {
      return 'assets/images/dhanucop.png';
    }
    if (lower.contains('blue copper')) {
      return 'assets/images/blue_copper.png';
    }
    if (lower.contains('blitox') ||
        lower.contains('copper oxychloride') || lower.contains('cupric chloride') ||
        lower.contains('heramba cop') || lower.contains('srikar copper')) {
      return 'assets/images/blitox.png';
    }

    // Propineb — Antracol (Bayer), Coromandel Propineb, Sudarshan Sutanil
    if (lower.contains('sutanil')) {
      return 'assets/images/sutanil.png';
    }
    if (lower.contains('coromandel propineb') || (lower.contains('coromandel') && lower.contains('propineb'))) {
      return 'assets/images/coromandel_propineb.png';
    }
    if (lower.contains('antracol') || lower.contains('propineb')) {
      return 'assets/images/antracol.png';
    }

    // ─────────────────────────────────────────────────────────────────────
    // ██ FUNGICIDES — Systemic (Triazoles & Strobilurins)
    // ─────────────────────────────────────────────────────────────────────

    // Propiconazole — Tilt (Syngenta), Bumper, Taspa (Adama), Nagarjuna Propiconazole, Crystal Tilt
    if (lower.contains('bumper')) {
      return 'assets/images/bumper.png';
    }
    if (lower.contains('taspa')) {
      return 'assets/images/taspa.png';
    }
    if (lower.contains('nagarjuna propiconazole') || (lower.contains('nagarjuna') && lower.contains('propiconazole'))) {
      return 'assets/images/nagarjuna_propiconazole.png';
    }
    if (lower.contains('tilt') || lower.contains('propiconazole') || lower.contains('crystal tilt')) {
      return 'assets/images/tilt.png';
    }

    // Tebuconazole — Folicur (Bayer), Raxil, Orius (Adama), Silvacur, Adama Teb, Indofil Avatar, Tata Ayaan
    if (lower.contains('raxil')) {
      return 'assets/images/raxil.png';
    }
    if (lower.contains('orius')) {
      return 'assets/images/orius.png';
    }
    if (lower.contains('silvacur')) {
      return 'assets/images/silvacur.png';
    }
    if (lower.contains('adama teb') || (lower.contains('adama') && lower.contains('teb'))) {
      return 'assets/images/adama_teb.png';
    }
    if (lower.contains('avatar')) {
      return 'assets/images/avatar.png';
    }
    if (lower.contains('ayaan')) {
      return 'assets/images/ayaan.png';
    }
    if (lower.contains('folicur') || lower.contains('tebuconazole') || lower.contains('opera')) {
      return 'assets/images/folicur.png';
    }

    // Hexaconazole — Contaf (Rallis), Hexadhan (Dhanuka), Sitara (Adama), Glow, Nagarjuna Hexaconazole, Sumitomo Taboli, Tata Taqat
    if (lower.contains('hexadhan')) {
      return 'assets/images/hexadhan.png';
    }
    if (lower.contains('sitara')) {
      return 'assets/images/sitara.png';
    }
    if (lower.contains('glow')) {
      return 'assets/images/glow.png';
    }
    if (lower.contains('nagarjuna hexaconazole') || (lower.contains('nagarjuna') && lower.contains('hexaconazole'))) {
      return 'assets/images/nagarjuna_hexaconazole.png';
    }
    if (lower.contains('taboli')) {
      return 'assets/images/taboli.png';
    }
    if (lower.contains('taqat')) {
      return 'assets/images/taqat.png';
    }
    if (lower.contains('contaf') || lower.contains('hexaconazole')) {
      return 'assets/images/contaf.png';
    }

    // Azoxystrobin — Amistar (Syngenta), Priori, Quadris, Tata Ergon, Crystal Amora, IFFCO MC Kagura
    if (lower.contains('priori')) {
      return 'assets/images/priori.png';
    }
    if (lower.contains('quadris')) {
      return 'assets/images/quadris.png';
    }
    if (lower.contains('ergon')) {
      return 'assets/images/ergon.png';
    }
    if (lower.contains('amora')) {
      return 'assets/images/amora.png';
    }
    if (lower.contains('kagura')) {
      return 'assets/images/kagura.png';
    }
    if (lower.contains('amistar') || lower.contains('azoxystrobin') || lower.contains('strobilurin')) {
      return 'assets/images/amistar.png';
    }

    // ─────────────────────────────────────────────────────────────────────
    // ██ FUNGICIDES — Systemic (Benzimidazoles)
    // ─────────────────────────────────────────────────────────────────────

    // Carbendazim — Bavistin (BASF/Crystal), Dhanustin, Saaf (FMC), Srikar Benz, Heramba Carb, Gromor Carb, Coromandel Carb, Bharat Carbendazim, Indofil Companion, Indofil Sprint
    if (lower.contains('dhanustin')) {
      return 'assets/images/dhanustin.png';
    }
    if (lower.contains('saaf')) {
      return 'assets/images/saaf.png';
    }
    if (lower.contains('bharat carb')) {
      return 'assets/images/bharat_carbendazim.png';
    }
    if (lower.contains('bavistin') || lower.contains('carbendazim') ||
        lower.contains('srikar benz') || lower.contains('heramba carb') ||
        lower.contains('gromor carb') || lower.contains('coromandel carb') ||
        lower.contains('companion') || lower.contains('sprint')) {
      return 'assets/images/bavistin.png';
    }

    // Thiophanate-methyl — Topsin-M, Roko, Indofil Roko
    if (lower.contains('roko')) {
      return 'assets/images/roko.png';
    }
    if (lower.contains('topsin') || lower.contains('thiophanate')) {
      return 'assets/images/topsin.png';
    }

    // ─────────────────────────────────────────────────────────────────────
    // ██ FUNGICIDES — Anti-oomycete (Late blight, Downy mildew)
    // ─────────────────────────────────────────────────────────────────────

    // Metalaxyl — Ridomil Gold (Syngenta), Apron, Nagarjuna Metalaxyl, Heramba Metalaxyl
    if (lower.contains('ridomil') || lower.contains('metalaxyl') || lower.contains('apron') ||
        lower.contains('fosetyl') || lower.contains('nagarjuna metalaxyl') || lower.contains('heramba metalaxyl')) {
      return 'assets/images/ridomil.png';
    }

    if (lower.contains('curzate')) {
      return 'assets/images/curzate.png';
    }
    if (lower.contains('moximate')) {
      return 'assets/images/moximate.png';
    }
    if (lower.contains('cymoxanil') || lower.contains('acrobat') || lower.contains('dimethomorph')) {
      return 'assets/images/ridomil.png';
    }

    // ─────────────────────────────────────────────────────────────────────
    // ██ FUNGICIDES — Tricyclazole (Rice blast)
    // ─────────────────────────────────────────────────────────────────────

    // Tricyclazole — Beam (Corteva), Civic, Trooper (Adama), Heramba Blast, Srikar Blast, Nagarjuna Tri
    if (lower.contains('beam') || lower.contains('civic') || lower.contains('tricyclazole') ||
        lower.contains('trooper') || lower.contains('rice blast') ||
        lower.contains('heramba blast') || lower.contains('srikar blast')) {
      return 'assets/images/beam.png';
    }

    // Isoprothiolane — Fujione (Bayer)
    if (lower.contains('fujione') || lower.contains('isoprothiolane')) {
      return 'assets/images/beam.png';
    }

    // ─────────────────────────────────────────────────────────────────────
    // ██ INSECTICIDES — Neonicotinoids
    // ─────────────────────────────────────────────────────────────────────

    // Imidacloprid — Confidor (Bayer), Tatamida, Dhanumid, Gromor Imida, Nagarjuna Imida, Adama Imida, Heramba Imida, Srikar Imida, Aeries Imida, Swallas Imida, Coromandel Imida, Bharat Imida, G-Imida (Gharda), NACL Nagata, Sudarshan Sumidon
    if (lower.contains('confidor') || lower.contains('imidacloprid') || lower.contains('tatamida') ||
        lower.contains('dhanumid') || lower.contains('gromor imid') ||
        lower.contains('nagarjuna imid') || lower.contains('adama imid') || lower.contains('heramba imid') ||
        lower.contains('srikar imid') || lower.contains('aeries imid') || lower.contains('swallas imid') ||
        lower.contains('coromandel imid') || lower.contains('bharat imid') || lower.contains('g-imida') ||
        lower.contains('nagata') || lower.contains('sumidon')) {
      return 'assets/images/confidor.png';
    }

    // Thiamethoxam & Dinotefuran — Actara (Syngenta), Areva, Voliam, Hachiman, Nagarjuna Thia, Sumitomo Dantotsu, PI Osheen (Dinotefuran)
    if (lower.contains('areva')) {
      return 'assets/images/areva.png';
    }
    if (lower.contains('actara') || lower.contains('thiamethoxam') ||
        lower.contains('voliam') || lower.contains('hachiman') || lower.contains('nagarjuna thia') ||
        lower.contains('dantotsu') || lower.contains('osheen') || lower.contains('dinotefuran')) {
      return 'assets/images/actara.png';
    }

    // Acetamiprid — Pride (Adama), Mospilan, Asataf (Rallis), Coromandel Aceta
    if (lower.contains('acetamiprid') || lower.contains('pride') || lower.contains('mospilan') || 
        lower.contains('asataf') || lower.contains('aceta')) {
      return 'assets/images/actara.png';
    }

    // ─────────────────────────────────────────────────────────────────────
    // ██ INSECTICIDES — Diamides
    // ─────────────────────────────────────────────────────────────────────

    // Chlorantraniliprole & Broflanilide — Coragen (Corteva/FMC), Shenzi, Ferterra, Sumitomo Premio, IFFCO MC Shinwa, IFFCO MC Satori, Gharda Puma, Meghmani Megastar, PI Brofreya (Broflanilide)
    if (lower.contains('shenzi')) {
      return 'assets/images/shenzi.png';
    }
    if (lower.contains('coragen') || lower.contains('chlorantraniliprole') ||
        lower.contains('ferterra') || lower.contains('premio') ||
        lower.contains('shinwa') || lower.contains('satori') || lower.contains('puma') || 
        lower.contains('megastar') || lower.contains('brofreya') || lower.contains('broflanilide')) {
      return 'assets/images/coragen.png';
    }

    // Flubendiamide — Belt (Bayer), Sumitomo Sumipremio
    if (lower.contains('belt') || lower.contains('flubendiamide') || lower.contains('sumipremio')) {
      return 'assets/images/coragen.png';
    }

    // Indoxacarb — Avant (Corteva), Sakar
    if (lower.contains('avant') || lower.contains('indoxacarb') || lower.contains('sakar')) {
      return 'assets/images/coragen.png';
    }

    // ─────────────────────────────────────────────────────────────────────
    // ██ INSECTICIDES — Other classes
    // ─────────────────────────────────────────────────────────────────────

    // Fipronil — Regent (BASF), Koral (Adama), Srikar Fipro, Heramba Fipro, Aeries Fipro, Gharda Police (Fipronil+Imida), Crystal Fipro, Meghmani Megacyper
    if (lower.contains('regent') || lower.contains('fipronil') || lower.contains('koral') ||
        lower.contains('srikar fipro') || lower.contains('heramba fipro') || lower.contains('aeries fipro') ||
        lower.contains('police') || lower.contains('fipro') || lower.contains('megacyper')) {
      return 'assets/images/regent.png';
    }

    // Emamectin benzoate — Proclaim (Syngenta), Karate-EM, Coragen EM, Nagarjuna Emam, Heramba Emam, Gromor Emam
    if (lower.contains('proclaim') || lower.contains('emamectin') || lower.contains('emma') ||
        lower.contains('nagarjuna emam') || lower.contains('heramba emam') || lower.contains('gromor emam')) {
      return 'assets/images/proclaim.png';
    }

    // Spinosad / Spinetoram — Tracer (Corteva), Delegate, Radiant
    if (lower.contains('tracer') || lower.contains('spinosad') || lower.contains('spinetoram') ||
        lower.contains('delegate') || lower.contains('radiant')) {
      return 'assets/images/tracer.png';
    }

    // Lambda-cyhalothrin — Warrior, Karate (Syngenta), Lambdex (Adama), Srikar Lambda, Heramba Lambda, Bharat Lambdacyhalothrin
    if (lower.contains('warrior') || lower.contains('karate') || lower.contains('lambda') ||
        lower.contains('lambdex') || lower.contains('lambdacyhalothrin') || lower.contains('srikar lambda') ||
        lower.contains('heramba lambda') || lower.contains('bharat lambda')) {
      return 'assets/images/regent.png';
    }

    // Cypermethrin — Cymbush, Gromor Cyper, Swallas Cyper, Bharat Cypermethrin
    if (lower.contains('cymbush') || lower.contains('cypermethrin') || lower.contains('gromor cyper') || lower.contains('swallas cyper') || lower.contains('bharat cyper')) {
      return 'assets/images/regent.png';
    }

    // Profenofos — Curacron (Syngenta), Profile (Adama), Rallis Tafgor
    if (lower.contains('curacron') || lower.contains('profenofos') || lower.contains('profile') || lower.contains('tafgor')) {
      return 'assets/images/confidor.png';
    }

    // ─────────────────────────────────────────────────────────────────────
    // ██ INSECTICIDES — Mites / Whitefly / BPH
    // ─────────────────────────────────────────────────────────────────────

    // Spiromesifen — Oberon (Bayer), Crystal Abacin
    if (lower.contains('oberon') || lower.contains('spiromesifen') || lower.contains('abacin')) {
      return 'assets/images/oberon.png';
    }

    // Flonicamid & Herbicides — Ulala (UPL), NACL Erase, Indofil Clout, PI Nominee Gold (Bispyribac-sodium)
    if (lower.contains('ulala') || lower.contains('flonicamid') || lower.contains('erase') || 
        lower.contains('clout') || lower.contains('nominee gold')) {
      return 'assets/images/ulala.png';
    }

    // Buprofezin & Tolfenpyrad — Applaud (Nichino), Hoppla, PI Keefun (Tolfenpyrad)
    if (lower.contains('applaud') || lower.contains('buprofezin') || lower.contains('hoppla') || 
        lower.contains('keefun') || lower.contains('tolfenpyrad')) {
      return 'assets/images/actara.png';
    }

    // ─────────────────────────────────────────────────────────────────────
    // ██ BACTERICIDES / ANTIBIOTICS
    // ─────────────────────────────────────────────────────────────────────

    if (lower.contains('streptocycline') || lower.contains('streptomycin') || lower.contains('kasugamycin') ||
        lower.contains('kasu-b') || lower.contains('bactericide') || lower.contains('nagarjuna bact') || lower.contains('gromor bact')) {
      return 'assets/images/blitox.png';
    }

    // ─────────────────────────────────────────────────────────────────────
    // ██ FERTILIZERS / NUTRIENTS / MICRONUTRIENTS (IFFCO, RCF, Chambal, FACT, NFL, NFCL, MFL, Zuari, Aries, SPIC, Manidharma)
    // ─────────────────────────────────────────────────────────────────────
    if (lower.contains('urea') || lower.contains('npk') || lower.contains('dap') || lower.contains('suphala') || 
        lower.contains('ujjwala') || lower.contains('factamfos') || lower.contains('sagarika') || 
        lower.contains('fertilizer') || lower.contains('micronutrient') || lower.contains('boron') ||
        lower.contains('vijay') || lower.contains('chelamin') || lower.contains('agromin') ||
        lower.contains('iffco') || lower.contains('rcf') || lower.contains('chambal') ||
        lower.contains('fact') || lower.contains('nfl') || lower.contains('nfcl') || lower.contains('mfl') || 
        lower.contains('zuari') || lower.contains('spic') || lower.contains('aries') || lower.contains('aeries') ||
        lower.contains('manidharma') || lower.contains('surabhi') || lower.contains('jothi')) {
      return 'assets/images/neem_oil.png'; // visual mapping for nutrients/organic growth
    }

    // ─────────────────────────────────────────────────────────────────────
    // ██ COMPANY SPECIFIC FALLBACKS
    // ─────────────────────────────────────────────────────────────────────
    if (lower.contains('tata') || lower.contains('rallis')) {
      if (lower.contains('fungic') || lower.contains('blight') || lower.contains('spot') || lower.contains('rust')) {
        return 'assets/images/contaf.png';
      }
      return 'assets/images/confidor.png';
    }
    if (lower.contains('godrej')) {
      return 'assets/images/neem_oil.png'; // double/vipul fallbacks
    }
    if (lower.contains('sumitomo')) {
      return 'assets/images/confidor.png';
    }
    if (lower.contains('indofil')) {
      return 'assets/images/m45.png';
    }
    if (lower.contains('crystal')) {
      return 'assets/images/bavistin.png';
    }
    if (lower.contains('meghmani')) {
      return 'assets/images/regent.png';
    }
    if (lower.contains('gharda')) {
      return 'assets/images/confidor.png';
    }
    if (lower.contains('bharat')) {
      return 'assets/images/regent.png';
    }
    if (lower.contains('sudarshan')) {
      return 'assets/images/confidor.png';
    }
    if (lower.contains('nova')) {
      return 'assets/images/neem_oil.png';
    }
    if (lower.contains('pi')) {
      return 'assets/images/coragen.png';
    }
    if (lower.contains('aries') || lower.contains('aeries')) {
      return 'assets/images/neem_oil.png';
    }
    if (lower.contains('spic')) {
      return 'assets/images/neem_oil.png';
    }
    if (lower.contains('manidharma')) {
      return 'assets/images/neem_oil.png';
    }

    return '';
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  ORGANIC / NATURAL / BIO PRODUCTS
  // ══════════════════════════════════════════════════════════════════════════
  static String getOrganicAsset(String organicString) {
    final lower = organicString.toLowerCase();

    // Neem-based — Neem oil, Neem Karma, Heramba Neem, Gromor Neem
    if (lower.contains('neem')) {
      return 'assets/images/neem_oil.png';
    }
    // Trichoderma / Pseudomonas — bio-fungicides, RCF Biola
    if (lower.contains('trichoderma') || lower.contains('pseudomonas') || lower.contains('biofungicide') ||
        lower.contains('bio fungicide') || lower.contains('bio-fungicide') || lower.contains('biola')) {
      return 'assets/images/neem_tricho.png';
    }
    // Bacillus / bio-insecticide
    if (lower.contains('bacillus') || lower.contains('beauveria') || lower.contains('metarhizium') ||
        lower.contains('bioinsecticide') || lower.contains('bio insecticide')) {
      return 'assets/images/neem_tricho.png';
    }
    // Bordeaux mixture / Copper (organic approved)
    if (lower.contains('bordeaux') || lower.contains('copper sulfate') || lower.contains('copper sulphate')) {
      return 'assets/images/blitox.png';
    }
    // Garlic extract / Organic sprays
    if (lower.contains('garlic') || lower.contains('ginger') || lower.contains('extract') || lower.contains('organic spray')) {
      return 'assets/images/neem_oil.png';
    }
    // Default organic
    return 'assets/images/neem_oil.png';
  }
}



