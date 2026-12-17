import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

import '../../../app/config/app_environment.dart';
import '../../../core/api/api_envelope.dart';
import '../../../core/api/api_error.dart';
import '../../../core/api/api_exception.dart';
import '../domain/auth_failure.dart';
import '../domain/auth_models.dart';
import 'native_refresh_session_adapter.dart';

final class AuthApiService {
  AuthApiService({
    required AppEnvironment environment,
    required NativeRefreshSessionAdapter refreshSession,
    Dio? dio,
  }) : _environment = environment,
       _refreshSession = refreshSession,
       _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 12),
               sendTimeout: const Duration(seconds: 12),
               receiveTimeout: const Duration(seconds: 12),
               responseType: ResponseType.plain,
             ),
           );

  final AppEnvironment _environment;
  final NativeRefreshSessionAdapter _refreshSession;
  final Dio _dio;
  final Set<CancelToken> _privateRequests = {};

  Future<AuthResponse> login(LoginRequest request) =>
      _authPost('/api/v1/auth/login', request.toJson(), expectCookie: true);

  Future<AuthResponse> register(RegisterRequest request) =>
      _authPost('/api/v1/auth/register', request.toJson(), expectCookie: true);

  Future<AuthResponse> refresh() async {
    final uri = _uri('/api/v1/auth/refresh');
    final cookie = await _refreshSession.readFor(uri);
    if (cookie == null) {
      throw const AuthFailure(code: 'UNAUTHENTICATED', statusCode: 401);
    }
    final response = await _request(
      'POST',
      uri,
      headers: {'Cookie': 'refresh_token=${cookie.value}'},
      refreshRequest: true,
    );
    return _decodeAuth(response, requireCookie: true);
  }

  Future<UserResponse> me(String accessToken) async {
    final response = await _request(
      'GET',
      _uri('/api/v1/users/me'),
      headers: {'Authorization': 'Bearer $accessToken'},
      private: true,
    );
    _requireSuccess(response);
    return ApiResponse<UserResponse>.decode(
      _body(response),
      decodeData:
          (value) => UserResponse.fromJson(apiJsonObjectFromValue(value)),
    ).data;
  }

  Future<void> logout() async {
    final uri = _uri('/api/v1/auth/logout');
    final cookie = await _refreshSession.readFor(uri);
    final response = await _request(
      'POST',
      uri,
      headers:
          cookie == null
              ? const {}
              : {'Cookie': 'refresh_token=${cookie.value}'},
      refreshRequest: true,
    );
    if (response.statusCode != 204) _throwResponse(response);
  }

  Future<void> logoutAll(String accessToken) async {
    final uri = _uri('/api/v1/auth/logout-all');
    final cookie = await _refreshSession.readFor(uri);
    final headers = <String, String>{'Authorization': 'Bearer $accessToken'};
    if (cookie != null) headers['Cookie'] = 'refresh_token=${cookie.value}';
    final response = await _request(
      'POST',
      uri,
      headers: headers,
      refreshRequest: true,
    );
    if (response.statusCode != 204) _throwResponse(response);
  }

  Future<Response<Object?>> executeAuthorized({
    required String method,
    required String path,
    required String accessToken,
    Object? data,
    CancelToken? cancelToken,
  }) async {
    return _request(
      method,
      _uri(path),
      headers: {'Authorization': 'Bearer $accessToken'},
      data: data,
      private: true,
      cancelToken: cancelToken,
    );
  }

  void cancelPrivateRequests() {
    for (final token in _privateRequests.toList()) {
      token.cancel('Session generation changed');
    }
    _privateRequests.clear();
  }

  Future<AuthResponse> _authPost(
    String path,
    Map<String, Object?> body, {
    required bool expectCookie,
  }) async {
    final response = await _request('POST', _uri(path), data: body);
    return _decodeAuth(response, requireCookie: expectCookie);
  }

  Future<AuthResponse> _decodeAuth(
    Response<Object?> response, {
    required bool requireCookie,
  }) async {
    _requireSuccess(response);
    final result =
        ApiResponse<AuthResponse>.decode(
          _body(response),
          decodeData:
              (value) => AuthResponse.fromJson(apiJsonObjectFromValue(value)),
        ).data;
    if (requireCookie) {
      final cookies = response.headers.map['set-cookie'];
      if (cookies == null || cookies.length != 1) {
        throw const AuthFailure(code: 'SESSION_COOKIE_MISSING');
      }
      try {
        await _refreshSession.captureSetCookie(
          setCookie: cookies.single,
          apiBaseUri: _environment.apiBaseUri,
        );
      } on PlatformException {
        await _refreshSession.clear();
        throw const AuthFailure(code: 'SESSION_STORAGE_FAILED');
      } on FormatException {
        await _refreshSession.clear();
        throw const AuthFailure(code: 'SESSION_COOKIE_REJECTED');
      }
    }
    return result;
  }

  Future<Response<Object?>> _request(
    String method,
    Uri uri, {
    Map<String, String> headers = const {},
    Object? data,
    bool private = false,
    bool refreshRequest = false,
    CancelToken? cancelToken,
  }) async {
    final token = cancelToken ?? CancelToken();
    if (private) _privateRequests.add(token);
    try {
      return await _dio.requestUri<Object?>(
        uri,
        data: data,
        cancelToken: token,
        options: Options(
          method: method,
          headers: {'Accept': 'application/json', ...headers},
          contentType: Headers.jsonContentType,
          extra: {'refreshRequest': refreshRequest},
          validateStatus: (_) => true,
        ),
      );
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) {
        throw const AuthFailure(code: 'REQUEST_CANCELLED');
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        throw const AuthFailure(code: 'NETWORK_TIMEOUT', isTransient: true);
      }
      throw const AuthFailure(code: 'NETWORK_UNAVAILABLE', isTransient: true);
    } finally {
      _privateRequests.remove(token);
    }
  }

  void _requireSuccess(Response<Object?> response) {
    if (response.statusCode == null ||
        response.statusCode! < 200 ||
        response.statusCode! >= 300) {
      _throwResponse(response);
    }
  }

  Never _throwResponse(Response<Object?> response) {
    final status = response.statusCode;
    try {
      final error = ApiErrorResponse.fromHttpResponse(
        status ?? 0,
        _body(response),
      );
      throw AuthFailure(code: error.error.code, statusCode: status);
    } on ApiException catch (error) {
      throw AuthFailure(
        code:
            error.kind == ApiExceptionKind.malformedResponse
                ? 'MALFORMED_RESPONSE'
                : 'HTTP_ERROR',
        statusCode: status,
      );
    }
  }

  String _body(Response<Object?> response) {
    final data = response.data;
    if (data is String) return data;
    if (data == null) return '';
    if (data is List<int>) return utf8.decode(data);
    if (data is Map || data is List) return jsonEncode(data);
    throw const ApiException.malformedResponse();
  }

  Uri _uri(String path) {
    final root = _environment.apiBaseUri.toString().replaceFirst(
      RegExp(r'/+$'),
      '',
    );
    return Uri.parse('$root$path');
  }
}
