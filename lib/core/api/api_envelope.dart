import 'dart:convert';

import 'api_exception.dart';

typedef ApiJsonObject = Map<String, Object?>;
typedef ApiJsonDecoder<T> = T Function(Object? value);

ApiJsonObject decodeApiJsonObject(String body) {
  try {
    final Object? decoded = jsonDecode(body);
    return apiJsonObjectFromValue(decoded);
  } on FormatException {
    throw const ApiException.malformedResponse();
  }
}

ApiJsonObject apiJsonObjectFromValue(Object? value) {
  if (value is! Map<Object?, Object?>) {
    throw const FormatException('Expected a JSON object.');
  }

  final result = <String, Object?>{};
  for (final entry in value.entries) {
    final key = entry.key;
    if (key is! String) {
      throw const FormatException('JSON object keys must be strings.');
    }
    result[key] = entry.value;
  }
  return result;
}

bool requiredApiBool(ApiJsonObject json, String key) {
  final value = json[key];
  if (value is! bool) {
    throw FormatException('Expected a boolean for $key.');
  }
  return value;
}

String requiredApiString(ApiJsonObject json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) {
    throw FormatException('Expected a non-empty string for $key.');
  }
  return value;
}

String? optionalApiString(ApiJsonObject json, String key) {
  final value = json[key];
  if (value == null) {
    return null;
  }
  if (value is! String) {
    throw FormatException('Expected a string for $key.');
  }
  return value;
}

DateTime? optionalApiTimestamp(ApiJsonObject json, String key) {
  final value = json[key];
  if (value == null) {
    return null;
  }
  if (value is! String) {
    throw FormatException('Expected an ISO-8601 string for $key.');
  }
  final timestamp = DateTime.tryParse(value);
  if (timestamp == null) {
    throw FormatException('Invalid timestamp for $key.');
  }
  return timestamp;
}

final class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    required this.data,
    this.requestId,
    this.timestamp,
  });

  factory ApiResponse.fromJson(
    ApiJsonObject json, {
    required ApiJsonDecoder<T> decodeData,
  }) {
    if (!requiredApiBool(json, 'success')) {
      throw const FormatException('Expected a successful API envelope.');
    }
    if (!json.containsKey('data')) {
      throw const FormatException('Missing data in successful API envelope.');
    }

    return ApiResponse<T>(
      success: true,
      data: decodeData(json['data']),
      requestId: optionalApiString(json, 'requestId'),
      timestamp: optionalApiTimestamp(json, 'timestamp'),
    );
  }

  factory ApiResponse.decode(
    String body, {
    required ApiJsonDecoder<T> decodeData,
  }) {
    try {
      return ApiResponse<T>.fromJson(
        decodeApiJsonObject(body),
        decodeData: decodeData,
      );
    } on FormatException {
      throw const ApiException.malformedResponse();
    }
  }

  final bool success;
  final T data;
  final String? requestId;
  final DateTime? timestamp;
}
