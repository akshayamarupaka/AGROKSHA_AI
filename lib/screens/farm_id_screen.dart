import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:gal/gal.dart';

import '../utils/app_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';

class FarmIdScreen extends StatefulWidget {
  final bool isOnboarding;
  const FarmIdScreen({super.key, this.isOnboarding = false});

  @override
  State<FarmIdScreen> createState() => _FarmIdScreenState();
}

class _FarmIdScreenState extends State<FarmIdScreen> with SingleTickerProviderStateMixin {
  final FlutterTts _tts = FlutterTts();
  bool _isPlaying = false;
  late AnimationController _glowCtrl;
  final ScreenshotController _screenshotController = ScreenshotController();

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _tts.stop();
    _glowCtrl.dispose();
    super.dispose();
  }

  String _buildAiSummary(UserModel? user, String crop) {
    if (user == null) return "Profile incomplete. Please edit your profile to see your AI Summary.";
    
    final dist = user.district != null && user.district!.isNotEmpty ? user.district! : 'your district';
    final acres = user.farmSize != null && user.farmSize!.isNotEmpty ? user.farmSize! : 'some land';
    final irrigation = user.irrigationType != null && user.irrigationType!.isNotEmpty ? user.irrigationType! : 'standard';
    
    return "You are a $crop farmer from $dist, cultivating $acres using $irrigation irrigation. Current market and weather conditions are stable for your crop.";
  }

  String _generateRealisticId(UserModel? user) {
    if (user == null) return 'AGS-IND-2026-0000';
    final dist = user.district != null && user.district!.length >= 3 
        ? user.district!.substring(0, 3).toUpperCase() 
        : 'IND';
    final shortId = user.id.length >= 4 ? user.id.substring(0, 4).toUpperCase() : '0142';
    return 'AGS-$dist-2026-$shortId';
  }

  int _calculateStabilityScore(UserModel? user) {
    if (user == null) return 40;
    int score = 50; // Base score
    if (user.district != null && user.district!.isNotEmpty) score += 10;
    if (user.farmSize != null && user.farmSize!.isNotEmpty) score += 10;
    if (user.irrigationType != null && user.irrigationType!.isNotEmpty) score += 10;
    if (user.experienceYears != null && user.experienceYears! > 5) score += 10;
    if (user.profileImagePath != null) score += 5;
    return score.clamp(0, 98); // Max out at 98 for realism
  }

  /// Builds QR payload in the exact user-specified format
  String _buildQrPayload(UserModel? user, String crop, String farmerId) {
    final name = user?.name ?? 'N/A';
    final age = user?.age?.toString() ?? 'N/A';
    final mobile = user?.mobile ?? 'N/A';
    final village = user?.village ?? '';
    final mandal = user?.mandal ?? '';
    final district = user?.district ?? '';
    final state = user?.state ?? '';
    final address = [village, mandal, district, state]
        .where((e) => e.isNotEmpty)
        .join(', ');
    final primaryCrop = user?.primaryCrop ?? crop;
    final secondaryCrop = user?.secondaryCrop ?? 'N/A';
    final soilType = user?.soilType ?? 'N/A';
    final irrigation = user?.irrigationType ?? 'N/A';
    final insurance = 'Kharif 2026 - $primaryCrop (PMFBY)';

    return 'AGROKSHA AI Verified✔️\n'
        'Farm ID: $farmerId\n'
        'Name: $name\n'
        'Age: $age\n'
        'Mobile No: $mobile\n'
        'Address: ${address.isNotEmpty ? address : 'N/A'}\n'
        'Primary crop : $primaryCrop\n'
        'Secondarary crop: $secondaryCrop\n'
        'Soil type: $soilType\n'
        'Irrigation type: $irrigation\n'
        'active Insurances (optinoal ): $insurance';
  }


  
  Future<void> _shareId() async {
    try {
      final directory = await getTemporaryDirectory();
      final imageFile = await _screenshotController.captureAndSave(directory.path, fileName: 'FarmID_${DateTime.now().millisecondsSinceEpoch}.png');
      if (imageFile != null) {
        await Share.shareXFiles([XFile(imageFile)], text: 'Check out my verified AGROKSHA AI Digi Farm ID!');
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to share ID: $e')));
    }
  }

  Future<void> _downloadId() async {
    try {
      final Uint8List? imageBytes = await _screenshotController.capture(pixelRatio: 3.0);
      if (imageBytes == null) return;

      // Save to temp file first, then use Gal to save to gallery
      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/AGROKSHA_FarmID_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(filePath);
      await file.writeAsBytes(imageBytes);
      await Gal.putImage(filePath, album: 'AGROKSHA');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('\u2705 Farm ID saved to Gallery!'),
          backgroundColor: const Color(0xFF15803D),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Download failed: $e'), backgroundColor: Colors.red));
    }
  }

  Future<void> _readProfile(UserModel? user, String summary) async {
    if (_isPlaying) {
      await _tts.stop();
      setState(() => _isPlaying = false);
      return;
    }
    
    setState(() => _isPlaying = true);
    await _tts.setLanguage('en-IN');
    
    String text = "Farm Profile. ${user?.name ?? 'Unknown Farmer'}. $summary";
    await _tts.speak(text);
    
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _isPlaying = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user = provider.currentUser;
    // Use new primaryCrop field if available, fallback to selectedCrop
    final crop = user?.primaryCrop ?? provider.selectedCrop;
    final summary = _buildAiSummary(user, crop);
    // Use stored farmerId if available, otherwise generate one
    final realisticId = user?.farmerId ?? _generateRealisticId(user);
    final isTe = provider.language == AppLanguage.telugu;
    // True when coming from onboarding wizard (farmerId newly generated)
    final isOnboarding = widget.isOnboarding;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F4),
      appBar: AppBar(
        title: Text(isOnboarding ? '🎉 Your Farmer ID' : (isTe ? 'నా ప్రొఫైల్' : 'My Profile'),
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF1B5E20),
        elevation: 0,
        automaticallyImplyLeading: !isOnboarding,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (isOnboarding) ...[              
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5EE),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF2E9659), width: 1.5),
                ),
                child: const Row(
                  children: [
                    Text('🎉', style: TextStyle(fontSize: 28)),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Registration Complete!', style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF1B6E3D))),
                          SizedBox(height: 4),
                          Text('Your AGROKSHA Farmer ID is ready. Download or share it below.',
                            style: TextStyle(fontSize: 12, color: Colors.black54)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            // 1. Premium Digi Farm ID Card
            Screenshot(controller: _screenshotController, child: _buildPremiumCard(user, crop, realisticId, _buildQrPayload(user, crop, realisticId))),
            
            const SizedBox(height: 16),

            // Download + Share row
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _downloadId,
                    icon: const Icon(Icons.save_alt_rounded, size: 18, color: Colors.white),
                    label: const Text('Save to Gallery', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B6E3D),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _shareId,
                    icon: const Icon(Icons.share_rounded, size: 18),
                    label: const Text('Share ID', style: TextStyle(fontWeight: FontWeight.w700)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF1B6E3D),
                      side: const BorderSide(color: Color(0xFF1B6E3D)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 2. SEPARATE STANDALONE QR — easy to scan
            _buildStandaloneQr(_buildQrPayload(user, crop, realisticId), realisticId),

            const SizedBox(height: 16),

            if (isOnboarding) ...[
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    context.read<AppProvider>().completeOnboarding();
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => HomeScreen()),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B6E3D),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Go to Dashboard 🏠', style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ] else ...[
              // 2. Farm Stability Score & AI Summary
              _buildStabilityAndSummary(summary, _calculateStabilityScore(user)),
              
              const SizedBox(height: 20),
              
              // 3. Health Insight Chips
              _buildInsightChips(),
              
              const SizedBox(height: 20),
              
              // 4. Quick Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildActionBtn(Icons.mic, 'Voice Fill', () => Navigator.pop(context)),
                  _buildActionBtn(_isPlaying ? Icons.stop : Icons.volume_up, 'Read Profile', () => _readProfile(user, summary), color: _isPlaying ? Colors.red : null),
                  _buildActionBtn(Icons.edit, 'Edit', () => Navigator.pop(context)),
                  _buildActionBtn(Icons.share, 'Share ID', _shareId),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // 5. Crop Timeline
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Past 3 Years Crop History', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20))),
              ),
              const SizedBox(height: 12),
              _buildTimeline(user),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumCard(UserModel? user, String crop, String realisticId, String qrPayload) {
    final farmSize = user?.farmSize ?? (user?.farmSizeAcres != null ? '${user!.farmSizeAcres} Ac' : '—');
    final district = user?.district ?? '—';
    final mobile = user?.mobile ?? '—';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 20, offset: const Offset(0, 6)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // ── Header Band ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF14532D), Color(0xFF166534), Color(0xFF15803D)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.eco_rounded, color: Color(0xFF86EFAC), size: 20),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AGROKSHA AI',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.8,
                        ),
                      ),
                      Text(
                        'Digital Farmer Identity Card',
                        style: TextStyle(
                          color: Color(0xFFBBF7D0),
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF86EFAC).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFF86EFAC).withValues(alpha: 0.4)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified_rounded, color: Color(0xFF86EFAC), size: 12),
                      SizedBox(width: 3),
                      Text('VERIFIED', style: TextStyle(color: Color(0xFF86EFAC), fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Gold ID Strip ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            color: const Color(0xFFFEF3C7),
            child: Row(
              children: [
                const Icon(Icons.badge_rounded, color: Color(0xFF92400E), size: 14),
                const SizedBox(width: 6),
                Text(
                  'ID: $realisticId',
                  style: const TextStyle(
                    color: Color(0xFF78350F),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),

          // ── Main Body ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Photo
                Column(
                  children: [
                    Container(
                      width: 80, height: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF14532D), width: 2),
                        color: const Color(0xFFF0FDF4),
                        image: (user?.profileImagePath != null && user!.profileImagePath!.isNotEmpty)
                            ? (user.profileImagePath!.startsWith('http')
                                ? DecorationImage(image: NetworkImage(user.profileImagePath!), fit: BoxFit.cover)
                                : File(user.profileImagePath!).existsSync()
                                    ? DecorationImage(image: FileImage(File(user.profileImagePath!)), fit: BoxFit.cover)
                                    : null)
                            : null,
                      ),
                      child: (user?.profileImagePath == null ||
                              user!.profileImagePath!.isEmpty ||
                              (!user.profileImagePath!.startsWith('http') && !File(user.profileImagePath!).existsSync()))
                          ? const Center(child: Text('👨‍🌾', style: TextStyle(fontSize: 36)))
                          : null,
                    ),
                    const SizedBox(height: 8),
                    // QR Code (compact)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFD1FAE5)),
                      ),
                      child: QrImageView(
                        data: qrPayload,
                        version: QrVersions.auto,
                        size: 72,
                        backgroundColor: Colors.white,
                        eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Color(0xFF14532D)),
                        dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Color(0xFF166534)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? 'Farmer Name',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1A1A1A),
                          letterSpacing: 0.3,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$crop Farmer',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF15803D),
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildDetailRow(Icons.phone_rounded, 'Mobile', mobile),
                      const SizedBox(height: 6),
                      _buildDetailRow(Icons.location_on_rounded, 'District', district),
                      const SizedBox(height: 6),
                      _buildDetailRow(Icons.landscape_rounded, 'Farm Size', farmSize.replaceAll('acres', 'Acres')),
                      const SizedBox(height: 6),
                      _buildDetailRow(Icons.grass_rounded, 'Crop', crop),
                      if (user?.irrigationType != null) ...[
                        const SizedBox(height: 6),
                        _buildDetailRow(Icons.water_drop_rounded, 'Irrigation', user!.irrigationType!),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Footer ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFFF0FDF4),
              border: Border(top: BorderSide(color: Color(0xFFD1FAE5))),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Powered by AGROKSHA AI  •  Team SARA',
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF6B7280)),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Color(0xFF9CA3AF),
            letterSpacing: 0.2,
          ),
        ),
        Flexible(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2937),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /// Standalone QR section — large, easy to scan, separate from the card
  Widget _buildStandaloneQr(String qrPayload, String farmerId) {
    final provider = context.read<AppProvider>();
    final user = provider.currentUser;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.qr_code_2_rounded, color: Color(0xFF15803D), size: 20),
              ),
              const SizedBox(width: 8),
              const Text(
                'SCAN TO VERIFY',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1F2937),
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Large QR
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFD1FAE5), width: 2),
            ),
            child: QrImageView(
              data: qrPayload,
              version: QrVersions.auto,
              size: 200,
              backgroundColor: Colors.white,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: Color(0xFF14532D),
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: Color(0xFF166534),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Farmer Name + ID below QR
          Text(
            user?.name ?? 'Farmer',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              farmerId,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF15803D),
                letterSpacing: 1.0,
                fontFamily: 'monospace',
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Footer
          const Text(
            'Point your camera at this QR code to view farmer details',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFF9CA3AF),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStabilityAndSummary(String summary, int score) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF1B5E20).withOpacity(0.2))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Circular Progress Score
          SizedBox(
            width: 70, height: 70,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(value: score / 100, strokeWidth: 6, backgroundColor: Colors.grey.shade200, valueColor: AlwaysStoppedAnimation(score > 70 ? Colors.green : Colors.orange)),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$score%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const Text('Score', style: TextStyle(fontSize: 8, color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Summary Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.auto_awesome, color: Color(0xFF1B5E20), size: 16),
                    SizedBox(width: 6),
                    Text('AI Farmer Summary', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1B5E20))),
                  ],
                ),
                const SizedBox(height: 6),
                Text(summary, style: const TextStyle(fontSize: 12, color: Colors.black87, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightChips() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildChip('Farm Health', 'Good', Colors.green),
        _buildChip('Weather Risk', 'Low', Colors.green),
        _buildChip('Market Trend', 'Stable', Colors.green),
        _buildChip('Irrigation', 'Optimum', Colors.green),
      ],
    );
  }

  Widget _buildChip(String title, String value, Color color) {
    return Container(
      width: 75,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5)]),
      child: Column(
        children: [
          Icon(Icons.analytics, color: Colors.grey.shade400, size: 18),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 9, color: Colors.grey), textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildActionBtn(IconData icon, String label, VoidCallback onTap, {Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
            child: Icon(icon, color: color ?? const Color(0xFF1B5E20), size: 22),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildTimeline(UserModel? user) {
    // If no real CropHistoryList, fallback to pastCrops strings for backward compatibility
    if (user == null || (user.cropHistoryList.isEmpty && user.pastCrops.isEmpty)) {
      return const Text('No crop history added.', style: TextStyle(color: Colors.grey));
    }
    
    int count = user.cropHistoryList.isNotEmpty ? user.cropHistoryList.length : user.pastCrops.length;

    return Column(
      children: List.generate(count, (i) {
        final year = user.cropHistoryList.isNotEmpty ? user.cropHistoryList[i].year : '${DateTime.now().year - i - 1}';
        final cropName = user.cropHistoryList.isNotEmpty ? user.cropHistoryList[i].cropName : user.pastCrops[i];
        final season = user.cropHistoryList.isNotEmpty ? (user.cropHistoryList[i].season ?? 'Kharif') : 'Kharif';
        final secondary = user.cropHistoryList.isNotEmpty ? user.cropHistoryList[i].secondaryCrop : null;
        final yieldStr = user.cropHistoryList.isNotEmpty ? user.cropHistoryList[i].yieldStr : '25 Qtl/Ac';
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFF1B5E20), borderRadius: BorderRadius.circular(20)),
                    child: Text(year, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                  if (i != count - 1)
                    Container(width: 2, height: 50, color: const Color(0xFF1B5E20).withOpacity(0.3), margin: const EdgeInsets.symmetric(vertical: 4)),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(cropName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.orange.shade200)),
                                  child: Text(season, style: TextStyle(color: Colors.orange.shade800, fontSize: 10, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            if (secondary != null && secondary.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text('Intercrop: $secondary', style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
                              ),
                            Text('Yield: $yieldStr', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          ],
                        ),
                      ),
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.grass, color: Colors.green, size: 20),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
