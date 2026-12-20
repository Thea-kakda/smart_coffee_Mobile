import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_coffee_mobile/app/app.dart';
import 'package:smart_coffee_mobile/app/config/app_environment.dart';
import 'package:smart_coffee_mobile/app/router/app_router.dart';

AppEnvironmentResult _validEnvironment() {
  return AppEnvironment.validate(
    apiBaseUrl: 'https://api.example.test',
    environmentName: 'test',
    releaseMode: true,
  );
}

Future<void> _pumpOnboarding(WidgetTester tester, {String route = '/'}) async {
  final router = createAppRouter(
    environment: _validEnvironment(),
    diagnosticsEnabled: false,
  );
  addTearDown(router.dispose);
  if (route != '/') {
    router.go(route);
  }
  await tester.pumpWidget(
    MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: SmartCoffeeApp(router: router),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'splash shows the Smart Coffee brand and continues to onboarding',
    (tester) async {
      await _pumpOnboarding(tester);

      expect(find.text('SMART Coffee & Bakery'), findsOneWidget);
      expect(find.text('CRAFT COFFEE • BAKED FRESH DAILY'), findsOneWidget);
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();

      expect(find.text('WELCOME TO SMART COFFEE'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
    },
  );

  testWidgets('onboarding page one explains the Smart Coffee offer', (
    tester,
  ) async {
    await _pumpOnboarding(tester, route: '/onboarding');

    expect(find.text('WELCOME TO SMART COFFEE'), findsOneWidget);
    expect(
      find.text(
        'Discover handcrafted coffee and fresh bakery products from SMART Coffee & Bakery.',
      ),
      findsOneWidget,
    );
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('skip leaves onboarding for login', (tester) async {
    await _pumpOnboarding(tester, route: '/onboarding');

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('next opens the ordering page', (tester) async {
    await _pumpOnboarding(tester, route: '/onboarding');

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('ORDER WITH EASE'), findsOneWidget);
  });

  testWidgets('next twice opens membership benefits', (tester) async {
    await _pumpOnboarding(tester, route: '/onboarding');

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('MEMBERSHIP BENEFITS'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('back returns to the previous onboarding page', (tester) async {
    await _pumpOnboarding(tester, route: '/onboarding');

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('WELCOME TO SMART COFFEE'), findsOneWidget);
  });

  testWidgets('pagination announces the current page', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpOnboarding(tester, route: '/onboarding');

    expect(find.bySemanticsLabel('Page 1 of 3'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Page 2 of 3'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('get started on the final page opens login', (tester) async {
    await _pumpOnboarding(tester, route: '/onboarding');

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('login opens registration and returns to login', (tester) async {
    await _pumpOnboarding(tester, route: '/login');

    expect(find.text('Welcome back'), findsOneWidget);
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);

    await tester.ensureVisible(find.text('Log in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('WELCOME TO SMART COFFEE'), findsOneWidget);
  });

  testWidgets('onboarding supports a small iPhone viewport and large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(
      environment: _validEnvironment(),
      diagnosticsEnabled: false,
    );
    addTearDown(router.dispose);
    router.go('/onboarding');

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          textScaler: TextScaler.linear(2),
          disableAnimations: true,
        ),
        child: SmartCoffeeApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Next'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('ORDER WITH EASE'), findsOneWidget);
  });
}
