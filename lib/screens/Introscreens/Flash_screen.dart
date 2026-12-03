import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

final secureStorage = const FlutterSecureStorage();

class FlashScreen extends StatefulWidget {
  const FlashScreen({super.key});

  @override
  State<FlashScreen> createState() => _FlashScreenState();
}

class _FlashScreenState extends State<FlashScreen> {
  @override
  void initState() {
    super.initState();
    FlutterNativeSplash.remove();
    _checkLogin();
  }

  void _checkLogin() async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      final token = await secureStorage.read(key: 'auth_token');

      if (token != null && token.isNotEmpty) {
        // 🔥 Token exists → Go to Dashboard and clear stack
        Get.offAllNamed(RouterConts.dashboard);
        return;
      }
    } catch (e) {
      debugPrint("⚠️ SecureStorage decryption error after app update: $e");
      // Corrupted Keystore/SharedPreferences from previous version — auto-clear it programmatically
      try {
        await secureStorage.deleteAll();
      } catch (_) {}
    }

    // ❌ No token or corrupted/expired token → Go to Login safely
    if (mounted) {
      Get.offNamed(RouterConts.loginScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/flahscreenbackground.png"),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset("assets/images/mymediatorlogo.png"),
              const SizedBox(height: 10),
              Text(
                "MYMEDIATOR",
                style: FontFamilies.cinzelDecorativeBold
                    .copyWith(fontSize: 40.sp, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
