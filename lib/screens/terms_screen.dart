import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../utils/app_provider.dart';
import '../data/translations.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final lang = provider.language.code;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    String _t(String key) {
      final te = {
        'title': 'నిబంధనలు & షరతులు (Terms & Conditions)',
        'header': 'నిబంధనలు & షరతులు',
        'subtitle': 'అగ్రోక్ష AI — రైతు కోసం, రైతు తోడు',
        't1_title': 'నిబంధనల అంగీకారం',
        't1_content': 'అగ్రోక్ష AI ని డౌన్‌లోడ్ చేయడం మరియు ఉపయోగించడం ద్వారా, మీరు ఈ నిబంధనలు & షరతులకు కట్టుబడి ఉండటానికి అంగీకరిస్తున్నారు. మీరు అంగీకరించకపోతే, దయచేసి యాప్‌ను ఉపయోగించవద్దు.',
        't2_title': 'అప్లికేషన్ ఉపయోగం',
        't2_content': 'భారతీయ రైతులకు వ్యవసాయ సలహాలు, వాతావరణ సమాచారం మరియు మార్కెట్ ధరలను అందించడానికి మాత్రమే అగ్రోక్ష AI రూపొందించబడింది. ఈ యాప్‌ను చట్టబద్ధమైన ప్రయోజనాల కోసం మాత్రమే ఉపయోగించాలి.',
        't3_title': 'AI వ్యవసాయ సలహా నిరాకరణ',
        't3_content': 'అందించిన AI-ఆధారిత సలహాలు మరియు సిఫార్సులు సమాచార ప్రయోజనాల కోసం మాత్రమే. అగ్రోక్ష AI పంట దిగుబడులు, వాతావరణ ఖచ్చితత్వం లేదా మార్కెట్ ఫలితాలకు హామీ ఇవ్వదు. క్లిష్టమైన నిర్ణయాల కోసం ఎల్లప్పుడూ ధృవీకరించబడిన వ్యవసాయ అధికారిని సంప్రదించండి.',
        't4_title': 'మార్కెట్ ధరలు',
        't4_content': 'ప్రదర్శించబడే మార్కెట్ ధరలు Agmarknet మరియు ఇతర ప్రభుత్వ వనరుల నుండి పొందబడతాయి. మేము ఖచ్చితత్వం కోసం ప్రయత్నిస్తున్నప్పటికీ, ధరలు మారవచ్చు. కొనుగోలు లేదా అమ్మకం నిర్ణయాలు తీసుకునే ముందు ఎల్లప్పుడూ సరిచూసుకోండి.',
        't5_title': 'స్థానం & అనుమతులు',
        't5_content': 'హైపర్-స్థానిక వాతావరణం మరియు మార్కెట్ డేటాను అందించడానికి యాప్ స్థాన యాక్సెస్‌ను అభ్యర్థిస్తుంది. వాయిస్-ఆధారిత పరస్పర చర్య కోసం మైక్రోఫోన్ యాక్సెస్ అభ్యర్థించబడింది. ఈ అనుమతులు ఐచ్ఛికం మరియు నిరాకరించవచ్చు.',
        't6_title': 'వినియోగదారు ఖాతాలు',
        't6_content': 'మీ ఖాతా ఆధారాలను సురక్షితంగా ఉంచడానికి మీరే బాధ్యత వహిస్తారు. వినియోగదారు నిర్లక్ష్యం వల్ల కలిగే అనధికారిక ప్రాప్యతకు అగ్రోక్ష AI బాధ్యత వహించదు.',
        't7_title': 'మేధో సంపత్తి',
        't7_content': 'అగ్రోక్ష AI లోని అన్ని కంటెంట్, బ్రాండింగ్, UI డిజైన్ మరియు AI సిస్టమ్స్ TEAM SARA యొక్క మేధో సంపత్తి. అనధికారికంగా కాపీ చేయడం లేదా పునరుత్పత్తి చేయడం నిషేధించబడింది.',
        't8_title': 'బాధ్యత పరిమితి',
        't8_content': 'యాప్ సిఫార్సులపై ఆధారపడటం వల్ల కలిగే పంట నష్టం, ఆర్థిక నష్టం లేదా నష్టాలకు TEAM SARA బాధ్యత వహించదు. యాప్‌ను అనుబంధ సలహా సాధనంగా మాత్రమే ఉపయోగించండి.',
        't9_title': 'నవీకరణలు & సవరణలు',
        't9_content': 'మేము ఈ నిబంధనలను ఎప్పుడైనా నవీకరించే హక్కును కలిగి ఉన్నాము. మార్పుల తర్వాత యాప్‌ను ఉపయోగించడం కొనసాగించడం సవరించిన నిబంధనలను అంగీకరించినట్లుగా పరిగణించబడుతుంది.',
        't10_title': 'పాలక చట్టం',
        't10_content': 'ఈ నిబంధనలు భారతదేశ చట్టాల ద్వారా నిర్వహించబడతాయి. ఏవైనా వివాదాలు భారతదేశంలోని కోర్టుల పరిధికి లోబడి ఉంటాయి.',
        'contact_title': 'ఏవైనా ప్రశ్నలు ఉన్నాయా?',
        'contact_sub': 'మా మద్దతు బృందాన్ని సంప్రదించండి',
        'contact_btn': 'మమ్మల్ని సంప్రదించండి (Contact Us)',
      };
      
      final hi = {
        'title': 'नियम और शर्तें (Terms & Conditions)',
        'header': 'नियम और शर्तें',
        'subtitle': 'एग्रोक्षा AI — किसान के लिए, किसान का साथी',
        't1_title': 'शर्तों की स्वीकृति',
        't1_content': 'एग्रोक्षा AI को डाउनलोड करके और इसका उपयोग करके, आप इन नियमों और शर्तों से बाध्य होने के लिए सहमत हैं। यदि आप सहमत नहीं हैं, तो कृपया ऐप का उपयोग न करें।',
        't2_title': 'अनुप्रयोग का उपयोग',
        't2_content': 'एग्रोक्षा AI विशेष रूप से भारतीय किसानों को कृषि मार्गदर्शन, मौसम की जानकारी और बाजार मूल्य प्राप्त करने के लिए डिज़ाइन किया गया है। ऐप का उपयोग केवल वैध उद्देश्यों के लिए किया जाना चाहिए।',
        't3_title': 'AI कृषि सलाहकार अस्वीकरण',
        't3_content': 'प्रदान की गई AI-आधारित सलाह और सिफारिशें केवल सूचनात्मक उद्देश्यों के लिए हैं। एग्रोक्षा AI फसल की पैदावार, मौसम की सटीकता या बाजार के परिणामों की गारंटी नहीं देता है। महत्वपूर्ण निर्णयों के लिए हमेशा एक प्रमाणित कृषि अधिकारी से परामर्श लें।',
        't4_title': 'बाजार मूल्य',
        't4_content': 'प्रदर्शित बाजार मूल्य एगमार्कनेट और अन्य सरकारी स्रोतों से प्राप्त किए जाते हैं। हालांकि हम सटीकता के लिए प्रयास करते हैं, कीमतें भिन्न हो सकती हैं। बेचने या खरीदने के निर्णय लेने से पहले हमेशा सत्यापित करें।',
        't5_title': 'स्थान और अनुमतियाँ',
        't5_content': 'ऐप हाइपर-स्थानीय मौसम और बाजार डेटा प्रदान करने के लिए स्थान पहुंच का अनुरोध करता है। आवाज-आधारित बातचीत के लिए माइक्रोफ़ोन पहुंच का अनुरोध किया जाता है। ये अनुमतियाँ वैकल्पिक हैं और इन्हें अस्वीकार किया जा सकता है।',
        't6_title': 'उपयोगकर्ता खाते',
        't6_content': 'आप अपने खाते के क्रेडेंशियल्स को सुरक्षित रखने के लिए जिम्मेदार हैं। उपयोगकर्ता की लापरवाही के परिणामस्वरूप अनधिकृत पहुंच के लिए एग्रोक्षा AI उत्तरदायी नहीं होगा।',
        't7_title': 'बौद्धिक संपदा',
        't7_content': 'एग्रोक्षा AI के भीतर सभी सामग्री, ब्रांडिंग, यूआई डिज़ाइन और एआई सिस्टम TEAM SARA की बौद्धिक संपदा हैं। अनधिकृत नकल या पुनरुत्पादन प्रतिबंधित है।',
        't8_title': 'दायित्व की सीमा',
        't8_content': 'ऐप की सिफारिशों पर निर्भरता से होने वाले किसी भी फसल नुकसान, वित्तीय नुकसान या नुकसान के लिए TEAM SARA उत्तरदायी नहीं होगा। ऐप का उपयोग केवल एक सहायक सलाहकार उपकरण के रूप में करें।',
        't9_title': 'अपडेट और संशोधन',
        't9_content': 'हम किसी भी समय इन शर्तों को अपडेट करने का अधिकार सुरक्षित रखते हैं। परिवर्तनों के बाद ऐप का निरंतर उपयोग संशोधित शर्तों की स्वीकृति माना जाएगा।',
        't10_title': 'शासकीय कानून',
        't10_content': 'ये शर्तें भारत के कानूनों द्वारा शासित होती हैं। कोई भी विवाद भारत की अदालतों के अधिकार क्षेत्र के अधीन होगा।',
        'contact_title': 'कोई प्रश्न हैं?',
        'contact_sub': 'हमारी सहायता टीम से संपर्क करें',
        'contact_btn': 'हमसे संपर्क करें (Contact Us)',
      };

      final en = {
        'title': 'Terms & Conditions',
        'header': 'Terms & Conditions',
        'subtitle': 'AGROKSHA AI — TEAM SARA',
        't1_title': 'Acceptance of Terms',
        't1_content': 'By downloading and using AGROKSHA AI, you agree to be bound by these Terms & Conditions. If you do not agree, please do not use the app.',
        't2_title': 'Use of the Application',
        't2_content': 'AGROKSHA AI is designed exclusively for Indian farmers to receive agricultural guidance, weather insights, and market information. The app must be used for lawful purposes only.',
        't3_title': 'AI Advisory Disclaimer',
        't3_content': 'The AI-based advice and recommendations provided are for informational purposes only. AGROKSHA AI does not guarantee crop yields, weather accuracy, or market outcomes. Always consult a certified Agriculture Officer for critical decisions.',
        't4_title': 'Market Prices',
        't4_content': 'Market prices displayed are fetched from Agmarknet and other government sources. While we strive for accuracy, prices can vary. Always verify before making selling or buying decisions.',
        't5_title': 'Location & Permissions',
        't5_content': 'The app requests location access to provide hyper-local weather and market data. Microphone access is requested for voice-based interaction. These permissions are optional and can be denied.',
        't6_title': 'User Accounts',
        't6_content': 'You are responsible for keeping your account credentials secure. AGROKSHA AI shall not be liable for unauthorized access resulting from user negligence.',
        't7_title': 'Intellectual Property',
        't7_content': 'All content, branding, UI design, and AI systems within AGROKSHA AI are the intellectual property of TEAM SARA. Unauthorized copying or reproduction is prohibited.',
        't8_title': 'Limitation of Liability',
        't8_content': 'TEAM SARA shall not be liable for any crop loss, financial loss, or damages arising from reliance on app recommendations. Use the app as a supplementary advisory tool only.',
        't9_title': 'Updates & Modifications',
        't9_content': 'We reserve the right to update these Terms at any time. Continued use of the app after changes constitutes acceptance of the revised Terms.',
        't10_title': 'Governing Law',
        't10_content': 'These Terms are governed by the laws of India. Any disputes shall be subject to the jurisdiction of courts in India.',
        'contact_title': 'Any questions?',
        'contact_sub': 'Contact our support team',
        'contact_btn': 'Contact Us',
      };

      if (lang == 'te') return te[key] ?? en[key] ?? key;
      if (lang == 'hi') return hi[key] ?? en[key] ?? key;
      return en[key] ?? key;
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: isDark ? Colors.white : AppColors.textDark, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(_t('title'), style: TextStyle(color: isDark ? Colors.white : AppColors.textDark, fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, Color(0xFF2E9659)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.gavel_rounded, color: Colors.white, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_t('header'), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                        Text(_t('subtitle'), style: const TextStyle(color: Colors.white70, fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 500.ms),
            const SizedBox(height: 20),
            _TermsSection(
              number: '1',
              title: _t('t1_title'),
              content: _t('t1_content'),
              delay: 100,
            ),
            _TermsSection(
              number: '2',
              title: _t('t2_title'),
              content: _t('t2_content'),
              delay: 150,
            ),
            _TermsSection(
              number: '3',
              title: _t('t3_title'),
              content: _t('t3_content'),
              delay: 200,
            ),
            _TermsSection(
              number: '4',
              title: _t('t4_title'),
              content: _t('t4_content'),
              delay: 250,
            ),
            _TermsSection(
              number: '5',
              title: _t('t5_title'),
              content: _t('t5_content'),
              delay: 300,
            ),
            _TermsSection(
              number: '6',
              title: _t('t6_title'),
              content: _t('t6_content'),
              delay: 350,
            ),
            _TermsSection(
              number: '7',
              title: _t('t7_title'),
              content: _t('t7_content'),
              delay: 400,
            ),
            _TermsSection(
              number: '8',
              title: _t('t8_title'),
              content: _t('t8_content'),
              delay: 450,
            ),
            _TermsSection(
              number: '9',
              title: _t('t9_title'),
              content: _t('t9_content'),
              delay: 500,
            ),
            _TermsSection(
              number: '10',
              title: _t('t10_title'),
              content: _t('t10_content'),
              delay: 550,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.primary.withOpacity(0.1)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_t('contact_title'), style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : AppColors.textDark)),
                        Text(_t('contact_sub'), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(_t('contact_btn'), style: const TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ).animate(delay: 600.ms).fadeIn(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _TermsSection extends StatelessWidget {
  final String number;
  final String title;
  final String content;
  final int delay;
  const _TermsSection({
    required this.number,
    required this.title,
    required this.content,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  shape: BoxShape.circle,
                ),
                child: Text(number, style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(content, style: const TextStyle(fontSize: 14, color: Colors.grey, height: 1.5)),
        ],
      ).animate(delay: delay.ms).fadeIn().slideY(begin: 0.08),
    );
  }
}
