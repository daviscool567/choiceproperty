import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class OtpViewModel extends ChangeNotifier {
  bool _isVerifying = false;
  String? _errorMessage;
  bool _isSuccess = false;

  bool get isVerifying => _isVerifying;
  String? get errorMessage => _errorMessage;
  bool get isSuccess => _isSuccess;

  void _setVerifying(bool v) {
    _isVerifying = v;
    notifyListeners();
  }

  void _setError(String? e) {
    _errorMessage = e;
    notifyListeners();
  }

  void _setSuccess(bool s) {
    _isSuccess = s;
    notifyListeners();
  }

  Future<bool> verifyOtp({
    required String email,
    required String otpCode,
  }) async {
    _setVerifying(true);
    _setError(null);
    _setSuccess(false);

    try {
      final uri = Uri.parse(
        'https://1stchoice-api-production.up.railway.app/auth/verify-otp',
      );

      final body = {
        'email': email.trim().toLowerCase(), // Ensure proper format
        'otp': otpCode,
      };

      print('📤 Verifying OTP for email: $email');
      print('📤 OTP: $otpCode');
      print('📤 Request body: $body');

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(body),
      );

      final responseData = json.decode(response.body);
      print("✅ verifyOtp response status: ${response.statusCode}");
      print("✅ verifyOtp response: $responseData");

      if (response.statusCode == 200) {
        if (responseData['success'] == true) {
          _setSuccess(true);
          _setVerifying(false);
          return true;
        } else {
          String msg = responseData['message'] is String
              ? responseData['message']
              : (responseData['message'] is List
                    ? (responseData['message'] as List).join(', ')
                    : 'OTP verification failed');
          _setError(msg);
          _setVerifying(false);
          return false;
        }
      } else {
        // Handle validation errors
        if (responseData['message'] != null) {
          _setError(responseData['message'].toString());
        } else if (responseData['errors'] != null) {
          final errors = responseData['errors'] as List;
          _setError(
            errors.isNotEmpty ? errors.first.toString() : 'Verification failed',
          );
        } else {
          _setError('OTP verification failed: ${response.statusCode}');
        }
        _setVerifying(false);
        return false;
      }
    } catch (e) {
      print('❌ OTP verification error: $e');
      _setError('Network error. Please try again.');
      _setVerifying(false);
      return false;
    }
  }
}
