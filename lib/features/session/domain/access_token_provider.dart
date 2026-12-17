abstract interface class AccessTokenProvider {
  Future<T> withAccessToken<T>(Future<T> Function(String accessToken) request);
}
