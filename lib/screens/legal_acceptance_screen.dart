/// ─────────────────────────────────────────────────────────────────────────────
/// AGROKSHA AI — Legal Acceptance Screen
/// Modern, clean, mobile-first legal policy onboarding flow matching user mockup.
/// ─────────────────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../utils/app_provider.dart';
import '../services/storage_service.dart';
import '../services/supabase_service.dart';
import 'basic_details_screen.dart';
import 'home_screen.dart';

class LegalAcceptanceScreen extends StatefulWidget {
  final bool isFromSettings;

  const LegalAcceptanceScreen({super.key, this.isFromSettings = false});

  static const String currentPrivacyVersion = '1.0';
  static const String currentTermsVersion = '1.0';
  static const String currentDisclaimerVersion = '1.0';

  @override
  State<LegalAcceptanceScreen> createState() => _LegalAcceptanceScreenState();
}

class _LegalAcceptanceScreenState extends State<LegalAcceptanceScreen> {
  bool _privacyAccepted = false;
  bool _termsAccepted = false;
  bool _disclaimerAccepted = false;
  bool _notificationsAccepted = true;
  bool _isSubmitting = false;
  bool _showSuccessStep = false;

  bool get _allAccepted => _privacyAccepted && _termsAccepted && _disclaimerAccepted;

  Future<void> _handleContinue() async {
    if (!_allAccepted || _isSubmitting) return;
    setState(() => _isSubmitting = true);

    try {
      final storage = await StorageService.init();
      await storage.saveLegalAcceptance(
        privacyVer: LegalAcceptanceScreen.currentPrivacyVersion,
        termsVer: LegalAcceptanceScreen.currentTermsVersion,
        disclaimerVer: LegalAcceptanceScreen.currentDisclaimerVersion,
      );

      final provider = context.read<AppProvider>();
      final uid = provider.currentUser?.id;
      if (uid != null && uid.isNotEmpty) {
        await SupabaseService.client.from('user_profiles').upsert({
          'id': uid,
          'privacy_accepted': true,
          'terms_accepted': true,
          'disclaimer_accepted': true,
          'accepted_at': DateTime.now().toIso8601String(),
          'privacy_version': LegalAcceptanceScreen.currentPrivacyVersion,
          'terms_version': LegalAcceptanceScreen.currentTermsVersion,
          'disclaimer_version': LegalAcceptanceScreen.currentDisclaimerVersion,
        });
      }

      if (!mounted) return;
      if (widget.isFromSettings) {
        Navigator.pop(context);
      } else {
        setState(() {
          _isSubmitting = false;
          _showSuccessStep = true;
        });
      }
    } catch (e) {
      if (mounted) {
        if (widget.isFromSettings) {
          Navigator.pop(context);
        } else {
          setState(() {
            _isSubmitting = false;
            _showSuccessStep = true;
          });
        }
      }
    }
  }

  void _proceedToProfileSetup() {
    final provider = context.read<AppProvider>();
    final supaUser = provider.currentUser;
    final onboarded = supaUser?.isFullyOnboarded ?? false;
    
    if (onboarded) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeScreen()));
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => BasicDetailsScreen(requiresMobile: supaUser?.mobile == null)));
    }
  }

  void _showDocumentScreen(String title, String subtitle, String intro, List<Map<String, dynamic>> sections) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: const Color(0xFF1B5E20),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
              onPressed: () => Navigator.pop(ctx),
            ),
            title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            centerTitle: true,
            elevation: 0,
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1A2E1A))),
                        const SizedBox(height: 6),
                        Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 16),
                        if (intro.isNotEmpty) ...[
                          Text(intro, style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.5)),
                          const SizedBox(height: 24),
                        ],
                        ...sections.map((sec) => Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (sec['icon'] != null) ...[
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F5E9),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(sec['icon'] as IconData, color: const Color(0xFF2E7D32), size: 24),
                                ),
                                const SizedBox(width: 16),
                              ],
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(sec['heading'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1B5E20))),
                                    const SizedBox(height: 6),
                                    Text(sec['body'] as String, style: const TextStyle(fontSize: 14, height: 1.4, color: Colors.black87)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -3))],
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B5E20),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: const Text('Close', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      body: SafeArea(
        child: _showSuccessStep ? _buildSuccessView() : _buildPolicySelectionView(),
      ),
    );
  }

  Widget _buildPolicySelectionView() {
    return Column(
      children: [
        // Exact Mockup Header
        Stack(
          children: [
            Container(
              height: 220,
              width: double.infinity,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/farm_bg.png'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.white.withOpacity(0.9), Colors.white.withOpacity(0.5)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -2,
              left: 0,
              right: 0,
              child: Container(
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFFF7F9F7),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Column(
                  children: [
                    Image.asset('assets/images/agroksha_logo.png', width: 48, height: 48),
                    const SizedBox(height: 8),
                    const Text(
                      'AGROKSHA AI',
                      style: TextStyle(color: Color(0xFF1B5E20), fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 1),
                    ),
                    const Text(
                      'రైతు కోసం, రైతు తోడు',
                      style: TextStyle(color: Color(0xFF2E7D32), fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B5E20),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: const Color(0xFF1B5E20).withOpacity(0.3), blurRadius: 10, spreadRadius: 2)
                        ]
                      ),
                      child: const Center(
                        child: Icon(Icons.shield_rounded, color: Colors.white, size: 44),
                      ),
                    ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
                  ],
                ),
              ),
            ),
          ],
        ),
        
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'Welcome to AGROKSHA AI',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF1B5E20), fontSize: 24, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Before you continue, please review and accept the following to ensure a safe and trusted farming experience.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54, fontSize: 14, height: 1.4, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 24),

                // Card 1: Privacy Policy
                _buildMockCard(
                  iconWidget: const Icon(Icons.lock_rounded, color: Color(0xFF1B5E20), size: 22),
                  title: 'Privacy Policy',
                  description: 'Learn how we collect, use, store and protect your personal information including location, crop images, weather data and more.',
                  linkText: 'View Privacy Policy >',
                  value: _privacyAccepted,
                  onChanged: (v) => setState(() => _privacyAccepted = v ?? false),
                  onLinkPressed: () => _showDocumentScreen(
                    'Privacy Policy',
                    'Last updated: 25 May 2025',
                    'Your privacy is important to us. This Privacy Policy explains how AGROKSHA AI collects, uses, stores, and protects your information.',
                    [
                      {'icon': Icons.shield_outlined, 'heading': '1. Information We Collect', 'body': ''},
                      {'icon': Icons.person_outline_rounded, 'heading': 'Personal Information', 'body': 'Name, phone number, email (if provided)'},
                      {'icon': Icons.location_on_outlined, 'heading': 'Location Information', 'body': 'We use your location to provide accurate weather and local farming updates.'},
                      {'icon': Icons.eco_outlined, 'heading': 'Crop & Farm Information', 'body': 'Crops grown, soil type, farm size and other details you provide.'},
                      {'icon': Icons.image_outlined, 'heading': 'Images & Media', 'body': 'Crop images and voice messages for disease detection and community posts.'},
                      {'icon': Icons.phone_android_rounded, 'heading': 'Device Information', 'body': 'Device type, app usage, and diagnostic logs for performance improvement.'},
                    ],
                  ),
                ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.05),

                const SizedBox(height: 14),

                // Card 2: Terms & Conditions
                _buildMockCard(
                  iconWidget: const Icon(Icons.article_rounded, color: Color(0xFF1B5E20), size: 22),
                  title: 'Terms & Conditions',
                  description: 'Understand the rules and guidelines for using AGROKSHA AI and all its features responsibly.',
                  linkText: 'View Terms & Conditions >',
                  value: _termsAccepted,
                  onChanged: (v) => setState(() => _termsAccepted = v ?? false),
                  onLinkPressed: () => _showDocumentScreen(
                    'Terms & Conditions',
                    'Last updated: 25 May 2025',
                    'By using AGROKSHA AI, you agree to the following terms and conditions.',
                    [
                      {'icon': null, 'heading': '1. Use of the App', 'body': 'You agree to use AGROKSHA AI only for lawful purposes and in a way that does not infringe the rights of others.'},
                      {'icon': null, 'heading': '2. User Responsibilities', 'body': 'Provide accurate information, use the app responsibly and follow community guidelines.'},
                      {'icon': null, 'heading': '3. Community Guidelines', 'body': 'Be respectful, helpful and supportive in Rythu Sangam. No spam, abuse or misleading information.'},
                      {'icon': null, 'heading': '4. Intellectual Property', 'body': 'All content, logos, designs and data in AGROKSHA AI are our property and protected by law.'},
                      {'icon': null, 'heading': '5. Limitation of Liability', 'body': 'We are not liable for any loss or damage resulting from the use of the app. Always verify before taking any agricultural action.'},
                    ],
                  ),
                ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.05),

                const SizedBox(height: 14),

                // Card 3: AI Agricultural Disclaimer
                _buildMockCard(
                  iconWidget: const Icon(Icons.smart_toy_rounded, color: Color(0xFF1B5E20), size: 22),
                  title: 'AI Agricultural Disclaimer',
                  description: 'AGROKSHA AI provides AI-assisted agricultural guidance. Final farming decisions are your responsibility.',
                  linkText: 'Read Disclaimer >',
                  value: _disclaimerAccepted,
                  onChanged: (v) => setState(() => _disclaimerAccepted = v ?? false),
                  onLinkPressed: () => _showDocumentScreen(
                    'AI Disclaimer',
                    'Last updated: 25 May 2025',
                    'AGROKSHA AI provides AI-assisted agricultural guidance using crop images, weather data, farmer inputs, and community knowledge.',
                    [
                      {'icon': Icons.info_outline_rounded, 'heading': 'Guidance Only', 'body': 'Recommendations are for informational purposes and support your decision-making.'},
                      {'icon': Icons.warning_amber_rounded, 'heading': 'Not a Substitute', 'body': 'This is not a substitute for professional agricultural advice.'},
                      {'icon': Icons.fact_check_outlined, 'heading': 'Verify & Follow', 'body': 'Always follow official product labels, local regulations and expert advice before taking any action.'},
                      {'icon': Icons.gpp_bad_outlined, 'heading': 'No Guarantee', 'body': 'We do not guarantee 100% accuracy. Use your own judgment.'},
                    ],
                  ),
                ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.05),

                const SizedBox(height: 14),

                // Card 4: Notifications (Optional)
                _buildMockCard(
                  iconWidget: const Icon(Icons.notifications_active_rounded, color: Color(0xFF1B5E20), size: 22),
                  title: 'Important Alerts',
                  description: 'I agree to receive important crop alerts, weather warnings, government scheme updates and community notifications from AGROKSHA AI.',
                  linkText: null,
                  value: _notificationsAccepted,
                  onChanged: (v) => setState(() => _notificationsAccepted = v ?? false),
                  onLinkPressed: null,
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.05),

                const SizedBox(height: 24),
                
                // Why these policies banner
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F8E9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      const Text('Why these policies?', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF1B5E20))),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildPolicyBenefit(Icons.security_rounded, 'Protects\nYour Data'),
                          _buildPolicyBenefit(Icons.handshake_rounded, 'Builds\nTrust'),
                          _buildPolicyBenefit(Icons.people_alt_rounded, 'Ensures Safe\nCommunity'),
                          _buildPolicyBenefit(Icons.eco_rounded, 'Better Farming\nExperience'),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.lock_outline_rounded, size: 14, color: Color(0xFF2E7D32)),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Your data is secure with us. We never share your personal information without your permission.',
                              style: TextStyle(fontSize: 12, color: Color(0xFF2E7D32), fontWeight: FontWeight.w600),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),

        // Bottom Continue Bar
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -3))],
          ),
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _allAccepted && !_isSubmitting ? _handleContinue : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _allAccepted ? const Color(0xFF1B5E20) : const Color(0xFFC8E6C9),
                    disabledBackgroundColor: const Color(0xFFC8E6C9),
                    elevation: _allAccepted ? 2 : 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isSubmitting
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                    : Text(
                        'Continue',
                        style: TextStyle(
                          color: _allAccepted ? Colors.white : const Color(0xFF81C784),
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                ),
              ),
              const SizedBox(height: 10),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.verified_user_outlined, size: 14, color: Colors.grey),
                  SizedBox(width: 6),
                  Text('Your trust and privacy are our top priority', style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMockCard({
    required Widget iconWidget,
    required String title,
    required String description,
    required String? linkText,
    required bool value,
    required ValueChanged<bool?> onChanged,
    required VoidCallback? onLinkPressed,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: value ? const Color(0xFF1B5E20) : const Color(0xFFE0E0E0), width: value ? 1.5 : 1),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: iconWidget,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1A2E1A))),
                const SizedBox(height: 4),
                Text(description, style: const TextStyle(fontSize: 12, color: Colors.black87, height: 1.35)),
                if (linkText != null) ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: onLinkPressed,
                    child: Text(linkText, style: const TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.w700, fontSize: 12)),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Transform.scale(
            scale: 1.1,
            child: Checkbox(
              value: value,
              onChanged: onChanged,
              activeColor: const Color(0xFF1B5E20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
            ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildSuccessView() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(
              color: Color(0xFFE8F5E9),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(Icons.check_circle_rounded, color: Color(0xFF2E7D32), size: 64),
            ),
          ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
          const SizedBox(height: 24),
          const Text(
            'Thank You!',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF1B5E20)),
          ),
          const SizedBox(height: 8),
          const Text(
            "You have successfully accepted all policies. Let's complete your profile and get started.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.black54, height: 1.4),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F9F7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE0E0E0)),
            ),
            child: Column(
              children: [
                _buildSuccessRow('Privacy Policy', true),
                const Divider(height: 20),
                _buildSuccessRow('Terms & Conditions', true),
                const Divider(height: 20),
                _buildSuccessRow('AI Disclaimer', true),
                const Divider(height: 20),
                _buildSuccessRow('Notifications (Optional)', _notificationsAccepted, isOpt: true),
              ],
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: _proceedToProfileSetup,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B5E20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 2,
              ),
              child: const Text('Continue to Profile Setup', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSuccessRow(String title, bool accepted, {bool isOpt = false}) {
    return Row(
      children: [
        Icon(Icons.check_circle_rounded, color: accepted ? const Color(0xFF2E7D32) : Colors.grey, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF1A2E1A)))),
        Text(
          accepted ? (isOpt ? 'Subscribed' : 'Accepted') : 'Skipped',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: accepted ? const Color(0xFF2E7D32) : Colors.grey),
        ),
      ],
    );
  }

  Widget _buildPolicyBenefit(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF2E7D32), size: 28),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFF1B5E20), fontSize: 11, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
