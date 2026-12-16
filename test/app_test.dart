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

void main() {
  testWidgets('app boots to the initialization screen', (tester) async {
    final router = createAppRouter(
      environment: _validEnvironment(),
      diagnosticsEnabled: true,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(SmartCoffeeApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('SMART Coffee & Bakery'), findsOneWidget);
    expect(find.text('Foundation ready'), findsOneWidget);
  });

  testWidgets('counter demo text is absent', (tester) async {
    final router = createAppRouter(
      environment: _validEnvironment(),
      diagnosticsEnabled: true,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(SmartCoffeeApp(router: router));
    await tester.pumpAndSettle();

    expect(find.textContaining('You have pushed the button'), findsNothing);
    expect(find.text('Flutter Demo'), findsNothing);
    expect(find.byTooltip('Increment'), findsNothing);
  });

  testWidgets('router initializes at the root route', (tester) async {
    final router = createAppRouter(
      environment: _validEnvironment(),
      diagnosticsEnabled: true,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(SmartCoffeeApp(router: router));
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/');
    expect(find.text('Initializing'), findsOneWidget);
  });

  testWidgets('unknown routes show a localized safe error', (tester) async {
    final router = createAppRouter(
      environment: _validEnvironment(),
      diagnosticsEnabled: true,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(SmartCoffeeApp(router: router));
    router.go('/not-a-route');
    await tester.pumpAndSettle();

    expect(find.text('This page is unavailable.'), findsOneWidget);
  });

  testWidgets('session diagnostics route is available in development', (
    tester,
  ) async {
    final router = createAppRouter(
      environment: _validEnvironment(),
      diagnosticsEnabled: true,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(SmartCoffeeApp(router: router));
    router.go('/session-diagnostics');
    await tester.pumpAndSettle();

    expect(find.text('Session diagnostics'), findsOneWidget);
    expect(find.text('Session status is unknown.'), findsOneWidget);
  });

  testWidgets('production hides technical diagnostics', (tester) async {
    final router = createAppRouter(
      environment: _validEnvironment(),
      diagnosticsEnabled: false,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(SmartCoffeeApp(router: router));
    router.go('/session-diagnostics');
    await tester.pumpAndSettle();

    expect(
      find.text('Technical diagnostics are hidden in production.'),
      findsOneWidget,
    );
    expect(find.text('Session diagnostics'), findsNothing);
  });

  testWidgets('configuration error is exposed accessibly', (tester) async {
    final router = createAppRouter(
      environment: const AppEnvironmentResult.invalid(
        AppEnvironmentIssue.missingApiBaseUrl,
      ),
      diagnosticsEnabled: true,
    );
    addTearDown(router.dispose);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(SmartCoffeeApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('App configuration needs attention.'), findsOneWidget);
    expect(
      find.bySemanticsLabel('App configuration needs attention.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
    semantics.dispose();
  });
}
