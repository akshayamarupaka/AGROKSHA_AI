import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../utils/app_provider.dart';
import 'farmer_profile_screen.dart';
import '../widgets/onboarding_progress.dart';

class BasicDetailsScreen extends StatefulWidget {
  final bool requiresMobile; // true if login was via Email or Google
  const BasicDetailsScreen({super.key, this.requiresMobile = false});

  @override
  State<BasicDetailsScreen> createState() => _BasicDetailsScreenState();
}

class _BasicDetailsScreenState extends State<BasicDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  final _mobileCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AppProvider>().currentUser;
    _nameCtrl = TextEditingController(text: user?.name ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _mobileCtrl.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final provider = context.read<AppProvider>();
      final current = provider.currentUser;
      if (current != null) {
        final updated = current.copyWith(
          name: _nameCtrl.text.trim(),
          mobile: widget.requiresMobile ? _mobileCtrl.text.trim() : current.mobile,
          termsAccepted: true,
          privacyPolicyAccepted: true,
          aiDisclaimerAccepted: true,
        );
        await provider.updateProfile(updated);
      }
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const FarmerProfileScreen()),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save profile: $e'),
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
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const OnboardingProgressBar(step: 1, total: 7),
                    const SizedBox(height: 28),
                    Text('Basic Details', style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800, color: const Color(0xFF1A2E1A))),
                    const SizedBox(height: 6),
                    Text('Tell us your name so we can personalise your experience.',
                      style: const TextStyle(color: Colors.black54, fontSize: 14)),
                    const SizedBox(height: 32),
                    _buildField(
                      controller: _nameCtrl,
                      label: 'Full Name',
                      hint: 'e.g. Ravi Kumar',
                      icon: Icons.person_outline_rounded,
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter your name' : null,
                    ).animate().fadeIn(delay: 100.ms).slideX(begin: 0.2),
                    if (widget.requiresMobile) ...[
                      const SizedBox(height: 20),
                      _buildField(
                        controller: _mobileCtrl,
                        label: 'Mobile Number',
                        hint: '10-digit mobile number',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Please enter mobile number';
                          if (v.trim().length != 10) return 'Enter a valid 10-digit number';
                          return null;
                        },
                      ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.2),
                    ],
                    const SizedBox(height: 40),
                    _buildNextButton(),
                  ],
                ),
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
        top: MediaQuery.of(context).padding.top + 16,
        left: 24, right: 24, bottom: 24,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1B6E3D), Color(0xFF2E9659)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Image.asset('assets/images/agroksha_logo.png', width: 38, height: 38,
            errorBuilder: (_, __, ___) => const Icon(Icons.eco, color: Colors.white, size: 38)),
          const SizedBox(width: 12),
          const Text('AGROKSHA AI', style: TextStyle(color: Colors.white,
            fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: 1.2)),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600,
          fontSize: 13, color: Color(0xFF1A2E1A))),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: const Color(0xFF2E9659), size: 20),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF2E9659), width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildNextButton() {
    return SizedBox(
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
    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3);
  }
}
