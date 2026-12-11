import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import 'login_screen.dart';
import 'home_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  Future<void> checkSession() async {
    await Future.delayed(const Duration(seconds: 2));

    bool rememberMe = await StorageService.getRememberMe();
    String? token = await StorageService.getToken();

    if (rememberMe && token != null) {
      try {
        bool valid = await AuthService.checkSession(token);

        if (valid) {
          Get.offAll(() => const HomeScreen());
          return;
        }
      } catch (e) {
        // Connection issue: let the user log in again.
      }

      await StorageService.clearSession();
    }

    Get.offAll(() => const LoginScreen());
  }

  @override
  Widget build(BuildContext context) {
    checkSession();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/booknest_logo.png',
              height: 90,
            ),

            const SizedBox(height: 12),

            const Text(
              'BookNest',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),

            const Text(
              'Discover Your Next Read',
              style: TextStyle(
                color: AppColors.grey,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 35),

            const CircularProgressIndicator(
              color: AppColors.purple,
              strokeWidth: 2,
            ),
          ],
        ),
      ),
    );
  }
}