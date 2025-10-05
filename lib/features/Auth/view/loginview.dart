import 'package:choiceproperty/features/Auth/view/signup_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shares/constom_botton.dart';
import '../../../shares/text_filed.dart';
import '../../forgot password/screen/forgot_password_view.dart';
import '../ViewModel/login_view_model.dart';

class Loginview extends StatefulWidget {
  const Loginview({Key? key}) : super(key: key);

  @override
  State<Loginview> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<Loginview> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _handleLogin() async {
    final loginViewModel = Provider.of<LoginViewModel>(context, listen: false);

    final success = await loginViewModel.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      _showSnackBar('Login successful!');

      // Force reload the auth state in the parent BottomNavScreen
      await loginViewModel.loadSavedAuth();

      // Just pop back to BottomNavScreen
      Navigator.of(context).pop(true);
    } else if (loginViewModel.errorMessage != null) {
      _showSnackBar(loginViewModel.errorMessage!, isError: true);
    }
  }

  void _navigateToForgotPassword() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ForgotPasswordScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Logo
              Column(
                children: [
                  Image.asset("assets/images/Logo 2.png", height: 120),
                ],
              ),
              const SizedBox(height: 15),

              // Title
              const Text(
                "Login to First Choice Properties",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 5),
              const Text(
                "Sign in to your account.",
                style: TextStyle(color: Colors.grey, fontSize: 18),
              ),
              const SizedBox(height: 30),

              // Email
              CustomTextField(
                hintText: "Email Address",
                prefixIcon: Icons.email_outlined,
                controller: _emailController,
              ),
              const SizedBox(height: 20),

              // Password
              CustomTextField(
                hintText: "Password",
                prefixIcon: Icons.lock_outline,
                obscureText: !_isPasswordVisible,
                controller: _passwordController,
                suffixIcon: IconButton(
                  icon: Icon(
                    _isPasswordVisible
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: Colors.grey,
                  ),
                  onPressed: () {
                    setState(() {
                      _isPasswordVisible = !_isPasswordVisible;
                    });
                  },
                ),
              ),
              const SizedBox(height: 10),

              // Forget Password - UPDATED
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _navigateToForgotPassword,
                  child: const Text(
                    "Forgot Password?",
                    style: TextStyle(
                      color: Color(0xFF004225),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Login Button with Loading State
              Consumer<LoginViewModel>(
                builder: (context, loginViewModel, child) {
                  return CustomButton(
                    text: loginViewModel.isLoading ? "Logging in..." : "Login",
                    onPressed: loginViewModel.isLoading ? null : _handleLogin,
                  );
                },
              ),
              const SizedBox(height: 20),

              // Error Message Display
              Consumer<LoginViewModel>(
                builder: (context, loginViewModel, child) {
                  if (loginViewModel.errorMessage != null) {
                    return Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: Colors.red.shade600,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              loginViewModel.errorMessage!,
                              style: TextStyle(
                                color: Colors.red.shade600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () => loginViewModel.clearError(),
                            color: Colors.red.shade600,
                          ),
                        ],
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),

              // Register
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Do not have an account? ",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => RegisterScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      "Register",
                      style: TextStyle(
                        color: Color(0xFF004225),
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
