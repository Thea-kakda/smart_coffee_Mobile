import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_coffee_mobile/app/config/app_environment.dart';
import 'package:smart_coffee_mobile/features/session/data/auth_api_service.dart';
import 'package:smart_coffee_mobile/features/session/data/native_refresh_session_adapter.dart';
import 'package:smart_coffee_mobile/features/session/data/remote_auth_repository.dart';
import 'package:smart_coffee_mobile/features/session/application/session_coordinator.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_models.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_failure.dart';
import 'package:smart_coffee_mobile/features/session/domain/session_state.dart';

const _channel = MethodChannel('com.smartcoffee.customer/session');
const _cookie =
    'refresh_token=AbCdEf0123456789_abcdEF0123456789; Path=/api/v1/auth; Max-Age=2592000; HttpOnly; Secure; SameSite=Lax';
const _authBody =
    '''{"success":true,"data":{"userId":"customer-1","fullName":"Sam Coffee","email":"sam@example.com","preferredLanguage":"en-US","accessToken":"short-lived-access"}}''';

final class _RequestRecord {
  const _RequestRecord(this.method, this.path, this.headers, this.data);
  final String method;
  final String path;
  final Map<String, dynamic> headers;
  final Object? data;
}

final class _Reply {
  const _Reply(this.status, this.body, {this.headers = const {}});
  final int status;
  final String body;
  final Map<String, List<String>> headers;
}

final class _QueueAdapter implements HttpClientAdapter {
  _QueueAdapter(this.replies);
  final List<_Reply> replies;
  final requests = <_RequestRecord>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(
      _RequestRecord(
        options.method,
        options.uri.path,
        Map<String, dynamic>.from(options.headers),
        options.data,
      ),
    );
    final reply = replies.removeAt(0);
    return ResponseBody.fromString(
      reply.body,
      reply.status,
      headers: reply.headers,
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(_channel, null));

  test(
    'auth endpoint requests use backend paths, DTO keys and rotated cookie',
    () async {
      final stored = <Map<Object?, Object?>>[];
      messenger.setMockMethodCallHandler(_channel, (call) async {
        if (call.method == 'storeRefreshCookie') {
          stored.add(Map<Object?, Object?>.from(call.arguments as Map));
        }
        if (call.method == 'readRefreshCookie') {
          return {
            'value': 'AbCdEf0123456789_abcdEF0123456789',
            'host': 'api.example.test',
            'expiresAt':
                DateTime.now()
                    .toUtc()
                    .add(const Duration(days: 5))
                    .millisecondsSinceEpoch,
          };
        }
        return null;
      });
      final adapter = _QueueAdapter([
        _Reply(
          200,
          _authBody,
          headers: {
            'set-cookie': [_cookie],
          },
        ),
        _Reply(
          200,
          _authBody,
          headers: {
            'set-cookie': [_cookie],
          },
        ),
        const _Reply(204, ''),
        const _Reply(204, ''),
      ]);
      final dio = Dio()..httpClientAdapter = adapter;
      final environment =
          AppEnvironment.validate(
            apiBaseUrl: 'https://api.example.test',
            environmentName: 'test',
            releaseMode: true,
          ).environment!;
      final service = AuthApiService(
        environment: environment,
        refreshSession: NativeRefreshSessionAdapter(channel: _channel),
        dio: dio,
      );

      final response = await service.login(
        const LoginRequest(email: 'sam@example.com', password: 'secret'),
      );
      expect(response.accessToken, 'short-lived-access');
      expect(adapter.requests[0].method, 'POST');
      expect(adapter.requests[0].path, '/api/v1/auth/login');
      expect(adapter.requests[0].data, {
        'email': 'sam@example.com',
        'password': 'secret',
      });
      expect(stored, hasLength(1));

      await service.refresh();
      expect(adapter.requests[1].path, '/api/v1/auth/refresh');
      expect(
        adapter.requests[1].headers['Cookie'],
        startsWith('refresh_token='),
      );
      expect(stored, hasLength(2));

      await service.logout();
      expect(adapter.requests[2].path, '/api/v1/auth/logout');
      expect(
        adapter.requests[2].headers['Cookie'],
        startsWith('refresh_token='),
      );

      await service.logoutAll('short-lived-access');
      expect(adapter.requests[3].path, '/api/v1/auth/logout-all');
      expect(
        adapter.requests[3].headers['Authorization'],
        'Bearer short-lived-access',
      );
      expect(
        adapter.requests[3].headers['Cookie'],
        startsWith('refresh_token='),
      );
    },
  );

  test('registration request does not send confirmation password', () async {
    messenger.setMockMethodCallHandler(_channel, (call) async => null);
    final adapter = _QueueAdapter([
      _Reply(
        201,
        _authBody,
        headers: {
          'set-cookie': [_cookie],
        },
      ),
    ]);
    final environment =
        AppEnvironment.validate(
          apiBaseUrl: 'https://api.example.test',
          environmentName: 'test',
          releaseMode: true,
        ).environment!;
    final service = AuthApiService(
      environment: environment,
      refreshSession: NativeRefreshSessionAdapter(channel: _channel),
      dio: Dio()..httpClientAdapter = adapter,
    );

    await service.register(
      const RegisterRequest(
        fullName: 'Sam Coffee',
        email: 'sam@example.com',
        password: 'secret-password',
        preferredLanguage: 'km',
      ),
    );
    expect(adapter.requests.single.method, 'POST');
    expect(adapter.requests.single.path, '/api/v1/auth/register');
    expect(adapter.requests.single.data, {
      'fullName': 'Sam Coffee',
      'email': 'sam@example.com',
      'password': 'secret-password',
      'preferredLanguage': 'km',
    });
  });

  test(
    'login accepts Dio JSON maps from the real auth envelope and stores HTTP refresh cookie',
    () async {
      final stored = <Map<Object?, Object?>>[];
      messenger.setMockMethodCallHandler(_channel, (call) async {
        if (call.method == 'storeRefreshCookie') {
          stored.add(Map<Object?, Object?>.from(call.arguments as Map));
        }
        return null;
      });
      final adapter = _QueueAdapter([
        const _Reply(
          200,
          '{"success":true,"data":{"userId":"customer-1",'
          '"fullName":"Sam Coffee","email":"sam@example.com",'
          '"preferredLanguage":"en-US","accessToken":"short-lived-access"},'
          '"requestId":"safe-test-request","timestamp":"2026-12-17T10:00:00Z"}',
          headers: {
            'content-type': ['application/json'],
            'set-cookie': [
              'refresh_token=AbCdEf0123456789_abcdEF0123456789AbCdEf0123456789AbCdEf0123456789; Path=/api/v1/auth; Max-Age=2592000; HttpOnly; SameSite=Lax',
            ],
          },
        ),
      ]);
      final dio = Dio(BaseOptions(responseType: ResponseType.plain))
        ..httpClientAdapter = adapter;
      final environment =
          AppEnvironment.validate(
            apiBaseUrl: 'http://10.0.2.2:18080',
            environmentName: 'test',
            releaseMode: false,
            allowedDebugHttpHosts: {'10.0.2.2'},
          ).environment!;
      final service = AuthApiService(
        environment: environment,
        refreshSession: NativeRefreshSessionAdapter(channel: _channel),
        dio: dio,
      );

      final response = await service.login(
        const LoginRequest(email: 'sam@example.com', password: 'secret'),
      );

      expect(response.userId, 'customer-1');
      expect(response.accessToken, 'short-lived-access');
      expect(stored, hasLength(1));
      expect(stored.single['host'], '10.0.2.2');
    },
  );

  test(
    'registration JSON map response establishes session and loads identity',
    () async {
      final stored = <Map<Object?, Object?>>[];
      messenger.setMockMethodCallHandler(_channel, (call) async {
        if (call.method == 'storeRefreshCookie') {
          stored.add(Map<Object?, Object?>.from(call.arguments as Map));
        }
        return null;
      });
      final adapter = _QueueAdapter([
        const _Reply(
          201,
          '{"success":true,"data":{"userId":"customer-1",'
          '"fullName":"Sam Coffee","email":"sam@example.com",'
          '"preferredLanguage":"en-US","accessToken":"short-lived-access"},'
          '"requestId":"safe-test-request","timestamp":"2026-12-17T10:00:00Z"}',
          headers: {
            'content-type': ['application/json'],
            'set-cookie': [
              'refresh_token=AbCdEf0123456789_abcdEF0123456789AbCdEf0123456789AbCdEf0123456789; Path=/api/v1/auth; Max-Age=2592000; HttpOnly; SameSite=Lax',
            ],
          },
        ),
        const _Reply(
          200,
          '{"success":true,"data":{"userId":"customer-1",'
          '"fullName":"Sam Coffee","email":"sam@example.com",'
          '"preferredLanguage":"en-US","status":"ACTIVE"},'
          '"requestId":"safe-test-me","timestamp":"2026-12-17T10:00:00Z"}',
          headers: {
            'content-type': ['application/json'],
          },
        ),
      ]);
      final environment =
          AppEnvironment.validate(
            apiBaseUrl: 'http://10.0.2.2:18080',
            environmentName: 'test',
            releaseMode: false,
            allowedDebugHttpHosts: {'10.0.2.2'},
          ).environment!;
      final session = SessionCoordinator(
        RemoteAuthRepository(
          environment: environment,
          refreshSession: NativeRefreshSessionAdapter(channel: _channel),
          service: AuthApiService(
            environment: environment,
            refreshSession: NativeRefreshSessionAdapter(channel: _channel),
            dio: Dio(BaseOptions(responseType: ResponseType.plain))
              ..httpClientAdapter = adapter,
          ),
        ),
      );
      addTearDown(session.dispose);

      await session.register(
        const RegisterRequest(
          fullName: 'Sam Coffee',
          email: 'sam@example.com',
          password: 'secret',
          preferredLanguage: 'en-US',
        ),
      );

      expect(session.state.status, SessionStatus.authenticated);
      expect(session.state.user?.userId, 'customer-1');
      expect(session.state.user?.status, 'ACTIVE');
      expect(stored, hasLength(1));
      expect(adapter.requests.map((request) => request.path), [
        '/api/v1/auth/register',
        '/api/v1/users/me',
      ]);
      expect(
        adapter.requests[1].headers['Authorization'],
        'Bearer short-lived-access',
      );
    },
  );

  test(
    'Dio JSON error map keeps backend auth failure status and code',
    () async {
      messenger.setMockMethodCallHandler(_channel, (call) async => null);
      final adapter = _QueueAdapter([
        const _Reply(
          401,
          '{"success":false,"error":{"code":"AUTH_UNAUTHORIZED",'
          '"message":"Invalid credentials","details":null},'
          '"requestId":"safe-test-error","timestamp":"2026-12-17T10:00:00Z"}',
          headers: {
            'content-type': ['application/json'],
          },
        ),
      ]);
      final environment =
          AppEnvironment.validate(
            apiBaseUrl: 'http://10.0.2.2:18080',
            environmentName: 'test',
            releaseMode: false,
            allowedDebugHttpHosts: {'10.0.2.2'},
          ).environment!;
      final service = AuthApiService(
        environment: environment,
        refreshSession: NativeRefreshSessionAdapter(channel: _channel),
        dio: Dio(BaseOptions(responseType: ResponseType.plain))
          ..httpClientAdapter = adapter,
      );

      await expectLater(
        service.login(
          const LoginRequest(email: 'sam@example.com', password: 'secret'),
        ),
        throwsA(
          isA<AuthFailure>()
              .having((failure) => failure.statusCode, 'statusCode', 401)
              .having((failure) => failure.code, 'code', 'AUTH_UNAUTHORIZED'),
        ),
      );
    },
  );
}
