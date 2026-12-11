
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../views/home_screen.dart';

class AuthController extends GetxController {
  // User information
  final RxString accessToken = ''.obs;
  final RxString userName = ''.obs;
  final RxString userEmail = ''.obs;

  // Login fields
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // Sign Up fields
  final nameController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final obscurePassword = true.obs;
  final obscureConfirmPassword = true.obs;

  final rememberMe = true.obs;
  final isLoading = false.obs;

  void togglePassword() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleConfirmPassword() {
    obscureConfirmPassword.value =
        !obscureConfirmPassword.value;
  }

  // LOGIN
  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar('Error', 'Please enter email and password');
      return;
    }

    isLoading.value = true;

    try {
      final response = await AuthService.login(email, password);

      if (response['data'] != null &&
          response['data']['accessToken'] != null) {
        final data = response['data'];

        accessToken.value = data['accessToken'];
        userName.value = data['user']['name'] ?? '';
        userEmail.value = data['user']['email'] ?? '';

        if (rememberMe.value) {
          await StorageService.saveSession(accessToken.value);
        } else {
          await StorageService.clearSession();
        }

        Get.offAll(() => const HomeScreen());
      } else {
        Get.snackbar(
          'Login Failed',
          response['message'] ?? 'Unable to login',
        );
      }
    } catch (e) {
      Get.snackbar('Error', 'Unable to connect to server');
    } finally {
      isLoading.value = false;
    }
  }

  // SIGN UP
  Future<void> register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword =
        confirmPasswordController.text.trim();

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      Get.snackbar('Error', 'Please fill all fields');
      return;
    }

    if (!GetUtils.isEmail(email)) {
      Get.snackbar('Error', 'Enter a valid email address');
      return;
    }

    if (password.length < 6) {
      Get.snackbar('Error', 'Password must be at least 6 characters');
      return;
    }

    if (password != confirmPassword) {
      Get.snackbar('Error', 'Passwords do not match');
      return;
    }

    isLoading.value = true;

    try {
      final response = await AuthService.register(
        name,
        email,
        password,
      );

      if (response['data'] != null) {
        Get.back();

        Get.snackbar(
          'Success',
          'Account created. Please login.',
        );
      } else {
        Get.snackbar(
          'Registration Failed',
          response['message'] ?? 'Unable to create account',
        );
      }
    } catch (e) {
      Get.snackbar('Error', 'Unable to connect to server');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    confirmPasswordController.dispose();

    super.onClose();
  }
}
