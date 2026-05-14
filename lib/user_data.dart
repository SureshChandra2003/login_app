import 'package:shared_preferences/shared_preferences.dart';

class UserData {
  static String name = "";
  static String email = "";
  static String password = "";
  static String profileImage = "";
  static String profileImageBase64 = "";

  static Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    email = email.toLowerCase().trim();
    await prefs.setString('name', name.trim());
    await prefs.setString('email', email);
    await prefs.setString('password', password);
    profileImage = "";
    profileImageBase64 = "";
    await prefs.setString('profileImage', '');
    await prefs.setString('profileImageBase64', '');
  }

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    name = (prefs.getString('name') ?? "").trim();
    email = (prefs.getString('email') ?? "").toLowerCase().trim();
    password = prefs.getString('password') ?? "";
    profileImage = prefs.getString('profileImage') ?? "";
    profileImageBase64 = prefs.getString('profileImageBase64') ?? "";
  }

  static Future<bool> accountExists() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString('email') ?? "").trim().isNotEmpty;
  }

  static Future<void> saveImage(String path) async {
    profileImage = path;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profileImage', path);
  }

  static Future<void> saveImageBase64(String base64Str) async {
    profileImageBase64 = base64Str;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profileImageBase64', base64Str);
  }

  static Future<void> setLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    name = "";
    email = "";
    password = "";
    profileImage = "";
    profileImageBase64 = "";
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }
}