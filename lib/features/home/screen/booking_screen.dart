// import 'package:choiceproperty/Themes/app_color.dart';
// import 'package:choiceproperty/features/home/models/property_model.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_animate/flutter_animate.dart';
//
// class BookingScreen extends StatefulWidget {
//   final PropertyModel property;
//   final bool isAuthenticated;
//
//   const BookingScreen({
//     super.key,
//     required this.property,
//     required this.isAuthenticated,
//   });
//
//   @override
//   State<BookingScreen> createState() => _BookingScreenState();
// }
//
// class _BookingScreenState extends State<BookingScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _nameController = TextEditingController();
//   final _emailController = TextEditingController();
//   final _phoneController = TextEditingController();
//   final _messageController = TextEditingController();
//   final _passwordController = TextEditingController();
//
//   bool _isLogin = true;
//   bool _obscurePassword = true;
//   bool _isLoading = false;
//
//   @override
//   void dispose() {
//     _nameController.dispose();
//     _emailController.dispose();
//     _phoneController.dispose();
//     _messageController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _handleSubmit() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     setState(() => _isLoading = true);
//
//     // Simulate API call
//     await Future.delayed(const Duration(seconds: 2));
//
//     if (!mounted) return;
//
//     setState(() => _isLoading = false);
//
//     // Show success message
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(
//           widget.isAuthenticated
//               ? 'Booking request sent successfully!'
//               : _isLogin
//               ? 'Login successful!'
//               : 'Account created successfully!',
//         ),
//         backgroundColor: AppColors.primary,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//       ),
//     );
//
//     // Navigate back after success
//     Future.delayed(const Duration(milliseconds: 500), () {
//       if (mounted) Navigator.pop(context);
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final size = MediaQuery.of(context).size;
//
//     return Scaffold(
//       body: Stack(
//         children: [
//           // Hero Image Section
//           Positioned(
//             top: 0,
//             left: 0,
//             right: 0,
//             child: Container(
//               height: size.height * 0.4,
//               decoration: BoxDecoration(
//                 image: widget.property.images.isNotEmpty
//                     ? DecorationImage(
//                         image: NetworkImage(widget.property.images.first),
//                         fit: BoxFit.cover,
//                       )
//                     : null,
//                 color: widget.property.images.isEmpty
//                     ? Colors.grey.shade300
//                     : null,
//               ),
//               child: Container(
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topCenter,
//                     end: Alignment.bottomCenter,
//                     colors: [
//                       Colors.black.withOpacity(0.5),
//                       Colors.black.withOpacity(0.7),
//                     ],
//                   ),
//                 ),
//                 child: SafeArea(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // Back Button
//                       IconButton(
//                         onPressed: () => Navigator.pop(context),
//                         icon: const Icon(Icons.arrow_back, color: Colors.white),
//                         style: IconButton.styleFrom(
//                           backgroundColor: Colors.black.withOpacity(0.3),
//                         ),
//                       ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.3),
//
//                       const Spacer(),
//
//                       // Property Info
//                       Padding(
//                         padding: const EdgeInsets.all(20),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                                   widget.property.title,
//                                   style: const TextStyle(
//                                     color: Colors.white,
//                                     fontSize: 24,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 )
//                                 .animate()
//                                 .fadeIn(duration: 800.ms)
//                                 .slideY(begin: 0.3),
//                             const SizedBox(height: 8),
//                             Text(
//                                   '₦${widget.property.price.toStringAsFixed(0)}${widget.property.priceType.isNotEmpty ? " / ${widget.property.priceType}" : ""}',
//                                   style: const TextStyle(
//                                     color: Colors.white,
//                                     fontSize: 20,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 )
//                                 .animate(delay: 200.ms)
//                                 .fadeIn(duration: 800.ms)
//                                 .slideY(begin: 0.3),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//
//           // Form Section
//           Positioned(
//             top: size.height * 0.35,
//             left: 0,
//             right: 0,
//             bottom: 0,
//             child: Container(
//               decoration: const BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
//               ),
//               child: SingleChildScrollView(
//                 padding: EdgeInsets.only(
//                   left: 24,
//                   right: 24,
//                   top: 32,
//                   bottom: MediaQuery.of(context).padding.bottom + 24,
//                 ),
//                 child: Form(
//                   key: _formKey,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // Title
//                       Text(
//                         widget.isAuthenticated
//                             ? 'Book This Property'
//                             : _isLogin
//                             ? 'Login to Continue'
//                             : 'Create Account',
//                         style: const TextStyle(
//                           fontSize: 28,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.black87,
//                         ),
//                       ).animate().fadeIn(duration: 800.ms).slideX(begin: -0.3),
//
//                       const SizedBox(height: 8),
//
//                       Text(
//                             widget.isAuthenticated
//                                 ? 'Fill in your details to book this property'
//                                 : _isLogin
//                                 ? 'Enter your credentials to book this property'
//                                 : 'Create an account to start booking properties',
//                             style: TextStyle(
//                               fontSize: 14,
//                               color: Colors.grey.shade600,
//                             ),
//                           )
//                           .animate(delay: 200.ms)
//                           .fadeIn(duration: 800.ms)
//                           .slideX(begin: -0.3),
//
//                       const SizedBox(height: 32),
//
//                       // Form Fields
//                       if (!widget.isAuthenticated && !_isLogin) ...[
//                         _buildTextField(
//                           controller: _nameController,
//                           label: 'Full Name',
//                           icon: Icons.person_outline,
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return 'Please enter your name';
//                             }
//                             return null;
//                           },
//                         ),
//                         const SizedBox(height: 16),
//                       ],
//
//                       if (widget.isAuthenticated) ...[
//                         _buildTextField(
//                           controller: _nameController,
//                           label: 'Full Name',
//                           icon: Icons.person_outline,
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return 'Please enter your name';
//                             }
//                             return null;
//                           },
//                         ),
//                         const SizedBox(height: 16),
//                       ],
//
//                       _buildTextField(
//                         controller: _emailController,
//                         label: 'Email Address',
//                         icon: Icons.email_outlined,
//                         keyboardType: TextInputType.emailAddress,
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return 'Please enter your email';
//                           }
//                           if (!value.contains('@')) {
//                             return 'Please enter a valid email';
//                           }
//                           return null;
//                         },
//                       ),
//
//                       const SizedBox(height: 16),
//
//                       if (!widget.isAuthenticated) ...[
//                         _buildTextField(
//                           controller: _passwordController,
//                           label: 'Password',
//                           icon: Icons.lock_outline,
//                           obscureText: _obscurePassword,
//                           suffixIcon: IconButton(
//                             icon: Icon(
//                               _obscurePassword
//                                   ? Icons.visibility_outlined
//                                   : Icons.visibility_off_outlined,
//                               color: Colors.grey,
//                             ),
//                             onPressed: () {
//                               setState(
//                                 () => _obscurePassword = !_obscurePassword,
//                               );
//                             },
//                           ),
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return 'Please enter your password';
//                             }
//                             if (!_isLogin && value.length < 6) {
//                               return 'Password must be at least 6 characters';
//                             }
//                             return null;
//                           },
//                         ),
//                         const SizedBox(height: 16),
//                       ],
//
//                       if (widget.isAuthenticated) ...[
//                         _buildTextField(
//                           controller: _phoneController,
//                           label: 'Phone Number',
//                           icon: Icons.phone_outlined,
//                           keyboardType: TextInputType.phone,
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return 'Please enter your phone number';
//                             }
//                             return null;
//                           },
//                         ),
//                         const SizedBox(height: 16),
//                         _buildTextField(
//                           controller: _messageController,
//                           label: 'Message (Optional)',
//                           icon: Icons.message_outlined,
//                           maxLines: 4,
//                           validator: null,
//                         ),
//                         const SizedBox(height: 24),
//                       ],
//
//                       // Submit Button
//                       SizedBox(
//                             width: double.infinity,
//                             height: 56,
//                             child: ElevatedButton(
//                               onPressed: _isLoading ? null : _handleSubmit,
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: AppColors.primary,
//                                 foregroundColor: Colors.white,
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(16),
//                                 ),
//                                 elevation: 2,
//                               ),
//                               child: _isLoading
//                                   ? const SizedBox(
//                                       height: 24,
//                                       width: 24,
//                                       child: CircularProgressIndicator(
//                                         color: Colors.white,
//                                         strokeWidth: 2,
//                                       ),
//                                     )
//                                   : Text(
//                                       widget.isAuthenticated
//                                           ? 'Send Booking Request'
//                                           : _isLogin
//                                           ? 'Login'
//                                           : 'Create Account',
//                                       style: const TextStyle(
//                                         fontSize: 16,
//                                         fontWeight: FontWeight.w600,
//                                       ),
//                                     ),
//                             ),
//                           )
//                           .animate(delay: 400.ms)
//                           .fadeIn(duration: 800.ms)
//                           .slideY(begin: 0.5),
//
//                       // Toggle Login/Signup
//                       if (!widget.isAuthenticated) ...[
//                         const SizedBox(height: 24),
//                         Center(
//                           child: TextButton(
//                             onPressed: () {
//                               setState(() => _isLogin = !_isLogin);
//                             },
//                             child: RichText(
//                               text: TextSpan(
//                                 text: _isLogin
//                                     ? "Don't have an account? "
//                                     : "Already have an account? ",
//                                 style: TextStyle(
//                                   color: Colors.grey.shade600,
//                                   fontSize: 14,
//                                 ),
//                                 children: [
//                                   TextSpan(
//                                     text: _isLogin ? 'Sign Up' : 'Login',
//                                     style: const TextStyle(
//                                       color: AppColors.primary,
//                                       fontWeight: FontWeight.w600,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ).animate(delay: 600.ms).fadeIn(duration: 800.ms),
//                       ],
//                     ],
//                   ),
//                 ),
//               ),
//             ).animate(delay: 400.ms).fadeIn(duration: 800.ms).slideY(begin: 0.3),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String label,
//     required IconData icon,
//     TextInputType? keyboardType,
//     bool obscureText = false,
//     Widget? suffixIcon,
//     int maxLines = 1,
//     String? Function(String?)? validator,
//   }) {
//     return TextFormField(
//       controller: controller,
//       keyboardType: keyboardType,
//       obscureText: obscureText,
//       maxLines: maxLines,
//       validator: validator,
//       decoration: InputDecoration(
//         labelText: label,
//         prefixIcon: Icon(icon, color: AppColors.primary),
//         suffixIcon: suffixIcon,
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide(color: Colors.grey.shade300),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide(color: Colors.grey.shade300),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: AppColors.primary, width: 2),
//         ),
//         errorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: Colors.red),
//         ),
//         filled: true,
//         fillColor: Colors.grey.shade50,
//       ),
//     ).animate(delay: 300.ms).fadeIn(duration: 800.ms).slideX(begin: -0.3);
//   }
// }
