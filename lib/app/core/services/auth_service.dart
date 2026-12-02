import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends GetxService {
  static AuthService get to => Get.find<AuthService>();

  static const String _keyIsLoggedIn = 'auth_is_logged_in';
  static const String _keyUserEmail = 'auth_user_email';

  FirebaseAuth? _auth;
  late final SharedPreferences _prefs;

  final isLoggedIn = false.obs;
  final currentUserEmail = ''.obs;
  final currentUserId = ''.obs;

  String? redirectRoute;

  Future<AuthService> init({SharedPreferences? prefs}) async {
    _prefs = prefs ?? await SharedPreferences.getInstance();
    isLoggedIn.value = _prefs.getBool(_keyIsLoggedIn) ?? false;
    currentUserEmail.value = _prefs.getString(_keyUserEmail) ?? '';

    try {
      _auth = FirebaseAuth.instance;
      _auth!.authStateChanges().listen((user) {
        if (user != null) {
          isLoggedIn.value = true;
          currentUserEmail.value = user.email ?? '';
          currentUserId.value = user.uid;
        } else {
          isLoggedIn.value = false;
          currentUserEmail.value = '';
          currentUserId.value = '';
        }
      });
    } catch (e) {
      // Firebase belum siap di platform ini
      _auth = null;
    }

    return this;
  }

  Future<void> register(String email, String password) async {
    if (_auth != null) {
      final credential = await _auth!.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      isLoggedIn.value = user != null;
      currentUserEmail.value = user?.email ?? email.trim();
      currentUserId.value = user?.uid ?? '';
    }
    await _prefs.setBool(_keyIsLoggedIn, true);
    await _prefs.setString(_keyUserEmail, currentUserEmail.value);
  }

  Future<void> login(String email, String password) async {
    if (_auth != null) {
      final credential = await _auth!.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      isLoggedIn.value = user != null;
      currentUserEmail.value = user?.email ?? email.trim();
      currentUserId.value = user?.uid ?? '';
    }
    await _prefs.setBool(_keyIsLoggedIn, true);
    await _prefs.setString(_keyUserEmail, currentUserEmail.value);
  }

  Future<void> logout() async {
    if (_auth != null) {
      await _auth!.signOut();
    }
    isLoggedIn.value = false;
    currentUserEmail.value = '';
    currentUserId.value = '';
    redirectRoute = null;
    await _prefs.remove(_keyIsLoggedIn);
    await _prefs.remove(_keyUserEmail);
  }

  static String mapFirebaseAuthError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'Email ini sudah terdaftar. Silakan login.';
        case 'invalid-email':
          return 'Format email tidak valid.';
        case 'weak-password':
          return 'Kata sandi minimal 6 karakter.';
        case 'user-not-found':
          return 'Akun tidak ditemukan. Silakan daftar dulu.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Email atau kata sandi salah.';
        case 'operation-not-allowed':
          return 'Metode login Email/Password belum diaktifkan di Firebase Console.';
        case 'too-many-requests':
          return 'Terlalu banyak percobaan. Coba lagi nanti.';
        default:
          return 'Gagal: ${error.message ?? error.code}';
      }
    }
    return 'Terjadi kesalahan: ${error.toString()}';
  }
}
