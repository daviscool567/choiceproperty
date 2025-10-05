import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class SignupViewModel extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _user;
  String? _token;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get user => _user;
  String? get token => _token;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;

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

  // ------------------- Validation -------------------
  String? validateUsername(String username) {
    if (username.trim().isEmpty) return 'Username is required';
    if (username.trim().length < 3)
      return 'Username must be at least 3 characters';
    return null;
  }

  String? validateFullName(String fullName) {
    if (fullName.trim().isEmpty) return 'Full name is required';
    if (fullName.trim().length < 2)
      return 'Full name must be at least 2 characters';
    return null;
  }

  String? validateEmail(String email) {
    if (email.trim().isEmpty) return 'Email is required';
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? validatePassword(String password) {
    if (password.isEmpty) return 'Password is required';
    if (password.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  String? validateConfirmPassword(String password, String confirmPassword) {
    if (confirmPassword.isEmpty) return 'Please confirm your password';
    if (password != confirmPassword) return 'Passwords do not match';
    return null;
  }

  // ------------------- Signup API -------------------
  Future<bool> signup({
    required String username,
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    // Validate all fields
    final usernameError = validateUsername(username);
    final fullNameError = validateFullName(fullName);
    final emailError = validateEmail(email);
    final passwordError = validatePassword(password);
    final confirmPasswordError = validateConfirmPassword(
      password,
      confirmPassword,
    );

    if (usernameError != null) {
      _setError(usernameError);
      return false;
    }
    if (fullNameError != null) {
      _setError(fullNameError);
      return false;
    }
    if (emailError != null) {
      _setError(emailError);
      return false;
    }
    if (passwordError != null) {
      _setError(passwordError);
      return false;
    }
    if (confirmPasswordError != null) {
      _setError(confirmPasswordError);
      return false;
    }

    _setLoading(true);
    _setError(null);

    try {
      final response = await http.post(
        Uri.parse(
          'https://1stchoice-api-production.up.railway.app/auth/register',
        ),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'username': username.trim(),
          'fullName': fullName.trim(),
          'email': email.trim(),
          'password': password,
        }),
      );

      final responseData = json.decode(response.body);
      print("➡️ Signup response: $responseData");

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (responseData['success'] == true) {
          _user = responseData['data']?['user'];
          _token = responseData['data']?['token']; // Get token if available

          if (_user != null) {
            await _saveUserData(_user!);
          }

          if (_token != null) {
            await _saveToken(_token!);
          }

          _setLoading(false);
          return true;
        } else {
          _setError(responseData['message'] ?? 'Registration failed');
          _setLoading(false);
          return false;
        }
      } else {
        _setError(responseData['message'] ?? 'Registration failed. Try again.');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Network error. Please check your internet connection.');
      _setLoading(false);
      return false;
    }
  }

  Future<void> _saveUserData(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', json.encode(user));
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  // Load saved auth data (similar to LoginViewModel)
  Future<void> loadSavedAuth() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('auth_token');

      final userData = prefs.getString('user_data');
      if (userData != null) {
        _user = json.decode(userData);
      }

      notifyListeners();
    } catch (e) {
      print('❌ Error loading auth from signup: $e');
    }
  }
}
