import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import 'user_data.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  await UserData.load();

  final hasAccount = await UserData.accountExists();
  if (isLoggedIn && !hasAccount) {
    await prefs.setBool('isLoggedIn', false);
    runApp(const MyApp(isLoggedIn: false));
  } else {
    runApp(MyApp(isLoggedIn: isLoggedIn));
  }
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: isLoggedIn ? const HomeScreen() : const LoginPage(),
    );
  }
}