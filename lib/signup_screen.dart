import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'user_data.dart';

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

bool isValidPassword(String password) {
  return RegExp(r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[@$!%*?&#^]).{8,}$')
      .hasMatch(password);
}

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  bool isPasswordVisible = false;
  bool isConfirmVisible = false;
  bool isChecked = false;
  bool _isLoading = false;

  final TextEditingController name = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController password = TextEditingController();
  final TextEditingController confirm = TextEditingController();

  final FocusNode _nameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();

  bool _nameTouched = false;
  bool _emailTouched = false;
  bool _passwordTouched = false;
  bool _confirmTouched = false;
  bool _termsTouched = false;

  String? get _nameError {
    if (!_nameTouched) return null;
    if (name.text.trim().isEmpty) return "Full name is required.";
    return null;
  }

  String? get _emailError {
    if (!_emailTouched) return null;
    if (email.text.trim().isEmpty) return "Email address is required.";
    if (!isValidEmail(email.text.trim())) {
      return "Enter a valid email. Example: john@gmail.com";
    }
    return null;
  }

  String? get _passwordError {
    if (!_passwordTouched) return null;
    if (password.text.isEmpty) return "Password is required.";
    if (!isValidPassword(password.text)) {
      return "Min 8 chars • 1 uppercase • 1 lowercase • 1 number • 1 special char";
    }
    return null;
  }

  String? get _confirmError {
    if (!_confirmTouched) return null;
    if (confirm.text.isEmpty) return "Please confirm your password.";
    if (confirm.text != password.text) return "Passwords do not match.";
    return null;
  }

  @override
  void initState() {
    super.initState();

    _nameFocus.addListener(() => setState(() {}));
    _emailFocus.addListener(() => setState(() {
      if (!_emailFocus.hasFocus && email.text.isNotEmpty)
        _emailTouched = true;
    }));
    _passwordFocus.addListener(() => setState(() {
      if (!_passwordFocus.hasFocus && password.text.isNotEmpty)
        _passwordTouched = true;
    }));
    _confirmFocus.addListener(() => setState(() {
      if (!_confirmFocus.hasFocus && confirm.text.isNotEmpty)
        _confirmTouched = true;
    }));

    name.addListener(() => setState(() {
      if (name.text.isNotEmpty) _nameTouched = true;
    }));
    email.addListener(() => setState(() {
      if (email.text.isNotEmpty) _emailTouched = true;
    }));
    password.addListener(() => setState(() {
      if (password.text.isNotEmpty) _passwordTouched = true;
    }));
    confirm.addListener(() => setState(() {
      if (confirm.text.isNotEmpty) _confirmTouched = true;
    }));
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    name.dispose();
    email.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    // Force all fields touched so errors appear
    setState(() {
      _nameTouched = true;
      _emailTouched = true;
      _passwordTouched = true;
      _confirmTouched = true;
      _termsTouched = true;
    });

    // 1. Terms check — inline only, no popup
    if (!isChecked) return;

    // 2. Field validation
    if (_nameError != null) {
      _nameFocus.requestFocus();
      return;
    }
    if (_emailError != null) {
      _emailFocus.requestFocus();
      return;
    }
    if (_passwordError != null) {
      _passwordFocus.requestFocus();
      return;
    }
    if (_confirmError != null) {
      _confirmFocus.requestFocus();
      return;
    }

    setState(() => _isLoading = true);

    // 3. Duplicate email check
    await UserData.load();
    final existingEmail = UserData.email.toLowerCase().trim();
    final newEmail = email.text.trim().toLowerCase();

    if (existingEmail.isNotEmpty && existingEmail == newEmail) {
      setState(() => _isLoading = false);
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF2D1B4E),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: const Text("Email Taken",
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
          content: const Text(
              "An account with this email already exists. Please sign in.",
              style: TextStyle(color: Colors.white70)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("OK",
                  style: TextStyle(
                      color: Colors.orange, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
      _emailFocus.requestFocus();
      return;
    }

    // 4. Save new account
    UserData.name = name.text.trim();
    UserData.email = newEmail;
    UserData.password = password.text;
    await UserData.save();

    setState(() => _isLoading = false);

    if (!mounted) return;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2D1B4E),
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text("Success!",
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
            "Account created successfully! Please sign in.",
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Sign In",
                style: TextStyle(
                    color: Colors.orange, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (ctx) => const LoginPage()),
          (route) => false,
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
              colors: [Color(0xFF2E1A47), Color(0xFF1B1230)],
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
                      const SizedBox(height: 20),
                      Image.asset("assets/icons/logo1.png", height: 100),
                      const SizedBox(height: 10),
                      const Text("Sign Up To Betrhealth",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold)),
                      const Text("Your smart fitness journey starts here",
                          style: TextStyle(color: Colors.white70)),
                      const SizedBox(height: 30),

                      _buildField(
                        label: "Full Name",
                        controller: name,
                        focusNode: _nameFocus,
                        icon: Icons.person,
                        errorText: _nameError,
                      ),
                      _buildField(
                        label: "Email Address",
                        controller: email,
                        focusNode: _emailFocus,
                        icon: Icons.email,
                        errorText: _emailError,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      _buildPassword(
                        label: "Password",
                        controller: password,
                        focusNode: _passwordFocus,
                        visible: isPasswordVisible,
                        toggle: () => setState(
                                () => isPasswordVisible = !isPasswordVisible),
                        errorText: _passwordError,
                      ),
                      _buildPassword(
                        label: "Confirm Password",
                        controller: confirm,
                        focusNode: _confirmFocus,
                        visible: isConfirmVisible,
                        toggle: () => setState(
                                () => isConfirmVisible = !isConfirmVisible),
                        errorText: _confirmError,
                      ),

                      const SizedBox(height: 10),

                      // ── Checkbox + inline error ──
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Checkbox(
                            value: isChecked,
                            activeColor: Colors.red,
                            side: BorderSide(
                              color: (_termsTouched && !isChecked)
                                  ? Colors.redAccent
                                  : Colors.white54,
                              width: 2,
                            ),
                            onChanged: (value) => setState(() {
                              isChecked = value!;
                              _termsTouched = true;
                            }),
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: RichText(
                                text: const TextSpan(
                                  style: TextStyle(fontSize: 13),
                                  children: [
                                    TextSpan(
                                      text: "By continuing, you agree to our ",
                                      style: TextStyle(color: Colors.white70),
                                    ),
                                    TextSpan(
                                      text:
                                      "Terms & Conditions, Privacy & Cookie Policy",
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Inline error — no popup
                      if (_termsTouched && !isChecked)
                        Padding(
                          padding:
                          const EdgeInsets.only(left: 12, bottom: 6),
                          child: Row(
                            children: const [
                              Icon(Icons.error_outline,
                                  color: Colors.redAccent, size: 14),
                              SizedBox(width: 4),
                              Text(
                                "Please accept the Terms & Conditions.",
                                style: TextStyle(
                                    color: Colors.redAccent, fontSize: 12),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 20),

                      GestureDetector(
                        onTap: _isLoading ? null : _handleRegister,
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
                                : const Text("Register",
                                style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ),

                      const Spacer(),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Already have an account? ",
                              style: TextStyle(color: Colors.white)),
                          GestureDetector(
                            onTap: () => Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (ctx) => const LoginPage()),
                            ),
                            child: const Text("Sign In",
                                style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                  decorationColor: Colors.red,
                                )),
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

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required FocusNode focusNode,
    required IconData icon,
    String? errorText,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            border: Border.all(
              color: hasError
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
            keyboardType: keyboardType,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              icon: Icon(icon, color: Colors.white70),
              hintText: label,
              hintStyle: const TextStyle(color: Colors.white54),
              border: InputBorder.none,
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: hasError
              ? Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.error_outline,
                    color: Colors.redAccent, size: 14),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    errorText,
                    style: const TextStyle(
                        color: Colors.redAccent, fontSize: 12),
                  ),
                ),
              ],
            ),
          )
              : const SizedBox(height: 11),
        ),
      ],
    );
  }

  Widget _buildPassword({
    required String label,
    required TextEditingController controller,
    required FocusNode focusNode,
    required bool visible,
    required VoidCallback toggle,
    String? errorText,
  }) {
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            border: Border.all(
              color: hasError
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
            obscureText: !visible,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              icon: const Icon(Icons.lock, color: Colors.white70),
              hintText: label,
              hintStyle: const TextStyle(color: Colors.white54),
              suffixIcon: IconButton(
                icon: Icon(
                    visible ? Icons.visibility : Icons.visibility_off,
                    color: Colors.white70),
                onPressed: toggle,
              ),
              border: InputBorder.none,
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: hasError
              ? Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.error_outline,
                    color: Colors.redAccent, size: 14),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    errorText,
                    style: const TextStyle(
                        color: Colors.redAccent, fontSize: 12),
                  ),
                ),
              ],
            ),
          )
              : const SizedBox(height: 11),
        ),
      ],
    );
  }
}