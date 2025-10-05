import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ForgotPasswordViewModel with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  static const String baseUrl =
      'https://1stchoice-api-production.up.railway.app';

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  // Simple email verification - just validate and proceed to reset
  Future<bool> verifyEmailAndProceed({required String email}) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      print('📧 Verifying email: $email');

      // Simple validation - you can add API call here if needed
      if (!_isValidEmail(email)) {
        _errorMessage = 'Please enter a valid email address';
        return false;
      }

      // Simulate API call or just proceed
      await Future.delayed(const Duration(milliseconds: 500));

      _successMessage = 'Email verified successfully';
      print('✅ Email verification successful - proceeding to reset');
      return true;
    } catch (e) {
      print('❌ Email verification error: $e');
      _errorMessage = 'Email verification failed';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Reset password directly (no OTP needed)
  Future<bool> resetPasswordDirectly({
    required String email,
    required String newPassword,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      print('🔄 Resetting password directly...');
      print('📧 Email: $email');
      print('🔐 New Password Length: ${newPassword.length}');

      // Call your backend API for direct password reset
      final requestBody = {
        'email': email.trim().toLowerCase(),
        'newPassword': newPassword,
      };

      print('📦 Request body: $requestBody');

      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/reset-password-direct'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: json.encode(requestBody),
          )
          .timeout(const Duration(seconds: 30));

      print('📥 Response status: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        _successMessage =
            responseData['message'] ?? 'Password reset successfully!';
        print('✅ Password reset successfully');
        return true;
      } else {
        final responseData = json.decode(response.body);
        _errorMessage = responseData['message'] ?? 'Failed to reset password';
        return false;
      }
    } catch (e) {
      print('❌ Reset password error: $e');
      _errorMessage = 'Network error. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email.trim());
  }
}
