import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';

import '../services/fast2sms_service.dart';
import '../services/otp_rate_limiter.dart';
import '../services/supabase_auth_service.dart';
import '../utils/app_provider.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'basic_details_screen.dart';
import 'legal_acceptance_screen.dart';
import '../services/supabase_service.dart';
import '../models/models.dart';

class OtpScreen extends StatefulWidget {
  final String phoneNumber;     // E.164 format, e.g. +919876543210
  final String displayPhone;    // Human-readable, e.g. +91 98765 43210
  final String sentOtp;

  const OtpScreen({
    super.key,
    required this.phoneNumber,
    required this.displayPhone,
    required this.sentOtp,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> with SingleTickerProviderStateMixin {
  final _pinController = TextEditingController();
  final _focusNode = FocusNode();

  late String _activeOtp;
  bool _isVerifying = false;
  bool _isResending = false;
  String? _error;

  // Resend countdown
  int _resendSeconds = 45;
  bool _canResend = false;
  Timer? _resendTimer;

  // Rate-limit state
  bool _isRateLimited = false;
  String _blockCountdown = '';
  Timer? _blockTimer;

  // Shake animation for wrong OTP
  late final AnimationController _shakeCtrl;
  late final Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    _activeOtp = widget.sentOtp;
    _shakeCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 500));
    _shakeAnim = Tween<double>(begin: 0, end: 24)
        .chain(CurveTween(curve: Curves.elasticIn))
        .animate(_shakeCtrl);
    _startResendTimer();
  }

  @override
  void dispose() {
    _pinController.dispose();
    _focusNode.dispose();
    _resendTimer?.cancel();
    _blockTimer?.cancel();
    _shakeCtrl.dispose();
    super.dispose();
  }

  // ── Timers ──────────────────────────────────────────────────────────────────

  void _startResendTimer() {
    setState(() { _resendSeconds = 45; _canResend = false; });
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_resendSeconds == 0) {
        setState(() => _canResend = true);
        t.cancel();
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  void _startBlockTimer(DateTime until) {
    _blockTimer?.cancel();
    _blockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final rem = until.difference(DateTime.now());
      if (rem <= Duration.zero) {
        setState(() { _isRateLimited = false; _blockCountdown = ''; });
        _blockTimer?.cancel();
        return;
      }
      final h = rem.inHours;
      final m = rem.inMinutes.remainder(60);
      final s = rem.inSeconds.remainder(60);
      setState(() {
        _blockCountdown = h > 0 ? '${h}h ${m}m ${s}s' : m > 0 ? '${m}m ${s}s' : '${s}s';
      });
    });
  }

  // ── Verify OTP ──────────────────────────────────────────────────────────────

  Future<void> _verifyOtp(String code) async {
    if (code.length != 6) return;
    FocusScope.of(context).unfocus();

    setState(() { _isVerifying = true; _error = null; });

    final isMatch = code == _activeOtp;

    if (!mounted) return;

    if (isMatch) {
      try {
        final provider = context.read<AppProvider>();
        final phone = widget.phoneNumber;
        final success = await provider.signInOrSignUpWithPhone(phone);
        if (!mounted) return;
        if (success) {
          _navigateAfterAuth(provider);
        } else {
          throw 'Failed to sign in/up via Supabase.';
        }
      } catch (e) {
        setState(() {
          _error = 'Sign-in succeeded but profile sync failed. Please try again.';
          _isVerifying = false;
        });
      }
    } else {
      // Wrong OTP — shake + clear
      _shakeCtrl.forward(from: 0);
      HapticFeedback.mediumImpact();
      setState(() {
        _error = 'Incorrect OTP. Please check the code and try again.';
        _isVerifying = false;
      });
      _pinController.clear();
      _focusNode.requestFocus();
    }
  }

  // ── Resend OTP ──────────────────────────────────────────────────────────────

  Future<void> _resendOtp() async {
    if (!_canResend || _isRateLimited) return;

    // Rate-limit check before resend
    final rateResult = await OtpRateLimiter.checkCanSend(widget.phoneNumber);
    if (!mounted) return;
    if (rateResult.isBlocked) {
      final until = rateResult.blockedUntil!;
      setState(() {
        _isRateLimited = true;
        _blockCountdown = rateResult.blockedForDisplay;
        _canResend = false;
        _error = null;
      });
      _startBlockTimer(until);
      return;
    }

    setState(() { _isResending = true; _error = null; });
    final result = await Fast2SmsService.sendOtp(phoneNumber: widget.phoneNumber);
    if (!mounted) return;

    if (result.success) {
      await OtpRateLimiter.recordSend(widget.phoneNumber);
      _pinController.clear();
      _startResendTimer();
      setState(() {
        _isResending = false;
        _activeOtp = result.otp!;
        if (rateResult.remaining == 0) {
          _error = '⚠️ This is your last OTP for 3 hours.';
        }
      });
    } else {
      setState(() {
        _error = result.errorMessage;
        _isResending = false;
      });
    }
  }

  // ── Navigation ──────────────────────────────────────────────────────────────

  Future<void> _navigateAfterAuth(AppProvider provider) async {
    Widget next;
    
    // Show a loading indicator dialog while we fetch the profile to prevent race conditions
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Color(0xFF1B6E3D)),
      ),
    );

    try {
      final authUser = SupabaseAuthService.currentUser;
      UserModel? supaUser = provider.currentUser;

      if (authUser != null) {
        // Fetch the fresh profile from Supabase to avoid race condition
        final freshProfile = await SupabaseService.instance.fetchUserProfile(authUser.id);
        if (freshProfile != null) {
          supaUser = freshProfile;
          // Synchronously cache the loaded user to the provider
          provider.currentUser = freshProfile;
        }
      }

      // Pop the loading dialog
      if (mounted) Navigator.pop(context);

      if (supaUser == null || !supaUser.isFullyOnboarded) {
        next = LegalAcceptanceScreen();
      } else {
        next = HomeScreen();
      }

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => next), (r) => false);
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      debugPrint("Error loading profile during OTP navigation: $e");
      
      // Fallback navigation in case of error
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => HomeScreen()), (r) => false);
      }
    }
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050E07),
      body: Stack(
        children: [
          // Background leaf pattern
          Positioned.fill(
            child: CustomPaint(painter: _LeafPatternPainter()),
          ),

          SafeArea(
            child: Column(
              children: [
                // ── Top bar ─────────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: Colors.white, size: 18),
                        ),
                      ),
                      const Spacer(),
                      Image.asset(
                        'assets/images/agroksha_logo.png',
                        width: 30, height: 30,
                        errorBuilder: (_, __, ___) => const Icon(Icons.eco, color: Colors.white, size: 30),
                      ),
                      const SizedBox(width: 8),
                      const Text('AGROKSHA AI',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900,
                          fontSize: 15, letterSpacing: 1.5)),
                    ],
                  ),
                ),

                const Spacer(flex: 1),

                // ── Main card ───────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Lock icon
                      Container(
                        width: 80, height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF2E9659), Color(0xFF1B6E3D)],
                            begin: Alignment.topLeft, end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(color: const Color(0xFF2E9659).withOpacity(0.4),
                              blurRadius: 20, offset: const Offset(0, 8)),
                          ],
                        ),
                        child: const Icon(Icons.verified_user_rounded,
                          color: Colors.white, size: 38),
                      ),
                      const SizedBox(height: 24),

                      const Text('OTP Verification',
                        style: TextStyle(color: Colors.white, fontSize: 26,
                          fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                      const SizedBox(height: 10),

                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: const TextStyle(fontSize: 14, color: Colors.white60, height: 1.5),
                          children: [
                            const TextSpan(text: 'Enter the 6-digit code sent to\n'),
                            TextSpan(text: widget.displayPhone,
                              style: const TextStyle(
                                color: Color(0xFF4DD68C),
                                fontWeight: FontWeight.w700, fontSize: 15)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // ── PIN input ────────────────────────────────────────────────
                AnimatedBuilder(
                  animation: _shakeAnim,
                  builder: (context, child) => Transform.translate(
                    offset: Offset(_shakeAnim.value * (_shakeCtrl.value < 0.5 ? -1 : 1), 0),
                    child: child,
                  ),
                  child: Pinput(
                    length: 6,
                    controller: _pinController,
                    focusNode: _focusNode,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    hapticFeedbackType: HapticFeedbackType.lightImpact,
                    onCompleted: _verifyOtp,
                    defaultPinTheme: PinTheme(
                      width: 52, height: 60,
                      textStyle: const TextStyle(
                        fontSize: 22, color: Colors.white, fontWeight: FontWeight.w700),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white24, width: 1.5),
                      ),
                    ),
                    focusedPinTheme: PinTheme(
                      width: 52, height: 60,
                      textStyle: const TextStyle(
                        fontSize: 22, color: Colors.white, fontWeight: FontWeight.w700),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2E9659).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF2E9659), width: 2),
                      ),
                    ),
                    submittedPinTheme: PinTheme(
                      width: 52, height: 60,
                      textStyle: const TextStyle(
                        fontSize: 22, color: Colors.white, fontWeight: FontWeight.w700),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2E9659).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF4DD68C), width: 1.5),
                      ),
                    ),
                    errorPinTheme: PinTheme(
                      width: 52, height: 60,
                      textStyle: const TextStyle(
                        fontSize: 22, color: Colors.redAccent, fontWeight: FontWeight.w700),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.redAccent, width: 2),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ── Error / Warning / Rate-limit banner ──────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      if (_isRateLimited) ...[
                        _buildBanner(
                          icon: '🔒',
                          title: 'OTP Limit Reached',
                          subtitle: 'Maximum 2 OTPs used. Try again in:',
                          detail: _blockCountdown,
                          color: const Color(0xFFFFF3CD),
                          border: const Color(0xFFFFB800),
                          textColor: const Color(0xFF7B4F00),
                          detailColor: const Color(0xFFD97706),
                        ),
                      ] else if (_error != null) ...[
                        _buildBanner(
                          icon: _error!.startsWith('⚠️') ? '⚠️' : '❌',
                          title: _error!.startsWith('⚠️') ? 'Warning' : 'Error',
                          subtitle: _error!.replaceFirst('⚠️ ', ''),
                          color: _error!.startsWith('⚠️')
                              ? const Color(0xFFFFF9E6)
                              : const Color(0xFFFFF0F0),
                          border: _error!.startsWith('⚠️')
                              ? const Color(0xFFFFB800)
                              : Colors.redAccent,
                          textColor: _error!.startsWith('⚠️')
                              ? const Color(0xFF7B4F00)
                              : Colors.red.shade800,
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // ── Verify button ────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isVerifying
                          ? null
                          : () => _verifyOtp(_pinController.text),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E9659),
                        disabledBackgroundColor: const Color(0xFF2E9659).withOpacity(0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: _isVerifying
                          ? const SizedBox(width: 24, height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2.5))
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Verify OTP',
                                  style: TextStyle(color: Colors.white,
                                    fontWeight: FontWeight.w800, fontSize: 16)),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward_rounded,
                                  color: Colors.white, size: 20),
                              ],
                            ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ── Resend row ───────────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Didn't receive code? ",
                      style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14),
                    ),
                    if (_isResending)
                      const SizedBox(
                        width: 16, height: 16,
                        child: CircularProgressIndicator(
                          color: Color(0xFF4DD68C), strokeWidth: 2))
                    else if (_isRateLimited)
                      Text('🔒 Locked • $_blockCountdown',
                        style: const TextStyle(
                          color: Color(0xFFFFB800), fontSize: 13, fontWeight: FontWeight.w700))
                    else if (_canResend)
                      GestureDetector(
                        onTap: _resendOtp,
                        child: const Text('Resend OTP',
                          style: TextStyle(
                            color: Color(0xFF4DD68C),
                            fontSize: 14, fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                            decorationColor: Color(0xFF4DD68C))),
                      )
                    else
                      Text(
                        'Resend in ${_resendSeconds}s',
                        style: const TextStyle(
                          color: Colors.deepOrange, fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),

                const Spacer(flex: 2),

                // ── Footer ───────────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.security_rounded,
                        size: 14, color: Colors.white.withOpacity(0.3)),
                      const SizedBox(width: 6),
                      Text('Secured by Fast2SMS & AGROKSHA AI',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.3), fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Full-screen loading overlay ─────────────────────────────────────
          if (_isVerifying)
            Container(
              color: Colors.black.withOpacity(0.4),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Color(0xFF4DD68C), strokeWidth: 3),
                    SizedBox(height: 16),
                    Text('Verifying OTP…',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ── Shared banner widget ─────────────────────────────────────────────────────

  Widget _buildBanner({
    required String icon,
    required String title,
    required String subtitle,
    String? detail,
    required Color color,
    required Color border,
    required Color textColor,
    Color? detailColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 13, color: textColor)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 12, color: textColor, height: 1.4)),
                if (detail != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.timer_outlined, size: 13, color: detailColor ?? textColor),
                      const SizedBox(width: 4),
                      Text(detail, style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13,
                        color: detailColor ?? textColor)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Custom background painter ────────────────────────────────────────────────

class _LeafPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2E9659).withOpacity(0.06)
      ..style = PaintingStyle.fill;

    // Draw subtle circular blobs for depth
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.15), 120, paint);
    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.7), 90, paint);

    final linePaint = Paint()
      ..color = const Color(0xFF2E9659).withOpacity(0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (var i = 0; i < 8; i++) {
      canvas.drawCircle(Offset(size.width / 2, size.height / 2),
        80.0 + i * 40, linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
