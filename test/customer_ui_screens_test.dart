import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_coffee_mobile/app/app.dart';
import 'package:smart_coffee_mobile/app/config/app_environment.dart';
import 'package:smart_coffee_mobile/app/router/app_router.dart';
import 'package:smart_coffee_mobile/core/localization/generated/app_localizations.dart';
import 'package:smart_coffee_mobile/features/menu/presentation/menu_screen.dart';
import 'package:smart_coffee_mobile/features/session/application/session_coordinator.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_failure.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_models.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_repository.dart';
import 'package:smart_coffee_mobile/features/topup/presentation/topup_screen.dart';

const _routes = [
  ('/menu', 'Menu'),
  ('/product/iced-coffee', 'Product details'),
  ('/store-location', 'Store location'),
  ('/cart', 'Cart'),
  ('/confirm-order', 'Confirm order'),
  ('/delivery', 'Delivery'),
  ('/payment-status', 'Payment status'),
  ('/topup', 'Top up'),
  ('/coupons', 'Coupons'),
  ('/membership', 'Membership'),
  ('/order-history', 'Order history'),
  ('/account', 'Account'),
  ('/profile', 'My profile'),
  ('/security', 'Security'),
  ('/change-password', 'Change password'),
  ('/help-center', 'Help center'),
  ('/feedback', 'Feedback'),
  ('/about', 'About us'),
];

AppEnvironmentResult _env() => AppEnvironment.validate(
  apiBaseUrl: 'https://api.example.test',
  environmentName: 'test',
  releaseMode: true,
);

const _protectedCustomerRoutes = [
  '/cart',
  '/confirm-order',
  '/payment-status',
  '/topup',
  '/coupons',
  '/membership',
  '/order-history',
  '/account',
  '/profile',
  '/security',
  '/change-password',
  '/feedback',
];

const _testUser = UserResponse(
  userId: 'user-1',
  fullName: 'Test Customer',
  email: 'customer@example.test',
  preferredLanguage: 'en-US',
  status: 'ACTIVE',
);

final class _RouterTestAuthRepository implements AuthRepository {
  bool hasCookie = false;
  AuthFailure? refreshFailure;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasRefreshSession() async => hasCookie;

  @override
  Future<AuthResponse> login(LoginRequest request) async {
    hasCookie = true;
    return const AuthResponse(
      userId: 'user-1',
      fullName: 'Test Customer',
      email: 'customer@example.test',
      preferredLanguage: 'en-US',
      accessToken: 'token',
    );
  }

  @override
  Future<AuthResponse> register(RegisterRequest request) async =>
      login(const LoginRequest(email: 'customer@example.test', password: 'pw'));

  @override
  Future<AuthResponse> refresh() async {
    if (refreshFailure != null) throw refreshFailure!;
    return const AuthResponse(
      userId: 'user-1',
      fullName: 'Test Customer',
      email: 'customer@example.test',
      preferredLanguage: 'en-US',
      accessToken: 'token-2',
    );
  }

  @override
  Future<UserResponse> currentUser(String accessToken) async => _testUser;

  @override
  Future<void> logout() async => hasCookie = false;

  @override
  Future<void> logoutAll(String accessToken) async => hasCookie = false;

  @override
  void cancelPrivateRequests() {}

  @override
  Future<void> clearRefreshSession() async => hasCookie = false;
}

Future<void> _pumpRoute(
  WidgetTester tester,
  String route, {
  Size size = const Size(390, 844),
  TextScaler textScaler = const TextScaler.linear(1),
  EdgeInsets viewInsets = EdgeInsets.zero,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final router = createAppRouter(
    environment: _env(),
    diagnosticsEnabled: false,
  );
  addTearDown(router.dispose);
  router.go(route);
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(textScaler: textScaler, viewInsets: viewInsets),
      child: SmartCoffeeApp(router: router),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _goBack(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Back'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('all customer preview routes render at responsive widths', (
    tester,
  ) async {
    for (final size in [
      const Size(320, 568),
      const Size(360, 800),
      const Size(390, 844),
      const Size(430, 932),
      const Size(844, 390),
      const Size(1024, 768),
    ]) {
      for (final route in _routes) {
        await _pumpRoute(tester, route.$1, size: size);
        expect(find.text(route.$2), findsWidgets);
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('customer screens remain usable with doubled text', (
    tester,
  ) async {
    for (final route in _routes) {
      await _pumpRoute(
        tester,
        route.$1,
        size: const Size(320, 568),
        textScaler: const TextScaler.linear(2),
      );
      expect(find.text(route.$2), findsWidgets);
      expect(tester.takeException(), isNull, reason: route.$1);
    }
  });

  testWidgets('ordering flow navigates from menu through payment preview', (
    tester,
  ) async {
    await _pumpRoute(tester, '/home');
    await tester.tap(find.byKey(const ValueKey('home-quick-coupon')));
    await tester.pumpAndSettle();
    expect(find.text('Coupons'), findsOneWidget);

    await _goBack(tester);
    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Menu'), findsOneWidget);

    await tester.tap(find.text('Iced coffee'));
    await tester.pumpAndSettle();
    expect(find.text('Product details'), findsOneWidget);

    await tester.tap(find.text('Add to cart'));
    await tester.pumpAndSettle();
    expect(find.text('Cart'), findsOneWidget);

    await tester.tap(find.text('Review order'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm order'), findsOneWidget);

    await tester.tap(find.text('Place order preview'));
    await tester.pumpAndSettle();
    expect(find.text('Payment status'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('account tiles navigate to every account section', (
    tester,
  ) async {
    final destinations = [
      ('account-profile', 'My profile'),
      ('account-security', 'Security'),
      ('account-help', 'Help center'),
      ('account-feedback', 'Feedback'),
      ('account-about', 'About us'),
    ];
    await _pumpRoute(tester, '/account');
    for (final destination in destinations) {
      await tester.tap(find.byKey(ValueKey(destination.$1)));
      await tester.pumpAndSettle();
      expect(find.text(destination.$2), findsWidgets);
      await _goBack(tester);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty and disabled preview states are explicit', (tester) async {
    await _pumpRoute(tester, '/order-history');
    expect(
      find.text('No orders yet. Your order history will appear here.'),
      findsOneWidget,
    );

    await _pumpRoute(tester, '/topup');
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    await _pumpRoute(tester, '/change-password');
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('new preview screens localize into Khmer', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('km', 'KH'),
        supportedLocales: const [Locale('en', 'US'), Locale('km', 'KH')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const MenuScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ម៉ឺនុយ'), findsWidgets);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('km', 'KH'),
        supportedLocales: const [Locale('en', 'US'), Locale('km', 'KH')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const TopUpScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('បញ្ចូលប្រាក់'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all customer routes render cleanly in Khmer at 320px and 2x text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final route in _routes) {
      final router = createAppRouter(
        environment: _env(),
        diagnosticsEnabled: false,
      );
      addTearDown(router.dispose);
      router.go(route.$1);
      await tester.pumpWidget(
        MaterialApp.router(
          locale: const Locale('km', 'KH'),
          supportedLocales: const [Locale('en', 'US'), Locale('km', 'KH')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(2),
            ),
            child: child!,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'km ${route.$1}');
    }
  });

  testWidgets('form screens remain safe with keyboard inset open', (
    tester,
  ) async {
    for (final route in ['/change-password', '/feedback']) {
      await _pumpRoute(
        tester,
        route,
        size: const Size(360, 640),
        viewInsets: const EdgeInsets.only(bottom: 300),
      );
      expect(tester.takeException(), isNull, reason: route);
    }
  });

  testWidgets('protected routes redirect when session is unknown', (
    tester,
  ) async {
    final repo = _RouterTestAuthRepository();
    final session = SessionCoordinator(repo);
    addTearDown(session.dispose);
    final router = createAppRouter(
      environment: _env(),
      diagnosticsEnabled: false,
      session: session,
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(SmartCoffeeApp(router: router));
    for (final route in _protectedCustomerRoutes) {
      router.go(route);
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.path,
        '/',
        reason: 'unknown should redirect $route to /',
      );
    }
  });

  testWidgets('protected routes redirect when unauthenticated', (tester) async {
    final repo = _RouterTestAuthRepository();
    final session = SessionCoordinator(repo);
    addTearDown(session.dispose);
    await session.restore();
    final router = createAppRouter(
      environment: _env(),
      diagnosticsEnabled: false,
      session: session,
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(SmartCoffeeApp(router: router));
    for (final route in _protectedCustomerRoutes) {
      router.go(route);
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.path,
        '/login',
        reason: 'unauthenticated should redirect $route to /login',
      );
    }
  });

  testWidgets('protected routes redirect when recovery is required', (
    tester,
  ) async {
    final repo = _RouterTestAuthRepository()
      ..hasCookie = true
      ..refreshFailure = const AuthFailure(
        code: 'NETWORK_UNAVAILABLE',
        isTransient: true,
      );
    final session = SessionCoordinator(repo);
    addTearDown(session.dispose);
    await session.restore();
    final router = createAppRouter(
      environment: _env(),
      diagnosticsEnabled: false,
      session: session,
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(SmartCoffeeApp(router: router));
    for (final route in _protectedCustomerRoutes) {
      router.go(route);
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.path,
        '/session-recovery',
        reason: 'recoveryRequired should redirect $route to /session-recovery',
      );
    }
  });

  testWidgets('authenticated users can access protected customer routes', (
    tester,
  ) async {
    final repo = _RouterTestAuthRepository();
    final session = SessionCoordinator(repo);
    addTearDown(session.dispose);
    await session.login(
      const LoginRequest(email: 'customer@example.test', password: 'pw'),
    );
    final router = createAppRouter(
      environment: _env(),
      diagnosticsEnabled: false,
      session: session,
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(SmartCoffeeApp(router: router));
    for (final route in _protectedCustomerRoutes) {
      router.go(route);
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.path,
        route,
        reason: 'authenticated should access $route',
      );
    }
  });

  testWidgets('authenticated login lands on home and keeps session route', (
    tester,
  ) async {
    final repo = _RouterTestAuthRepository();
    final session = SessionCoordinator(repo);
    addTearDown(session.dispose);
    final router = createAppRouter(
      environment: _env(),
      diagnosticsEnabled: false,
      session: session,
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(SmartCoffeeApp(router: router));
    router.go('/login');
    await tester.pumpAndSettle();
    await session.login(
      const LoginRequest(email: 'customer@example.test', password: 'pw'),
    );
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/home');

    router.go('/session');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/session');
    expect(find.text('Signed in'), findsOneWidget);
  });

  testWidgets('authenticated registration lands on home', (tester) async {
    final repo = _RouterTestAuthRepository();
    final session = SessionCoordinator(repo);
    addTearDown(session.dispose);
    final router = createAppRouter(
      environment: _env(),
      diagnosticsEnabled: false,
      session: session,
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(SmartCoffeeApp(router: router));
    router.go('/register');
    await tester.pumpAndSettle();
    await session.register(
      const RegisterRequest(
        fullName: 'Test Customer',
        email: 'customer@example.test',
        password: 'Passw0rd!123',
        preferredLanguage: 'en',
      ),
    );
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/home');
  });

  testWidgets('valid session restoration lands on home', (tester) async {
    final repo = _RouterTestAuthRepository()..hasCookie = true;
    final session = SessionCoordinator(repo);
    addTearDown(session.dispose);
    final router = createAppRouter(
      environment: _env(),
      diagnosticsEnabled: false,
      session: session,
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(SmartCoffeeApp(router: router));
    await session.restore();
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/home');
  });

  testWidgets('logout returns to login and blocks protected routes', (
    tester,
  ) async {
    final repo = _RouterTestAuthRepository();
    final session = SessionCoordinator(repo);
    addTearDown(session.dispose);
    await session.login(
      const LoginRequest(email: 'customer@example.test', password: 'pw'),
    );
    final router = createAppRouter(
      environment: _env(),
      diagnosticsEnabled: false,
      session: session,
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(SmartCoffeeApp(router: router));
    router.go('/home');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/home');

    await session.logout();
    await tester.pumpAndSettle();
    router.go('/account');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/login');
  });
}
