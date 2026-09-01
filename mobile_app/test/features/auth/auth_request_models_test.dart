import 'package:darra_app/features/auth/domain/models/auth_request_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Auth request models', () {
    test('login uses the exact NestJS request contract', () {
      const LoginRequest request = LoginRequest(
        identifier: ' user@example.test ',
        password: 'Password123',
        rememberMe: true,
      );

      expect(request.toJson(), <String, dynamic>{
        'identifier': 'user@example.test',
        'password': 'Password123',
        'rememberMe': true,
      });
    });

    test('registration uses only the approved NestJS fields', () {
      const RegisterRequest request = RegisterRequest(
        fullName: ' Synthetic User ',
        username: 'Synthetic_User',
        mobileNumber: '+962790000000',
        email: ' SYNTHETIC@EXAMPLE.TEST ',
        password: 'Password123',
        confirmPassword: 'Password123',
        termsAccepted: true,
        termsVersion: '1.0',
      );

      final Map<String, dynamic> json = request.toJson();

      expect(json, <String, dynamic>{
        'fullName': 'Synthetic User',
        'username': 'synthetic_user',
        'mobileNumber': '+962790000000',
        'email': 'synthetic@example.test',
        'password': 'Password123',
        'confirmPassword': 'Password123',
        'termsAccepted': true,
        'termsVersion': '1.0',
      });

      expect(json, isNot(contains('acceptedTerms')));
      expect(json, isNot(contains('termsAcceptedAt')));
      expect(json, isNot(contains('mockCardProfile')));
    });
  });
}
