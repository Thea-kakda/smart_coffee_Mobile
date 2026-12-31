import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/api/api_envelope.dart';
import '../../../core/api/api_error.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/api/authenticated_api_client.dart';
import '../../session/domain/auth_failure.dart';
import '../../session/domain/auth_models.dart';
import '../domain/profile_models.dart';
import '../domain/profile_repository.dart';

final class RemoteProfileRepository implements ProfileRepository {
  const RemoteProfileRepository({required AuthenticatedApiClient apiClient})
    : _apiClient = apiClient;

  static const _userMePath = '/api/v1/users/me';
  static const _customerMePath = '/api/v1/customers/me';

  final AuthenticatedApiClient _apiClient;

  @override
  Future<UserResponse> getCurrentUser() => _send<UserResponse>(
    method: 'GET',
    path: _userMePath,
    decode: UserResponse.fromJson,
  );

  @override
  Future<CustomerProfileResponse> getCustomerProfile() =>
      _send<CustomerProfileResponse>(
        method: 'GET',
        path: _customerMePath,
        decode: CustomerProfileResponse.fromJson,
      );

  @override
  Future<UserResponse> updateUserProfile(UpdateUserProfileRequest request) =>
      _send<UserResponse>(
        method: 'PUT',
        path: _userMePath,
        data: request.toJson(),
        decode: UserResponse.fromJson,
      );

  @override
  Future<CustomerProfileResponse> updateCustomerProfile(
    UpdateCustomerProfileRequest request,
  ) => _send<CustomerProfileResponse>(
    method: 'PUT',
    path: _customerMePath,
    data: request.toJson(),
    decode: CustomerProfileResponse.fromJson,
  );

  Future<T> _send<T>({
    required String method,
    required String path,
    required T Function(ApiJsonObject json) decode,
    Object? data,
  }) async {
    final Response<Object?> response = await _apiClient.execute(
      method: method,
      path: path,
      data: data,
    );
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
      }
    }
    throw _httpFailure(status, body);
  }

  AuthFailure _httpFailure(int status, String body) {
    if (status == 401) {
      return const AuthFailure(code: 'AUTH_UNAUTHORIZED', statusCode: 401);
    }
    try {
      final error = ApiErrorResponse.fromHttpResponse(status, body);
      final detailMessage = _validationMessage(error);
      return AuthFailure(
        code: error.error.code,
        statusCode: status,
        message: detailMessage ?? error.error.message,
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

  String? _validationMessage(ApiErrorResponse error) {
    try {
      final details = error.error.validationDetails;
      if (details.isEmpty) return null;
      return details.map((detail) => detail.message).join('; ');
    } on FormatException {
      return null;
    }
  }

  String _bodyText(Object? data) {
    if (data == null) return '';
    if (data is String) return data;
    if (data is List<int>) return utf8.decode(data);
    if (data is Map || data is List) return jsonEncode(data);
    throw const ApiException.malformedResponse();
  }
}
