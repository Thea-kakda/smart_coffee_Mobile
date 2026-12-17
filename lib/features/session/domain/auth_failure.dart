final class AuthFailure implements Exception {
  const AuthFailure({
    required this.code,
    this.statusCode,
    this.isTransient = false,
  });

  final String code;
  final int? statusCode;
  final bool isTransient;

  @override
  String toString() => 'AuthFailure($code)';
}
