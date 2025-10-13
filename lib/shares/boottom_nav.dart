import 'dart:async';

import 'package:choiceproperty/Themes/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../features/Auth/ViewModel/login_view_model.dart';
import '../features/Auth/service/auth_service.dart';
import '../features/CustomerServics/customer_screen.dart';
import '../features/Favorite/screen/favorte_screen.dart';
import '../features/home/screen/home_screen.dart';
import '../features/profile/screen/profile_screen.dart';

class BottomNavScreen extends StatefulWidget {
  const BottomNavScreen({super.key});

  @override
  State<BottomNavScreen> createState() => _BottomNavScreenState();
}

class _BottomNavScreenState extends State<BottomNavScreen>
    with TickerProviderStateMixin {
  int _selectedIndex = 0;
  late AnimationController _animationController;
  late AnimationController _rippleController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rippleAnimation;

  final List<Widget> _pages = const [
    HomeScreen(),
    CustomerSupportScreen(),
    FavoritesScreen(),
    ProfileScreen(),
  ];

  final List<NavItem> _navItems = const [
    NavItem(Icons.home_rounded, Icons.home_outlined, "Home"),
    NavItem(Icons.chat_rounded, Icons.chat_outlined, "Chat"),
    NavItem(Icons.favorite_rounded, Icons.favorite_border, "Favorites"),
    NavItem(Icons.person_rounded, Icons.person_outline, "Profile"),
  ];

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    _rippleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _rippleController, curve: Curves.easeOut),
    );

    // Load auth state when the app starts
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final loginViewModel = Provider.of<LoginViewModel>(
        context,
        listen: false,
      );
      await loginViewModel.loadSavedAuth();

      // Initialize session manager
      SessionManager.initialize(loginViewModel);
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  Future<void> _onItemTapped(int index) async {
    final requiresAuth = index == 2 || index == 3; // Favorites and Profile

    if (requiresAuth && !SessionManager.isAuthenticated) {
      // Store the target index
      final targetIndex = index;

      // Navigate to login using session manager
      final loginSuccess = await SessionManager.navigateToLogin(
        context,
        message: index == 2
            ? 'Login to view your favorite properties'
            : 'Login to access your profile',
      );

      // After returning from login
      if (!mounted) return;

      // If login was successful, navigate to the requested tab
      if (loginSuccess) {
        _navigateToTab(targetIndex);
      }
    } else {
      // No auth required OR already authenticated
      _navigateToTab(index);
    }
  }

  void _navigateToTab(int index) {
    if (_selectedIndex != index) {
      HapticFeedback.lightImpact();
      setState(() => _selectedIndex = index);
      _animationController.reset();
      _animationController.forward();
      _rippleController.reset();
      _rippleController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LoginViewModel>(
      builder: (context, loginViewModel, child) {
        // Show loading while checking auth state
        if (!loginViewModel.isInitialized) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Use session manager to determine if tabs should be unlocked
        return _buildMainScreen(SessionManager.isAuthenticated);
      },
    );
  }

  Widget _buildMainScreen(bool shouldShowUnlocked) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: Container(
        padding: EdgeInsets.only(
          bottom: bottomPadding > 0 ? bottomPadding : 8,
          top: 10,
          left: 20,
          right: 20,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Colors.grey.shade50, Colors.white],
            stops: const [0.0, 0.5, 1.0],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
            BoxShadow(
              color: AppColors.primary.withOpacity(0.05),
              blurRadius: 30,
              offset: const Offset(0, -10),
            ),
          ],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          child: SizedBox(
            height: 70,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: List.generate(
                _navItems.length,
                (index) => _buildNavItem(index, shouldShowUnlocked),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, bool shouldShowUnlocked) {
    final isSelected = _selectedIndex == index;
    final navItem = _navItems[index];
    final requiresAuth = index == 2 || index == 3;

    // Show locked only if it requires auth AND user hasn't unlocked this session
    final isLocked = requiresAuth && !shouldShowUnlocked;

    return Expanded(
      child: GestureDetector(
        onTap: () => _onItemTapped(index),
        child: Container(
          height: 60,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (isSelected)
                AnimatedBuilder(
                  animation: _rippleAnimation,
                  builder: (context, child) {
                    return Container(
                      width: 50 * _rippleAnimation.value,
                      height: 50 * _rippleAnimation.value,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(
                          0.1 * (1 - _rippleAnimation.value),
                        ),
                        shape: BoxShape.circle,
                      ),
                    );
                  },
                ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOutCubic,
                width: isSelected ? 60 : 45,
                height: isSelected ? 60 : 45,
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.primary.withOpacity(0.15),
                            AppColors.primary.withOpacity(0.05),
                          ],
                        )
                      : null,
                  borderRadius: BorderRadius.circular(20),
                  border: isSelected
                      ? Border.all(
                          color: AppColors.primary.withOpacity(0.2),
                          width: 1,
                        )
                      : null,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.2),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: AnimatedBuilder(
                  animation: _scaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: isSelected ? _scaleAnimation.value : 1.0,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              Icon(
                                isSelected ? navItem.activeIcon : navItem.icon,
                                size: isSelected ? 26 : 22,
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.grey.shade600,
                              ),
                              if (isLocked)
                                Positioned(
                                  top: -2,
                                  right: -2,
                                  child: Container(
                                    padding: const EdgeInsets.all(1.5),
                                    decoration: BoxDecoration(
                                      color: Colors.orange,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1.2,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.lock,
                                      size: 6,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          if (isSelected)
                            AnimatedOpacity(
                              duration: const Duration(milliseconds: 200),
                              opacity: 1.0,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  navItem.label,
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _onItemTapped(index),
                    splashColor: AppColors.primary.withOpacity(0.1),
                    highlightColor: AppColors.primary.withOpacity(0.05),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const NavItem(this.activeIcon, this.icon, this.label);
}
