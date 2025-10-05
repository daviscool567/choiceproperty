import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  static const String _hasSeenOnboardingKey = 'has_seen_onboarding';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _authTokenKey = 'auth_token';
  static const String _userDataKey = 'user_data';

  // ✅ Check if user has seen onboarding before
  static Future<bool> hasSeenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_hasSeenOnboardingKey) ?? false;
  }

  // ✅ Mark onboarding as seen
  static Future<void> setOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hasSeenOnboardingKey, true);
    print('✅ Onboarding marked as seen');
  }

  // ✅ Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final isLogged = prefs.getBool(_isLoggedInKey) ?? false;
    final hasToken = prefs.getString(_authTokenKey) != null;
    return isLogged && hasToken;
  }

  // ✅ Save login state
  static Future<void> saveLoginState({
    required String token,
    required Map<String, dynamic> userData,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, true);
    await prefs.setString(_authTokenKey, token);
    await prefs.setString(
      _userDataKey,
      json.encode(userData),
    ); // ✅ save as JSON
    print('✅ Login state saved - Token: ${token.substring(0, 20)}...');
  }

  // ✅ Get saved auth token
  static Future<String?> getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_authTokenKey);
  }

  // ✅ Get saved user data
  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_userDataKey);
    if (jsonString == null || jsonString.isEmpty) return null;
    try {
      return json.decode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      print('⚠️ Failed to decode user data: $e');
      return null;
    }
  }

  // ✅ Clear login state (logout)
  static Future<void> clearLoginState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_isLoggedInKey);
    await prefs.remove(_authTokenKey);
    await prefs.remove(_userDataKey);
    print('✅ Login state cleared');
  }

  // ✅ Clear everything (for debugging)
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    print('✅ All preferences cleared');
  }

  // ✅ Reset onboarding (for testing)
  static Future<void> resetOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_hasSeenOnboardingKey);
    print('✅ Onboarding reset - will show again');
  }
}
