// import 'package:choiceproperty/Themes/app_color.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'package:provider/provider.dart';
//
// import '../../Auth/ViewModel/change_password_view_model.dart';
// import '../../Auth/view/loginview.dart';
//
// class ResetPasswordScreen extends StatefulWidget {
//   final String email;
//   final String otp; // Token from OTP verification
//
//   const ResetPasswordScreen({
//     super.key,
//     required this.email,
//     required this.otp,
//   });
//
//   @override
//   State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
// }
//
// class _ResetPasswordScreenState extends State<ResetPasswordScreen>
//     with TickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   final _currentPasswordController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _confirmPasswordController = TextEditingController();
//
//   bool _obscureCurrentPassword = true;
//   bool _obscurePassword = true;
//   bool _obscureConfirmPassword = true;
//
//   late AnimationController _headerController;
//   late AnimationController _formController;
//
//   @override
//   void initState() {
//     super.initState();
//     _headerController = AnimationController(
//       duration: const Duration(milliseconds: 1000),
//       vsync: this,
//     );
//     _formController = AnimationController(
//       duration: const Duration(milliseconds: 1200),
//       vsync: this,
//     );
//
//     _headerController.forward();
//     Future.delayed(const Duration(milliseconds: 200), () {
//       _formController.forward();
//     });
//   }
//
//   @override
//   void dispose() {
//     _headerController.dispose();
//     _formController.dispose();
//     _currentPasswordController.dispose();
//     _passwordController.dispose();
//     _confirmPasswordController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _resetPassword(ChangePasswordViewModel vm) async {
//     if (!_formKey.currentState!.validate()) {
//       HapticFeedback.lightImpact();
//       return;
//     }
//
//     if (_passwordController.text != _confirmPasswordController.text) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Passwords do not match'),
//           backgroundColor: Colors.red,
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//       return;
//     }
//
//     vm.clearMessages();
//     HapticFeedback.mediumImpact();
//
//     final success = await vm.changePassword(
//       token: widget.otp, // Token from OTP verification
//       oldPassword: _currentPasswordController.text.trim(),
//       newPassword: _passwordController.text.trim(),
//     );
//
//     if (success && mounted) {
//       HapticFeedback.heavyImpact();
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: const Text('Password changed successfully! Please login.'),
//           backgroundColor: AppColors.primary,
//           duration: const Duration(seconds: 2),
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//         ),
//       );
//
//       await Future.delayed(const Duration(seconds: 2));
//       if (mounted) {
//         Navigator.pushAndRemoveUntil(
//           context,
//           MaterialPageRoute(builder: (context) => const Loginview()),
//           (route) => false,
//         );
//       }
//     } else if (vm.errorMessage != null && mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(vm.errorMessage!),
//           backgroundColor: Colors.red,
//           duration: const Duration(seconds: 3),
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//         ),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return ChangeNotifierProvider(
//       create: (_) => ChangePasswordViewModel(),
//       child: Scaffold(
//         backgroundColor: Colors.grey.shade50,
//         body: SafeArea(
//           child: SingleChildScrollView(
//             child: SizedBox(
//               height:
//                   MediaQuery.of(context).size.height -
//                   MediaQuery.of(context).padding.top,
//               child: Column(
//                 children: [
//                   Padding(
//                     padding: const EdgeInsets.all(16),
//                     child: Row(
//                       children: [
//                         Container(
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(12),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: Colors.black.withOpacity(0.05),
//                                     blurRadius: 10,
//                                     offset: const Offset(0, 2),
//                                   ),
//                                 ],
//                               ),
//                               child: IconButton(
//                                 icon: const Icon(Icons.arrow_back_ios_new),
//                                 onPressed: () {
//                                   HapticFeedback.lightImpact();
//                                   Navigator.pop(context);
//                                 },
//                               ),
//                             )
//                             .animate(controller: _headerController)
//                             .fadeIn(duration: 600.ms)
//                             .slideX(begin: -0.3),
//                       ],
//                     ),
//                   ),
//                   Expanded(child: _buildResetPasswordView()),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildResetPasswordView() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 24),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           Container(
//                 width: 120,
//                 height: 120,
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [
//                       AppColors.primary,
//                       AppColors.primary.withOpacity(0.7),
//                     ],
//                   ),
//                   shape: BoxShape.circle,
//                   boxShadow: [
//                     BoxShadow(
//                       color: AppColors.primary.withOpacity(0.3),
//                       blurRadius: 20,
//                       offset: const Offset(0, 10),
//                     ),
//                   ],
//                 ),
//                 child: const Icon(
//                   Icons.lock_open_rounded,
//                   size: 50,
//                   color: Colors.white,
//                 ),
//               )
//               .animate(controller: _headerController)
//               .fadeIn(duration: 800.ms)
//               .scale(delay: 200.ms),
//
//           const SizedBox(height: 32),
//
//           Text(
//                 'Create New Password',
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(
//                   fontSize: 28,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.black87,
//                 ),
//               )
//               .animate(controller: _headerController)
//               .fadeIn(duration: 800.ms, delay: 400.ms)
//               .slideY(begin: 0.3),
//
//           const SizedBox(height: 12),
//
//           Text(
//                 'Your new password must be different from previously used passwords',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontSize: 16,
//                   color: Colors.grey.shade600,
//                   height: 1.5,
//                 ),
//               )
//               .animate(controller: _headerController)
//               .fadeIn(duration: 800.ms, delay: 600.ms)
//               .slideY(begin: 0.3),
//
//           const SizedBox(height: 40),
//
//           Consumer<ChangePasswordViewModel>(
//             builder: (context, vm, child) {
//               return Form(
//                 key: _formKey,
//                 child: Column(
//                   children: [
//                     // Current Password
//                     _buildPasswordField(
//                       controller: _currentPasswordController,
//                       label: 'Current Password',
//                       obscureText: _obscureCurrentPassword,
//                       toggleObscure: () {
//                         setState(() {
//                           _obscureCurrentPassword = !_obscureCurrentPassword;
//                         });
//                       },
//                     ),
//
//                     const SizedBox(height: 16),
//
//                     // New Password
//                     _buildPasswordField(
//                       controller: _passwordController,
//                       label: 'New Password',
//                       obscureText: _obscurePassword,
//                       toggleObscure: () {
//                         setState(() {
//                           _obscurePassword = !_obscurePassword;
//                         });
//                       },
//                     ),
//
//                     const SizedBox(height: 16),
//
//                     // Confirm Password
//                     _buildPasswordField(
//                       controller: _confirmPasswordController,
//                       label: 'Confirm Password',
//                       obscureText: _obscureConfirmPassword,
//                       toggleObscure: () {
//                         setState(() {
//                           _obscureConfirmPassword = !_obscureConfirmPassword;
//                         });
//                       },
//                       validator: (value) {
//                         if (value == null || value.isEmpty) {
//                           return 'Please confirm your password';
//                         }
//                         if (value != _passwordController.text) {
//                           return 'Passwords do not match';
//                         }
//                         return null;
//                       },
//                     ),
//
//                     const SizedBox(height: 32),
//
//                     // Change Password Button
//                     SizedBox(
//                       width: double.infinity,
//                       height: 56,
//                       child: ElevatedButton(
//                         onPressed: vm.isLoading
//                             ? null
//                             : () => _resetPassword(vm),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: AppColors.primary,
//                           foregroundColor: Colors.white,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(16),
//                           ),
//                         ),
//                         child: vm.isLoading
//                             ? const SizedBox(
//                                 width: 24,
//                                 height: 24,
//                                 child: CircularProgressIndicator(
//                                   color: Colors.white,
//                                   strokeWidth: 2,
//                                 ),
//                               )
//                             : const Text(
//                                 'Change Password',
//                                 style: TextStyle(
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPasswordField({
//     required TextEditingController controller,
//     required String label,
//     required bool obscureText,
//     required VoidCallback toggleObscure,
//     String? Function(String?)? validator,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: TextFormField(
//         controller: controller,
//         obscureText: obscureText,
//         style: const TextStyle(fontSize: 16),
//         decoration: InputDecoration(
//           labelText: label,
//           prefixIcon: Icon(Icons.lock_outline, color: AppColors.primary),
//           suffixIcon: IconButton(
//             icon: Icon(
//               obscureText ? Icons.visibility_off : Icons.visibility,
//               color: Colors.grey,
//             ),
//             onPressed: toggleObscure,
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(16),
//             borderSide: BorderSide.none,
//           ),
//           filled: true,
//           fillColor: Colors.white,
//         ),
//         validator:
//             validator ??
//             (value) {
//               if (value == null || value.isEmpty) {
//                 return 'Please enter $label';
//               }
//               if (label != 'Confirm Password' && value.length < 6) {
//                 return '$label must be at least 6 characters';
//               }
//               return null;
//             },
//       ),
//     );
//   }
// }
