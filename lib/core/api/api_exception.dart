enum ApiExceptionKind {
  network,
  timeout,
  cancelled,
  unauthenticated,
  malformedResponse,
}

final class ApiException implements Exception {
  const ApiException(this.kind, this.message, {this.statusCode});

  const ApiException.network()
    : this(ApiExceptionKind.network, 'Network request failed.');

  const ApiException.timeout()
    : this(ApiExceptionKind.timeout, 'Network request timed out.');

  const ApiException.cancelled()
    : this(ApiExceptionKind.cancelled, 'Network request was cancelled.');

  const ApiException.unauthenticated()
    : this(
        ApiExceptionKind.unauthenticated,
        'Authentication is required.',
        statusCode: 401,
      );

  const ApiException.malformedResponse()
    : this(
        ApiExceptionKind.malformedResponse,
        'The server response could not be read.',
      );

  final ApiExceptionKind kind;
  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException(${kind.name})';
}
