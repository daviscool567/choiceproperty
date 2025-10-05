import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LoginViewModel extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _token;
  Map<String, dynamic>? _user;
  bool _isInitialized = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get token => _token;
  Map<String, dynamic>? get user => _user;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;
  bool get isInitialized => _isInitialized;

  String? get userName => _user?['name'] ?? _user?['fullName'];
  String? get userEmail => _user?['email'];

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// NEW: Manually set authentication state
  void setAuthenticated(String token, Map<String, dynamic>? user) async {
    _token = token;
    _user = user;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    if (user != null) {
      await prefs.setString('user_data', json.encode(user));
    }

    notifyListeners();
  }

  Future<bool> login({required String email, required String password}) async {
    try {
      _setLoading(true);
      _setError(null);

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

      final requestBody = {
        'email': email.trim().toLowerCase(),
        'password': password,
      };

      final response = await http.post(
        Uri.parse('https://1stchoice-api-production.up.railway.app/auth/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(requestBody),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = responseData['data'];
        _token = data?['token'];
        _user = data?['user'];

        if (_token != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', _token!);
          if (_user != null) {
            await prefs.setString('user_data', json.encode(_user));
          }
        }

        _setError(null);
        _isInitialized = true;
        notifyListeners();
        return true;
      } else {
        String errorMsg = 'Login failed. Please try again.';
        if (responseData is Map<String, dynamic>) {
          errorMsg =
              responseData['message'] ??
              responseData['error'] ??
              responseData['msg'] ??
              errorMsg;
        }
        _setError(errorMsg);
        return false;
      }
    } catch (e) {
      _setError('Network error. Please check your connection and try again.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      await prefs.remove('user_data');

      _token = null;
      _user = null;
      _errorMessage = null;

      notifyListeners();
    } catch (e) {
      _setError('Error during logout');
    }
  }

  Future<void> loadSavedAuth() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('auth_token');

      final userData = prefs.getString('user_data');
      if (userData != null) {
        _user = json.decode(userData);
      }

      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      _isInitialized = true;
      notifyListeners();
    }
  }

  // ----------------------------
  // KEEPING CHANGE PASSWORD METHOD
  // ----------------------------
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      if (_token == null) {
        _setError('Not authenticated');
        return false;
      }

      if (newPassword != confirmPassword) {
        _setError('Passwords do not match');
        return false;
      }

      if (newPassword.length < 6) {
        _setError('Password must be at least 6 characters');
        return false;
      }

      _setLoading(true);

      final response = await http.post(
        Uri.parse(
          'https://1stchoice-api-production.up.railway.app/auth/change-password',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: json.encode({
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        }),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        _setError(null);
        return true;
      } else {
        _setError(responseData['message'] ?? 'Failed to change password');
        return false;
      }
    } catch (e) {
      _setError('Error changing password');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  bool validateEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email.trim());
  }

  bool validatePassword(String password) {
    return password.length >= 6;
  }
}
