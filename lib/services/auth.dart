// 📁 lib/services/auth.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:eventx/admin/home_admin.dart';
import 'package:eventx/pages/bottomnav.dart';
import 'package:eventx/pages/login.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthMethods {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _handleSuccessfulAuthentication(
    User user, {
    String? name,
  }) async {
    final userDocRef = _firestore.collection('users').doc(user.uid);
    final userDoc = await userDocRef.get();

    if (!userDoc.exists) {
      await userDocRef.set({
        'name': name ?? user.displayName ?? 'EventX User',
        'email': user.email ?? '',
        'photoUrl': user.photoURL ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'userId': user.uid,
        'bio': '',
        'role': 'user',
        'interests': [],
      });
    } else {
      final data = userDoc.data()!;
      if ((data['photoUrl'] == null || data['photoUrl'].isEmpty) &&
          user.photoURL != null) {
        await userDocRef.update({'photoUrl': user.photoURL});
      }
    }

    final updatedUserDoc = await userDocRef.get();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('userId', user.uid);
    await prefs.setString('userName', updatedUserDoc.get('name') ?? '');
    await prefs.setString('userImage', updatedUserDoc.get('photoUrl') ?? '');
    await prefs.setString('userEmail', updatedUserDoc.get('email') ?? '');
  }

  Future<User?> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    // ... This method is correct, no changes needed ...
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);
      User? user = userCredential.user;
      if (user != null) {
        await _handleSuccessfulAuthentication(user, name: name);
      }
      return user;
    } on FirebaseAuthException {
      rethrow;
    }
  }

  Future<User?> logInWithEmail({
    required String email,
    required String password,
  }) async {
    // ... This method is correct, no changes needed ...
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = userCredential.user;
      if (user != null) {
        await _handleSuccessfulAuthentication(user);
      }
      return user;
    } on FirebaseAuthException {
      rethrow;
    }
  }

  Future<void> logInAdmin({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    // ... This method is correct, no changes needed ...
  }

  // --- signInWithGoogle method is already correct ---
  Future<void> signInWithGoogle(BuildContext context) async {
    try {
      GoogleAuthProvider googleProvider = GoogleAuthProvider();
      final UserCredential userCredential = await _auth.signInWithPopup(
        googleProvider,
      );
      final User? user = userCredential.user;

      if (user != null && context.mounted) {
        await _handleSuccessfulAuthentication(user);
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const Bottomnav()),
          (route) => false,
        );
      }
    } catch (e) {
      debugPrint('Google sign-in error: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,
            content: Text("Google sign-in failed. Please try again."),
          ),
        );
      }
    }
  }

  // --- CORRECTED signOut METHOD ---
  Future<void> signOut(BuildContext context) async {
    try {
      // FIX: Use the static instance 'GoogleSignIn.instance'
      await GoogleSignIn().signOut();
      await _auth.signOut();

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginPage()),
          (Route<dynamic> route) => false,
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text("Error signing out: $e"),
          ),
        );
      }
    }
  }

  // --- CORRECTED deleteUser METHOD ---
  Future<void> deleteUser(BuildContext context) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      final user = _auth.currentUser;
      if (user == null) return;

      await _firestore.collection('users').doc(user.uid).delete();
      await user.delete();

      // FIX: Use a new instance of GoogleSignIn
      await GoogleSignIn().signOut();
      await _auth.signOut();

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (Route<dynamic> route) => false,
      );
    } on FirebaseAuthException catch (e) {
      String message = "Could not delete account.";
      if (e.code == 'requires-recent-login') {
        message =
            "This is a sensitive action. Please log out and log back in before trying again.";
      }
      scaffoldMessenger.showSnackBar(
        SnackBar(backgroundColor: Colors.red, content: Text(message)),
      );
    }
  }

  User? getCurrentUser() => _auth.currentUser;
}
