import 'package:flutter_test/flutter_test.dart';
import 'package:ai_calorie_tracker/services/auth_service.dart';

void main() {
  group('AuthService.mapErrorCode', () {
    test('maps invalid credentials to user-friendly Indonesian message', () {
      expect(
        AuthService.mapErrorCode('wrong-password'),
        'Email atau kata sandi salah.',
      );
      expect(
        AuthService.mapErrorCode('invalid-credential'),
        'Email atau kata sandi salah.',
      );
      expect(
        AuthService.mapErrorCode('email-already-in-use'),
        contains('sudah terdaftar'),
      );
      expect(
        AuthService.mapErrorCode('network-request-failed'),
        contains('koneksi internet'),
      );
    });
  });
}
