import 'package:flutter_test/flutter_test.dart';
import 'package:smart_coffee_mobile/core/api/api_envelope.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_models.dart';

void main() {
  test('login request uses backend JSON keys', () {
    expect(const LoginRequest(email: 'a@b.co', password: 'pw').toJson(), {
      'email': 'a@b.co',
      'password': 'pw',
    });
  });

  test('registration omits confirmation password', () {
    final json =
        const RegisterRequest(
          fullName: 'Sam Coffee',
          email: 'a@b.co',
          password: 'long-password',
          preferredLanguage: 'en',
        ).toJson();
    expect(
      json.keys,
      containsAll(['fullName', 'email', 'password', 'preferredLanguage']),
    );
    expect(json.containsKey('confirmPassword'), isFalse);
  });

  test('auth response uses exact fields and has no refresh token field', () {
    final response = AuthResponse.fromJson({
      'userId': 'id',
      'fullName': 'Sam Coffee',
      'email': 'a@b.co',
      'preferredLanguage': 'en-US',
      'accessToken': 'access',
    });
    expect(response.accessToken, 'access');
    expect(response.toString().contains('access'), isFalse);
    expect(
      () => AuthResponse.fromJson({'refreshToken': 'not-supported'}),
      throwsFormatException,
    );
  });

  test('current user DTO matches backend profile fields', () {
    final user = UserResponse.fromJson(
      apiJsonObjectFromValue({
        'userId': 'id',
        'fullName': 'Sam Coffee',
        'email': 'a@b.co',
        'preferredLanguage': 'km-KH',
        'status': 'ACTIVE',
      }),
    );
    expect(user.status, 'ACTIVE');
    expect(user.preferredLanguage, 'km-KH');
  });
}
