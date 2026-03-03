import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:budjet_traker/presentation/screen/onboarding.dart';
import 'package:budjet_traker/presentation/screen/homescreen.dart';
import 'package:budjet_traker/services/auth_service.dart';
import 'package:budjet_traker/utils/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Initialize Firebase Messaging
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  await messaging.requestPermission();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ThemeProvider _themeProvider = ThemeProvider();
  late final AuthService
  _authService; // Use late final to ensure single instance
  List<RemoteMessage> _notifications = [];

  @override
  void initState() {
    super.initState();
    _authService = AuthService(); // Initialize here
    _themeProvider.addListener(_handleThemeChange);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _notifications.add(message);
      print('Message received: ${message.notification?.title}');
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Message clicked!');
    });

    FirebaseMessaging.instance.getToken().then((token) {
      print("FCM Token: $token");
    });
  }

  void _handleThemeChange() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _themeProvider.removeListener(_handleThemeChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Budget Tracker',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: _themeProvider.themeMode,
      home: StreamBuilder(
        stream: _authService.authStateChanges,
        builder: (context, snapshot) {
          // Show loading while checking auth state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: Color(0xFF4CAF50)),
              ),
            );
          }

          debugPrint(
            'Auth state snapshot: ${snapshot.hasData}, data: ${snapshot.data}',
          );

          // If user is authenticated, show HomeScreen
          // Otherwise, show OnboardingScreen
          if (snapshot.hasData && snapshot.data != null) {
            return const HomeScreen();
          }

          return const OnboardingScreen();
        },
      ),
    );
  }
}
