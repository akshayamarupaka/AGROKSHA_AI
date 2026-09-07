import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../utils/app_provider.dart';
import 'preferences_screen.dart';
import '../widgets/onboarding_progress.dart';

class FarmDetailsScreen extends StatefulWidget {
  const FarmDetailsScreen({super.key});

  @override
  State<FarmDetailsScreen> createState() => _FarmDetailsScreenState();
}

class _FarmDetailsScreenState extends State<FarmDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _farmSizeCtrl = TextEditingController();
  String? _irrigationType;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AppProvider>().currentUser;
    _farmSizeCtrl.text = user?.farmSizeAcres ?? '';
    _irrigationType = user?.irrigationType;
  }

  static const List<Map<String, dynamic>> _irrigationTypes = [
    {'key': 'Drip', 'label': 'Drip', 'icon': Icons.water_drop_outlined, 'color': Color(0xFF0288D1)},
    {'key': 'Sprinkler', 'label': 'Sprinkler', 'icon': Icons.shower_outlined, 'color': Color(0xFF00ACC1)},
    {'key': 'Canal', 'label': 'Canal', 'icon': Icons.water_outlined, 'color': Color(0xFF26A69A)},
    {'key': 'Borewell', 'label': 'Borewell', 'icon': Icons.terrain_outlined, 'color': Color(0xFF5C6BC0)},
    {'key': 'Rain-fed', 'label': 'Rain-fed', 'icon': Icons.thunderstorm_outlined, 'color': Color(0xFF42A5F5)},
    {'key': 'Other', 'label': 'Other', 'icon': Icons.more_horiz_rounded, 'color': Color(0xFF78909C)},
  ];

  Future<void> _next() async {
    if (!_formKey.currentState!.validate()) return;
    if (_irrigationType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select irrigation type'), backgroundColor: Color(0xFF2E9659)));
      return;
    }
    setState(() => _isLoading = true);
    try {
      final provider = context.read<AppProvider>();
      final current = provider.currentUser;
      if (current != null) {
        await provider.updateProfile(current.copyWith(
          farmSizeAcres: _farmSizeCtrl.text.trim(),
          farmSize: '${_farmSizeCtrl.text.trim()} acres',
          irrigationType: _irrigationType,
        ));
      }
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const PreferencesScreen(isOnboarding: true)),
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
  void dispose() {
    _farmSizeCtrl.dispose();
    super.dispose();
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
                    OnboardingProgressBar(step: 5, total: 7),
                    const SizedBox(height: 24),
                    Text('Farm Details', style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800, color: const Color(0xFF1A2E1A))),
                    const SizedBox(height: 6),
                    const Text('Tell us about the size and irrigation of your farm.',
                      style: TextStyle(color: Colors.black54, fontSize: 14)),
                    const SizedBox(height: 28),

                    // Farm Size
                    const Text('Farm Size (in Acres) *', style: TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF1A2E1A))),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _farmSizeCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Please enter farm size';
                        if (double.tryParse(v.trim()) == null) return 'Enter a valid number (e.g. 2.5)';
                        return null;
                      },
                      decoration: InputDecoration(
                        hintText: 'e.g. 2.5',
                        prefixIcon: const Icon(Icons.landscape_outlined, color: Color(0xFF2E9659), size: 20),
                        suffixText: 'acres',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: Color(0xFF2E9659), width: 2)),
                        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: Colors.red, width: 1.5)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                    ).animate().fadeIn(delay: 100.ms),
                    const SizedBox(height: 28),

                    // Irrigation Type
                    const Text('Irrigation Type *', style: TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF1A2E1A))),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 1.2,
                      ),
                      itemCount: _irrigationTypes.length,
                      itemBuilder: (ctx, i) {
                        final item = _irrigationTypes[i];
                        final selected = _irrigationType == item['key'];
                        final color = item['color'] as Color;
                        return GestureDetector(
                          onTap: () => setState(() => _irrigationType = item['key'] as String),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: selected ? color.withOpacity(0.12) : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: selected ? color : Colors.transparent, width: 2.5),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6, offset: const Offset(0, 2))],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(item['icon'] as IconData, color: selected ? color : Colors.black45, size: 26),
                                const SizedBox(height: 6),
                                Text(item['label'] as String, style: TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.w700,
                                  color: selected ? color : const Color(0xFF1A2E1A))),
                              ],
                            ),
                          ),
                        ).animate().fadeIn(delay: Duration(milliseconds: 100 + i * 60));
                      },
                    ),
                    const SizedBox(height: 36),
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
                    ).animate().fadeIn(delay: 400.ms),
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
