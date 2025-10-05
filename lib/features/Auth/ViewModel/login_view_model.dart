import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../servics/app_perferences.dart';

class LoginViewModel extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  String? _token;
  Map<String, dynamic>? _user;
  bool _isInitialized = false;
  bool _isDisposed = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  String? get token => _token;
  Map<String, dynamic>? get user => _user;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;
  bool get isInitialized => _isInitialized;

  String? get userName => _user?['fullName'] ?? _user?['username'];
  String? get userEmail => _user?['email'];

  static const String baseUrl =
      'https://1stchoice-api-production.up.railway.app';

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _safeNotifyListeners() {
    if (!_isDisposed && hasListeners) notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    _safeNotifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    _safeNotifyListeners();
  }

  void _setSuccess(String? success) {
    _successMessage = success;
    _safeNotifyListeners();
  }

  /// ✅ NEW: clear only error message
  void clearError() {
    _errorMessage = null;
    _safeNotifyListeners();
  }

  /// ✅ Clears both error and success messages
  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    _safeNotifyListeners();
  }

  /// ✅ LOGIN METHOD
  Future<bool> login({required String email, required String password}) async {
    try {
      _setLoading(true);
      _setError(null);
      _setSuccess(null);

      if (email.trim().isEmpty) {
        _setError('Email is required');
        return false;
      }
      if (password.isEmpty) {
        _setError('Password is required');
        return false;
      }
      if (!validateEmail(email)) {
        _setError('Please enter a valid email address');
        return false;
      }

      final body = json.encode({
        'email': email.trim().toLowerCase(),
        'password': password,
      });

      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = responseData['data'];
        _token = data?['tokens']?['accessToken'];
        _user = data?['user'];

        if (_token == null || _token!.isEmpty) {
          _setError('Token not found in response.');
          return false;
        }

        await AppPreferences.saveLoginState(
          token: _token!,
          userData: _user ?? {},
        );

        _setSuccess('Login successful!');
        _isInitialized = true;
        _safeNotifyListeners();
        return true;
      } else {
        final errorMsg =
            responseData['message'] ??
            responseData['error'] ??
            'Login failed. Please try again.';
        _setError(errorMsg);
        return false;
      }
    } catch (e, stack) {
      if (kDebugMode) print('❌ Login error: $e\n$stack');
      _setError('Network or server error. Please try again.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// ✅ LOGOUT METHOD
  Future<void> logout() async {
    try {
      await AppPreferences.clearLoginState();
      _token = null;
      _user = null;
      clearMessages();
      _safeNotifyListeners();
    } catch (e) {
      _setError('Error during logout.');
    }
  }

  /// ✅ LOAD SAVED AUTH
  Future<void> loadSavedAuth() async {
    try {
      final isLoggedIn = await AppPreferences.isLoggedIn();
      if (isLoggedIn) {
        _token = await AppPreferences.getAuthToken();
        _user = await AppPreferences.getUserData();
      }
      _isInitialized = true;
      _safeNotifyListeners();
    } catch (e) {
      _isInitialized = true;
      _safeNotifyListeners();
    }
  }

  bool validateEmail(String email) =>
      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email.trim());

  bool validatePassword(String password) => password.length >= 6;

  /// ✅ PASSWORD RESET (SIMULATED)
  Future<bool> verifyAndUpdatePassword({
    required String email,
    required String newPassword,
  }) async {
    try {
      _setLoading(true);
      _setError(null);
      _setSuccess(null);

      await Future.delayed(const Duration(seconds: 2));
      _setSuccess('Password reset simulated for $email.');
      return true;
    } catch (e) {
      _setError('Error resetting password.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> verifyEmailForPasswordReset({required String email}) async {
    try {
      _setLoading(true);
      _setError(null);
      _setSuccess(null);

      if (!validateEmail(email)) {
        _setError('Please enter a valid email.');
        return false;
      }

      await Future.delayed(const Duration(milliseconds: 800));
      _setSuccess('Email verified successfully.');
      return true;
    } catch (e) {
      _setError('Email verification failed.');
      return false;
    } finally {
      _setLoading(false);
    }
  }
}
