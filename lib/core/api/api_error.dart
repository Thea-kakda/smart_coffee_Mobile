import 'api_envelope.dart';
import 'api_exception.dart';

final class ApiValidationDetail {
  const ApiValidationDetail({
    required this.field,
    required this.code,
    required this.message,
  });

  factory ApiValidationDetail.fromJson(ApiJsonObject json) {
    return ApiValidationDetail(
      field: requiredApiString(json, 'field'),
      code: requiredApiString(json, 'code'),
      message: requiredApiString(json, 'message'),
    );
  }

  final String field;
  final String code;
  final String message;
}

final class ApiError {
  const ApiError({required this.code, required this.message, this.details});

  factory ApiError.fromJson(ApiJsonObject json) {
    return ApiError(
      code: requiredApiString(json, 'code'),
      message: requiredApiString(json, 'message'),
      details: json['details'],
    );
  }

  final String code;
  final String message;
  final Object? details;

  List<ApiValidationDetail> get validationDetails {
    final Object? value = details;
    if (value is! List<Object?>) {
      return const [];
    }
    return value
        .map((item) {
          return ApiValidationDetail.fromJson(apiJsonObjectFromValue(item));
        })
        .toList(growable: false);
  }
}

final class ApiErrorResponse {
  const ApiErrorResponse({
    required this.success,
    required this.error,
    this.requestId,
    this.timestamp,
    this.statusCode,
  });

  factory ApiErrorResponse.fromJson(ApiJsonObject json, {int? statusCode}) {
    if (requiredApiBool(json, 'success')) {
      throw const FormatException('Expected an error API envelope.');
    }

    return ApiErrorResponse(
      success: false,
      error: ApiError.fromJson(apiJsonObjectFromValue(json['error'])),
      requestId: optionalApiString(json, 'requestId'),
      timestamp: optionalApiTimestamp(json, 'timestamp'),
      statusCode: statusCode,
    );
  }

  factory ApiErrorResponse.fromHttpResponse(int statusCode, String body) {
    if (statusCode == 401 && body.trim().isEmpty) {
      return ApiErrorResponse(
        success: false,
        error: ApiError(
          code: 'UNAUTHENTICATED',
          message: 'Authentication is required.',
        ),
        statusCode: statusCode,
      );
    }
    try {
      return ApiErrorResponse.fromJson(
        decodeApiJsonObject(body),
        statusCode: statusCode,
      );
    } on FormatException {
      throw const ApiException.malformedResponse();
    }
  }

  final bool success;
  final ApiError error;
  final String? requestId;
  final DateTime? timestamp;
  final int? statusCode;
}
