import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ResendOtpViewModel extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    _successMessage = null;
    notifyListeners();
  }

  void _setSuccess(String? message) {
    _successMessage = message;
    _errorMessage = null;
    notifyListeners();
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Call backend to resend OTP
  Future<bool> resendOtp({required String email}) async {
    try {
      _setLoading(true);
      clearMessages();

      if (email.trim().isEmpty) {
        _setError("Email is required");
        return false;
      }

      final response = await http.post(
        Uri.parse(
          "https://1stchoice-api-production.up.railway.app/auth/resend-otp",
        ),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({"email": email.trim().toLowerCase()}),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final success = responseData['success'] ?? false;
        final message = responseData['message'] ?? "OTP resent successfully";

        if (success) {
          _setSuccess(message);
          return true;
        } else {
          _setError(message);
          return false;
        }
      } else {
        String errorMsg = "Failed to resend OTP. Please try again.";
        if (responseData is Map<String, dynamic>) {
          errorMsg = responseData['message'] ?? errorMsg;
        }
        _setError(errorMsg);
        return false;
      }
    } catch (e) {
      _setError("Network error. Please check your connection.");
      return false;
    } finally {
      _setLoading(false);
    }
  }
}
