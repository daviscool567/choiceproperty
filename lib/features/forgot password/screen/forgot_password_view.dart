import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../Themes/app_color.dart';
import '../model/forgot_password_view_model.dart';

class ForgotResetPasswordScreen extends StatefulWidget {
  const ForgotResetPasswordScreen({super.key});

  @override
  State<ForgotResetPasswordScreen> createState() =>
      _ForgotResetPasswordScreenState();
}

class _ForgotResetPasswordScreenState extends State<ForgotResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();

  bool _otpSent = false;
  bool _otpVerified = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  Future<void> _sendOTP(ForgotPasswordViewModel vm) async {
    if (_emailController.text.isEmpty ||
        !vm.validateEmail(_emailController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid email'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final success = await vm.sendOTP(email: _emailController.text.trim());
    if (success && mounted) {
      setState(() => _otpSent = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.successMessage ?? 'OTP sent!'),
          backgroundColor: AppColors.primary,
        ),
      );
    } else if (vm.errorMessage != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.errorMessage!), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _verifyOTP(ForgotPasswordViewModel vm) async {
    if (_otpController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter OTP'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final success = await vm.verifyOTP(
      email: _emailController.text.trim(),
      otp: _otpController.text.trim(),
    );

    if (success && mounted) {
      setState(() => _otpVerified = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.successMessage ?? 'OTP verified!'),
          backgroundColor: AppColors.primary,
        ),
      );
    } else if (vm.errorMessage != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.errorMessage!), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _resetPassword(ForgotPasswordViewModel vm) async {
    if (!_formKey.currentState!.validate()) return;

    final success = await vm.resetPassword(
      email: _emailController.text.trim(),
      newPassword: _newPasswordController.text.trim(),
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.successMessage ?? 'Password reset successfully!'),
          backgroundColor: AppColors.primary,
        ),
      );
      // Navigate back to login
      Future.delayed(const Duration(seconds: 2), () {
        Navigator.pop(context);
      });
    } else if (vm.errorMessage != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.errorMessage!), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ForgotPasswordViewModel(),
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Consumer<ForgotPasswordViewModel>(
              builder: (context, vm, _) => Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 50),
                    Icon(
                      Icons.lock_reset_rounded,
                      size: 80,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 30),
                    Text(
                      !_otpSent
                          ? 'Forgot Password'
                          : !_otpVerified
                          ? 'Verify OTP'
                          : 'Reset Password',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return 'Email is required';
                        return null;
                      },
                      enabled: !_otpSent,
                    ),
                    const SizedBox(height: 16),
                    if (_otpSent && !_otpVerified)
                      TextFormField(
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'OTP',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'OTP is required';
                          return null;
                        },
                      ),
                    if (_otpVerified)
                      TextFormField(
                        controller: _newPasswordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'New Password',
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () {
                              setState(
                                () => _obscurePassword = !_obscurePassword,
                              );
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'Password is required';
                          if (value.length < 6)
                            return 'Password must be at least 6 characters';
                          return null;
                        },
                      ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: vm.isLoading
                          ? null
                          : !_otpSent
                          ? () => _sendOTP(vm)
                          : !_otpVerified
                          ? () => _verifyOTP(vm)
                          : () => _resetPassword(vm),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            AppColors.primary, // Your app green color
                        foregroundColor: Colors.white, // White text color
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: vm.isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              !_otpSent
                                  ? 'Send OTP'
                                  : !_otpVerified
                                  ? 'Verify OTP'
                                  : 'Reset Password',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white, // White text color
                              ),
                            ),
                    ),
                    const SizedBox(height: 16),
                    if (_otpSent && !_otpVerified)
                      TextButton(
                        onPressed: () => setState(() => _otpSent = false),
                        child: const Text('Change Email'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
