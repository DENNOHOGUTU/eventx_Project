// lib/services/auth_wrapper.dart

import 'package:eventx/pages/home.dart';
import 'package:eventx/pages/login.dart';
import 'package:eventx/pages/signup.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      // This stream listens for login/logout events from Firebase
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // While checking, show a loading indicator
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // If the snapshot has data, the user is logged in
        if (snapshot.hasData) {
          return const Home(); // Go to the main app (Home Page)
        }

        // Otherwise, the user is not logged in
        return const LoginPage(); // Go to the Login Page
      },
    );
  }
}
