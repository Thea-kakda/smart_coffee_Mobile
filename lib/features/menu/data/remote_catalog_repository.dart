import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/api/api_envelope.dart';
import '../../../core/api/api_error.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/api/authenticated_api_client.dart';
import '../../../core/api/paginated_response.dart';
import '../../session/domain/auth_failure.dart';
import '../domain/catalog_models.dart';
import '../domain/catalog_repository.dart';

final class RemoteCategoryRepository implements CategoryRepository {
  const RemoteCategoryRepository({required AuthenticatedApiClient apiClient})
    : _apiClient = apiClient;

  static const _categoriesPath = '/api/v1/categories';

  final AuthenticatedApiClient _apiClient;

  @override
  Future<List<CategoryResponse>> listCategories() async {
    return _send<List<CategoryResponse>>(
      apiClient: _apiClient,
      path: _categoriesPath,
      decodeValue: (value) {
        if (value is! List<Object?>) {
          throw const FormatException('Expected category list.');
        }
        return value
            .map(
              (item) => CategoryResponse.fromJson(apiJsonObjectFromValue(item)),
            )
            .toList(growable: false);
      },
    );
  }
}

final class RemoteCatalogRepository implements CatalogRepository {
  const RemoteCatalogRepository({required AuthenticatedApiClient apiClient})
    : _apiClient = apiClient;

  final AuthenticatedApiClient _apiClient;

  @override
  Future<PaginatedResponse<ProductSummaryResponse>> listCatalog({
    required String storeId,
    String search = '',
    String? categoryId,
    bool availableOnly = false,
    int page = 0,
    int size = 20,
  }) {
    final encodedStoreId = Uri.encodeComponent(storeId);
    final query = <String, String>{
      'search': search,
      if (categoryId != null && categoryId.isNotEmpty) 'categoryId': categoryId,
      'availableOnly': '$availableOnly',
      'page': '$page',
      'size': '$size',
    };
    return _send<PaginatedResponse<ProductSummaryResponse>>(
      apiClient: _apiClient,
      path: '/api/v1/app/stores/$encodedStoreId/catalog',
      queryParameters: query,
      decodeValue:
          (value) => PaginatedResponse<ProductSummaryResponse>.fromJson(
            apiJsonObjectFromValue(value),
            decodeItem: ProductSummaryResponse.fromJson,
          ),
    );
  }

  @override
  Future<ProductDetailsResponse> getProductDetail({
    required String storeId,
    required String productId,
  }) {
    final encodedStoreId = Uri.encodeComponent(storeId);
    final encodedProductId = Uri.encodeComponent(productId);
    return _send<ProductDetailsResponse>(
      apiClient: _apiClient,
      path: '/api/v1/app/stores/$encodedStoreId/catalog/products/$encodedProductId',
      decodeValue:
          (value) =>
              ProductDetailsResponse.fromJson(apiJsonObjectFromValue(value)),
    );
  }
}

Future<T> _send<T>({
  required AuthenticatedApiClient apiClient,
  required String path,
  required T Function(Object? value) decodeValue,
  Map<String, String>? queryParameters,
}) async {
  final requestPath =
      queryParameters == null || queryParameters.isEmpty
          ? path
          : Uri(path: path, queryParameters: queryParameters).toString();
  final Response<Object?> response;
  try {
    response = await apiClient.execute(method: 'GET', path: requestPath);
  } on DioException catch (error) {
    throw _dioFailure(error);
  }
  final status = response.statusCode ?? 0;
  final body = _bodyText(response.data);
  if (status >= 200 && status < 300) {
    try {
      return ApiResponse<T>.decode(body, decodeData: decodeValue).data;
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
