import 'package:eventx/admin/ticket_event.dart';
import 'package:eventx/admin/upload_event.dart';
import 'package:eventx/ai/chat_screen.dart';
import 'package:eventx/pages/booking.dart';
import 'package:eventx/pages/home.dart';
import 'package:eventx/pages/login.dart';
import 'package:eventx/pages/profile.dart';
import 'package:eventx/pages/signup.dart';
import 'package:eventx/pages/splash_screen.dart';
import 'package:eventx/services/theme_provider.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Optional delay for splash screen
  await Future.delayed(const Duration(seconds: 3));

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'EventX',
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.themeMode,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.white,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const SplashScreenWrapper(),
    );
  }
}

class SplashScreenWrapper extends StatelessWidget {
  const SplashScreenWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // Direct user to SplashScreen, LoginPage, or Home
    return const SplashScreen(); // You can change this to LoginPage() or Home()
  }
}
