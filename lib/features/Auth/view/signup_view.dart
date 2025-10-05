import 'package:choiceproperty/features/Auth/view/loginview.dart';
import 'package:choiceproperty/features/Auth/view/otp_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shares/constom_botton.dart';
import '../../../shares/text_filed.dart';
import '../ViewModel/signup_view_model.dart';

class RegisterScreen extends StatefulWidget {
  RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void dispose() {
    usernameController.dispose();
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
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

  void _handleSignup() async {
    final signupViewModel = Provider.of<SignupViewModel>(
      context,
      listen: false,
    );

    final success = await signupViewModel.signup(
      username: usernameController.text,
      fullName: fullNameController.text,
      email: emailController.text,
      password: passwordController.text,
      confirmPassword: confirmPasswordController.text,
    );

    if (success && mounted) {
      _showSnackBar(
        'Registration successful! Please check your email for OTP.',
      );

      // grab the registered email from controller or viewmodel
      final registeredEmail =
          signupViewModel.user?['email'] ?? emailController.text;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OtpVerificationScreen(email: registeredEmail),
        ),
      );
    } else if (mounted && signupViewModel.errorMessage != null) {
      _showSnackBar(signupViewModel.errorMessage!, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Logo
              Column(
                children: [
                  Image.asset("assets/images/Logo 2.png", height: 120),
                ],
              ),
              const SizedBox(height: 10),

              // Title
              const Text(
                "Account Creation",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 5),
              const Text(
                "Create your account to get started.",
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 30),

              // Username
              CustomTextField(
                hintText: "Username",
                prefixIcon: Icons.person_outline,
                controller: usernameController,
              ),
              const SizedBox(height: 20),

              // Full name
              CustomTextField(
                hintText: "Full name",
                prefixIcon: Icons.person,
                controller: fullNameController,
              ),
              const SizedBox(height: 20),

              // Email
              CustomTextField(
                hintText: "Email Address",
                prefixIcon: Icons.email_outlined,
                controller: emailController,
              ),
              const SizedBox(height: 20),

              // Password
              CustomTextField(
                hintText: "Password",
                prefixIcon: Icons.lock_outline,
                obscureText: !_isPasswordVisible,
                controller: passwordController,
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
              const SizedBox(height: 20),

              // Confirm Password
              CustomTextField(
                hintText: "Confirm Password",
                prefixIcon: Icons.lock_outline,
                obscureText: !_isConfirmPasswordVisible,
                controller: confirmPasswordController,
                suffixIcon: IconButton(
                  icon: Icon(
                    _isConfirmPasswordVisible
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: Colors.grey,
                  ),
                  onPressed: () {
                    setState(() {
                      _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                    });
                  },
                ),
              ),
              const SizedBox(height: 30),

              // Continue Button with Loading State
              Consumer<SignupViewModel>(
                builder: (context, signupViewModel, child) {
                  return CustomButton(
                    text: signupViewModel.isLoading
                        ? "Creating Account..."
                        : "Continue",
                    onPressed: signupViewModel.isLoading ? null : _handleSignup,
                  );
                },
              ),
              const SizedBox(height: 20),

              // Error Message Display
              Consumer<SignupViewModel>(
                builder: (context, signupViewModel, child) {
                  if (signupViewModel.errorMessage != null) {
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
                              signupViewModel.errorMessage!,
                              style: TextStyle(
                                color: Colors.red.shade600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () => signupViewModel.clearError(),
                            color: Colors.red.shade600,
                          ),
                        ],
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),

              // Already have account? Login
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Already have an account? "),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const Loginview()),
                      );
                    },
                    child: const Text(
                      "Login",
                      style: TextStyle(
                        color: Color(0xFF004225),
                        fontWeight: FontWeight.bold,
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
