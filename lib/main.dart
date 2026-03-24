// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/follow_service.dart';
import 'providers/post_provider.dart';
import 'providers/thread_provider.dart';
import 'providers/post_provider.dart' show navigatorKey;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  print('✅ Firebase initialized successfully!');

  final authService = AuthService();
  await authService.loadSavedSession();

  final followService = FollowService();
  if (authService.isLoggedIn) {
    followService.setCurrentUser(authService.currentUser!['id'].toString());
  }

  runApp(MyApp(authService: authService, followService: followService));
}

class MyApp extends StatelessWidget {
  final AuthService authService;
  final FollowService followService;

  const MyApp({super.key, required this.authService, required this.followService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authService),
        ChangeNotifierProvider.value(value: followService),
        ChangeNotifierProvider(create: (_) => PostProvider()),
        ChangeNotifierProvider(create: (_) => ThreadProvider()),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        title: 'SpotiThreads',
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF001A0C),
          primaryColor: const Color(0xFF1DB954),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1DB954),
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        home: const SplashScreen(),
      ),
    );
  }
}