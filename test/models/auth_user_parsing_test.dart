import 'package:flutter_test/flutter_test.dart';
import 'package:kuri_crypto/models/auth_user.dart';

void main() {
  group('AuthUser JSON Parsing Tests', () {
    test('should parse level as integer', () {
      final json = {
        'id': '123',
        'email': 'test@example.com',
        'provider': 'phone',
        'level': 2, // Integer value
      };

      final user = AuthUser.fromJson(json);
      expect(user.level, equals(2));
    });

    test('should parse level as string', () {
      final json = {
        'id': '123',
        'email': 'test@example.com',
        'provider': 'phone',
        'level': '3', // String value
      };

      final user = AuthUser.fromJson(json);
      expect(user.level, equals(3));
    });

    test('should handle null level', () {
      final json = {
        'id': '123',
        'email': 'test@example.com',
        'provider': 'phone',
        'level': null,
      };

      final user = AuthUser.fromJson(json);
      expect(user.level, equals(1)); // Default value
    });

    test('should handle missing level field', () {
      final json = {
        'id': '123',
        'email': 'test@example.com',
        'provider': 'phone',
        // No level field
      };

      final user = AuthUser.fromJson(json);
      expect(user.level, equals(1)); // Default value
    });

    test('should handle invalid level string', () {
      final json = {
        'id': '123',
        'email': 'test@example.com',
        'provider': 'phone',
        'level': 'invalid', // Invalid string
      };

      final user = AuthUser.fromJson(json);
      expect(user.level, equals(1)); // Default value
    });

    test('should parse phone number correctly', () {
      final json = {
        'id': '123',
        'email': 'test@example.com',
        'phone_number': '+593983606090',
        'provider': 'phone',
        'level': 2,
      };

      final user = AuthUser.fromJson(json);
      expect(user.phoneNumber, equals('+593983606090'));
      expect(user.provider, equals('phone'));
    });
  });
}
