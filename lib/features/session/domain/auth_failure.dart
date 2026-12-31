final class AuthFailure implements Exception {
  const AuthFailure({
    required this.code,
    this.statusCode,
    this.isTransient = false,
    this.message,
  });

  final String code;
  final int? statusCode;
  final bool isTransient;
  final String? message;

  @override
  String toString() => 'AuthFailure($code)';
}
