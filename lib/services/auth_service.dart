import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class AuthException implements Exception {
  final String message;
  final String? code;

  const AuthException(this.message, {this.code});

  @override
  String toString() => message;
}

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  bool _initialized = false;

  bool get isInitialized => _initialized;

  Future<bool> tryInitialize() async {
    if (_initialized) return true;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _initialized = true;
      return true;
    } catch (_) {
      _initialized = false;
      return false;
    }
  }

  FirebaseAuth _requireAuth() {
    if (!_initialized) {
      throw const AuthException(
        'Layanan Firebase belum terkonfigurasi. Pastikan file google-services.json sudah terpasang.',
        code: 'firebase-not-configured',
      );
    }
    return FirebaseAuth.instance;
  }

  User? get currentUser {
    if (!_initialized) return null;
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  bool get isSignedIn => currentUser != null;

  Future<String?> getIdToken({bool forceRefresh = false}) async {
    final user = currentUser;
    if (user == null) return null;
    return user.getIdToken(forceRefresh);
  }

  Future<User> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await tryInitialize();
    final auth = _requireAuth();
    try {
      final credential = await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException('Gagal masuk ke akun.');
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e), code: e.code);
    }
  }

  Future<User> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    await tryInitialize();
    final auth = _requireAuth();
    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException('Gagal membuat akun.');
      }
      await user.updateDisplayName(name.trim());
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e), code: e.code);
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await tryInitialize();
    final auth = _requireAuth();
    try {
      await auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e), code: e.code);
    }
  }

  Future<void> reauthenticateWithPassword(String currentPassword) async {
    final auth = _requireAuth();
    final user = auth.currentUser;
    if (user == null || user.email == null) {
      throw const AuthException(
        'Sesi akun tidak ditemukan. Silakan masuk kembali.',
        code: 'no-current-user',
      );
    }
    try {
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e), code: e.code);
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await reauthenticateWithPassword(currentPassword);
    final user = _requireAuth().currentUser!;
    try {
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e), code: e.code);
    }
  }

  Future<void> signOut() async {
    if (!_initialized) return;
    await FirebaseAuth.instance.signOut();
  }

  static String mapErrorCode(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Format alamat email tidak valid.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk dengan akun tersebut.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah. Gunakan minimal 8 karakter.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi beberapa menit lagi.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet. Periksa jaringan Anda.';
      case 'requires-recent-login':
        return 'Demi keamanan, silakan masuk ulang terlebih dahulu.';
      default:
        return 'Autentikasi gagal ($code). Silakan coba lagi.';
    }
  }

  String _mapFirebaseError(FirebaseAuthException e) => mapErrorCode(e.code);
}
