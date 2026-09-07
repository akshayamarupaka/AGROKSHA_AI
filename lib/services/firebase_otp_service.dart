// AGROKSHA AI — Firebase Phone OTP Service
//
// Uses Firebase Auth for phone number verification (OTP).
// After successful verification, syncs session to Supabase profile table.

import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Result returned by [FirebaseOtpService.sendOtp].
class OtpSendResult {
  final bool success;
  final String? verificationId;
  final int? forceResendingToken;
  final String? errorMessage;

  const OtpSendResult._({
    required this.success,
    this.verificationId,
    this.forceResendingToken,
    this.errorMessage,
  });

  factory OtpSendResult.ok({
    required String verificationId,
    int? forceResendingToken,
  }) =>
      OtpSendResult._(
        success: true,
        verificationId: verificationId,
        forceResendingToken: forceResendingToken,
      );

  factory OtpSendResult.error(String message) =>
      OtpSendResult._(success: false, errorMessage: message);
}

/// Result returned by [FirebaseOtpService.verifyOtp].
class OtpVerifyResult {
  final bool success;
  final UserCredential? credential;
  final String? phoneNumber;
  final String? errorMessage;

  const OtpVerifyResult._({
    required this.success,
    this.credential,
    this.phoneNumber,
    this.errorMessage,
  });

  factory OtpVerifyResult.ok(UserCredential cred, String phone) =>
      OtpVerifyResult._(success: true, credential: cred, phoneNumber: phone);

  factory OtpVerifyResult.error(String message) =>
      OtpVerifyResult._(success: false, errorMessage: message);
}

class FirebaseOtpService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // ── Current verification session ────────────────────────────────────────────
  static String? _verificationId;
  static int? _resendToken;
  static String? _pendingPhone;

  static String? get pendingPhone => _pendingPhone;
  static User? get currentUser => _auth.currentUser;
  static bool get isLoggedIn => _auth.currentUser != null;

  // ── Stream of auth state changes ─────────────────────────────────────────────
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Send OTP ────────────────────────────────────────────────────────────────

  /// Sends OTP to [phoneNumber] (must be in E.164 format, e.g. +919876543210).
  ///
  /// Returns an [OtpSendResult] — if [success] is true, proceed to OTP entry.
  /// Pass [resendToken] from a previous send to force-resend without recaptcha.
  static Future<OtpSendResult> sendOtp({
    required String phoneNumber,
    int? resendToken,
  }) async {
    final completer = Completer<OtpSendResult>();

    try {
      _pendingPhone = phoneNumber;

      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        forceResendingToken: resendToken,
        timeout: const Duration(seconds: 120),

        // ── Auto-retrieval (Android SMS listener) ────────────────────────────
        // Called when Android auto-reads the SMS — no manual entry needed.
        verificationCompleted: (PhoneAuthCredential credential) async {
          debugPrint('FirebaseOTP: Auto-retrieved credential for $phoneNumber');
          // Sign in automatically; the UI will react via authStateChanges stream.
          try {
            await _auth.signInWithCredential(credential);
          } catch (e) {
            debugPrint('FirebaseOTP: Auto sign-in failed: $e');
          }
        },

        // ── Verification code sent ───────────────────────────────────────────
        codeSent: (String verificationId, int? token) {
          debugPrint('FirebaseOTP: OTP sent to $phoneNumber, vId=$verificationId');
          _verificationId = verificationId;
          _resendToken = token;
          if (!completer.isCompleted) {
            completer.complete(
              OtpSendResult.ok(verificationId: verificationId, forceResendingToken: token));
          }
        },

        // ── Failed ─────────────────────────────────────────────────────────
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('FirebaseOTP: Verification failed: ${e.code} — ${e.message}');
          final msg = _friendlyError(e);
          if (!completer.isCompleted) {
            completer.complete(OtpSendResult.error(msg));
          }
        },

        // ── Code auto-retrieved timeout ──────────────────────────────────────
        codeAutoRetrievalTimeout: (String verificationId) {
          debugPrint('FirebaseOTP: Auto-retrieval timeout for $phoneNumber');
          _verificationId = verificationId;
          // Don't complete here — codeSent already did, this is just a fallback update.
        },
      );
    } catch (e) {
      debugPrint('FirebaseOTP: sendOtp exception: $e');
      if (!completer.isCompleted) {
        completer.complete(OtpSendResult.error('Failed to send OTP. Please try again.'));
      }
    }

    return completer.future;
  }

  // ── Verify OTP ──────────────────────────────────────────────────────────────

  /// Verifies the [otp] entered by the user against the last sent verification ID.
  static Future<OtpVerifyResult> verifyOtp({
    required String otp,
    String? verificationId,
  }) async {
    final vid = verificationId ?? _verificationId;
    if (vid == null) {
      return OtpVerifyResult.error('Session expired. Please request a new OTP.');
    }

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: vid,
        smsCode: otp,
      );
      final result = await _auth.signInWithCredential(credential);
      debugPrint('FirebaseOTP: Verified successfully. UID=${result.user?.uid}');
      return OtpVerifyResult.ok(result, _pendingPhone ?? '');
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseOTP: verifyOtp error: ${e.code}');
      return OtpVerifyResult.error(_friendlyError(e));
    } catch (e) {
      return OtpVerifyResult.error('Verification failed. Please try again.');
    }
  }

  // ── Resend OTP ──────────────────────────────────────────────────────────────

  /// Resends OTP to the same phone using the stored resend token.
  static Future<OtpSendResult> resendOtp({required String phoneNumber}) =>
      sendOtp(phoneNumber: phoneNumber, resendToken: _resendToken);

  // ── Sign out ─────────────────────────────────────────────────────────────────

  static Future<void> signOut() async {
    await _auth.signOut();
    _verificationId = null;
    _resendToken = null;
    _pendingPhone = null;
    debugPrint('FirebaseOTP: Signed out');
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  static String _friendlyError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-phone-number':
        return 'Invalid phone number. Please check and try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a few minutes and try again.';
      case 'invalid-verification-code':
        return 'Incorrect OTP. Please check the code and try again.';
      case 'session-expired':
        return 'OTP has expired. Please request a new one.';
      case 'quota-exceeded':
        return 'SMS quota exceeded. Please try again later.';
      case 'network-request-failed':
        return 'No internet connection. Please check your network.';
      case 'missing-phone-number':
        return 'Phone number is required.';
      case 'captcha-check-failed':
        return 'Security check failed. Please try again.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
