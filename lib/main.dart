import 'package:choiceproperty/features/splash%20screen/splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/Auth/ViewModel/login_view_model.dart';
import 'features/Auth/ViewModel/signup_view_model.dart';
import 'features/Favorite/provider/favorte_prover.dart';
import 'features/NotificationServic/notification_service.dart';
import 'features/forgot password/model/forgot_password_view_model.dart';
import 'features/home/provider/property_provider.dart';
import 'features/profile/provider/profile_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => LoginViewModel()),
        ChangeNotifierProvider(create: (_) => SignupViewModel()),
        ChangeNotifierProvider(create: (_) => PropertyProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(
          create: (_) => ForgotPasswordViewModel(),
        ), // 👈 Added this
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Choice Property',
        theme: ThemeData(
          primaryColor: const Color(0xFF004225),
          scaffoldBackgroundColor: Colors.white,
          useMaterial3: true,
        ),
        home: const AppWithNotifications(),
      ),
    );
  }
}

class AppWithNotifications extends StatefulWidget {
  const AppWithNotifications({super.key});

  @override
  State<AppWithNotifications> createState() => _AppWithNotificationsState();
}

class _AppWithNotificationsState extends State<AppWithNotifications> {
  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    try {
      await NotificationService.initialize();
      print('✅ Notifications initialized successfully');
    } catch (e) {
      print('❌ Error initializing notifications: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SplashScreen();
  }
}
