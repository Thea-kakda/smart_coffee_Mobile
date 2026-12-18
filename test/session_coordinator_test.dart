import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_coffee_mobile/features/session/application/session_coordinator.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_failure.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_models.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_repository.dart';
import 'package:smart_coffee_mobile/features/session/domain/session_state.dart';

const _user = UserResponse(
  userId: 'user-1',
  fullName: 'Sam Coffee',
  email: 'sam@example.com',
  preferredLanguage: 'en-US',
  status: 'ACTIVE',
);
const _secondUser = UserResponse(
  userId: 'user-2',
  fullName: 'New Coffee',
  email: 'new@example.com',
  preferredLanguage: 'en-US',
  status: 'ACTIVE',
);

AuthResponse _auth(String token) => AuthResponse(
  userId: _user.userId,
  fullName: _user.fullName,
  email: _user.email,
  preferredLanguage: _user.preferredLanguage,
  accessToken: token,
);

final class _FakeAuthRepository implements AuthRepository {
  bool hasCookie = false;
  int refreshCalls = 0;
  int logoutCalls = 0;
  bool logoutConfirmed = true;
  AuthResponse loginResponse = _auth('access-1');
  AuthFailure? refreshFailure;
  Completer<void>? refreshGate;
  Completer<void>? refreshStarted;
  final currentUserTokens = <String>[];
  UserResponse userResponse = _user;
  void Function()? onCancel;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasRefreshSession() async => hasCookie;

  @override
  Future<AuthResponse> login(LoginRequest request) async {
    hasCookie = true;
    return loginResponse;
  }

  @override
  Future<AuthResponse> register(RegisterRequest request) async {
    hasCookie = true;
    return _auth('access-1');
  }

  @override
  Future<AuthResponse> refresh() async {
    refreshCalls++;
    if (refreshStarted != null && !refreshStarted!.isCompleted) {
      refreshStarted!.complete();
    }
    await refreshGate?.future;
    if (refreshFailure != null) throw refreshFailure!;
    hasCookie = true;
    return _auth('access-2');
  }

  @override
  Future<UserResponse> currentUser(String accessToken) async {
    currentUserTokens.add(accessToken);
    return userResponse;
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
    hasCookie = false;
    if (!logoutConfirmed) {
      throw const AuthFailure(code: 'NETWORK_UNAVAILABLE', isTransient: true);
    }
  }

  @override
  Future<void> logoutAll(String accessToken) => logout();

  @override
  void cancelPrivateRequests() => onCancel?.call();

  @override
  Future<void> clearRefreshSession() async => hasCookie = false;
}

void main() {
  late _FakeAuthRepository repository;
  late SessionCoordinator coordinator;

  setUp(() {
    repository = _FakeAuthRepository();
    coordinator = SessionCoordinator(repository);
  });
  tearDown(() => coordinator.dispose());

  test('startup without a refresh cookie becomes unauthenticated', () async {
    await coordinator.restore();
    expect(coordinator.state.status, SessionStatus.unauthenticated);
  });

  test('parallel 401 callers share one refresh and each replay once', () async {
    await coordinator.login(
      const LoginRequest(email: 'a@b.co', password: 'pw'),
    );
    repository.refreshGate = Completer<void>();
    var requestCount = 0;

    Future<String> request(String token) async {
      requestCount++;
      if (token == 'access-1') {
        throw const AuthFailure(code: 'AUTH_UNAUTHORIZED', statusCode: 401);
      }
      return token;
    }

    final futures = List.generate(
      5,
      (_) => coordinator.withAccessToken(request),
    );
    await Future<void>.delayed(Duration.zero);
    expect(repository.refreshCalls, 1);
    repository.refreshGate!.complete();

    expect(await Future.wait(futures), List.filled(5, 'access-2'));
    expect(repository.refreshCalls, 1);
    expect(requestCount, 10);
  });

  test('a retried 401 is returned without a second refresh', () async {
    await coordinator.login(
      const LoginRequest(email: 'a@b.co', password: 'pw'),
    );
    var attempts = 0;
    await expectLater(
      coordinator.withAccessToken((_) async {
        attempts++;
        throw const AuthFailure(code: 'AUTH_UNAUTHORIZED', statusCode: 401);
      }),
      throwsA(isA<AuthFailure>()),
    );
    expect(attempts, 2);
    expect(repository.refreshCalls, 1);
  });

  test('refresh timeout clears cookie and enters recovery required', () async {
    await coordinator.login(
      const LoginRequest(email: 'a@b.co', password: 'pw'),
    );
    repository.refreshFailure = const AuthFailure(
      code: 'NETWORK_TIMEOUT',
      isTransient: true,
    );
    await expectLater(
      coordinator.withAccessToken((_) async {
        throw const AuthFailure(code: 'AUTH_UNAUTHORIZED', statusCode: 401);
      }),
      throwsA(isA<AuthFailure>()),
    );
    expect(repository.hasCookie, isFalse);
    expect(coordinator.accessToken, isNull);
    expect(coordinator.state.status, SessionStatus.recoveryRequired);
  });

  test('transient refresh loss cannot restore the stale session', () async {
    await coordinator.login(
      const LoginRequest(email: 'a@b.co', password: 'pw'),
    );
    repository.refreshFailure = const AuthFailure(
      code: 'NETWORK_UNAVAILABLE',
      isTransient: true,
    );
    var privateRequestAttempts = 0;

    await expectLater(
      coordinator.withAccessToken((_) async {
        privateRequestAttempts++;
        throw const AuthFailure(code: 'AUTH_UNAUTHORIZED', statusCode: 401);
      }),
      throwsA(isA<AuthFailure>()),
    );
    expect(privateRequestAttempts, 1);

    final callsBeforeRestore = repository.refreshCalls;
    await coordinator.restore();
    await expectLater(
      coordinator.withAccessToken((_) async {
        privateRequestAttempts++;
        return 'private';
      }),
      throwsA(isA<AuthFailure>()),
    );
    expect(repository.refreshCalls, callsBeforeRestore);
    expect(privateRequestAttempts, 1);
    expect(repository.hasCookie, isFalse);
    expect(coordinator.accessToken, isNull);
    expect(coordinator.state.status, SessionStatus.recoveryRequired);
  });

  test('logout during refresh discards the late refreshed identity', () async {
    await coordinator.login(
      const LoginRequest(email: 'a@b.co', password: 'pw'),
    );
    repository.currentUserTokens.clear();
    repository.refreshGate = Completer<void>();
    repository.refreshStarted = Completer<void>();
    var privateRequestsCancelled = false;
    repository.onCancel = () => privateRequestsCancelled = true;

    final request = coordinator.withAccessToken((_) async {
      throw const AuthFailure(code: 'AUTH_UNAUTHORIZED', statusCode: 401);
    });
    await repository.refreshStarted!.future;

    final logout = coordinator.logout();
    repository.refreshGate!.complete();

    await expectLater(request, throwsA(isA<AuthFailure>()));
    expect(await logout, isTrue);
    expect(privateRequestsCancelled, isTrue);
    expect(repository.currentUserTokens, isEmpty);
    expect(repository.hasCookie, isFalse);
    expect(coordinator.accessToken, isNull);
    expect(coordinator.state.status, SessionStatus.unauthenticated);
  });

  test('logout clears local session and reports server result', () async {
    await coordinator.login(
      const LoginRequest(email: 'a@b.co', password: 'pw'),
    );
    expect(await coordinator.logout(), isTrue);
    expect(repository.logoutCalls, 1);
    expect(repository.hasCookie, isFalse);
    expect(coordinator.state.status, SessionStatus.unauthenticated);
  });

  test('logout reports an unconfirmed server revocation', () async {
    await coordinator.login(
      const LoginRequest(email: 'a@b.co', password: 'pw'),
    );
    repository.logoutConfirmed = false;
    expect(await coordinator.logout(), isFalse);
    expect(repository.hasCookie, isFalse);
    expect(coordinator.state.status, SessionStatus.unauthenticated);
  });

  test(
    'account switch cancels requests and clears prior session first',
    () async {
      await coordinator.login(
        const LoginRequest(email: 'a@b.co', password: 'pw'),
      );
      var cancelled = false;
      repository.onCancel = () => cancelled = true;
      expect(await coordinator.switchAccount(), isTrue);
      expect(cancelled, isTrue);
      expect(repository.hasCookie, isFalse);
      expect(coordinator.accessToken, isNull);
      expect(coordinator.state.status, SessionStatus.unauthenticated);
    },
  );

  test(
    'account switch during refresh discards old identity before new login',
    () async {
      await coordinator.login(
        const LoginRequest(email: 'a@b.co', password: 'pw'),
      );
      repository.currentUserTokens.clear();
      repository.refreshGate = Completer<void>();
      repository.refreshStarted = Completer<void>();
      var privateRequestsCancelled = false;
      repository.onCancel = () => privateRequestsCancelled = true;

      final request = coordinator.withAccessToken((_) async {
        throw const AuthFailure(code: 'AUTH_UNAUTHORIZED', statusCode: 401);
      });
      await repository.refreshStarted!.future;

      final switching = coordinator.switchAccount();
      repository.refreshGate!.complete();

      await expectLater(request, throwsA(isA<AuthFailure>()));
      expect(await switching, isTrue);
      expect(privateRequestsCancelled, isTrue);
      expect(repository.currentUserTokens, isEmpty);
      expect(coordinator.state.status, SessionStatus.unauthenticated);
      expect(coordinator.state.user, isNull);

      repository.loginResponse = AuthResponse(
        userId: _secondUser.userId,
        fullName: _secondUser.fullName,
        email: _secondUser.email,
        preferredLanguage: _secondUser.preferredLanguage,
        accessToken: 'access-new',
      );
      repository.userResponse = _secondUser;
      await coordinator.login(
        const LoginRequest(email: 'new@example.com', password: 'pw'),
      );
      expect(coordinator.state.user?.userId, 'user-2');
      expect(coordinator.accessToken, 'access-new');
    },
  );
}
