import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_coffee_mobile/core/logging/safe_logger.dart';
import 'package:smart_coffee_mobile/core/security/sensitive_value_redactor.dart';

final class PrivateDiagnostic {
  @override
  String toString() => 'private diagnostic payload';
}

void main() {
  test('safe logger applies redaction before debug output', () {
    const sentinel = 'LOGGER_REDACTION_SENTINEL';
    final previousDebugPrint = debugPrint;
    final output = StringBuffer();
    debugPrint = (message, {wrapWidth}) {
      output.write(message);
    };
    addTearDown(() {
      debugPrint = previousDebugPrint;
    });

    const SafeLogger().debug(
      'Request',
      context: {'Authorization': 'Bearer $sentinel'},
    );

    expect(output.toString(), isNot(contains(sentinel)));
    expect(output.toString(), contains('[REDACTED]'));
  });

  test('disabled safe logger emits nothing', () {
    final previousDebugPrint = debugPrint;
    final output = StringBuffer();
    debugPrint = (message, {wrapWidth}) {
      output.write(message);
    };
    addTearDown(() {
      debugPrint = previousDebugPrint;
    });

    const SafeLogger(enabled: false).debug('Request');

    expect(output.toString(), isEmpty);
  });

  test('redacts bearer authorization values', () {
    const sentinel = 'REDACTION_SENTINEL';
    final result = SensitiveValueRedactor.redactString(
      'Authorization: Bearer $sentinel',
    );

    expect(result, isNot(contains(sentinel)));
    expect(result, contains('[REDACTED]'));
  });

  test('redacts Cookie and Set-Cookie headers', () {
    const sentinel = 'COOKIE_REDACTION_SENTINEL';
    final headers = SensitiveValueRedactor.redactHeaders({
      'Cookie': sentinel,
      'Set-Cookie': sentinel,
      'Accept': 'application/json',
    });

    expect(headers['Cookie'], '[REDACTED]');
    expect(headers['Set-Cookie'], '[REDACTED]');
    expect(headers['Accept'], 'application/json');
    expect(headers.values, isNot(contains(sentinel)));
  });

  test('redacts password and token fields recursively', () {
    const sentinel = 'FIELD_REDACTION_SENTINEL';
    final safe = SensitiveValueRedactor.redactValue({
      'password': sentinel,
      'accessToken': sentinel,
      'refresh_token': sentinel,
      'nested': {'apiKey': sentinel, 'note': 'safe'},
    });
    final encoded = safe.toString();

    expect(encoded, isNot(contains(sentinel)));
    expect(encoded, contains('[REDACTED]'));
    expect(encoded, contains('safe'));
  });

  test('redacts query values in signed URLs', () {
    const sentinel = 'SIGNED_URL_SENTINEL';
    final result = SensitiveValueRedactor.redactString(
      'https://storage.example.invalid/file?X-Amz-Signature=$sentinel&download=1',
    );

    expect(result, isNot(contains(sentinel)));
    expect(result, contains('X-Amz-Signature=[REDACTED]'));
    expect(result, contains('download=[REDACTED]'));
  });

  test('unknown objects use bounded type descriptions', () {
    final safe = SensitiveValueRedactor.redactValue(PrivateDiagnostic());

    expect(safe, '<PrivateDiagnostic>');
    expect(safe.toString(), isNot(contains('private diagnostic payload')));
  });

  test('long strings are bounded after redaction', () {
    final safe = SensitiveValueRedactor.redactString('x' * 2000);

    expect(safe.length, lessThanOrEqualTo(1011));
    expect(safe, endsWith('[TRUNCATED]'));
  });
}
