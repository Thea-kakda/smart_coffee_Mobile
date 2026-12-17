import '../../../app/config/app_environment.dart';
import '../domain/auth_models.dart';
import '../domain/auth_repository.dart';
import 'auth_api_service.dart';
import 'native_refresh_session_adapter.dart';

final class RemoteAuthRepository implements AuthRepository {
  RemoteAuthRepository({
    required AppEnvironment environment,
    required NativeRefreshSessionAdapter refreshSession,
    AuthApiService? service,
  }) : _environment = environment,
       _refreshSession = refreshSession,
       _service =
           service ??
           AuthApiService(
             environment: environment,
             refreshSession: refreshSession,
           );

  final AppEnvironment _environment;
  final NativeRefreshSessionAdapter _refreshSession;
  final AuthApiService _service;

  @override
  Future<void> initialize() => _refreshSession.initialize();

  @override
  Future<bool> hasRefreshSession() async =>
      await _refreshSession.readFor(_authUri('refresh')) != null;

  @override
  Future<AuthResponse> login(LoginRequest request) => _service.login(request);

  @override
  Future<AuthResponse> register(RegisterRequest request) =>
      _service.register(request);

  @override
  Future<AuthResponse> refresh() => _service.refresh();

  @override
  Future<UserResponse> currentUser(String accessToken) =>
      _service.me(accessToken);

  @override
  Future<void> logout() => _service.logout();

  @override
  Future<void> logoutAll(String accessToken) => _service.logoutAll(accessToken);

  @override
  void cancelPrivateRequests() => _service.cancelPrivateRequests();

  @override
  Future<void> clearRefreshSession() => _refreshSession.clear();

  Uri _authUri(String endpoint) {
    final root = _environment.apiBaseUri.toString().replaceFirst(
      RegExp(r'/+$'),
      '',
    );
    return Uri.parse('$root/api/v1/auth/$endpoint');
  }
}
