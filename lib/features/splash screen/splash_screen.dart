import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shares/boottom_nav.dart';
import '../Auth/ViewModel/login_view_model.dart';
import '../onboarding/onboarding_screen.dart';
import '../servics/app_perferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // FIXED: Start with opacity 0 and fade IN to 1, then fade out
    _fadeAnimation =
        Tween<double>(
          begin: 0.0, // Start invisible
          end: 1.0, // Fade in to visible
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.0, 0.5, curve: Curves.easeInOut),
          ),
        );

    _scaleAnimation =
        Tween<double>(
          begin: 0.8, // Start smaller
          end: 1.0, // Scale up to normal size
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack),
          ),
        );

    // Start the animation immediately
    _controller.forward().then((_) {
      // After fade in completes, wait a bit then navigate
      Timer(const Duration(milliseconds: 1500), () {
        if (mounted) {
          _checkNavigationDestination();
        }
      });
    });
  }

  Future<void> _checkNavigationDestination() async {
    final hasSeenOnboarding = await AppPreferences.hasSeenOnboarding();
    final isLoggedIn = await AppPreferences.isLoggedIn();

    if (!mounted) return;

    // Create a fade out animation before navigation
    await _controller.reverse();

    if (!hasSeenOnboarding) {
      _navigateToOnboarding();
    } else {
      if (isLoggedIn) {
        await _loadUserSession();
      }
      _navigateToHome();
    }
  }

  Future<void> _loadUserSession() async {
    final loginViewModel = Provider.of<LoginViewModel>(context, listen: false);
    await loginViewModel.loadSavedAuth();
  }

  void _navigateToOnboarding() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const EnhancedOnboardingScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  void _navigateToHome() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const BottomNavScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Opacity(
            opacity: _fadeAnimation.value,
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: Center(
                child: Image.asset(
                  "assets/images/Logo 2.png",
                  height: 130,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
