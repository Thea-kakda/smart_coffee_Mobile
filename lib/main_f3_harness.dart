import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:smart_coffee_mobile/app/config/app_environment.dart';
import 'package:smart_coffee_mobile/core/api/authenticated_api_client.dart';
import 'package:smart_coffee_mobile/features/session/application/session_coordinator.dart';
import 'package:smart_coffee_mobile/features/session/data/auth_api_service.dart';
import 'package:smart_coffee_mobile/features/session/data/native_refresh_session_adapter.dart';
import 'package:smart_coffee_mobile/features/session/data/remote_auth_repository.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_failure.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_models.dart';
import 'package:smart_coffee_mobile/features/session/domain/session_state.dart';

const _proxy = 'http://127.0.0.1:18081';
final _status = ValueNotifier<String>('Starting verification');
var _stage = 'bootstrap';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: ValueListenableBuilder<String>(
            valueListenable: _status,
            builder:
                (_, value, __) => Text(value, textDirection: TextDirection.ltr),
          ),
        ),
      ),
    ),
  );
  try {
    await _run();
    _status.value = 'F3 verification passed';
    print('F3_RESULT overall=PASS');
  } on AuthFailure catch (error) {
    _status.value = 'F3 verification failed';
    print(
      'F3_RESULT overall=FAIL stage=$_stage auth_code=${error.code} status=${error.statusCode}',
    );
  } catch (error) {
    _status.value = 'F3 verification failed';
    print('F3_RESULT overall=FAIL stage=$_stage type=${error.runtimeType}');
  }
}

Future<void> _run() async {
  _stage = 'environment';
  final envResult = AppEnvironment.fromEnvironment();
  final env = envResult.environment;
  _ensure(env != null, 'environment');
  final nativeStore = NativeRefreshSessionAdapter();
  await nativeStore.initialize();
  await nativeStore.clear();
  final service = AuthApiService(
    environment: env!,
    refreshSession: nativeStore,
  );
  final repository = RemoteAuthRepository(
    environment: env,
    refreshSession: nativeStore,
    service: service,
  );
  final session = SessionCoordinator(repository);
  final api = AuthenticatedApiClient(session: session, authApi: service);
  try {
    _stage = 'account-provision';
    await repository.initialize();
    await _reset();
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final passwordA = _password();
    final passwordB = _password();
    final accountA = LoginRequest(
      email: 'f3a-$stamp@example.test',
      password: passwordA,
    );
    final accountB = LoginRequest(
      email: 'f3b-$stamp@example.test',
      password: passwordB,
    );
    await session.register(
      RegisterRequest(
        fullName: 'F3 Disposable A',
        email: accountA.email,
        password: passwordA,
        preferredLanguage: 'en-US',
      ),
    );
    final userA = session.state.user!;
    await session.register(
      RegisterRequest(
        fullName: 'F3 Disposable B',
        email: accountB.email,
        password: passwordB,
        preferredLanguage: 'en-US',
      ),
    );
    final userB = session.state.user!;
    await session.login(accountA);
    _ensure(session.state.user?.userId == userA.userId, 'initial-account-a');

    _stage = 'parallel-setup';
    await _reset();
    _stage = 'parallel-after-reset';
    await _faults({'force401': 5, 'hold401': true});
    _stage = 'parallel-after-faults';
    final parallel = List.generate(5, (_) => _captureStatus(_me(api)));
    _stage = 'parallel-dispatched';
    _stage = 'parallel-wait-401';
    await _waitFor('held401', 5);
    await _post('/__control/release/401');
    final parallelStatuses = await Future.wait(
      parallel,
    ).timeout(const Duration(seconds: 30));
    _stage = 'parallel-assert';
    final parallelState = await _state();
    _ensure(
      parallelStatuses.every((status) => status == 200),
      'parallel-retries',
    );
    _ensure(
      _count(parallelState, 'GET /api/v1/users/me') == 11,
      'parallel-me-count',
    );
    _ensure(parallelState['forced401'] == 5, 'parallel-original-count');
    _ensure(
      parallelState['forwardedMe'] == 6,
      'parallel-replay-plus-identity-count',
    );
    _ensure(
      _count(parallelState, 'POST /api/v1/auth/refresh') == 1,
      'parallel-refresh-count',
    );
    _ensure(session.state.user?.userId == userA.userId, 'parallel-identity');
    print(
      'F3_RESULT scenario=parallel_401 originals=5 refresh=1 retries=5 refresh_identity=1 me_total=11 statuses=200 identity=A',
    );

    _stage = 'response-loss-setup';
    final beforeRotation = await _sessionCount(userA.userId);
    await _reset();
    await _faults({'force401': 1, 'dropRefresh': true});
    _stage = 'response-loss-refresh';
    final droppedRequestCode = await _captureFailure(_me(api));
    final droppedState = await _state();
    final afterRotation = await _sessionCount(userA.userId);
    final cookieAfterDrop = await repository.hasRefreshSession();
    await session.restore();
    final restoreState = await _state();
    final privateAfterDropCode = await _captureFailure(_me(api));
    _ensure(droppedRequestCode != null, 'dropped-request-failed');
    _ensure(
      session.state.status == SessionStatus.recoveryRequired,
      'drop-recovery-required',
    );
    _ensure(!cookieAfterDrop, 'drop-native-cookie-cleared');
    _ensure(
      _count(droppedState, 'POST /api/v1/auth/refresh') == 1,
      'drop-one-refresh',
    );
    _ensure(droppedState['droppedCommits'] == 1, 'drop-commit-proxy-evidence');
    _ensure(
      afterRotation['total'] == beforeRotation['total'] + 1,
      'drop-db-rotation-commit',
    );
    _ensure(
      _count(restoreState, 'POST /api/v1/auth/refresh') == 1,
      'drop-no-auto-restore',
    );
    _ensure(
      privateAfterDropCode == 'UNAUTHENTICATED',
      'drop-private-route-closed',
    );
    print(
      'F3_RESULT scenario=response_loss refresh=1 upstream_commit=confirmed db_sessions=${beforeRotation['total']}->${afterRotation['total']} native_cookie=cleared state=recovery_required reauth=next',
    );

    _stage = 'controlled-reauth';
    await session.login(accountB);
    _ensure(session.state.user?.userId == userB.userId, 'controlled-reauth-b');
    print(
      'F3_RESULT scenario=controlled_reauth identity=B status=authenticated',
    );

    _stage = 'logout-setup';
    await _reset();
    await _faults({'force401': 1, 'holdRefresh': true});
    _stage = 'logout-pending-refresh';
    final refreshTriggered = _captureFailure(_me(api));
    await _waitFor('heldRefresh', 1);
    _stage = 'logout-release';
    final logoutFuture = session.logout();
    await Future<void>.delayed(Duration.zero);
    await _post('/__control/release/refresh');
    final logoutConfirmed = await logoutFuture.timeout(
      const Duration(seconds: 30),
    );
    final refreshRaceCode = await refreshTriggered.timeout(
      const Duration(seconds: 30),
    );
    final logoutRaceState = await _state();
    _ensure(logoutConfirmed, 'logout-server-confirmed');
    _ensure(
      refreshRaceCode == 'SESSION_CHANGED',
      'logout-late-refresh-discarded',
    );
    _ensure(!await repository.hasRefreshSession(), 'logout-cookie-cleared');
    _ensure(
      session.state.status == SessionStatus.unauthenticated,
      'logout-unauthenticated',
    );
    _ensure(
      _count(logoutRaceState, 'GET /api/v1/users/me') == 1,
      'logout-no-late-me',
    );
    print(
      'F3_RESULT scenario=logout_race refresh=1 late_me=0 cookie=cleared state=unauthenticated',
    );

    _stage = 'account-switch-login-a';
    await session.login(accountA);
    _stage = 'account-switch-setup';
    await _reset();
    await _faults({'force401': 1, 'holdRefresh': true});
    _stage = 'account-switch-pending-refresh';
    final oldRefreshCaller = _captureFailure(_me(api));
    await _waitFor('heldRefresh', 1);
    _stage = 'account-switch-release';
    final switching = session.switchAccount();
    await Future<void>.delayed(Duration.zero);
    await _post('/__control/release/refresh');
    final switched = await switching.timeout(const Duration(seconds: 30));
    final oldRefreshResult = await oldRefreshCaller.timeout(
      const Duration(seconds: 30),
    );
    _ensure(switched, 'switch-server-confirmed');
    _ensure(
      oldRefreshResult == 'SESSION_CHANGED',
      'switch-old-refresh-ignored',
    );
    _ensure(
      session.state.status == SessionStatus.unauthenticated,
      'switch-clears-old-state',
    );
    _stage = 'account-switch-login-b';
    await session.login(accountB);
    _ensure(session.state.user?.userId == userB.userId, 'switch-new-identity');
    _ensure(await repository.hasRefreshSession(), 'switch-new-native-cookie');
    final accountBRequest = await _me(api);
    _ensure(accountBRequest.statusCode == 200, 'switch-b-private-request');
    _stage = 'account-switch-restore-b';
    final preRestoreHasCookie = await repository.hasRefreshSession();
    final probeRepo = RemoteAuthRepository(
      environment: env,
      refreshSession: NativeRefreshSessionAdapter(),
    );
    await probeRepo.initialize();
    final preRestoreHasCookie2 = await probeRepo.hasRefreshSession();
    final postCheckCookie = await repository.hasRefreshSession();
    print('F3_RESULT scenario=account_switch_pre_restore hasCookie=$preRestoreHasCookie hasCookie2=$preRestoreHasCookie2 postCheck=$postCheckCookie');
    final restoredRepo = RemoteAuthRepository(
      environment: env,
      refreshSession: NativeRefreshSessionAdapter(),
    );
    final restored = SessionCoordinator(restoredRepo);
    try {
      final beforeRestoreCookie = await restoredRepo.hasRefreshSession();
      final beforeRestoreCookie2 = await restoredRepo.hasRefreshSession();
      // Stepwise probe to locate first failing operation.
      final probeAdapter = NativeRefreshSessionAdapter();
      await probeAdapter.initialize();
      final probeUri = Uri.parse('${env.apiBaseUri.toString().replaceFirst(RegExp(r'/+\$'), '')}/api/v1/auth/refresh');
      final probeRead1 = await probeAdapter.readFor(probeUri);
      final probeRead2 = await probeAdapter.readFor(probeUri);
      String refreshProbe = 'not-run';
      try {
        final probeAuth = await restoredRepo.refresh();
        refreshProbe = 'ok:${probeAuth.accessToken.isNotEmpty}';
      } catch (e) {
        refreshProbe = 'err:${e.runtimeType}:${e is AuthFailure ? e.code : ''}:${e is AuthFailure ? e.statusCode : ''}';
      }
      final afterProbeCookie = await restoredRepo.hasRefreshSession();
      print('F3_RESULT scenario=account_switch_probe read1=${probeRead1 != null} read2=${probeRead2 != null} refreshProbe=$refreshProbe afterProbeCookie=$afterProbeCookie');
      await restored.restore();
      final afterRestoreCookie = await restoredRepo.hasRefreshSession();
      final restoredStatus = restored.state.status.name;
      final restoredId = restored.state.user?.userId ?? '';
      final postRestoreCookie = await repository.hasRefreshSession();
      print(
        'F3_RESULT scenario=account_switch old_refresh=ignored identity=B cookie=valid beforeRestoreCookie=$beforeRestoreCookie beforeRestoreCookie2=$beforeRestoreCookie2 afterRestoreCookie=$afterRestoreCookie restore_status=$restoredStatus restore_id=$restoredId postRestoreCookie=$postRestoreCookie',
      );
      _ensure(
        restored.state.status == SessionStatus.authenticated,
        'switch-restored-authenticated',
      );
      _ensure(
        restored.state.user?.userId == userB.userId,
        'switch-restored-identity-b',
      );
    } finally {
      restored.dispose();
    }
  } finally {
    try {
      if (session.state.status == SessionStatus.authenticated) {
        await session.logout().timeout(const Duration(seconds: 15));
      }
      await nativeStore.clear();
    } catch (_) {}
    session.dispose();
  }
}

String _password() {
  const chars = 'abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final random = Random.secure();
  final middle =
      List.generate(22, (_) => chars[random.nextInt(chars.length)]).join();
  return 'F3a!${middle}9Zx';
}

Future<Response<Object?>> _me(AuthenticatedApiClient api) =>
    api.execute(method: 'GET', path: '/api/v1/users/me');

Future<int?> _captureStatus(Future<Response<Object?>> future) async {
  try {
    return (await future).statusCode;
  } on AuthFailure {
    return null;
  }
}

Future<String?> _captureFailure(Future<Response<Object?>> future) async {
  try {
    await future;
    return null;
  } on AuthFailure catch (error) {
    return error.code;
  } catch (error) {
    return error.runtimeType.toString();
  }
}

Future<Map<String, dynamic>> _controlGet(String path) async {
  final client = HttpClient();
  try {
    final request = await client.getUrl(Uri.parse('$_proxy$path'));
    final response = await request.close().timeout(const Duration(seconds: 8));
    final content = await response.transform(utf8.decoder).join();
    if (response.statusCode != 200)
      throw StateError('control_get_${response.statusCode}');
    return jsonDecode(content) as Map<String, dynamic>;
  } finally {
    client.close(force: true);
  }
}

Future<void> _post(String path, [Map<String, Object?> body = const {}]) async {
  final client = HttpClient();
  try {
    final request = await client.postUrl(Uri.parse('$_proxy$path'));
    request.headers.contentType = ContentType.json;
    final encoded = jsonEncode(body);
    request.contentLength = utf8.encode(encoded).length;
    request.write(encoded);
    final response = await request.close().timeout(const Duration(seconds: 8));
    await response.drain<void>();
    if (response.statusCode != 200)
      throw StateError('control_post_${response.statusCode}');
  } on HttpException catch (error) {
    print(
      'F3_CONTROL_FAILURE method=POST path=${Uri.parse(path).path} message=${error.message}',
    );
    rethrow;
  } finally {
    client.close(force: true);
  }
}

Future<void> _reset() => _post('/__control/reset');
Future<void> _faults(Map<String, Object?> faults) =>
    _post('/__control/faults', faults);

Future<Map<String, dynamic>> _state() => _controlGet('/__control/state');

Future<void> _waitFor(String key, int expected) async {
  final deadline = DateTime.now().add(const Duration(seconds: 20));
  while (DateTime.now().isBefore(deadline)) {
    final value = await _state();
    if ((value[key] as int? ?? 0) >= expected) return;
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
  throw StateError('proxy_wait_timeout_$key');
}

Future<Map<String, dynamic>> _sessionCount(String userId) =>
    _controlGet('/__control/session-count?userId=$userId');

int _count(Map<String, dynamic> state, String request) {
  final counts = state['counts'] as Map<String, dynamic>? ?? const {};
  return counts[request] as int? ?? 0;
}

void _ensure(bool condition, String assertion) {
  if (!condition) throw StateError('assertion_$assertion');
}
