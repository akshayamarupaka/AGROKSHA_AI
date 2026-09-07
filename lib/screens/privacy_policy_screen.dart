import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../utils/app_provider.dart';
import '../data/translations.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final lang = provider.language.code;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    String _t(String key) {
      final te = {
        'title': 'గోప్యతా విధానం (Privacy Policy)',
        'header': 'మీ డేటా సురక్షితం',
        'p1_title': 'వ్యక్తిగత వివరాల నిల్వ',
        'p1_content': 'రైతు డేటా మరియు వ్యక్తిగత వివరాలు స్థానికంగా మరియు సురక్షితమైన సెషన్ నిర్వహణ ద్వారా సురక్షితంగా నిల్వ చేయబడతాయి. మేము మీ గోప్యతకు మొదటి ప్రాధాన్యత ఇస్తాము.',
        'p2_title': 'స్థాన వినియోగం',
        'p2_content': 'ఖచ్చితమైన, హైపర్-స్థానిక వాతావరణ సమాచారం, మార్కెట్ ధరలు మరియు వ్యవసాయ సలహాలను అందించడానికి మాత్రమే మీ స్థానం ఉపయోగించబడుతుంది. మేము మిమ్మల్ని నిరంతరం ట్రాక్ చేయము.',
        'p3_title': 'డేటా అమ్మకాలు లేవు',
        'p3_content': 'అగ్రోక్ష AI మీ డేటాను మూడవ పక్షాలకు, మార్కెటింగ్ ఏజెన్సీలకు లేదా ఏ ఇతర సంస్థలకు విక్రయించదు అని హామీ ఇస్తుంది.',
        'p4_title': 'వినియోగదారు నియంత్రణ',
        'p4_content': 'మీ ప్రాధాన్యతలపై మీకు పూర్తి నియంత్రణ ఉంటుంది. సెట్టింగ్‌ల మెను నుండి ఎప్పుడైనా మీ ప్రొఫైల్, స్థాన డేటా మరియు ప్రాధాన్యతలను నవీకరించవచ్చు లేదా తొలగించవచ్చు.',
        'p5_title': 'సురక్షిత లాగిన్ విధానాలు',
        'p5_content': 'మీ ఖాతా అనధికారిక యాక్సెస్ నుండి సురక్షితంగా ఉండేలా చూసుకోవడానికి మేము పరిశ్రమ-ప్రామాణిక సురక్షిత లాగిన్ పద్ధతులు మరియు ఎన్‌క్రిప్టెడ్ సెషన్ నిర్వహణను ఉపయోగిస్తాము.',
        'last_updated': 'చివరిగా నవీకరించబడింది: ఏప్రిల్ 2026',
      };
      
      final hi = {
        'title': 'गोपनीयता नीति (Privacy Policy)',
        'header': 'आपका डेटा सुरक्षित है',
        'p1_title': 'व्यक्तिगत विवरण भंडारण',
        'p1_content': 'किसान डेटा और व्यक्तिगत विवरण सुरक्षित रूप से स्थानीय स्तर पर और सुरक्षित सत्र प्रबंधन के माध्यम से संग्रहीत किए जाते हैं। हम आपकी गोपनीयता को सर्वोच्च प्राथमिकता देते हैं।',
        'p2_title': 'स्थान का उपयोग',
        'p2_content': 'आपके स्थान का उपयोग केवल सटीक, हाइपर-स्थानीय मौसम अंतर्दृष्टि, बाजार मूल्य और खेती के सुझाव प्रदान करने के लिए किया जाता है। हम लगातार आपके स्थान को ट्रैक नहीं करते हैं।',
        'p3_title': 'कोई डेटा बेचना नहीं',
        'p3_content': 'एग्रोक्षा AI गारंटी देता है कि आपका डेटा किसी तीसरे पक्ष, विपणन एजेंसियों या किसी बाहरी संस्था को नहीं बेचा जाता है।',
        'p4_title': 'उपयोगकर्ता नियंत्रण',
        'p4_content': 'आपकी प्राथमिकताओं पर आपका पूरा नियंत्रण है। आप सेटिंग मेनू से कभी भी अपनी प्रोफ़ाइल, स्थान डेटा और प्राथमिकताओं को अपडेट या हटा सकते हैं।',
        'p5_title': 'सुरक्षित लॉगिन प्रथाएं',
        'p5_content': 'हम यह सुनिश्चित करने के लिए कि आपका खाता अनधिकृत पहुंच से सुरक्षित रहे, उद्योग-मानक सुरक्षित लॉगिन प्रथाओं और एन्क्रिप्टेड सत्र प्रबंधन का उपयोग करते हैं।',
        'last_updated': 'अंतिम अपडेट: अप्रैल 2026',
      };

      final en = {
        'title': 'Privacy Policy',
        'header': 'Your Data is Protected',
        'p1_title': 'Personal Details Storage',
        'p1_content': 'Farmer data and personal details are securely stored locally and via secure session management. We prioritize your privacy above all.',
        'p2_title': 'Location Usage',
        'p2_content': 'Your location is used strictly for providing accurate, hyper-local weather insights, market prices, and farming suggestions. We do not track you continuously.',
        'p3_title': 'No Data Selling',
        'p3_content': 'AGROKSHA AI guarantees that your data is NOT sold to third parties, marketing agencies, or any external entities.',
        'p4_title': 'User Control',
        'p4_content': 'You have full control over your preferences. You can update or delete your profile, location data, and preferences anytime from the Settings menu.',
        'p5_title': 'Secure Login Practices',
        'p5_content': 'We employ industry-standard secure login practices and encrypted session management to ensure your account remains safe from unauthorized access.',
        'last_updated': 'Last updated: April 2026',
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
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.shield_rounded, color: AppColors.primary, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _t('header'),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ).animate().fadeIn().slideX(begin: -0.2),
            const SizedBox(height: 24),
            _PolicySection(
              title: _t('p1_title'),
              icon: Icons.person_rounded,
              content: _t('p1_content'),
              delay: 100,
            ),
            const SizedBox(height: 16),
            _PolicySection(
              title: _t('p2_title'),
              icon: Icons.location_on_rounded,
              content: _t('p2_content'),
              delay: 200,
            ),
            const SizedBox(height: 16),
            _PolicySection(
              title: _t('p3_title'),
              icon: Icons.block_rounded,
              content: _t('p3_content'),
              delay: 300,
            ),
            const SizedBox(height: 16),
            _PolicySection(
              title: _t('p4_title'),
              icon: Icons.settings_rounded,
              content: _t('p4_content'),
              delay: 400,
            ),
            const SizedBox(height: 16),
            _PolicySection(
              title: _t('p5_title'),
              icon: Icons.lock_rounded,
              content: _t('p5_content'),
              delay: 500,
            ),
            const SizedBox(height: 40),
            Center(
              child: Text(
                _t('last_updated'),
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white54 : AppColors.textLight,
                ),
              ),
            ).animate(delay: 600.ms).fadeIn(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String content;
  final IconData icon;
  final int delay;

  const _PolicySection({
    required this.title,
    required this.content,
    required this.icon,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withOpacity(0.1)),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: TextStyle(
              fontSize: 13,

              height: 1.5,



              color: isDark ? Colors.white70 : AppColors.textMedium,



            ),



          ),



        ],



      ),



    ).animate(delay: delay.ms).fadeIn().slideY(begin: 0.1);



  }



}



