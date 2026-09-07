import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../utils/app_provider.dart';
import 'soil_type_screen.dart';
import '../widgets/onboarding_progress.dart';

const List<Map<String, String>> kIndianCrops = [
  {'name': 'Rice', 'emoji': '🌾'},
  {'name': 'Wheat', 'emoji': '🌾'},
  {'name': 'Cotton', 'emoji': '☁️'},
  {'name': 'Sugarcane', 'emoji': '🎋'},
  {'name': 'Maize', 'emoji': '🌽'},
  {'name': 'Soybean', 'emoji': '🫘'},
  {'name': 'Groundnut', 'emoji': '🥜'},
  {'name': 'Sunflower', 'emoji': '🌻'},
  {'name': 'Turmeric', 'emoji': '🟡'},
  {'name': 'Chilli', 'emoji': '🌶️'},
  {'name': 'Tomato', 'emoji': '🍅'},
  {'name': 'Onion', 'emoji': '🧅'},
  {'name': 'Potato', 'emoji': '🥔'},
  {'name': 'Brinjal', 'emoji': '🍆'},
  {'name': 'Okra (Bhindi)', 'emoji': '🥦'},
  {'name': 'Banana', 'emoji': '🍌'},
  {'name': 'Mango', 'emoji': '🥭'},
  {'name': 'Papaya', 'emoji': '🍈'},
  {'name': 'Coconut', 'emoji': '🥥'},
  {'name': 'Areca Nut', 'emoji': '🌰'},
  {'name': 'Jowar (Sorghum)', 'emoji': '🌾'},
  {'name': 'Bajra (Pearl Millet)', 'emoji': '🌾'},
  {'name': 'Ragi (Finger Millet)', 'emoji': '🌾'},
  {'name': 'Toor Dal (Pigeon Pea)', 'emoji': '🫘'},
  {'name': 'Chana Dal (Chickpea)', 'emoji': '🫘'},
  {'name': 'Moong Dal', 'emoji': '🫘'},
  {'name': 'Urad Dal', 'emoji': '🫘'},
  {'name': 'Mustard', 'emoji': '🌱'},
  {'name': 'Sesame', 'emoji': '🌱'},
  {'name': 'Linseed', 'emoji': '🌱'},
  {'name': 'Tobacco', 'emoji': '🍃'},
  {'name': 'Jute', 'emoji': '🌿'},
  {'name': 'Castor', 'emoji': '🌱'},
  {'name': 'Rubber', 'emoji': '🌳'},
  {'name': 'Tea', 'emoji': '🍵'},
  {'name': 'Coffee', 'emoji': '☕'},
  {'name': 'Cardamom', 'emoji': '🫚'},
  {'name': 'Ginger', 'emoji': '🫚'},
  {'name': 'Garlic', 'emoji': '🧄'},
  {'name': 'Other', 'emoji': '🌿'},
];

class FarmerProfileScreen extends StatefulWidget {
  const FarmerProfileScreen({super.key});

  @override
  State<FarmerProfileScreen> createState() => _FarmerProfileScreenState();
}

class _FarmerProfileScreenState extends State<FarmerProfileScreen> {
  String? _primaryCrop;
  String? _secondaryCrop;
  String _searchQuery = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AppProvider>().currentUser;
    _primaryCrop = user?.primaryCrop;
    _secondaryCrop = user?.secondaryCrop;
  }

  List<Map<String, String>> get _filteredCrops {
    if (_searchQuery.isEmpty) return kIndianCrops;
    return kIndianCrops
        .where((c) => c['name']!.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  Future<void> _next() async {
    if (_primaryCrop == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your primary crop'), backgroundColor: Color(0xFF2E9659)));
      return;
    }
    setState(() => _isLoading = true);
    try {
      final provider = context.read<AppProvider>();
      final current = provider.currentUser;
      if (current != null) {
        await provider.updateProfile(current.copyWith(
          primaryCrop: _primaryCrop,
          secondaryCrop: _secondaryCrop,
          preferredCrops: [
            _primaryCrop!,
            if (_secondaryCrop != null) _secondaryCrop!,
          ],
        ));
      }
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const SoilTypeScreen()),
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
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const OnboardingProgressBar(step: 2, total: 7),
                        const SizedBox(height: 24),
                        Text('Farmer Profile', style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800, color: const Color(0xFF1A2E1A))),
                        const SizedBox(height: 6),
                        const Text('Select the crops you grow on your farm.',
                          style: TextStyle(color: Colors.black54, fontSize: 14)),
                        const SizedBox(height: 20),
                        if (_primaryCrop != null) _buildSelectedChips(),
                        const SizedBox(height: 16),
                        _buildSearchBox(),
                        const SizedBox(height: 8),
                        const Text('Primary Crop *', style: TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF1A2E1A))),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.1,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) {
                        final crop = _filteredCrops[i];
                        final isPrimary = _primaryCrop == crop['name'];
                        final isSecondary = _secondaryCrop == crop['name'];
                        return _CropCard(
                          crop: crop,
                          isPrimary: isPrimary,
                          isSecondary: isSecondary,
                          onTap: () => setState(() {
                            if (_primaryCrop == null || isPrimary) {
                              _primaryCrop = isPrimary ? null : crop['name'];
                              if (isPrimary) _secondaryCrop = null;
                            } else if (_secondaryCrop == null || isSecondary) {
                              _secondaryCrop = isSecondary ? null : crop['name'];
                            }
                          }),
                        ).animate().fadeIn(delay: Duration(milliseconds: i * 30));
                      },
                      childCount: _filteredCrops.length,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: _buildNextButton(),
                  ),
                ),
              ],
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

  Widget _buildSelectedChips() {
    return Wrap(
      spacing: 8,
      children: [
        if (_primaryCrop != null)
          Chip(
            avatar: const CircleAvatar(backgroundColor: Color(0xFF2E9659),
              child: Text('P', style: TextStyle(color: Colors.white, fontSize: 10))),
            label: Text(_primaryCrop!, style: const TextStyle(fontSize: 12)),
            backgroundColor: const Color(0xFFE8F5EE),
            deleteIcon: const Icon(Icons.close, size: 14),
            onDeleted: () => setState(() { _primaryCrop = null; _secondaryCrop = null; }),
          ),
        if (_secondaryCrop != null)
          Chip(
            avatar: const CircleAvatar(backgroundColor: Colors.orange,
              child: Text('S', style: TextStyle(color: Colors.white, fontSize: 10))),
            label: Text(_secondaryCrop!, style: const TextStyle(fontSize: 12)),
            backgroundColor: const Color(0xFFFFF3E0),
            deleteIcon: const Icon(Icons.close, size: 14),
            onDeleted: () => setState(() => _secondaryCrop = null),
          ),
      ],
    );
  }

  Widget _buildSearchBox() {
    return TextField(
      onChanged: (v) => setState(() => _searchQuery = v),
      decoration: InputDecoration(
        hintText: 'Search crops...',
        prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF2E9659)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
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
    );
  }
}

class _CropCard extends StatelessWidget {
  final Map<String, String> crop;
  final bool isPrimary;
  final bool isSecondary;
  final VoidCallback onTap;
  const _CropCard({required this.crop, required this.isPrimary, required this.isSecondary, required this.onTap});

  @override
  Widget build(BuildContext context) {
    Color borderColor = Colors.transparent;
    Color bgColor = Colors.white;
    if (isPrimary) { borderColor = const Color(0xFF2E9659); bgColor = const Color(0xFFE8F5EE); }
    if (isSecondary) { borderColor = Colors.orange; bgColor = const Color(0xFFFFF3E0); }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 2),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(crop['emoji']!, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 6),
            Text(crop['name']!, textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                color: isPrimary ? const Color(0xFF1B6E3D) : isSecondary ? Colors.orange.shade800 : const Color(0xFF1A2E1A)),
              maxLines: 2, overflow: TextOverflow.ellipsis),
            if (isPrimary) const Text('Primary', style: TextStyle(fontSize: 9, color: Color(0xFF2E9659), fontWeight: FontWeight.w700)),
            if (isSecondary) const Text('Secondary', style: TextStyle(fontSize: 9, color: Colors.orange, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
