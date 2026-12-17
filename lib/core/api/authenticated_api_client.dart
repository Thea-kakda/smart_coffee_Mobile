import 'package:dio/dio.dart';

import '../../features/session/application/session_coordinator.dart';
import '../../features/session/data/auth_api_service.dart';
import '../../features/session/domain/auth_failure.dart';

/// Routes protected calls through the session's one-refresh/one-replay policy.
final class AuthenticatedApiClient {
  const AuthenticatedApiClient({required this.session, required this.authApi});

  final SessionCoordinator session;
  final AuthApiService authApi;

  Future<Response<Object?>> execute({
    required String method,
    required String path,
    Object? data,
    CancelToken? cancelToken,
  }) {
    return session.withAccessToken((token) async {
      final response = await authApi.executeAuthorized(
        method: method,
        path: path,
        accessToken: token,
        data: data,
        cancelToken: cancelToken,
      );
      if (response.statusCode == 401) {
        throw AuthFailure(code: 'AUTH_UNAUTHORIZED', statusCode: 401);
      }
      return response;
    });
  }
}
