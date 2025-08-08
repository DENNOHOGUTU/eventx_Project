import 'package:eventx/pages/home.dart';
import 'package:eventx/pages/signup.dart';
import 'package:eventx/services/auth.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // <-- ADDED
import 'package:local_auth/local_auth.dart'; // <-- ADDED

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // --- State Variables ---
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  // --- Styles ---
  static const Color primaryColor = Color(0xFF6351EC);
  static const Color lightTextColor = Color(0xFF8A8A8E);
  static const Color formFieldBgColor = Color(0xFFF7F7F9);
  static const Color errorColor = Colors.redAccent;

  // --- BIOMETRIC STATE ---
  final LocalAuthentication auth = LocalAuthentication();
  bool _isBiometricAvailable = false;
  // --- END BIOMETRIC STATE ---

  @override
  void initState() {
    super.initState();
    _checkBiometrics(); // Check for biometric support on page load
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // --- LOGIC: Handle Email & Password Login ---
  Future<void> _logInWithEmail() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      User? user = await AuthMethods().logInWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (user != null && mounted) {
        // SUCCESS!
        // TODO: Securely store the user's credentials (e.g., email)
        // so biometric login can use it next time. Use 'flutter_secure_storage'.
        _navigateToHome();
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        String message = "An error occurred. Please try again.";
        if (e.code == 'user-not-found' ||
            e.code == 'wrong-password' ||
            e.code == 'invalid-credential') {
          message = "Incorrect email or password.";
        }
        _showErrorSnackBar(message);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // --- LOGIC: Handle Biometric Login ---
  Future<void> _checkBiometrics() async {
    try {
      _isBiometricAvailable = await auth.canCheckBiometrics;
    } on PlatformException catch (e) {
      _isBiometricAvailable = false;
      print(e);
    }
    if (!mounted) return;
    setState(() {}); // Re-render to show/hide the button
  }

  Future<void> _authenticateWithBiometrics() async {
    bool authenticated = false;
    try {
      authenticated = await auth.authenticate(
        localizedReason: 'Scan your fingerprint or face to log in to EventX',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } on PlatformException catch (e) {
      print(e);
      _showErrorSnackBar("Biometric error: ${e.message}");
      return;
    }
    if (!mounted) return;

    if (authenticated) {
      // SUCCESS! Now, you need to log the user in using saved credentials.
      // This part requires a secure storage solution like 'flutter_secure_storage'.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Biometric success! TODO: Log in with stored credentials.',
          ),
        ),
      );
      // Example of what to do next:
      // 1. Retrieve saved email/password from flutter_secure_storage.
      // 2. Call your `AuthMethods().logInWithEmail(...)` with the saved credentials.
      // 3. If successful, navigate to the home page.
      _navigateToHome();
    }
  }
  // --- END BIOMETRIC LOGIC ---

  // --- HELPER METHODS for UI & Navigation ---
  void _navigateToHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const Home()),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: errorColor, content: Text(message)),
    );
  }

  // --- UI: The main build method ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ... (Your Logo and Titles remain the same) ...
                const Text(
                  "Welcome Back!",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Log in to continue your event journey.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: lightTextColor),
                ),
                const SizedBox(height: 32),

                // Social & Biometric Login Section
                _buildSocialAndBiometricLogins(), // <-- Replaced with a helper method
                const SizedBox(height: 24),

                _buildDivider(),
                const SizedBox(height: 24),

                // ... (Your Form, Login Button, and Sign Up Link remain the same) ...
                // Login Form
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildTextFormField(
                        controller: _emailController,
                        hintText: "Email Address",
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null ||
                              !RegExp(
                                r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$",
                              ).hasMatch(value)) {
                            return 'Please enter a valid email';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildTextFormField(
                        controller: _passwordController,
                        hintText: "Password",
                        prefixIcon: Icons.lock_outline,
                        obscureText: _obscurePassword,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: lightTextColor,
                          ),
                          onPressed:
                              () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                        ),
                        validator: (value) {
                          if (value == null || value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _logInWithEmail,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child:
                              _isLoading
                                  ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                  : const Text(
                                    "Log In",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                    ),
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _buildSignUpLink(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- UI HELPER WIDGETS ---

  // NEW HELPER WIDGET for social buttons
  Widget _buildSocialAndBiometricLogins() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Google Sign-in Button
        Expanded(
          child: ElevatedButton.icon(
            onPressed:
                _isLoading
                    ? null
                    : () => AuthMethods().signInWithGoogle(context),
            icon: const Icon(
              Icons.g_mobiledata,
              color: Colors.white,
            ), // Placeholder
            label: const Text(
              "Sign in with Google",
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        // Conditionally add the Biometric button
        if (_isBiometricAvailable) ...[
          const SizedBox(width: 16),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              padding: const EdgeInsets.all(12),
              icon: const Icon(
                Icons.fingerprint,
                size: 28,
                color: primaryColor,
              ),
              onPressed: _isLoading ? null : _authenticateWithBiometrics,
              tooltip: 'Login with Biometrics',
            ),
          ),
        ],
      ],
    );
  }

  // ... (Your other _build... helper methods remain exactly the same) ...
  Widget _buildDivider() {
    return const Row(
      children: [
        Expanded(child: Divider()),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0),
          child: Text("OR", style: TextStyle(color: lightTextColor)),
        ),
        Expanded(child: Divider()),
      ],
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
    bool obscureText = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(prefixIcon, color: lightTextColor),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: formFieldBgColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildSignUpLink(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Don't have an account? ",
          style: TextStyle(color: lightTextColor),
        ),
        GestureDetector(
          onTap: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (context) => const SignUp()));
          },
          child: const Text(
            "Sign Up",
            style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
