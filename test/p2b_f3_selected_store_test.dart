import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_coffee_mobile/features/session/application/session_coordinator.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_models.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_repository.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_failure.dart';
import 'package:smart_coffee_mobile/features/store/application/selected_store_context.dart';
import 'package:smart_coffee_mobile/features/store/application/selected_store_session_guard.dart';
import 'package:smart_coffee_mobile/features/store/data/native_selected_store_storage.dart';

import 'support/p2b_f3_fakes.dart';

const _userA = UserResponse(
  userId: 'user-a',
  fullName: 'Customer A',
  email: 'a@example.test',
  preferredLanguage: 'en-US',
  status: 'ACTIVE',
);

const _userB = UserResponse(
  userId: 'user-b',
  fullName: 'Customer B',
  email: 'b@example.test',
  preferredLanguage: 'en-US',
  status: 'ACTIVE',
);

final class _GuardAuthRepository implements AuthRepository {
  bool hasCookie = false;
  UserResponse user = _userA;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasRefreshSession() async => hasCookie;

  @override
  Future<AuthResponse> login(LoginRequest request) async {
    hasCookie = true;
    return _authFor(user);
  }

  @override
  Future<AuthResponse> register(RegisterRequest request) async {
    hasCookie = true;
    return _authFor(user);
  }

  @override
  Future<AuthResponse> refresh() async {
    hasCookie = true;
    return _authFor(user);
  }

  @override
  Future<UserResponse> currentUser(String accessToken) async => user;

  @override
  Future<void> logout() async => hasCookie = false;

  @override
  Future<void> logoutAll(String accessToken) async => hasCookie = false;

  @override
  void cancelPrivateRequests() {}

  @override
  Future<void> clearRefreshSession() async => hasCookie = false;

  AuthResponse _authFor(UserResponse user) => AuthResponse(
    userId: user.userId,
    fullName: user.fullName,
    email: user.email,
    preferredLanguage: user.preferredLanguage,
    accessToken: 'token-${user.userId}',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SelectedStoreContext persistence', () {
    test('select persists only the store id and clear removes it', () async {
      final storage = FakeSelectedStoreStorage();
      final context = SelectedStoreContext(storage: storage);

      context.selectStore(bkk1Store);
      await Future<void>.delayed(Duration.zero);

      expect(storage.value, bkk1Store.storeId);
      expect(storage.writes, 1);

      context.clearStore();
      await Future<void>.delayed(Duration.zero);

      expect(storage.value, isNull);
      expect(storage.clears, 1);
      expect(context.hasSelectedStore, isFalse);
    });

    test('restores a valid active store after restart', () async {
      final storage = FakeSelectedStoreStorage(value: bkk1Store.storeId);
      final repository = FakeStoreRepository(stores: [bkk02Store, bkk1Store]);
      final context = SelectedStoreContext(storage: storage);

      await context.restoreSelectedStore(repository);

      expect(context.selectedStoreId, bkk1Store.storeId);
      expect(context.selectedStore?.storeName, bkk1Store.storeName);
      expect(context.selectionEpoch, 1);
      expect(repository.getStoreCalls, [bkk1Store.storeId]);
      expect(storage.value, bkk1Store.storeId);
    });

    test('clears an inactive persisted store', () async {
      final storage = FakeSelectedStoreStorage(value: inactiveStore.storeId);
      final repository = FakeStoreRepository(stores: [inactiveStore]);
      final context = SelectedStoreContext(storage: storage);

      await context.restoreSelectedStore(repository);

      expect(context.hasSelectedStore, isFalse);
      expect(storage.value, isNull);
      expect(storage.clears, 1);
    });

    test('clears a persisted store that no longer exists', () async {
      final storage = FakeSelectedStoreStorage(value: 'store-deleted');
      final repository = FakeStoreRepository(stores: [bkk1Store]);
      final context = SelectedStoreContext(storage: storage);

      await context.restoreSelectedStore(repository);

      expect(context.hasSelectedStore, isFalse);
      expect(storage.value, isNull);
      expect(storage.clears, 1);
    });

    test(
      'keeps a persisted store id after a transient failure and retries',
      () async {
        final failures = <String, AuthFailure>{
          bkk1Store.storeId: const AuthFailure(
            code: 'NETWORK_ERROR',
            isTransient: true,
          ),
        };
        final storage = FakeSelectedStoreStorage(value: bkk1Store.storeId);
        final repository = FakeStoreRepository(
          stores: [bkk1Store],
          getStoreFailures: failures,
        );
        final context = SelectedStoreContext(storage: storage);

        await expectLater(
          context.restoreSelectedStore(repository),
          throwsA(isA<AuthFailure>()),
        );
        expect(storage.value, bkk1Store.storeId);
        expect(context.hasSelectedStore, isFalse);

        failures.clear();
        await context.restoreSelectedStore(repository);

        expect(context.selectedStoreId, bkk1Store.storeId);
      },
    );

    test('account reset invalidates an in-flight restore', () async {
      final gate = Completer<void>();
      final storage = FakeSelectedStoreStorage(value: bkk1Store.storeId);
      final repository = FakeStoreRepository(stores: [bkk1Store])
        ..getStoreGates[bkk1Store.storeId] = gate;
      final context = SelectedStoreContext(storage: storage);

      final restore = context.restoreSelectedStore(repository);
      await Future<void>.delayed(Duration.zero);
      context.resetForAccountChange();
      gate.complete();
      await restore;

      expect(context.hasSelectedStore, isFalse);
      expect(storage.value, isNull);
    });

    test('storage read failure falls back to no selected store', () async {
      final storage = FakeSelectedStoreStorage(failRead: true);
      final repository = FakeStoreRepository(stores: [bkk1Store]);
      final context = SelectedStoreContext(storage: storage);

      await context.restoreSelectedStore(repository);

      expect(context.hasSelectedStore, isFalse);
    });
  });

  group('NativeSelectedStoreStorage', () {
    const channel = MethodChannel('com.smartcoffee.customer/preferences');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    test('reads, writes, clears, and rejects malformed store ids', () async {
      final calls = <MethodCall>[];
      String? stored;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        switch (call.method) {
          case 'readSelectedStoreId':
            return stored;
          case 'storeSelectedStoreId':
            stored = (call.arguments as Map)['storeId'] as String;
            return null;
          case 'clearSelectedStoreId':
            stored = null;
            return null;
        }
        return null;
      });
      final storage = NativeSelectedStoreStorage(channel: channel);

      expect(await storage.readSelectedStoreId(), isNull);
      await storage.writeSelectedStoreId(bkk1Store.storeId);
      expect(await storage.readSelectedStoreId(), bkk1Store.storeId);
      await storage.clearSelectedStoreId();
      expect(await storage.readSelectedStoreId(), isNull);
      expect(calls.map((call) => call.method), [
        'readSelectedStoreId',
        'storeSelectedStoreId',
        'readSelectedStoreId',
        'clearSelectedStoreId',
        'readSelectedStoreId',
      ]);
    });

    test('clears a malformed persisted store id', () async {
      var cleared = false;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'readSelectedStoreId') return 'bad store id';
        if (call.method == 'clearSelectedStoreId') {
          cleared = true;
          return null;
        }
        return null;
      });
      final storage = NativeSelectedStoreStorage(channel: channel);

      expect(await storage.readSelectedStoreId(), isNull);
      expect(cleared, isTrue);
    });
  });

  group('SelectedStoreSessionGuard', () {
    test('startup without a session clears persisted selection', () async {
      final storage = FakeSelectedStoreStorage(value: bkk1Store.storeId);
      final storeContext = SelectedStoreContext(storage: storage);
      final auth = _GuardAuthRepository();
      final session = SessionCoordinator(auth);
      final guard = SelectedStoreSessionGuard(
        session: session,
        storeContext: storeContext,
      );
      addTearDown(() {
        guard.dispose();
        session.dispose();
      });

      await session.restore();
      await Future<void>.delayed(Duration.zero);

      expect(storeContext.hasSelectedStore, isFalse);
      expect(storage.value, isNull);
    });

    test('logout and another account cannot inherit the selection', () async {
      final storage = FakeSelectedStoreStorage();
      final storeContext = SelectedStoreContext(storage: storage);
      final auth = _GuardAuthRepository();
      final session = SessionCoordinator(auth);
      final guard = SelectedStoreSessionGuard(
        session: session,
        storeContext: storeContext,
      );
      addTearDown(() {
        guard.dispose();
        session.dispose();
      });
      final repository = FakeStoreRepository(stores: [bkk1Store]);

      await session.login(
        const LoginRequest(email: 'a@example.test', password: 'password'),
      );
      storeContext.selectStore(bkk1Store);
      await Future<void>.delayed(Duration.zero);
      expect(storage.value, bkk1Store.storeId);

      await session.logout();
      await Future<void>.delayed(Duration.zero);
      expect(storeContext.hasSelectedStore, isFalse);
      expect(storage.value, isNull);

      auth.user = _userB;
      await session.login(
        const LoginRequest(email: 'b@example.test', password: 'password'),
      );
      await storeContext.restoreSelectedStore(repository);

      expect(session.state.user?.userId, _userB.userId);
      expect(storeContext.hasSelectedStore, isFalse);
    });
  });
}
