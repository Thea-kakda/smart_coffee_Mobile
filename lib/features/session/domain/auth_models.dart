import '../../../core/api/api_envelope.dart';

final class LoginRequest {
  const LoginRequest({required this.email, required this.password});

  final String email;
  final String password;

  ApiJsonObject toJson() => {'email': email, 'password': password};
}

final class RegisterRequest {
  const RegisterRequest({
    required this.fullName,
    required this.email,
    required this.password,
    required this.preferredLanguage,
  });

  final String fullName;
  final String email;
  final String password;
  final String preferredLanguage;

  ApiJsonObject toJson() => {
    'fullName': fullName,
    'email': email,
    'password': password,
    'preferredLanguage': preferredLanguage,
  };
}

final class AuthResponse {
  const AuthResponse({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.preferredLanguage,
    required this.accessToken,
  });

  factory AuthResponse.fromJson(ApiJsonObject json) => AuthResponse(
    userId: requiredApiString(json, 'userId'),
    fullName: requiredApiString(json, 'fullName'),
    email: requiredApiString(json, 'email'),
    preferredLanguage: requiredApiString(json, 'preferredLanguage'),
    accessToken: requiredApiString(json, 'accessToken'),
  );

  final String userId;
  final String fullName;
  final String email;
  final String preferredLanguage;
  final String accessToken;
}

final class UserResponse {
  const UserResponse({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.preferredLanguage,
    required this.status,
  });

  factory UserResponse.fromJson(ApiJsonObject json) => UserResponse(
    userId: requiredApiString(json, 'userId'),
    fullName: requiredApiString(json, 'fullName'),
    email: requiredApiString(json, 'email'),
    preferredLanguage: requiredApiString(json, 'preferredLanguage'),
    status: requiredApiString(json, 'status'),
  );

  ApiJsonObject toJson() => {
    'userId': userId,
    'fullName': fullName,
    'email': email,
    'preferredLanguage': preferredLanguage,
    'status': status,
  };

  final String userId;
  final String fullName;
  final String email;
  final String preferredLanguage;
  final String status;
}
