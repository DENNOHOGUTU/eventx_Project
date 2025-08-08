/*import 'dart:async';
import 'package:eventx/services/auth_wrapper.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

// We need 'SingleTickerProviderStateMixin' for the animation controller
class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // 1. Setup the animation controller
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000), // 2-second animation
    );

    // 2. Create a "curved" animation for a more natural feel
    _animation = CurvedAnimation(
      parent: _controller,
      curve:
          Curves.easeIn, // The animation will start slow and speed up slightly
    );

    // 3. Start the animation
    _controller.forward();

    // 4. Setup the timer to navigate after the animation
    Timer(const Duration(milliseconds: 3000), _navigateToNextScreen);
  }

  void _navigateToNextScreen() {
    if (mounted) {
      // Use a simple FadeTransition route for a smooth exit
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const AuthWrapper(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C2E), // A premium dark background
      body: Center(
        // Use a FadeTransition and a ScaleTransition to combine the effects
        child: FadeTransition(
          opacity: _animation,
          child: ScaleTransition(
            scale: _animation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Your App Logo
                Image.asset(
                  'images/event_logo.png', // Make sure this path is correct!
                  height: 120,
                ),
                const SizedBox(height: 20),
                // App Name
                const Text(
                  "EventX",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white, // White text for the dark background
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
*/

import 'dart:async';
import 'package:eventx/services/auth_wrapper.dart'; // We will create this next
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    // Setup the animation
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_animationController);
    _animationController.forward();

    // Setup the timer for navigation
    Timer(const Duration(seconds: 3), _navigateToNextScreen);
  }

  void _navigateToNextScreen() {
    // Navigate to our new AuthWrapper which will decide the correct page
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const AuthWrapper()),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // A clean white background
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Your App Logo
              Image.asset(
                'images/event_logo.png', // Make sure this path is correct!
                height: 120,
              ),
              const SizedBox(height: 20),
              // App Name
              const Text(
                "EventX",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6351EC),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
