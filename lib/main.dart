import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'app/core/services/auth_service.dart';
import 'app/core/theme/app_theme.dart';
import 'app/data/local/storage_service.dart';
import 'app/routes/app_pages.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

    final storageService = await Get.putAsync(() => StorageService().init());
  await Get.putAsync(() => AuthService().init());

  // Tentukan halaman awal: kalau belum login, tendang ke Login
  final isLoggedIn = AuthService.to.isLoggedIn.value;
  final initialRoute = isLoggedIn ? AppPages.INITIAL : '/login'; 

  runApp(
    GetMaterialApp(
      title: "KicksStore",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: storageService.themeMode,
      initialRoute: initialRoute, // ← Paksa cek login di awal
      getPages: AppPages.routes,
    ),
  );
}
