import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../utils/app_provider.dart';
import 'location_setup_screen.dart';
import '../widgets/onboarding_progress.dart';

class SoilTypeScreen extends StatefulWidget {
  const SoilTypeScreen({super.key});

  @override
  State<SoilTypeScreen> createState() => _SoilTypeScreenState();
}

class _SoilTypeScreenState extends State<SoilTypeScreen> {
  String? _selectedSoil;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AppProvider>().currentUser;
    _selectedSoil = user?.soilType;
  }

  static const List<_SoilOption> _soils = [
    _SoilOption(key: 'black', label: 'Black Soil', emoji: '⚫', description: 'Rich in clay, good for cotton & wheat', color: Color(0xFF2D2D2D), lightColor: Color(0xFFE8E8E8)),
    _SoilOption(key: 'red', label: 'Red Soil', emoji: '🔴', description: 'Iron-rich, good for groundnuts & millets', color: Color(0xFFC0392B), lightColor: Color(0xFFFDE8E6)),
    _SoilOption(key: 'sandy', label: 'Sandy Soil', emoji: '🏜', description: 'Well-drained, good for root crops', color: Color(0xFFE67E22), lightColor: Color(0xFFFDF0E0)),
    _SoilOption(key: 'clay', label: 'Clay Soil', emoji: '🧱', description: 'Heavy, retains water, good for paddy', color: Color(0xFF8D6E63), lightColor: Color(0xFFF3EBE8)),
    _SoilOption(key: 'loamy', label: 'Loamy Soil', emoji: '🌿', description: 'Best for most crops, balanced nutrition', color: Color(0xFF388E3C), lightColor: Color(0xFFE8F5E9)),
    _SoilOption(key: 'unknown', label: "Don't Know", emoji: '❓', description: 'No problem — we will help identify it', color: Color(0xFF607D8B), lightColor: Color(0xFFECEFF1)),
  ];

  Future<void> _next() async {
    if (_selectedSoil == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your soil type'), backgroundColor: Color(0xFF2E9659)));
      return;
    }
    setState(() => _isLoading = true);
    try {
      final provider = context.read<AppProvider>();
      final current = provider.currentUser;
      if (current != null) {
        await provider.updateProfile(current.copyWith(soilType: _selectedSoil));
      }
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const LocationSetupScreen(isFirstLaunch: true)),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OnboardingProgressBar(step: 3, total: 7),
                  const SizedBox(height: 24),
                  Text('Soil Type', style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800, color: const Color(0xFF1A2E1A))),
                  const SizedBox(height: 6),
                  const Text('What kind of soil does your farm have?',
                    style: TextStyle(color: Colors.black54, fontSize: 14)),
                  const SizedBox(height: 24),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 1.22,
                    ),
                    itemCount: _soils.length,
                    itemBuilder: (ctx, i) {
                      final soil = _soils[i];
                      final selected = _selectedSoil == soil.key;
                      return _SoilCard(
                        soil: soil,
                        selected: selected,
                        onTap: () => setState(() => _selectedSoil = soil.key),
                      ).animate().fadeIn(delay: Duration(milliseconds: i * 80)).scale(begin: const Offset(0.85, 0.85));
                    },
                  ),
                  const SizedBox(height: 32),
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

class _SoilOption {
  final String key;
  final String label;
  final String emoji;
  final String description;
  final Color color;
  final Color lightColor;
  const _SoilOption({required this.key, required this.label, required this.emoji,
    required this.description, required this.color, required this.lightColor});
}

class _SoilCard extends StatelessWidget {
  final _SoilOption soil;
  final bool selected;
  final VoidCallback onTap;
  const _SoilCard({required this.soil, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? soil.lightColor : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? soil.color : Colors.transparent, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: selected ? soil.color.withOpacity(0.2) : Colors.black.withOpacity(0.05),
              blurRadius: selected ? 12 : 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(soil.emoji, style: const TextStyle(fontSize: 28)),
                if (selected)
                  Icon(Icons.check_circle_rounded, color: soil.color, size: 20),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(soil.label, style: TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 13,
                  color: selected ? soil.color : const Color(0xFF1A2E1A))),
                const SizedBox(height: 2),
                Text(soil.description, style: const TextStyle(fontSize: 10, color: Colors.black45),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
