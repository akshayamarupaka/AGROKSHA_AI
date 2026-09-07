import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../utils/app_provider.dart';
import '../data/translations.dart';
import 'legal_acceptance_screen.dart';

import '../widgets/onboarding_progress.dart';
import 'home_screen.dart';

class PreferencesScreen extends StatefulWidget {
  final bool isOnboarding;
  const PreferencesScreen({super.key, this.isOnboarding = false});

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  String? _selectedLang;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AppProvider>().currentUser;
    _selectedLang = user?.preferredLanguage ?? context.read<AppProvider>().langCode;
  }

  static const List<Map<String, String>> _languages = [
    {'code': 'en', 'name': 'English', 'native': 'English', 'flag': '🇬🇧'},
    {'code': 'te', 'name': 'Telugu', 'native': 'తెలుగు', 'flag': '🇮🇳'},
    {'code': 'hi', 'name': 'Hindi', 'native': 'हिन्दी', 'flag': '🇮🇳'},
    {'code': 'kn', 'name': 'Kannada', 'native': 'ಕನ್ನಡ', 'flag': '🇮🇳'},
    {'code': 'ta', 'name': 'Tamil', 'native': 'தமிழ்', 'flag': '🇮🇳'},
    {'code': 'mr', 'name': 'Marathi', 'native': 'मराठी', 'flag': '🇮🇳'},
    {'code': 'ml', 'name': 'Malayalam', 'native': 'മലയാളം', 'flag': '🇮🇳'},
    {'code': 'gu', 'name': 'Gujarati', 'native': 'ગુજરાતી', 'flag': '🇮🇳'},
    {'code': 'pa', 'name': 'Punjabi', 'native': 'ਪੰਜਾਬੀ', 'flag': '🇮🇳'},
    {'code': 'or', 'name': 'Odia', 'native': 'ଓଡ଼ିଆ', 'flag': '🇮🇳'},
  ];

  Future<void> _next() async {
    if (_selectedLang == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your preferred language'), backgroundColor: Color(0xFF2E9659)));
      return;
    }
    setState(() => _isLoading = true);
    try {
      final provider = context.read<AppProvider>();
      final lang = AppLanguageExt.fromCode(_selectedLang!);
      // Always set language in provider immediately
      provider.setLanguage(lang);

      final current = provider.currentUser;
      if (current != null) {
        // Try to save to DB — but don't block navigation on failure
        try {
          final acceptedLegal = provider.storage.hasAcceptedCurrentLegal(
            reqPrivacyVer: LegalAcceptanceScreen.currentPrivacyVersion,
            reqTermsVer: LegalAcceptanceScreen.currentTermsVersion,
            reqDisclaimerVer: LegalAcceptanceScreen.currentDisclaimerVersion,
          );
          final updated = current.copyWith(
            preferredLanguage: _selectedLang,
            onboardingComplete: (widget.isOnboarding && acceptedLegal) ? true : current.onboardingComplete,
          );
          await provider.updateProfile(updated);
        } catch (e) {
          debugPrint('PreferencesScreen: updateProfile failed (non-blocking): $e');
        }
      }

      if (!mounted) return;

      // Always navigate after language is set
      if (widget.isOnboarding) {
        final acceptedLegal = context.read<AppProvider>().storage.hasAcceptedCurrentLegal(
          reqPrivacyVer: LegalAcceptanceScreen.currentPrivacyVersion,
          reqTermsVer: LegalAcceptanceScreen.currentTermsVersion,
          reqDisclaimerVer: LegalAcceptanceScreen.currentDisclaimerVersion,
        );
        if (!acceptedLegal) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LegalAcceptanceScreen()),
            (route) => false,
          );
        } else {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => HomeScreen()),
            (route) => false,
          );
        }
      } else {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OnboardingProgressBar(step: 7, total: 7),
                  const SizedBox(height: 24),
                  Text('Preferences', style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800, color: const Color(0xFF1A2E1A))),
                  const SizedBox(height: 6),
                  const Text('Choose your preferred language for the app.',
                    style: TextStyle(color: Colors.black54, fontSize: 14)),
                  const SizedBox(height: 24),
                  ...List.generate(_languages.length, (i) {
                    final lang = _languages[i];
                    final selected = _selectedLang == lang['code'];
                    return GestureDetector(
                      onTap: () => setState(() => _selectedLang = lang['code']),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        decoration: BoxDecoration(
                          color: selected ? const Color(0xFFE8F5EE) : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? const Color(0xFF2E9659) : Colors.transparent,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))
                          ],
                        ),
                        child: Row(
                          children: [
                            Text(lang['flag']!, style: const TextStyle(fontSize: 24)),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(lang['name']!, style: TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 15,
                                    color: selected ? const Color(0xFF1B6E3D) : const Color(0xFF1A2E1A))),
                                  Text(lang['native']!, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                                ],
                              ),
                            ),
                            if (selected)
                              const Icon(Icons.check_circle_rounded, color: Color(0xFF2E9659), size: 22),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: Duration(milliseconds: i * 50)).slideX(begin: 0.1);
                  }),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _next,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E9659),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: _isLoading
                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                        : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Text('Next', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                          ]),
                    ),
                  ).animate().fadeIn(delay: 500.ms),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        left: 24, right: 24, bottom: 20,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1B6E3D), Color(0xFF2E9659)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: () => Navigator.of(context).pop(),
            padding: EdgeInsets.zero,
          ),
          Image.asset('assets/images/agroksha_logo.png', width: 34, height: 34,
            errorBuilder: (_, __, ___) => const Icon(Icons.eco, color: Colors.white, size: 34)),
          const SizedBox(width: 10),
          const Text('AGROKSHA AI', style: TextStyle(color: Colors.white,
            fontWeight: FontWeight.w900, fontSize: 17, letterSpacing: 1.2)),
        ],
      ),
    );
  }
}
