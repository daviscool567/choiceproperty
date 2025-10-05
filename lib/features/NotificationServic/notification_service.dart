import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

// Top-level function to handle background messages
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('🔔 Background message: ${message.notification?.title}');
}

class NotificationService {
  static final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static bool _isInitialized = false;
  static StreamController<String>? _notificationStreamController;

  static Stream<String> get notificationStream =>
      _notificationStreamController!.stream;

  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      print('🚀 Starting notification service initialization...');

      // Initialize stream controller
      _notificationStreamController = StreamController<String>.broadcast();

      // Initialize Firebase
      await Firebase.initializeApp();
      print('✅ Firebase initialized');

      // Initialize timezone
      tz.initializeTimeZones();
      tz.setLocalLocation(
        tz.getLocation('Africa/Nairobi'),
      ); // Adjust to your timezone
      print('✅ Timezone initialized');

      // Setup local notifications first
      await _setupLocalNotifications();

      // Request permissions
      NotificationSettings settings = await _firebaseMessaging
          .requestPermission(
            alert: true,
            badge: true,
            sound: true,
            provisional: false,
            criticalAlert: false,
            announcement: false,
          );

      print('📱 Notification permission: ${settings.authorizationStatus}');

      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        // Get FCM token
        String? token = await _firebaseMessaging.getToken();
        print('🔑 FCM Token: $token');

        if (token != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('fcm_token', token);

          // Subscribe to topics
          await subscribeToTopics();
        }

        // Setup message handlers
        await _setupFirebaseHandlers();

        // Setup scheduled notifications
        await _setupScheduledNotifications();
      }

      _isInitialized = true;
      print('✅✅✅ Notification service fully initialized!');

      // Show welcome notification on first launch
      final prefs = await SharedPreferences.getInstance();
      final firstLaunch = prefs.getBool('first_launch') ?? true;
      if (firstLaunch) {
        await showWelcomeNotification();
        await prefs.setBool('first_launch', false);
      }
    } catch (e) {
      print('❌ Error initializing notifications: $e');
    }
  }

  static Future<void> _setupLocalNotifications() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'property_alerts',
      'Property Alerts',
      description: 'Notifications for new properties and updates',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
      enableLights: true,
    );

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(android: androidSettings, iOS: iosSettings);

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        _onNotificationTap(response);
      },
    );

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    print('✅ Local notifications setup completed');
  }

  static Future<void> _setupFirebaseHandlers() async {
    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('📨 Foreground message: ${message.notification?.title}');

      _showLocalNotification(
        title: message.notification?.title ?? 'New Update',
        body: message.notification?.body ?? 'You have a new notification',
        payload: message.data['route'] ?? '/home',
      );
    });

    // Handle notification tap when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('🚀 App opened from background notification');
      _onNotificationOpened(message);
    });

    // Handle notification tap when app is terminated
    RemoteMessage? initialMessage = await FirebaseMessaging.instance
        .getInitialMessage();
    if (initialMessage != null) {
      print('🚀 App opened from terminated state');
      _onNotificationOpened(initialMessage);
    }

    print('✅ Firebase handlers setup completed');
  }

  static Future<void> _setupScheduledNotifications() async {
    // Cancel existing scheduled notifications
    await _notificationsPlugin.cancelAll();

    // Morning greeting at 9:00 AM
    await _scheduleDailyNotification(
      id: 1,
      title: '🌅 Good Morning from 1st Choice!',
      body:
          'Start your day exploring amazing properties. Your dream home awaits!',
      hour: 9,
      minute: 0,
    );

    // Afternoon reminder at 2:00 PM
    await _scheduleDailyNotification(
      id: 2,
      title: '🏡 New Properties Just Listed!',
      body:
          'Don\'t miss out! Check the latest additions to our property collection.',
      hour: 14,
      minute: 0,
    );

    // Evening update at 6:00 PM
    await _scheduleDailyNotification(
      id: 3,
      title: '🌆 Evening Property Update',
      body:
          'Browse tonight and find your perfect home with 1st Choice Properties!',
      hour: 18,
      minute: 0,
    );

    print('✅ Scheduled daily notifications setup completed');
  }

  static Future<void> _scheduleDailyNotification({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'property_alerts',
          'Property Alerts',
          channelDescription: 'Daily property notifications and reminders',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          enableLights: true,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    print(
      '📅 Scheduled notification #$id for $hour:${minute.toString().padLeft(2, '0')}',
    );
  }

  static Future<void> _showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'property_alerts',
          'Property Alerts',
          channelDescription: 'Property notifications and reminders',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          enableLights: true,
          icon: '@mipmap/ic_launcher',
          largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
          styleInformation: BigTextStyleInformation(''),
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      details,
      payload: payload,
    );
  }

  static void _onNotificationTap(NotificationResponse response) {
    print('👆 Notification tapped with payload: ${response.payload}');
    if (response.payload != null) {
      _notificationStreamController?.add(response.payload!);
    }
  }

  static void _onNotificationOpened(RemoteMessage message) {
    print('🚀 Notification opened with data: ${message.data}');
    final route = message.data['route'] ?? '/home';
    _notificationStreamController?.add(route);
  }

  // Public methods for triggering notifications

  static Future<void> showNewPropertyAlert({
    required String propertyTitle,
    required String propertyId,
    String? imageUrl,
  }) async {
    await _showLocalNotification(
      title: '🏡 New Property Available!',
      body: 'Just listed: $propertyTitle - Check it out now!',
      payload: '/property/$propertyId',
    );
    print('✅ New property notification sent: $propertyTitle');
  }

  static Future<void> showWelcomeNotification() async {
    await Future.delayed(const Duration(seconds: 2));
    await _showLocalNotification(
      title: '👋 Welcome to 1st Choice Properties!',
      body:
          'Discover your dream home with us. Start browsing amazing properties now!',
      payload: '/home',
    );
    print('✅ Welcome notification sent');
  }

  static Future<void> showPropertyUpdateNotification(int newCount) async {
    await _showLocalNotification(
      title: '🆕 $newCount New Properties Added!',
      body: 'Fresh listings just for you. Browse and find your perfect match!',
      payload: '/home',
    );
    print('✅ Property update notification sent: $newCount new properties');
  }

  static Future<void> showDailyGreeting() async {
    final hour = DateTime.now().hour;
    String greeting;
    String emoji;

    if (hour < 12) {
      greeting = 'Good Morning';
      emoji = '🌅';
    } else if (hour < 17) {
      greeting = 'Good Afternoon';
      emoji = '☀️';
    } else {
      greeting = 'Good Evening';
      emoji = '🌆';
    }

    await _showLocalNotification(
      title: '$emoji $greeting from 1st Choice!',
      body: 'Explore new properties and find your dream home today!',
      payload: '/home',
    );
    print('✅ Daily greeting sent: $greeting');
  }

  static Future<String?> getFCMToken() async {
    return await _firebaseMessaging.getToken();
  }

  static Future<void> subscribeToTopics() async {
    try {
      await _firebaseMessaging.subscribeToTopic('all_users');
      await _firebaseMessaging.subscribeToTopic('new_properties');
      await _firebaseMessaging.subscribeToTopic('property_updates');
      print('✅ Subscribed to notification topics');
    } catch (e) {
      print('❌ Error subscribing to topics: $e');
    }
  }

  static Future<void> unsubscribeFromTopics() async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic('all_users');
      await _firebaseMessaging.unsubscribeFromTopic('new_properties');
      await _firebaseMessaging.unsubscribeFromTopic('property_updates');
      print('✅ Unsubscribed from notification topics');
    } catch (e) {
      print('❌ Error unsubscribing from topics: $e');
    }
  }

  static Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
    print('✅ All notifications cancelled');
  }

  static void dispose() {
    _notificationStreamController?.close();
  }
}
