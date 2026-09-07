import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../utils/app_provider.dart';
import '../services/otp_rate_limiter.dart';
import '../services/fast2sms_service.dart';
import 'home_screen.dart';
import 'location_setup_screen.dart';
import 'basic_details_screen.dart';
import 'otp_screen.dart';
import 'signup_screen.dart';
import '../services/supabase_auth_service.dart';
import '../services/supabase_service.dart';
import '../models/models.dart';
import 'package:truecaller_sdk/truecaller_sdk.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  int _currentTab = 0; // 0 for Mobile, 1 for Email

  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _otpSent = false;
  bool _isLoading = false;
  bool _obscurePassword = true;
  String _phoneNumber = '';
  
  // ── Resend countdown ──────────────────────────────────────────
  int _secondsRemaining = 45;
  Timer? _timer;
  bool _canResend = false;
  String? _errorMessage;

  // ── Consent State removed ─────────────────────────────────────────────
  // ── Rate-limit state ──────────────────────────────────────────
  /// True while the phone number is inside a rate-limit lockout.
  bool _isRateLimited = false;
  /// When the current lockout expires (null when not locked).
  DateTime? _blockedUntil;
  /// Live countdown ticker for the rate-limit banner.
  Timer? _blockTimer;
  /// Human-readable countdown shown in the banner.
  String _blockCountdown = '';

  StreamSubscription<TcSdkCallback>? _truecallerSubscription;

  @override
  void initState() {
    super.initState();
    // Pre-check rate-limit as soon as 10 digits are entered in the phone field.
    _phoneController.addListener(_onPhoneChanged);
    _initTruecaller();
  }

  void _initTruecaller() {
    debugPrint("Truecaller: Initializing stream listener...");
    _truecallerSubscription = TcSdk.streamCallbackData.listen((tcSdkCallback) {
      if (!mounted) return;
      debugPrint("Truecaller Stream Event: ${tcSdkCallback.result}");
      
      switch (tcSdkCallback.result) {
        case TcSdkCallbackResult.success:
          debugPrint("Truecaller Auth Code: ${tcSdkCallback.tcOAuthData?.authorizationCode}");
          _handleTruecallerSuccess(tcSdkCallback.profile?.phoneNumber ?? '');
          break;
        case TcSdkCallbackResult.failure:
          debugPrint("Truecaller error: ${tcSdkCallback.error?.code} - ${tcSdkCallback.error?.message}");
          setState(() {
            _isLoading = false;
            _errorMessage = 'Truecaller error: ${tcSdkCallback.error?.message ?? "Unknown error"}';
          });
          break;
        case TcSdkCallbackResult.verification:
          debugPrint("Truecaller verification required");
          setState(() {
            _isLoading = false;
            _errorMessage = 'Truecaller: Verification required';
          });
          break;
        case TcSdkCallbackResult.verifiedBefore:
          debugPrint("Truecaller verified before");
          _handleTruecallerSuccess(tcSdkCallback.profile?.phoneNumber ?? '');
          break;
        case TcSdkCallbackResult.exception:
          debugPrint("Truecaller exception: ${tcSdkCallback.exception?.code} - ${tcSdkCallback.exception?.message}");
          setState(() {
            _isLoading = false;
            _errorMessage = 'Truecaller exception: ${tcSdkCallback.exception?.message ?? "Unknown exception"}';
          });
          break;
        default:
          debugPrint("Truecaller unhandled callback result: ${tcSdkCallback.result}");
          setState(() {
            _isLoading = false;
          });
          break;
      }
    }, onError: (err) {
      debugPrint("Truecaller Stream error: $err");
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Truecaller Stream error: $err';
        });
      }
    });

    try {
      debugPrint("Truecaller: Calling initializeSDK...");
      TcSdk.initializeSDK(sdkOption: TcSdkOptions.OPTION_VERIFY_ONLY_TC_USERS).then((_) {
        debugPrint("Truecaller: SDK initialization future completed successfully.");
      }).catchError((err) {
        debugPrint("Truecaller: SDK initialization future caught error: $err");
      });
    } catch (e) {
      debugPrint("Truecaller Init Exception: $e");
      if (mounted) {
        setState(() {
          _errorMessage = "Truecaller Init Exception: $e";
        });
      }
    }
  }

  Future<void> _handleTruecallerSuccess(String phoneNumber) async {
    if (phoneNumber.isEmpty) {
      setState(() => _errorMessage = 'Truecaller did not return a verified phone number.');
      return;
    }
    setState(() { _isLoading = true; _errorMessage = null; });
    try {
      final provider = context.read<AppProvider>();
      // Use the new deterministic Phone Auth Bridge
      final success = await provider.signInOrSignUpWithPhone(phoneNumber);
      if (!mounted) return;
      if (success) {
        _navigateBasedOnUserState(provider, loginType: 'mobile');
      } else {
        throw 'Failed to create session.';
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Called every time the phone field changes.
  /// When the number reaches 10 digits, check existing lockout from prefs.
  Future<void> _onPhoneChanged() async {
    final digits = _phoneController.text.trim();
    if (digits.length == 10 && int.tryParse(digits) != null) {
      final fullPhone = '+91$digits';
      final remaining = await OtpRateLimiter.lockoutRemaining(fullPhone);
      if (!mounted) return;
      if (remaining > Duration.zero) {
        final until = DateTime.now().add(remaining);
        setState(() {
          _isRateLimited = true;
          _blockedUntil = until;
        });
        _startBlockCountdown(until);
      } else {
        // Clear previous lockout state if it has expired.
        if (_isRateLimited) {
          setState(() {
            _isRateLimited = false;
            _blockedUntil = null;
            _blockCountdown = '';
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _timer?.cancel();
    _blockTimer?.cancel();
    _truecallerSubscription?.cancel();
    super.dispose();
  }

  // ── Rate-limit countdown ticker ───────────────────────────────
  void _startBlockCountdown(DateTime until) {
    _blockTimer?.cancel();
    _blockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final rem = until.difference(DateTime.now());
      if (rem <= Duration.zero) {
        setState(() {
          _isRateLimited = false;
          _blockedUntil = null;
          _blockCountdown = '';
        });
        _blockTimer?.cancel();
        return;
      }
      setState(() {
        final h = rem.inHours;
        final m = rem.inMinutes.remainder(60);
        final s = rem.inSeconds.remainder(60);
        if (h > 0) {
          _blockCountdown = '${h}h ${m}m ${s}s';
        } else if (m > 0) {
          _blockCountdown = '${m}m ${s}s';
        } else {
          _blockCountdown = '${s}s';
        }
      });
    });
  }

  void _startTimer() {
    setState(() {
      _secondsRemaining = 45;
      _canResend = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsRemaining == 0) {
        setState(() {
          _canResend = true;
          timer.cancel();
        });
      } else {
        setState(() {
          _secondsRemaining--;
        });
      }
    });
  }

  // ── Phone / OTP methods ──────────────────────────────────────
  Future<void> _handleSendOtp() async {
    if (_isRateLimited) return;
    FocusScope.of(context).unfocus();
    final phone = _phoneController.text.trim();
    if (phone.length != 10 || int.tryParse(phone) == null) {
      setState(() => _errorMessage = 'Please enter a valid 10-digit mobile number');
      return;
    }

    final fullPhone = '+91$phone';

    // ── Rate-limit check ──────────────────────────────────────────
    final rateResult = await OtpRateLimiter.checkCanSend(fullPhone);
    if (rateResult.isBlocked) {
      setState(() {
        _isRateLimited = true;
        _blockedUntil = rateResult.blockedUntil;
        _blockCountdown = rateResult.blockedForDisplay;
        _errorMessage = null;
      });
      _startBlockCountdown(rateResult.blockedUntil!);
      return;
    }
    // ─────────────────────────────────────────────────────────────

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _isRateLimited = false;
      _phoneNumber = fullPhone;
    });

    try {
      // Use Fast2SMS for phone OTP.
      final result = await Fast2SmsService.sendOtp(phoneNumber: _phoneNumber);
      if (!mounted) return;

      if (result.success) {
        // Record the send for rate limiting.
        await OtpRateLimiter.recordSend(_phoneNumber);
        if (!mounted) return;

        // Show last-OTP warning before navigating away.
        if (rateResult.remaining == 0) {
          setState(() => _errorMessage = '⚠️ This is your last OTP for 3 hours.');
          await Future.delayed(const Duration(milliseconds: 1200));
          if (!mounted) return;
        }

        // Navigate to dedicated OTP screen.
        final displayPhone = '+91 ${_phoneController.text.trim().replaceAllMapped(
          RegExp(r'(\d{5})(\d{5})'), (m) => '${m[1]} ${m[2]}')}'; 
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => OtpScreen(
            phoneNumber: _phoneNumber,
            displayPhone: displayPhone,
            sentOtp: result.otp!,
          ),
        ));
      } else {
        setState(() => _errorMessage = result.errorMessage ?? 'Failed to send OTP.');
      }
    } catch (e) {
      setState(() => _errorMessage = e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleVerifyOtp() async {
    FocusScope.of(context).unfocus();
    final code = _otpController.text.trim();
    if (code.length != 6 || int.tryParse(code) == null) {
      setState(() => _errorMessage = 'Please enter the 6-digit OTP');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final provider = context.read<AppProvider>();
      final success = await provider.verifyPhoneOtp(
        phoneNumber: _phoneNumber,
        token: code,
      );
      if (!mounted) return;
      if (success) {
        _navigateBasedOnUserState(provider, loginType: 'mobile');
      } else {
        throw 'Invalid OTP.';
      }
    } catch (e) {
      setState(() => _errorMessage = e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- Methods for Email/Google ---
  Future<void> _handleEmailLogin() async {
    final email = _emailController.text.trim();
    final pass = _passwordController.text;
    if (email.isEmpty || pass.isEmpty) {
      setState(() => _errorMessage = 'Enter your email and password');
      return;
    }
    setState(() { _isLoading = true; _errorMessage = null; });
    try {
      final provider = context.read<AppProvider>();
      final success = await provider.signInWithEmail(email: email, password: pass);
      if (!mounted) return;
      if (success) _navigateBasedOnUserState(provider, loginType: 'email');
      else setState(() => _errorMessage = 'Login failed. Check credentials.');
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() { _isLoading = true; _errorMessage = null; });
    try {
      final provider = context.read<AppProvider>();
      final success = await provider.signInWithGoogle();
      if (!mounted) return;
      if (success) _navigateBasedOnUserState(provider, loginType: 'google');
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Routes user to the correct next screen based on onboarding state.
  /// [loginType]: 'mobile', 'email', 'google' — used to decide if mobile must be collected.
  Future<void> _navigateBasedOnUserState(AppProvider provider, {String loginType = 'mobile', bool isGuest = false}) async {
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
      final supaUser = SupabaseAuthService.currentUser;
      UserModel? user = provider.currentUser;

      if (supaUser != null) {
        // Fetch the fresh profile from Supabase to avoid race condition
        final freshProfile = await SupabaseService.instance.fetchUserProfile(supaUser.id);
        if (freshProfile != null) {
          user = freshProfile;
          // Synchronously cache the loaded user to the provider
          provider.currentUser = freshProfile;
        }
      }

      // Pop the loading dialog
      if (mounted) Navigator.pop(context);

      if (isGuest) {
        next = provider.hasLocation ? HomeScreen() : const LocationSetupScreen(isFirstLaunch: true);
      } else if (user != null && user.isFullyOnboarded) {
        // Onboarding complete — go directly to Dashboard
        next = HomeScreen();
      } else {
        // Needs onboarding — go to Step 1, pass requiresMobile if not mobile login
        final requiresMobile = (loginType == 'email' || loginType == 'google');
        next = BasicDetailsScreen(requiresMobile: requiresMobile);
      }

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => next), (route) => false);
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      debugPrint("Error loading profile during login: $e");
      
      // Fallback navigation in case of error
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => HomeScreen()), (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Image Section
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.38,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/farm_bg.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                  // Gradient overlay to make logo pop if needed
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.1),
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.3),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Overlapping Card Section
            Transform.translate(
              offset: const Offset(0, -40),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Custom Tab Switcher
                      _buildTabSwitcher(),
                      const SizedBox(height: 32),
                      
                      // ── Rate-limit lockout banner ───────────────────────
                      if (_isRateLimited && _blockedUntil != null) ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3CD),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFFFB800), width: 1.5),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('🔒', style: TextStyle(fontSize: 22)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('OTP Limit Reached',
                                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF7B4F00))),
                                    const SizedBox(height: 4),
                                    Text(
                                      'You have used the maximum 2 OTPs allowed.\n'
                                      'Please try again after the lockout expires.',
                                      style: const TextStyle(fontSize: 12, color: Color(0xFF7B4F00), height: 1.4),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(Icons.timer_outlined, size: 14, color: Color(0xFF7B4F00)),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Unlocks in: $_blockCountdown',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                            color: Color(0xFFD97706),
                                            fontFeatures: [FontFeature.tabularFigures()],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // ── Regular error message ────────────────────────────
                      if (_errorMessage != null && !_isRateLimited) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: _errorMessage!.startsWith('⚠️')
                                ? Colors.orange.shade50
                                : Colors.red.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _errorMessage!.startsWith('⚠️')
                                  ? Colors.orange.shade300
                                  : Colors.red.shade200,
                            ),
                          ),
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(
                              color: _errorMessage!.startsWith('⚠️')
                                  ? Colors.orange.shade800
                                  : Colors.red.shade800,
                              fontSize: 13,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Form Content
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _currentTab == 0 ? _buildMobileView() : _buildEmailView(),
                      ),
                      
                      const SizedBox(height: 24),
                      // Consent Checkboxes Removed
                      
                      const SizedBox(height: 32),
                      
                      // Divider
                      Row(
                        children: [
                          const Expanded(child: Divider(color: Color(0xFFE0E0E0))),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: [
                                Icon(Icons.eco, color: AppColors.accent, size: 16),
                                const SizedBox(width: 8),
                                const Text('OR CONTINUE WITH', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w600)),
                                const SizedBox(width: 8),
                                Icon(Icons.eco, color: AppColors.accent, size: 16),
                              ],
                            ),
                          ),
                          const Expanded(child: Divider(color: Color(0xFFE0E0E0))),
                        ],
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Google Button
                      Container(
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: Colors.grey.shade300),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                                                  child: InkWell(
                            borderRadius: BorderRadius.circular(28),
                            onTap: _isLoading ? null : _handleGoogleSignIn,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.network('https://www.gstatic.com/images/branding/product/2x/googleg_64dp.png', height: 24),
                                const SizedBox(width: 12),
                                const Text('Continue with Google', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Sign Up Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Don't have an account? ", style: TextStyle(color: Colors.black54, fontSize: 14)),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupScreen()));
                            },
                            child: const Text("Sign Up →", style: TextStyle(color: AppColors.primary, fontSize: 14, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Feature Icons Row
                      _buildFeaturesRow(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabSwitcher() {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() { _currentTab = 0; _errorMessage = null; }),
              child: Container(
                decoration: BoxDecoration(
                  color: _currentTab == 0 ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.phone_rounded, color: _currentTab == 0 ? Colors.white : Colors.black54, size: 20),
                      const SizedBox(width: 8),
                      Text('Mobile Number', style: TextStyle(color: _currentTab == 0 ? Colors.white : Colors.black54, fontWeight: FontWeight.w600, fontSize: 15)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() { _currentTab = 1; _errorMessage = null; }),
              child: Container(
                decoration: BoxDecoration(
                  color: _currentTab == 1 ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.email_outlined, color: _currentTab == 1 ? Colors.white : Colors.black54, size: 20),
                      const SizedBox(width: 8),
                      Text('Email', style: TextStyle(color: _currentTab == 1 ? Colors.white : Colors.black54, fontWeight: FontWeight.w600, fontSize: 15)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileView() {
    return Column(
      key: const ValueKey('mobile_view'),
      children: [
        const Text(
          '1-Tap Login with Truecaller',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        const Text(
          'Fast and secure phone verification.',
          style: TextStyle(fontSize: 13, color: Colors.grey),
        ),
        const SizedBox(height: 20),
        
        // Truecaller Button
        _buildGradientButton(
          text: 'Verify with Truecaller',
          icon: Icons.verified_user,
          gradient: AppColors.loginButtonGradient,
          onPressed: _isLoading ? null : () async {
            setState(() { _isLoading = true; _errorMessage = null; });
            try {
              debugPrint("Truecaller: Checking isOAuthFlowUsable...");
              final isUsable = await TcSdk.isOAuthFlowUsable;
              debugPrint("Truecaller: isOAuthFlowUsable = $isUsable");
              
              if (isUsable != true) {
                throw "Truecaller App is not installed or configured on this device. Please enter your phone number below for SMS OTP login.";
              }
              
              debugPrint("Truecaller: Generating random code verifier...");
              final codeVerifier = await TcSdk.generateRandomCodeVerifier;
              debugPrint("Truecaller: codeVerifier = $codeVerifier");
              
              if (codeVerifier == null) {
                throw "Could not generate Truecaller code verifier.";
              }
              
              debugPrint("Truecaller: Generating code challenge...");
              final codeChallenge = await TcSdk.generateCodeChallenge(codeVerifier);
              debugPrint("Truecaller: codeChallenge = $codeChallenge");
              
              if (codeChallenge == null) {
                throw "Could not generate Truecaller code challenge.";
              }
              
              debugPrint("Truecaller: Setting configuration parameters...");
              // We do NOT await these calls because their Kotlin side does not return success,
              // which would cause the Dart futures to hang indefinitely.
              unawaited(TcSdk.setCodeChallenge(codeChallenge));
              unawaited(TcSdk.setOAuthState("state123"));
              unawaited(TcSdk.setOAuthScopes(["profile", "phone", "openid"]));
              
              debugPrint("Truecaller: Triggering getAuthorizationCode...");
              unawaited(TcSdk.getAuthorizationCode);
              
              debugPrint("Truecaller: Dispatched getAuthorizationCode successfully.");
              
              // Reset loading state so the rest of the UI (like Email/Google login) remains active
              if (mounted) {
                setState(() {
                  _isLoading = false;
                });
              }
            } catch (e) {
              debugPrint("Truecaller Button Error: $e");
              if (mounted) {
                setState(() { 
                  _isLoading = false; 
                  _errorMessage = e.toString().replaceAll('Exception: ', ''); 
                });
              }
            }
          },
        ),
        
        const SizedBox(height: 24),
        
        // OR Divider
        Row(
          children: [
            const Expanded(child: Divider(color: Color(0xFFE0E0E0))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'OR LOGIN VIA SMS OTP',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5),
              ),
            ),
            const Expanded(child: Divider(color: Color(0xFFE0E0E0))),
          ],
        ),
        
        const SizedBox(height: 24),

        // Phone Number Input Field
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Text(
                '+91',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 12),
              Container(width: 1, height: 24, color: Colors.grey.shade300),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  decoration: const InputDecoration(
                    counterText: '',
                    labelText: 'Mobile Number',
                    labelStyle: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
                    hintText: 'Enter 10-digit number',
                    hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 20),

        // Send OTP Button
        _buildGradientButton(
          text: 'Send OTP',
          suffixIcon: Icons.arrow_forward,
          gradient: AppColors.loginButtonGradient,
          onPressed: _isLoading ? null : _handleSendOtp,
        ),
      ],
    );
  }

  Widget _buildEmailView() {
    return Column(
      key: const ValueKey('email_view'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: const TextSpan(
            text: 'Login with ',
            style: TextStyle(color: Colors.black87, fontSize: 24, fontWeight: FontWeight.w800),
            children: [
              TextSpan(text: 'Email ', style: TextStyle(color: AppColors.primary)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        const Text('Welcome back! Please login to continue', style: TextStyle(color: Colors.grey, fontSize: 14)),
        const SizedBox(height: 24),
        
        // Email Field
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Icon(Icons.email_outlined, color: AppColors.primary.withValues(alpha: 0.7)),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    labelStyle: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
                    hintText: 'Enter your email address',
                    hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Password Field
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Icon(Icons.lock_outline, color: AppColors.primary.withValues(alpha: 0.7)),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    labelStyle: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
                    hintText: 'Enter your password',
                    hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              IconButton(
                icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.grey),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {},
            child: const Text('Forgot Password?', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(height: 12),
        
        // Login Button
        _buildGradientButton(
          text: 'Login',
          suffixIcon: Icons.arrow_forward,
          gradient: AppColors.loginButtonGradient,
          onPressed: _isLoading ? null : _handleEmailLogin,
        ),
      ],
    );
  }

  Widget _buildGradientButton({required String text, IconData? icon, IconData? suffixIcon, required Gradient gradient, VoidCallback? onPressed}) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        gradient: onPressed == null ? null : gradient,
        color: onPressed == null ? Colors.grey.shade300 : null,
        borderRadius: BorderRadius.circular(28),
        boxShadow: onPressed == null ? [] : [
          BoxShadow(color: (gradient.colors.first as Color).withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 6)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[Icon(icon, color: Colors.white, size: 20), const SizedBox(width: 8)],
                Text(text, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                if (suffixIcon != null) ...[const Spacer(), Container(padding: const EdgeInsets.all(4), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: Icon(suffixIcon, color: AppColors.primary, size: 16))],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturesRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildFeatureIcon(Icons.eco, 'Smart Advisory', 'AI Powered Solutions', Colors.green),
        _buildFeatureIcon(Icons.cloud_queue, 'Weather Updates', 'Real-time Forecast', Colors.orange),
        _buildFeatureIcon(Icons.bar_chart, 'Market Prices', 'Latest Market Trends', Colors.blue),
        _buildFeatureIcon(Icons.agriculture, 'Better Farming', 'Higher Productivity', Colors.purple),
      ],
    );
  }

  Widget _buildFeatureIcon(IconData icon, String title, String subtitle, Color color) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87), textAlign: TextAlign.center, maxLines: 1),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(fontSize: 8, color: Colors.grey), textAlign: TextAlign.center, maxLines: 2),
        ],
      ),
    );
  }
}
