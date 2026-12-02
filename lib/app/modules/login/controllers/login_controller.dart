import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController emailController;
  late final TextEditingController passwordController;

  final isLoading = false.obs;
  final isPasswordHidden = true.obs;

  @override
  void onInit() {
    super.onInit();
    emailController = TextEditingController();
    passwordController = TextEditingController();
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Alamat email wajib diisi';
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value.trim())) return 'Format email tidak valid';
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Kata sandi wajib diisi';
    if (value.length < 6) return 'Kata sandi minimal 6 karakter';
    if (!RegExp(r'[0-9]').hasMatch(value)) return 'Harus mengandung minimal 1 angka';
    return null;
  }

  void togglePasswordVisibility() {
    isPasswordHidden.value = !isPasswordHidden.value;
  }

  Future<void> login() async {
    if (formKey.currentState != null && !formKey.currentState!.validate()) return;

    isLoading.value = true;
    try {
      // 1. Login ke Firebase
      if (Get.isRegistered<AuthService>()) {
        await AuthService.to.login(
          emailController.text.trim(),
          passwordController.text,
        );
      }

      // 2. Baca returnRoute
      String? returnRoute;
      if (Get.isRegistered<AuthService>()) {
        returnRoute = AuthService.to.redirectRoute;
        AuthService.to.redirectRoute = null;
      }

      // 3. Snackbar Sukses
      Get.snackbar(
        'Berhasil Masuk 🎉',
        'Selamat datang, ${emailController.text.trim()}',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );

      // 4. Navigasi (Pakai offAllNamed!)
      if (returnRoute != null && returnRoute.isNotEmpty) {
        Get.offAllNamed(returnRoute);
      } else {
        Get.offAllNamed('/home'); // Sesuaikan string '/home' dengan route beranda kamu
      }
    } catch (e) {
      final msg = AuthService.mapFirebaseAuthError(e);
      Get.snackbar(
        'Gagal Masuk',
        msg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }
}
