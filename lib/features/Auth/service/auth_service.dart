import 'package:flutter/material.dart';

import '../ViewModel/login_view_model.dart';
import '../view/loginview.dart';

class SessionManager {
  static bool _hasLoggedInThisSession = false;
  static LoginViewModel? _loginViewModel;

  static void initialize(LoginViewModel loginViewModel) {
    _loginViewModel = loginViewModel;
    // If user was already logged in, consider session active
    if (loginViewModel.isAuthenticated) {
      _hasLoggedInThisSession = true;
    }
  }

  static bool get isAuthenticated =>
      _loginViewModel?.isAuthenticated == true || _hasLoggedInThisSession;

  static void onLoginSuccess() {
    _hasLoggedInThisSession = true;
  }

  static Future<bool> requireAuthentication(
    BuildContext context, {
    required String message,
  }) async {
    if (isAuthenticated) return true;

    final shouldLogin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Login Required'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Login'),
          ),
        ],
      ),
    );

    if (shouldLogin != true) return false;

    final result = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const Loginview()));

    if (result == true) {
      onLoginSuccess();
      return true;
    }

    return false;
  }

  // For direct navigation (like in BottomNavScreen)
  static Future<bool> navigateToLogin(
    BuildContext context, {
    required String message,
  }) async {
    final result = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const Loginview()));

    if (result == true) {
      onLoginSuccess();
      return true;
    }

    return false;
  }
}
