// AGROKSHA AI — OTP Rate Limiter Service
//
// Rules:
//   • Max 2 OTPs per phone number per reset window.
//   • First limit window: 3 hours (resets after 3 hrs).
//   • If a 2nd rate-limit event occurs within the same phone session,
//     the next lockout is 24 hours.
//   • All state persisted via SharedPreferences so it survives app restart.

import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class OtpRateLimiter {
  // ─── SharedPreferences key prefixes ────────────────────────────────────────
  static const String _keyCount    = 'otp_count_';      // int — OTPs sent this window
  static const String _keyWindowStart = 'otp_ws_';      // int — window start epoch ms
  static const String _keyViolations  = 'otp_viol_';    // int — how many times rate-limited
  static const String _keyLockedUntil  = 'otp_lock_';   // int — locked-until epoch ms

  // ─── Policy constants ──────────────────────────────────────────────────────
  static const int _maxOtps = 2;
  static const Duration _firstWindow   = Duration(hours: 3);
  static const Duration _secondWindow  = Duration(hours: 24);

  // ─── Helpers ───────────────────────────────────────────────────────────────

  /// Normalises the phone to use as a prefs key (strips `+` and spaces).
  static String _key(String suffix, String phone) =>
      '$suffix${phone.replaceAll(RegExp(r'[^0-9]'), '')}';

  // ─── Public API ────────────────────────────────────────────────────────────

  /// Call this BEFORE sending an OTP.
  /// Returns [OtpRateStatus.allowed] when the send is permitted.
  /// Returns [OtpRateStatus.blocked] with [OtpRateResult.blockedUntil] set when not.
  static Future<OtpRateResult> checkCanSend(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;

    final lockedUntilMs = prefs.getInt(_key(_keyLockedUntil, phone)) ?? 0;
    if (lockedUntilMs > now) {
      // Still inside a lockout window.
      final blockedUntil = DateTime.fromMillisecondsSinceEpoch(lockedUntilMs);
      return OtpRateResult.blocked(blockedUntil: blockedUntil);
    }

    // Either never locked, or lockout has expired — check the send window.
    final windowStartMs = prefs.getInt(_key(_keyWindowStart, phone)) ?? 0;
    final windowStart = DateTime.fromMillisecondsSinceEpoch(windowStartMs);
    final violations  = prefs.getInt(_key(_keyViolations, phone)) ?? 0;
    final window = violations >= 1 ? _secondWindow : _firstWindow;

    // Reset window if it has expired.
    if (windowStartMs == 0 || DateTime.now().difference(windowStart) >= window) {
      await _resetWindow(prefs, phone);
      return OtpRateResult.allowed(remaining: _maxOtps - 1);
    }

    // Inside active window — check count.
    final count = prefs.getInt(_key(_keyCount, phone)) ?? 0;
    if (count >= _maxOtps) {
      // Enforce a new lockout.
      final newViolations = violations + 1;
      final lockDuration  = newViolations >= 2 ? _secondWindow : _firstWindow;
      final lockedUntil   = DateTime.now().add(lockDuration);
      await prefs.setInt(_key(_keyLockedUntil, phone), lockedUntil.millisecondsSinceEpoch);
      await prefs.setInt(_key(_keyViolations, phone), newViolations);
      debugPrint('OtpRateLimiter: blocked $phone until $lockedUntil (violation #$newViolations)');
      return OtpRateResult.blocked(blockedUntil: lockedUntil);
    }

    return OtpRateResult.allowed(remaining: _maxOtps - count - 1);
  }

  /// Call this AFTER an OTP is successfully dispatched.
  static Future<void> recordSend(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    final now   = DateTime.now().millisecondsSinceEpoch;

    final windowStartMs = prefs.getInt(_key(_keyWindowStart, phone)) ?? 0;
    if (windowStartMs == 0) {
      // Start a fresh window.
      await prefs.setInt(_key(_keyWindowStart, phone), now);
    }

    final count = prefs.getInt(_key(_keyCount, phone)) ?? 0;
    await prefs.setInt(_key(_keyCount, phone), count + 1);
    debugPrint('OtpRateLimiter: recorded send for $phone — count now ${count + 1}');
  }

  /// Returns how much time remains in a lockout for [phone].
  /// Returns [Duration.zero] if not currently locked.
  static Future<Duration> lockoutRemaining(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    final now   = DateTime.now().millisecondsSinceEpoch;
    final lockedUntilMs = prefs.getInt(_key(_keyLockedUntil, phone)) ?? 0;
    if (lockedUntilMs <= now) return Duration.zero;
    return Duration(milliseconds: lockedUntilMs - now);
  }

  /// DEBUG / support tool — clears all rate-limit data for a phone.
  static Future<void> clearForPhone(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(_keyCount, phone));
    await prefs.remove(_key(_keyWindowStart, phone));
    await prefs.remove(_key(_keyViolations, phone));
    await prefs.remove(_key(_keyLockedUntil, phone));
    debugPrint('OtpRateLimiter: cleared all limits for $phone');
  }

  // ─── Private helpers ───────────────────────────────────────────────────────
  static Future<void> _resetWindow(SharedPreferences prefs, String phone) async {
    await prefs.remove(_key(_keyCount, phone));
    await prefs.remove(_key(_keyWindowStart, phone));
    // NOTE: violations & lockedUntil are intentionally NOT reset here —
    // they persist across windows to track repeat offenders.
    debugPrint('OtpRateLimiter: window reset for $phone');
  }
}

// ─── Result model ─────────────────────────────────────────────────────────────

enum OtpRateStatus { allowed, blocked }

class OtpRateResult {
  final OtpRateStatus status;

  /// How many more OTPs can be sent before hitting the limit.
  /// Only meaningful when [status] == [OtpRateStatus.allowed].
  final int remaining;

  /// When the lockout expires.
  /// Only meaningful when [status] == [OtpRateStatus.blocked].
  final DateTime? blockedUntil;

  const OtpRateResult._({
    required this.status,
    this.remaining = 0,
    this.blockedUntil,
  });

  factory OtpRateResult.allowed({required int remaining}) =>
      OtpRateResult._(status: OtpRateStatus.allowed, remaining: remaining);

  factory OtpRateResult.blocked({required DateTime blockedUntil}) =>
      OtpRateResult._(status: OtpRateStatus.blocked, blockedUntil: blockedUntil);

  bool get isBlocked => status == OtpRateStatus.blocked;

  /// Human-readable countdown string, e.g. "2h 15m" or "45m 30s".
  String get blockedForDisplay {
    if (blockedUntil == null) return '';
    final remaining = blockedUntil!.difference(DateTime.now());
    if (remaining <= Duration.zero) return 'a moment';
    final h = remaining.inHours;
    final m = remaining.inMinutes.remainder(60);
    final s = remaining.inSeconds.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    if (m > 0) return '${m}m ${s}s';
    return '${s}s';
  }
}
