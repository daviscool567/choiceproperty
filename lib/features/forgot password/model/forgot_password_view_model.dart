import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ForgotPasswordViewModel extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  static const String baseUrl =
      'https://1stchoice-api-production.up.railway.app';

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _setSuccess(String? success) {
    _successMessage = success;
    notifyListeners();
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Step 1: Send OTP to email
  Future<bool> sendOTP({required String email}) async {
    _setLoading(true);
    _setError(null);
    _setSuccess(null);

    try {
      final url = Uri.parse('$baseUrl/auth/forgot-password');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email.trim().toLowerCase()}),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _setSuccess(data['message'] ?? 'OTP sent to your email!');
        return true;
      } else {
        _setError(
          data['message'] is List
              ? (data['message'] as List).join(", ")
              : data['message'] ?? 'Failed to send OTP',
        );
        return false;
      }
    } catch (e) {
      _setError('Network error. Please check your connection.');
      if (kDebugMode) print('Send OTP error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Step 2: Verify OTP
  Future<bool> verifyOTP({required String email, required String otp}) async {
    _setLoading(true);
    _setError(null);
    _setSuccess(null);

    try {
      final url = Uri.parse('$baseUrl/auth/verify-forgot-password-otp');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email.trim().toLowerCase(),
          'otp': otp.trim(),
        }),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _setSuccess(data['message'] ?? 'OTP verified successfully!');
        return true;
      } else {
        _setError(
          data['message'] is List
              ? (data['message'] as List).join(", ")
              : data['message'] ?? 'Invalid or expired OTP',
        );
        return false;
      }
    } catch (e) {
      _setError('Network error. Please try again.');
      if (kDebugMode) print('Verify OTP error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Step 3: Reset password (no OTP or token required)
  Future<bool> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    _setLoading(true);
    _setError(null);
    _setSuccess(null);

    try {
      final url = Uri.parse('$baseUrl/auth/reset-password');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email.trim().toLowerCase(),
          'newPassword': newPassword.trim(),
        }),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _setSuccess(
          data['message'] is String
              ? data['message']
              : (data['message'] as List).join(", "),
        );
        return true;
      } else {
        _setError(
          data['message'] is String
              ? data['message']
              : (data['message'] as List).join(", "),
        );
        return false;
      }
    } catch (e) {
      _setError('Network error. Please try again.');
      if (kDebugMode) print('Reset password error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Email validation
  bool validateEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email.trim());
  }

  // Password validation
  bool validatePassword(String password) {
    return password.length >= 6;
  }
}
