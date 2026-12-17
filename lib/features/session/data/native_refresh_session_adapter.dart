import 'dart:io';

import 'package:flutter/services.dart';

final class StoredRefreshCookie {
  const StoredRefreshCookie(this.value, this.expiresAt);

  final String value;
  final DateTime expiresAt;
}

/// Persists only the refresh-cookie value using Android Keystore encryption or
/// an iOS Keychain item. Cookie policy and endpoint scoping stay in this class.
final class NativeRefreshSessionAdapter {
  NativeRefreshSessionAdapter({MethodChannel? channel})
    : _channel =
          channel ?? const MethodChannel('com.smartcoffee.customer/session');

  final MethodChannel _channel;

  Future<void> initialize() =>
      _channel.invokeMethod<void>('initializeSessionStore');

  Future<void> captureSetCookie({
    required String setCookie,
    required Uri apiBaseUri,
  }) async {
    final cookie = Cookie.fromSetCookieValue(setCookie);
    if (cookie.name != 'refresh_token' ||
        !RegExp(r'^[A-Za-z0-9_-]{32,160}$').hasMatch(cookie.value) ||
        !cookie.httpOnly) {
      throw const FormatException('Unexpected refresh cookie.');
    }
    if (cookie.domain != null || cookie.path != '/api/v1/auth') {
      throw const FormatException(
        'Refresh cookie scope is not host-only auth path.',
      );
    }
    if ((apiBaseUri.scheme == 'https' && !cookie.secure) ||
        (apiBaseUri.scheme != 'https' && cookie.secure)) {
      throw const FormatException('Secure refresh cookie requires HTTPS.');
    }
    final now = DateTime.now().toUtc();
    final expiresAt =
        cookie.maxAge != null
            ? now.add(Duration(seconds: cookie.maxAge!))
            : cookie.expires?.toUtc();
    if (expiresAt == null || !expiresAt.isAfter(now)) {
      throw const FormatException('Refresh cookie has no valid expiry.');
    }
    await _channel.invokeMethod<void>('storeRefreshCookie', {
      'value': cookie.value,
      'host': apiBaseUri.host.toLowerCase(),
      'expiresAt': expiresAt.millisecondsSinceEpoch,
    });
  }

  Future<StoredRefreshCookie?> readFor(Uri requestUri) async {
    if (!_matchesAuthScope(requestUri)) return null;
    final result = await _channel.invokeMapMethod<String, Object?>(
      'readRefreshCookie',
    );
    if (result == null) return null;
    final value = result['value'];
    final host = result['host'];
    final expiry = result['expiresAt'];
    if (value is! String ||
        value.isEmpty ||
        host is! String ||
        host.toLowerCase() != requestUri.host.toLowerCase() ||
        expiry is! int) {
      await clear();
      return null;
    }
    final expiresAt = DateTime.fromMillisecondsSinceEpoch(expiry, isUtc: true);
    if (!expiresAt.isAfter(DateTime.now().toUtc())) {
      await clear();
      return null;
    }
    return StoredRefreshCookie(value, expiresAt);
  }

  Future<void> clear() => _channel.invokeMethod<void>('clearRefreshCookie');

  bool _matchesAuthScope(Uri uri) =>
      uri.hasAuthority &&
      RegExp(
        r'(^|/)api/v1/auth/(refresh|logout|logout-all)$',
      ).hasMatch(uri.path) &&
      (uri.scheme == 'https' || uri.scheme == 'http');
}
