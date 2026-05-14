import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'user_data.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _image;
  Uint8List? _webImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadSavedImage();
  }

  void _loadSavedImage() {
    if (kIsWeb) {
      if (UserData.profileImageBase64.isNotEmpty) {
        setState(() {
          _webImage = base64Decode(UserData.profileImageBase64);
        });
      }
    } else {
      if (UserData.profileImage.isNotEmpty) {
        final file = File(UserData.profileImage);
        if (file.existsSync()) {
          setState(() => _image = file);
        }
      }
    }
  }

  Future<void> pickImage() async {
    final XFile? pickedFile =
    await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        final base64Str = base64Encode(bytes);
        await UserData.saveImageBase64(base64Str);
        setState(() => _webImage = bytes);
      } else {
        await UserData.saveImage(pickedFile.path);
        setState(() => _image = File(pickedFile.path));
      }
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2D1B4E),
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Logout",
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text("Are you sure you want to logout?",
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel",
                style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Logout",
                style: TextStyle(
                    color: Colors.orange, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await UserData.logout();
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (ctx) => const LoginPage()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E0F3C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E0F3C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Profile",
            style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              GestureDetector(
                onTap: pickImage,
                child: kIsWeb
                    ? (_webImage != null
                    ? ClipOval(
                    child: Image.memory(_webImage!,
                        width: 110,
                        height: 110,
                        fit: BoxFit.cover))
                    : defaultAvatar())
                    : (_image != null
                    ? ClipOval(
                    child: Image.file(_image!,
                        width: 110,
                        height: 110,
                        fit: BoxFit.cover))
                    : defaultAvatar()),
              ),

              const SizedBox(height: 15),
              Text(UserData.name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text(UserData.email,
                  style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 25),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  statCard("Coins", "160", Icons.monetization_on),
                  statCard("Goals", "10", Icons.flag),
                  statCard("Badges", "10", Icons.emoji_events),
                ],
              ),

              const SizedBox(height: 25),

              sectionTitle("My Activity"),
              optionTile(Icons.flag, "My Goals"),
              optionTile(Icons.sports_esports, "My Bets"),
              optionTile(Icons.emoji_events, "Achievements"),

              const SizedBox(height: 20),

              sectionTitle("Settings"),
              optionTile(Icons.card_giftcard, "Refer & Earn"),
              optionTile(Icons.support_agent, "Contact Us"),
              optionTile(Icons.description, "Terms & Conditions"),
              optionTile(Icons.lock, "Privacy Policy"),

              const SizedBox(height: 30),

              GestureDetector(
                onTap: _handleLogout,
                child: Container(
                  height: 50,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Colors.orange, Colors.red]),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: const Center(
                    child: Text("Logout",
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget defaultAvatar() {
    return Container(
      width: 110,
      height: 110,
      decoration: const BoxDecoration(
          color: Colors.white24, shape: BoxShape.circle),
      child: const Icon(Icons.camera_alt, color: Colors.white, size: 30),
    );
  }

  Widget statCard(String title, String value, IconData icon) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: const Color(0xFF2D1B4E),
          borderRadius: BorderRadius.circular(15)),
      child: Column(
        children: [
          Icon(icon, color: Colors.white70),
          const SizedBox(height: 5),
          Text(title,
              style: const TextStyle(color: Colors.white70, fontSize: 11)),
          const SizedBox(height: 5),
          Text(value,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget sectionTitle(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500)),
      ),
    );
  }

  Widget optionTile(IconData icon, String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
          color: const Color(0xFF2D1B4E),
          borderRadius: BorderRadius.circular(15)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(children: [
            Icon(icon, color: Colors.white70),
            const SizedBox(width: 10),
            Text(text, style: const TextStyle(color: Colors.white)),
          ]),
          const Icon(Icons.arrow_forward_ios,
              size: 16, color: Colors.white),
        ],
      ),
    );
  }
}