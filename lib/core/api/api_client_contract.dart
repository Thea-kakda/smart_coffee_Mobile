import 'api_envelope.dart';

enum ApiMethod { get, post, put, patch, delete }

final class ApiRequest {
  const ApiRequest({
    required this.method,
    required this.uri,
    this.headers = const {},
    this.body,
  });

  final ApiMethod method;
  final Uri uri;
  final Map<String, String> headers;
  final String? body;
}

abstract interface class ApiClientContract {
  Future<ApiResponse<T>> execute<T>(
    ApiRequest request, {
    required ApiJsonDecoder<T> decodeData,
  });
}
