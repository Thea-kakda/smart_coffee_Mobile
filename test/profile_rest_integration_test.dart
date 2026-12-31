import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_coffee_mobile/app/app.dart';
import 'package:smart_coffee_mobile/app/config/app_environment.dart';
import 'package:smart_coffee_mobile/app/router/app_router.dart';
import 'package:smart_coffee_mobile/core/api/authenticated_api_client.dart';
import 'package:smart_coffee_mobile/features/profile/data/remote_profile_repository.dart';
import 'package:smart_coffee_mobile/features/profile/domain/profile_models.dart';
import 'package:smart_coffee_mobile/features/profile/domain/profile_repository.dart';
import 'package:smart_coffee_mobile/features/session/application/session_coordinator.dart';
import 'package:smart_coffee_mobile/features/session/data/auth_api_service.dart';
import 'package:smart_coffee_mobile/features/session/data/native_refresh_session_adapter.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_failure.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_models.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_repository.dart';
import 'package:smart_coffee_mobile/features/session/domain/session_state.dart';

const _userIdA = 'customer-a';
const _userIdB = 'customer-b';

const _userA = UserResponse(
  userId: _userIdA,
  fullName: 'Sokha A',
  email: 'a@example.com',
  preferredLanguage: 'en-US',
  status: 'ACTIVE',
);

const _userB = UserResponse(
  userId: _userIdB,
  fullName: 'Dara B',
  email: 'b@example.com',
  preferredLanguage: 'km-KH',
  status: 'ACTIVE',
);

const _customerA = CustomerProfileResponse(
  customerId: 'profile-a',
  userId: _userIdA,
  preferredStoreId: 'store-1',
  loyaltyNumber: 'LC-001',
  birthDate: '1998-04-15',
  marketingOptIn: false,
);

const _customerB = CustomerProfileResponse(
  customerId: 'profile-b',
  userId: _userIdB,
  preferredStoreId: 'store-2',
  loyaltyNumber: 'LC-002',
  birthDate: '2001-09-03',
  marketingOptIn: true,
);

AppEnvironmentResult _envResult() => AppEnvironment.validate(
  apiBaseUrl: 'https://api.example.test',
  environmentName: 'test',
  releaseMode: true,
);

AppEnvironment _env() => _envResult().environment!;

final class _RequestRecord {
  const _RequestRecord(this.method, this.path, this.headers, this.data);
  final String method;
  final String path;
  final Map<String, dynamic> headers;
  final Object? data;
}

final class _Reply {
  const _Reply(this.status, this.body);
  final int status;
  final String body;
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
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

final class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository(this.user);
  UserResponse user;
  String token = 'access-token';
  AuthFailure? refreshFailure;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasRefreshSession() async => true;

  @override
  Future<AuthResponse> login(LoginRequest request) async => AuthResponse(
    userId: user.userId,
    fullName: user.fullName,
    email: user.email,
    preferredLanguage: user.preferredLanguage,
    accessToken: token,
  );

  @override
  Future<AuthResponse> register(RegisterRequest request) =>
      throw UnimplementedError();

  @override
  Future<AuthResponse> refresh() async {
    if (refreshFailure != null) throw refreshFailure!;
    return login(const LoginRequest(email: '', password: ''));
  }

  @override
  Future<UserResponse> currentUser(String accessToken) async => user;

  @override
  Future<void> logout() async {}

  @override
  Future<void> logoutAll(String accessToken) async {}

  @override
  void cancelPrivateRequests() {}

  @override
  Future<void> clearRefreshSession() async {}
}

final class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository({this.initialUser = _userA, this.initialCustomer})
    : user = initialUser,
      customer = initialCustomer;

  UserResponse initialUser;
  CustomerProfileResponse? initialCustomer;
  UserResponse user;
  CustomerProfileResponse? customer;
  final calls = <String>[];
  AuthFailure? nextFailure;
  bool? lastMarketingOptIn;
  String? lastPreferredStoreId;
  String? lastBirthDate;
  String? lastFullName;
  String? lastPhone;

  @override
  Future<UserResponse> getCurrentUser() async {
    calls.add('GET /api/v1/users/me');
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw failure;
    return user;
  }

  @override
  Future<CustomerProfileResponse> getCustomerProfile() async {
    calls.add('GET /api/v1/customers/me');
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw failure;
    return customer ?? _notFound();
  }

  @override
  Future<UserResponse> updateUserProfile(UpdateUserProfileRequest request) async {
    calls.add('PUT /api/v1/users/me');
    lastFullName = request.fullName;
    lastPhone = request.phone;
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw failure;
    user = user.copyWith(fullName: request.fullName ?? user.fullName);
    return user;
  }

  @override
  Future<CustomerProfileResponse> updateCustomerProfile(
    UpdateCustomerProfileRequest request,
  ) async {
    calls.add('PUT /api/v1/customers/me');
    lastMarketingOptIn = request.marketingOptIn;
    lastPreferredStoreId = request.preferredStoreId;
    lastBirthDate = request.birthDate;
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw failure;
    customer = (customer ?? _notFound()).copyWith(
      preferredStoreId: request.preferredStoreId,
      birthDate: request.birthDate,
      marketingOptIn: request.marketingOptIn,
    );
    return customer!;
  }

  CustomerProfileResponse _notFound() =>
      CustomerProfileResponse(customerId: 'c', userId: user.userId, marketingOptIn: false);
}

extension on UserResponse {
  UserResponse copyWith({String? fullName}) => UserResponse(
    userId: userId,
    fullName: fullName ?? this.fullName,
    email: email,
    preferredLanguage: preferredLanguage,
    status: status,
  );
}

extension on CustomerProfileResponse {
  CustomerProfileResponse copyWith({
    String? preferredStoreId,
    String? birthDate,
    bool? marketingOptIn,
  }) => CustomerProfileResponse(
    customerId: customerId,
    userId: userId,
    preferredStoreId: preferredStoreId ?? this.preferredStoreId,
    loyaltyNumber: loyaltyNumber,
    birthDate: birthDate ?? this.birthDate,
    marketingOptIn: marketingOptIn ?? this.marketingOptIn,
  );
}

Future<SessionCoordinator> _signedInSession(UserResponse user) async {
  final coordinator = SessionCoordinator(_FakeAuthRepository(user));
  await coordinator.login(const LoginRequest(email: '', password: ''));
  return coordinator;
}

Future<void> _pumpRoute(
  WidgetTester tester, {
  required SessionCoordinator session,
  ProfileRepository? profileRepository,
  String route = '/account',
}) async {
  final router = createAppRouter(
    environment: _envResult(),
    diagnosticsEnabled: false,
    session: session,
    profileRepository: profileRepository,
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(SmartCoffeeApp(router: router));
  router.go(route);
  await tester.pumpAndSettle();
}

Future<void> _tapKey(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

void main() {
  test('DTO parsing and request serialization match backend contracts', () {
    final user = UserResponse.fromJson(<String, Object?>{
      'userId': _userIdA,
      'fullName': 'Sokha A',
      'email': 'a@example.com',
      'preferredLanguage': 'en-US',
      'status': 'ACTIVE',
    });
    expect(user.userId, _userIdA);
    expect(user.status, 'ACTIVE');

    final customer = CustomerProfileResponse.fromJson(<String, Object?>{
      'customerId': 'profile-a',
      'userId': _userIdA,
      'preferredStoreId': 'store-1',
      'loyaltyNumber': 'LC-001',
      'birthDate': '1998-04-15',
      'marketingOptIn': false,
    });
    expect(customer.birthDate, '1998-04-15');
    expect(customer.marketingOptIn, isFalse);

    expect(
      () => CustomerProfileResponse.fromJson(<String, Object?>{
        'customerId': 'profile-a',
        'userId': _userIdA,
        'birthDate': '1998-02-31',
        'marketingOptIn': false,
      }),
      throwsFormatException,
    );

    expect(
      const UpdateUserProfileRequest(
        fullName: 'Sokha New',
        phone: '+85512345678',
      ).toJson(),
      {'fullName': 'Sokha New', 'phone': '+85512345678'},
    );
    expect(UpdateUserProfileRequest.isValidPhone(''), isTrue);
    expect(UpdateUserProfileRequest.isValidPhone('+85512345678'), isTrue);
    expect(UpdateUserProfileRequest.isValidPhone('012345678'), isFalse);

    expect(
      const UpdateCustomerProfileRequest(
        preferredStoreId: 'store-1',
        birthDate: '1998-04-15',
        marketingOptIn: true,
      ).toJson(),
      {
        'preferredStoreId': 'store-1',
        'birthDate': '1998-04-15',
        'marketingOptIn': true,
      },
    );
  });

  test('RemoteProfileRepository uses backend paths, headers and envelopes', () async {
    final adapter = _QueueAdapter([
      _Reply(
        200,
        '{"success":true,"data":{"userId":"$_userIdA","fullName":"Sokha A",'
        '"email":"a@example.com","preferredLanguage":"en-US","status":"ACTIVE"},'
        '"requestId":"req-1","timestamp":"2026-12-30T00:00:00Z"}',
      ),
      _Reply(
        200,
        '{"success":true,"data":{"customerId":"profile-a","userId":"$_userIdA",'
        '"preferredStoreId":"store-1","loyaltyNumber":"LC-001",'
        '"birthDate":"1998-04-15","marketingOptIn":false}}',
      ),
      _Reply(
        200,
        '{"success":true,"data":{"userId":"$_userIdA","fullName":"Sokha New",'
        '"email":"a@example.com","preferredLanguage":"en-US","status":"ACTIVE"}}',
      ),
      _Reply(
        200,
        '{"success":true,"data":{"customerId":"profile-a","userId":"$_userIdA",'
        '"preferredStoreId":"store-1","loyaltyNumber":"LC-001",'
        '"birthDate":"1998-04-15","marketingOptIn":true}}',
      ),
    ]);
    final authApi = AuthApiService(
      environment: _env(),
      refreshSession: NativeRefreshSessionAdapter(),
      dio: Dio(BaseOptions(responseType: ResponseType.plain))
        ..httpClientAdapter = adapter,
    );
    final session = await _signedInSession(_userA);
    addTearDown(session.dispose);
    final repository = RemoteProfileRepository(
      apiClient: AuthenticatedApiClient(session: session, authApi: authApi),
    );

    expect((await repository.getCurrentUser()).fullName, 'Sokha A');
    expect((await repository.getCustomerProfile()).loyaltyNumber, 'LC-001');
    final updatedUser = await repository.updateUserProfile(
      const UpdateUserProfileRequest(fullName: 'Sokha New', phone: '+85512345678'),
    );
    session.applyUpdatedUserProfile(updatedUser);
    final updatedCustomer = await repository.updateCustomerProfile(
      const UpdateCustomerProfileRequest(
        preferredStoreId: 'store-1',
        birthDate: '1998-04-15',
        marketingOptIn: true,
      ),
    );

    expect(updatedCustomer.marketingOptIn, isTrue);
    expect(session.state.user?.fullName, 'Sokha New');
    expect(adapter.requests.map((r) => '${r.method} ${r.path}'), [
      'GET /api/v1/users/me',
      'GET /api/v1/customers/me',
      'PUT /api/v1/users/me',
      'PUT /api/v1/customers/me',
    ]);
    for (final request in adapter.requests) {
      expect(request.headers['Authorization'], 'Bearer access-token');
    }
    expect(adapter.requests[2].data, {
      'fullName': 'Sokha New',
      'phone': '+85512345678',
    });
    expect(adapter.requests[3].data, {
      'preferredStoreId': 'store-1',
      'birthDate': '1998-04-15',
      'marketingOptIn': true,
    });
  });

  test('RemoteProfileRepository maps validation and 404 failures', () async {
    final adapter = _QueueAdapter([
      const _Reply(
        400,
        '{"success":false,"error":{"code":"VALIDATION_ERROR",'
        '"message":"Request validation failed","details":[{"field":"phone",'
        '"code":"INVALID","message":"phone must match +855 followed by 8 or 9 digits"}]}}',
      ),
      const _Reply(
        404,
        '{"success":false,"error":{"code":"RESOURCE_NOT_FOUND",'
        '"message":"Customer profile not found"}}',
      ),
    ]);
    final authApi = AuthApiService(
      environment: _env(),
      refreshSession: NativeRefreshSessionAdapter(),
      dio: Dio(BaseOptions(responseType: ResponseType.plain))
        ..httpClientAdapter = adapter,
    );
    final session = await _signedInSession(_userA);
    addTearDown(session.dispose);
    final repository = RemoteProfileRepository(
      apiClient: AuthenticatedApiClient(session: session, authApi: authApi),
    );

    await expectLater(
      repository.updateUserProfile(const UpdateUserProfileRequest(phone: '123')),
      throwsA(
        isA<AuthFailure>()
            .having((f) => f.code, 'code', 'VALIDATION_ERROR')
            .having(
              (f) => f.message,
              'message',
              contains('phone must match +855'),
            ),
      ),
    );
    await expectLater(
      repository.getCustomerProfile(),
      throwsA(
        isA<AuthFailure>()
            .having((f) => f.code, 'code', 'RESOURCE_NOT_FOUND')
            .having((f) => f.statusCode, 'statusCode', 404),
      ),
    );
  });

  testWidgets('AccountScreen displays real identity, retry and logout', (
    tester,
  ) async {
    final repo = _FakeProfileRepository()
      ..nextFailure = const AuthFailure(code: 'NETWORK_UNAVAILABLE', isTransient: true);
    final session = await _signedInSession(_userA);
    addTearDown(session.dispose);
    await _pumpRoute(tester, session: session, profileRepository: repo);

    expect(find.byKey(const ValueKey('account-identity-error')), findsOneWidget);
    await _tapKey(tester, const ValueKey('account-identity-retry'));
    expect(find.byKey(const ValueKey('account-user-name')), findsOneWidget);
    expect(find.text('Sokha A'), findsOneWidget);
    expect(find.text('a@example.com'), findsOneWidget);

    await _tapKey(tester, const ValueKey('account-logout'));
    expect(session.state.status, SessionStatus.unauthenticated);
    expect(find.byKey(const ValueKey('account-user-name')), findsNothing);
  });

  testWidgets('ProfileScreen loads user and customer profile and saves name and phone', (
    tester,
  ) async {
    final repo = _FakeProfileRepository(initialCustomer: _customerA);
    final session = await _signedInSession(_userA);
    addTearDown(session.dispose);
    await _pumpRoute(
      tester,
      session: session,
      profileRepository: repo,
      route: '/profile',
    );

    expect(find.text('Sokha A'), findsWidgets);
    expect(find.text('a@example.com'), findsOneWidget);
    expect(find.text('LC-001'), findsOneWidget);
    expect(find.text('1998-04-15'), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-marketing-switch')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('profile-full-name-field')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('profile-full-name-field')),
      'Sokha Updated',
    );
    await tester.enterText(
      find.byKey(const ValueKey('profile-phone-field')),
      '+85512345678',
    );
    await _tapKey(tester, const ValueKey('profile-save'));

    expect(repo.lastFullName, 'Sokha Updated');
    expect(repo.lastPhone, '+85512345678');
    expect(repo.calls, isNot(contains('PUT /api/v1/customers/me')));
    expect(find.byKey(const ValueKey('profile-save-success')), findsOneWidget);
    expect(session.state.user?.fullName, 'Sokha Updated');
  });

  testWidgets('ProfileScreen preserves customer values on marketing opt-in change', (
    tester,
  ) async {
    final repo = _FakeProfileRepository(initialCustomer: _customerA);
    final session = await _signedInSession(_userA);
    addTearDown(session.dispose);
    await _pumpRoute(
      tester,
      session: session,
      profileRepository: repo,
      route: '/profile',
    );

    await _tapKey(tester, const ValueKey('profile-marketing-switch'));
    await _tapKey(tester, const ValueKey('profile-save'));

    expect(repo.lastPreferredStoreId, 'store-1');
    expect(repo.lastBirthDate, '1998-04-15');
    expect(repo.lastMarketingOptIn, isTrue);
    expect(repo.calls, contains('PUT /api/v1/customers/me'));
  });

  testWidgets('Customer A and B profile data never cross-contaminate', (
    tester,
  ) async {
    final repo = _FakeProfileRepository(
      initialUser: _userA,
      initialCustomer: _customerA,
    );
    final session = await _signedInSession(_userA);
    addTearDown(session.dispose);
    await _pumpRoute(
      tester,
      session: session,
      profileRepository: repo,
      route: '/profile',
    );
    expect(find.text('LC-001'), findsOneWidget);

    final secondSession = await _signedInSession(_userB);
    final secondRepo = _FakeProfileRepository(
      initialUser: _userB,
      initialCustomer: _customerB,
    );
    await _pumpRoute(
      tester,
      session: secondSession,
      profileRepository: secondRepo,
      route: '/profile',
    );
    addTearDown(secondSession.dispose);

    expect(find.text('LC-002'), findsOneWidget);
    expect(find.text('LC-001'), findsNothing);
    expect(find.text('b@example.com'), findsOneWidget);
    expect(find.text('a@example.com'), findsNothing);
  });

  testWidgets('ProfileScreen validates phone and handles 401 expiration', (
    tester,
  ) async {
    final repo = _FakeProfileRepository(initialCustomer: _customerA);
    final session = await _signedInSession(_userA);
    addTearDown(session.dispose);
    await _pumpRoute(
      tester,
      session: session,
      profileRepository: repo,
      route: '/profile',
    );

    await tester.ensureVisible(find.byKey(const ValueKey('profile-phone-field')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('profile-phone-field')),
      '012345678',
    );
    await _tapKey(tester, const ValueKey('profile-save'));
    expect(find.text('Phone must match +855 followed by 8 or 9 digits.'), findsOneWidget);
    expect(repo.calls, isNot(contains('PUT /api/v1/users/me')));

    repo.nextFailure = const AuthFailure(code: 'AUTH_UNAUTHORIZED', statusCode: 401);
    await tester.enterText(
      find.byKey(const ValueKey('profile-phone-field')),
      '+85512345678',
    );
    await _tapKey(tester, const ValueKey('profile-save'));
    expect(session.state.status, SessionStatus.unauthenticated);
  });
}
