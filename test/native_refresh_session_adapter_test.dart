import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_coffee_mobile/features/session/data/native_refresh_session_adapter.dart';

const _channel = MethodChannel('com.smartcoffee.customer/session');
const _cookie =
    'refresh_token=AbCdEf0123456789_abcdEF0123456789; Path=/api/v1/auth; Max-Age=2592000; HttpOnly; Secure; SameSite=Lax';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(_channel, null));

  test('captures only the host-only HttpOnly auth cookie and expiry', () async {
    MethodCall? stored;
    messenger.setMockMethodCallHandler(_channel, (call) async {
      stored = call;
      return null;
    });
    final adapter = NativeRefreshSessionAdapter(channel: _channel);

    await adapter.captureSetCookie(
      setCookie: _cookie,
      apiBaseUri: Uri.https('api.example.test', '/'),
    );

    expect(stored?.method, 'storeRefreshCookie');
    final args = Map<Object?, Object?>.from(stored!.arguments as Map);
    expect(args['host'], 'api.example.test');
    expect(args['value'], 'AbCdEf0123456789_abcdEF0123456789');
    expect(args['expiresAt'], isA<int>());
  });

  test('rejects a cookie with a Domain attribute', () async {
    final adapter = NativeRefreshSessionAdapter(channel: _channel);
    await expectLater(
      adapter.captureSetCookie(
        setCookie: _cookie.replaceFirst(
          '; Path=',
          '; Domain=example.test; Path=',
        ),
        apiBaseUri: Uri.https('api.example.test', '/'),
      ),
      throwsFormatException,
    );
  });

  test('rejects a non-Secure cookie on HTTPS', () async {
    final adapter = NativeRefreshSessionAdapter(channel: _channel);
    await expectLater(
      adapter.captureSetCookie(
        setCookie: _cookie.replaceAll('; Secure', ''),
        apiBaseUri: Uri.https('api.example.test', '/'),
      ),
      throwsFormatException,
    );
  });

  test('sends stored cookie only to matching host auth endpoints', () async {
    messenger.setMockMethodCallHandler(_channel, (call) async {
      if (call.method == 'readRefreshCookie') {
        return {
          'value': 'AbCdEf0123456789_abcdEF0123456789',
          'host': 'api.example.test',
          'expiresAt':
              DateTime.now()
                  .toUtc()
                  .add(const Duration(days: 2))
                  .millisecondsSinceEpoch,
        };
      }
      return null;
    });
    final adapter = NativeRefreshSessionAdapter(channel: _channel);
    expect(
      await adapter.readFor(
        Uri.https('api.example.test', '/api/v1/auth/refresh'),
      ),
      isNotNull,
    );
    expect(
      await adapter.readFor(
        Uri.https('other.example.test', '/api/v1/auth/refresh'),
      ),
      isNull,
    );
    expect(
      await adapter.readFor(Uri.https('api.example.test', '/api/v1/users/me')),
      isNull,
    );
  });
}
