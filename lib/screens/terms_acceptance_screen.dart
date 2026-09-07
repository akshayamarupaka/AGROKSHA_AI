import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'terms_screen.dart';

class TermsAcceptanceScreen extends StatefulWidget {
  const TermsAcceptanceScreen({super.key});

  @override
  State<TermsAcceptanceScreen> createState() => _TermsAcceptanceScreenState();
}

class _TermsAcceptanceScreenState extends State<TermsAcceptanceScreen> {
  bool _agreeTerms = false;
  bool _privacyAccepted = false;
  bool _aiDisclaimerAccepted = false;
  
  String? _errorMessage;

  void _handleAccept() async {
    if (!_agreeTerms || !_privacyAccepted || !_aiDisclaimerAccepted) {
      setState(() => _errorMessage = 'Please accept all Terms, Privacy Policy, and AI Disclaimer to continue.');
      return;
    }
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasAcceptedTermsLocallyV2', true);
    
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Legal Agreements', style: TextStyle(color: Colors.black87, fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.security_rounded, size: 64, color: AppColors.primary),
              const SizedBox(height: 16),
              const Text(
                'Welcome to Agroksha AI',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.black87),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Before we start, please review and accept our terms to ensure a safe and secure experience.',
                style: TextStyle(fontSize: 14, color: Colors.grey, height: 1.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: Colors.red.shade800, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 24),
              ],
              
              // Checkboxes
              _buildCheckboxItem(
                value: _agreeTerms,
                label: 'I agree to the Terms of Service, Privacy Policy, and AI Advisory Disclaimer',
                onChanged: (v) => setState(() {
                  _agreeTerms = v ?? false;
                  _privacyAccepted = v ?? false;
                  _aiDisclaimerAccepted = v ?? false;
                }),
              ),
              
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsScreen()));
                  },
                  child: const Text(
                    'View Full Policies (Optional)',
                    style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500, fontSize: 13),
                  ),
                ),
              ),
              
              const Spacer(),
              
              // Accept Button
              Container(
                height: 56,
                decoration: BoxDecoration(
                  gradient: AppColors.loginButtonGradient,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 6)),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(28),
                    onTap: _handleAccept,
                    child: const Center(
                      child: Text('Accept & Continue', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckboxItem({required bool value, required String label, required ValueChanged<bool?> onChanged}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: CheckboxListTile(
        value: value,
        onChanged: onChanged,
        title: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87)),
        activeColor: AppColors.primary,
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
