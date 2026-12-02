import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/auth_service.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    if (!AuthService.to.isLoggedIn.value) {
      // Simpan rute checkout secara eksplisit menggunakan string path
      AuthService.to.redirectRoute = '/checkout';

      Get.snackbar(
        'Akses Dibatasi',
        'Silakan masuk akun terlebih dahulu untuk melanjutkan proses pemesanan.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFF1E293B),
        colorText: Colors.white,
        icon: const Icon(Icons.lock_outline_rounded, color: Colors.orangeAccent),
      );

      // Kembalikan ke halaman login
      return const RouteSettings(name: '/login');
    }
    return null;
  }
}
