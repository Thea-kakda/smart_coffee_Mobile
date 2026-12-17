import 'auth_models.dart';

abstract interface class AuthRepository {
  Future<void> initialize();
  Future<bool> hasRefreshSession();
  Future<AuthResponse> login(LoginRequest request);
  Future<AuthResponse> register(RegisterRequest request);
  Future<AuthResponse> refresh();
  Future<UserResponse> currentUser(String accessToken);
  Future<void> logout();
  Future<void> logoutAll(String accessToken);
  void cancelPrivateRequests();
  Future<void> clearRefreshSession();
}
