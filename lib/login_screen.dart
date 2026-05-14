import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'signup_screen.dart';
import 'user_data.dart';
import 'home_screen.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

bool isValidEmail(String email) {
  final trimmed = email.trim();
  if (trimmed.isEmpty) return false;
  if (!trimmed.contains('@')) return false;
  final parts = trimmed.split('@');
  if (parts.length != 2) return false;
  if (parts[0].isEmpty || parts[1].isEmpty) return false;
  if (!parts[1].contains('.')) return false;
  final domainParts = parts[1].split('.');
  if (domainParts.last.length < 2) return false;
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$').hasMatch(trimmed);
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool isPasswordVisible = false;
  bool _isLoading = false;

  final TextEditingController email = TextEditingController();
  final TextEditingController password = TextEditingController();

  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  String? _emailError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();

    _emailFocus.addListener(() {
      if (!_emailFocus.hasFocus) {
        // Validate when email field loses focus
        if (email.text.trim().isEmpty) {
          setState(() => _emailError = "Please enter your email address.");
        } else if (!isValidEmail(email.text.trim())) {
          setState(() => _emailError = "Enter a valid email. Example: john@gmail.com");
        } else {
          setState(() => _emailError = null);
        }
      } else {
        // Clear error when field gains focus
        setState(() => _emailError = null);
      }
    });

    _passwordFocus.addListener(() {
      if (!_passwordFocus.hasFocus) {
        // Validate when password field loses focus
        if (password.text.trim().isEmpty) {
          setState(() => _passwordError = "Please enter your password.");
        } else {
          setState(() => _passwordError = null);
        }
      } else {
        // Clear error when field gains focus
        setState(() => _passwordError = null);
      }
    });

    // Clear errors while user is actively typing
    email.addListener(() {
      if (_emailError != null) setState(() => _emailError = null);
    });
    password.addListener(() {
      if (_passwordError != null) setState(() => _passwordError = null);
    });
  }

  @override
  void dispose() {
    _emailFocus.dispose();
    _passwordFocus.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void showThemedDialog(String message, {String? title}) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF2D1B4E),
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title ?? "Notice",
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        content:
        Text(message, style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK",
                style: TextStyle(
                    color: Colors.orange, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void showNoInternetDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF2D1B4E),
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [
          Icon(Icons.wifi_off, color: Colors.red),
          SizedBox(width: 10),
          Text("No Internet",
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
        ]),
        content: const Text(
            "Please check your internet connection and try again.",
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK",
                style: TextStyle(
                    color: Colors.orange, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<bool> checkInternet() async {
    var result = await Connectivity().checkConnectivity();
    return result != ConnectivityResult.none;
  }

  Future<void> _handleLogin() async {
    if (_isLoading) return;

    // Clear previous errors before validating
    setState(() {
      _emailError = null;
      _passwordError = null;
    });

    if (!await checkInternet()) {
      showNoInternetDialog();
      return;
    }

    // Validate email
    if (email.text.trim().isEmpty) {
      setState(() => _emailError = "Please enter your email address.");
      _emailFocus.requestFocus();
      return;
    }

    if (!isValidEmail(email.text.trim())) {
      setState(() => _emailError = "Enter a valid email. Example: john@gmail.com");
      _emailFocus.requestFocus();
      return;
    }

    // Validate password
    if (password.text.trim().isEmpty) {
      setState(() => _passwordError = "Please enter your password.");
      _passwordFocus.requestFocus();
      return;
    }

    setState(() => _isLoading = true);

    final prefs = await SharedPreferences.getInstance();
    final storedEmail =
    (prefs.getString('email') ?? "").toLowerCase().trim();
    final storedPassword = prefs.getString('password') ?? "";
    final storedName = (prefs.getString('name') ?? "").trim();
    final storedImage = prefs.getString('profileImage') ?? "";
    final storedImageBase64 = prefs.getString('profileImageBase64') ?? "";

    setState(() => _isLoading = false);

    final enteredEmail = email.text.trim().toLowerCase();

    if (storedEmail.isEmpty) {
      showThemedDialog("No account found. Please sign up first.",
          title: "Account Not Found");
      return;
    }

    if (enteredEmail != storedEmail) {
      setState(() => _emailError =
      "No account found with this email. Please check and try again.");
      _emailFocus.requestFocus();
      return;
    }

    if (password.text != storedPassword) {
      setState(
              () => _passwordError = "Incorrect password. Please try again.");
      _passwordFocus.requestFocus();
      return;
    }

    UserData.name = storedName;
    UserData.email = storedEmail;
    UserData.password = storedPassword;
    UserData.profileImage = storedImage;
    UserData.profileImageBase64 = storedImageBase64;

    await prefs.setBool('isLoggedIn', true);

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
          (route) => false,
    );
  }

  void _showForgotPasswordDialog() {
    final TextEditingController forgotEmail = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2D1B4E),
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Forgot Password",
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: forgotEmail,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: "Enter your registered email",
            hintStyle: const TextStyle(color: Colors.white54),
            filled: true,
            fillColor: const Color(0xFF3A2555),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel",
                style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final prefs = await SharedPreferences.getInstance();
              final stored =
              (prefs.getString('email') ?? "").toLowerCase().trim();
              final storedPass = prefs.getString('password') ?? "";
              final entered = forgotEmail.text.trim().toLowerCase();
              if (stored.isNotEmpty && entered == stored) {
                showThemedDialog("Your password is: $storedPass",
                    title: "Password Found");
              } else {
                showThemedDialog("No account found with this email.",
                    title: "Email Not Found");
              }
            },
            child: const Text("Submit",
                style: TextStyle(
                    color: Colors.orange, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2C1745), Color(0xFF4B2A7B)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top -
                      MediaQuery.of(context).padding.bottom,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      const SizedBox(height: 30),
                      Image.asset("assets/icons/logo1.png", height: 100),
                      const SizedBox(height: 15),
                      const Text("Sign In To Betrhealth",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold)),
                      const Text("Your smart fitness journey starts here",
                          style: TextStyle(color: Colors.white70)),
                      const SizedBox(height: 30),

                      buildField("Email Address", email, _emailFocus,
                          Icons.email, _emailError),
                      buildPassword("Password", password, _passwordFocus,
                          _passwordError),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _showForgotPasswordDialog,
                          child: const Text("Forgot Password",
                              style: TextStyle(
                                  color: Colors.red,
                                  decoration: TextDecoration.underline,
                                  decorationColor: Colors.red,
                                  decorationThickness: 1)),
                        ),
                      ),

                      const SizedBox(height: 10),

                      GestureDetector(
                        onTap: _handleLogin,
                        child: Container(
                          height: 55,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                                colors: [Colors.orange, Colors.red]),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Center(
                            child: _isLoading
                                ? const CircularProgressIndicator(
                                color: Colors.white)
                                : const Text("Sign In",
                                style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ),

                      const Spacer(),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Don't have an account? ",
                              style: TextStyle(color: Colors.white70)),
                          GestureDetector(
                            onTap: () => Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const SignUpScreen()),
                            ),
                            child: const Text("Sign Up",
                                style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.underline,
                                    decorationColor: Colors.red,
                                    decorationThickness: 2)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildField(String label, TextEditingController controller,
      FocusNode focusNode, IconData icon, String? errorText) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            border: Border.all(
              color: errorText != null
                  ? Colors.redAccent
                  : focusNode.hasFocus
                  ? Colors.red
                  : Colors.transparent,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(12),
            color: const Color(0xFF3A2555),
          ),
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              icon: Icon(icon, color: Colors.white70),
              hintText: label,
              hintStyle: const TextStyle(color: Colors.white54),
              border: InputBorder.none,
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 8),
            child: Text(errorText,
                style: const TextStyle(
                    color: Colors.redAccent, fontSize: 12)),
          )
        else
          const SizedBox(height: 11),
      ],
    );
  }

  Widget buildPassword(String label, TextEditingController controller,
      FocusNode focusNode, String? errorText) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            border: Border.all(
              color: errorText != null
                  ? Colors.redAccent
                  : focusNode.hasFocus
                  ? Colors.red
                  : Colors.transparent,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(12),
            color: const Color(0xFF3A2555),
          ),
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            obscureText: !isPasswordVisible,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              icon: const Icon(Icons.lock, color: Colors.white70),
              hintText: label,
              hintStyle: const TextStyle(color: Colors.white54),
              suffixIcon: IconButton(
                icon: Icon(
                    isPasswordVisible
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: Colors.white70),
                onPressed: () =>
                    setState(() => isPasswordVisible = !isPasswordVisible),
              ),
              border: InputBorder.none,
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 8),
            child: Text(errorText,
                style: const TextStyle(
                    color: Colors.redAccent, fontSize: 12)),
          )
        else
          const SizedBox(height: 11),
      ],
    );
  }
}