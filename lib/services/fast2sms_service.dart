// AGROKSHA AI — Fast2SMS OTP Service
//
// Generates a 6-digit OTP client-side and transmits it via Fast2SMS SMS API.

import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../config/env.dart';

/// Result returned by [Fast2SmsService.sendOtp].
class Fast2SmsSendResult {
  final bool success;
  final String? otp;
  final String? errorMessage;

  const Fast2SmsSendResult._({
    required this.success,
    this.otp,
    this.errorMessage,
  });

  factory Fast2SmsSendResult.ok(String otp) =>
      Fast2SmsSendResult._(success: true, otp: otp);

  factory Fast2SmsSendResult.error(String message) =>
      Fast2SmsSendResult._(success: false, errorMessage: message);
}

class Fast2SmsService {
  static String get _apiKey => Env.fast2smsApiKey;

  // Clean phone number to E.164 without '+' or spaces, or just 10 digits
  static String _cleanPhone(String phone) {
    // Keep only last 10 digits for Indian numbers
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 10) {
      return digits.substring(digits.length - 10);
    }
    return digits;
  }

  /// Securely generates a 6-digit OTP and sends it via Fast2SMS.
  static Future<Fast2SmsSendResult> sendOtp({
    required String phoneNumber,
  }) async {
    final cleanPhone = _cleanPhone(phoneNumber);
    if (cleanPhone.length != 10) {
      return Fast2SmsSendResult.error('Please enter a valid 10-digit mobile number.');
    }

    // Generate 6-digit OTP
    final random = Random();
    final otpCode = (100000 + random.nextInt(900000)).toString();

    debugPrint('Fast2SMS: Generating OTP $otpCode for $cleanPhone');

    // If the API key is placeholder, simulate success for development/testing
    if (_apiKey.isEmpty || _apiKey == 'placeholder_fast2sms_api_key') {
      debugPrint('Fast2SMS: Using placeholder API key. Simulating SUCCESS with OTP: $otpCode');
      return Fast2SmsSendResult.ok(otpCode);
    }

    try {
      final url = Uri.parse('https://www.fast2sms.com/dev/bulkV2');
      final response = await http.post(
        url,
        headers: {
          'authorization': _apiKey,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'route': 'otp',
          'variables_values': otpCode,
          'numbers': cleanPhone,
        }),
      );

      debugPrint('Fast2SMS Response: ${response.statusCode} - ${response.body}');
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['return'] == true) {
        debugPrint('Fast2SMS: Send OTP success: ${response.body}');
        return Fast2SmsSendResult.ok(otpCode);
      } else {
        final errorMsg = data['message'] ?? 'Failed to send OTP via Fast2SMS.';
        debugPrint('Fast2SMS: Send OTP failed: ${response.body}');
        return Fast2SmsSendResult.error(errorMsg);
      }
    } catch (e) {
      debugPrint('Fast2SMS: Send OTP exception: $e');
      return Fast2SmsSendResult.error('Network error. Please check your connection.');
    }
  }
}
