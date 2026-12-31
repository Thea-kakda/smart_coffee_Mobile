import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/api/api_envelope.dart';
import '../../../core/api/api_error.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/api/authenticated_api_client.dart';
import '../../../core/api/paginated_response.dart';
import '../../session/domain/auth_failure.dart';
import '../domain/store_models.dart';
import '../domain/store_repository.dart';

final class RemoteStoreRepository implements StoreRepository {
  const RemoteStoreRepository({required AuthenticatedApiClient apiClient})
    : _apiClient = apiClient;

  static const _storesPath = '/api/v1/stores';

  final AuthenticatedApiClient _apiClient;

  @override
  Future<PaginatedResponse<StoreResponse>> listStores({
    String search = '',
    int page = 0,
    int size = 20,
  }) => _send<PaginatedResponse<StoreResponse>>(
    path: _storesPath,
    queryParameters: <String, String>{
      'search': search,
      'page': '$page',
      'size': '$size',
    },
    decode:
        (json) => PaginatedResponse<StoreResponse>.fromJson(
          json,
          decodeItem: StoreResponse.fromJson,
        ),
  );

  @override
  Future<StoreResponse> getStore(String storeId) => _send<StoreResponse>(
    path: '$_storesPath/${Uri.encodeComponent(storeId)}',
    decode: StoreResponse.fromJson,
  );

  Future<T> _send<T>({
    required String path,
    required T Function(ApiJsonObject json) decode,
    Map<String, String>? queryParameters,
  }) async {
    final requestPath =
        queryParameters == null || queryParameters.isEmpty
            ? path
            : Uri(path: path, queryParameters: queryParameters).toString();
    final Response<Object?> response;
    try {
      response = await _apiClient.execute(method: 'GET', path: requestPath);
    } on DioException catch (error) {
      throw _dioFailure(error);
    }
    final status = response.statusCode ?? 0;
    final body = _bodyText(response.data);
    if (status >= 200 && status < 300) {
      try {
        return ApiResponse<T>.decode(
          body,
          decodeData: (value) => decode(apiJsonObjectFromValue(value)),
        ).data;
      } on ApiException {
        throw AuthFailure(code: 'MALFORMED_RESPONSE', statusCode: status);
      } on FormatException {
        throw AuthFailure(code: 'MALFORMED_RESPONSE', statusCode: status);
      }
    }
    throw _httpFailure(status, body);
  }

  AuthFailure _dioFailure(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return const AuthFailure(code: 'NETWORK_TIMEOUT', isTransient: true);
    }
    return const AuthFailure(code: 'NETWORK_ERROR', isTransient: true);
  }

  AuthFailure _httpFailure(int status, String body) {
    if (status == 401) {
      return const AuthFailure(code: 'AUTH_UNAUTHORIZED', statusCode: 401);
    }
    if (status == 403) {
      return const AuthFailure(code: 'AUTH_FORBIDDEN', statusCode: 403);
    }
    try {
      final error = ApiErrorResponse.fromHttpResponse(status, body);
      return AuthFailure(
        code: error.error.code,
        statusCode: status,
        message: error.error.message,
        isTransient: status >= 500,
      );
    } on ApiException {
      return AuthFailure(
        code: status >= 500 ? 'HTTP_ERROR' : 'MALFORMED_RESPONSE',
        statusCode: status,
        isTransient: status >= 500,
      );
    } on FormatException {
      return AuthFailure(
        code: 'HTTP_ERROR',
        statusCode: status,
        isTransient: status >= 500,
      );
    }
  }

  String _bodyText(Object? data) {
    if (data is String) {
      return data;
    }
    if (data is Map || data is List) {
      return jsonEncode(data);
    }
    return '';
  }
}
