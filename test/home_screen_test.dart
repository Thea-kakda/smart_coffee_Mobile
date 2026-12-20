import 'package:flutter/material.dart';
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

Future<void> _pumpHome(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  TextScaler? textScaler,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final router = createAppRouter(
    environment: _validEnvironment(),
    diagnosticsEnabled: false,
  );
  addTearDown(router.dispose);
  router.go('/home');
  final mediaQueryData =
      textScaler == null
          ? const MediaQueryData()
          : MediaQueryData(textScaler: textScaler);
  await tester.pumpWidget(
    MediaQuery(data: mediaQueryData, child: SmartCoffeeApp(router: router)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('home renders the designed preview sections', (tester) async {
    await _pumpHome(tester);

    expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-header')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-search-preview')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-promo-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-quick-coffee')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-quick-bakery')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-quick-coupon')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-quick-membership')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('home-product-iced-coffee')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('home-product-croissant')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('home-preview-notice')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('home-bottom-navigation')),
      findsOneWidget,
    );

    expect(find.text('Welcome to SMART Coffee'), findsOneWidget);
    expect(find.text('Find coffee, bakery, and more'), findsOneWidget);
    expect(find.text('Your next favorite is brewing'), findsOneWidget);
    expect(find.text('Preview menu'), findsOneWidget);
    expect(find.text('Featured preview'), findsOneWidget);
    expect(find.text('Iced coffee'), findsOneWidget);
    expect(find.text('Fresh croissant'), findsOneWidget);
    expect(
      find.text(
        'Preview only — no live prices, orders, points, or account data.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('home remains constrained on a large viewport', (tester) async {
    await _pumpHome(tester, size: const Size(1200, 900));

    final constrainedBoxes =
        find
            .descendant(
              of: find.byKey(const ValueKey('home-screen')),
              matching: find.byType(ConstrainedBox),
            )
            .evaluate()
            .map((element) => element.widget)
            .whereType<ConstrainedBox>()
            .where((widget) => widget.constraints.maxWidth == 600)
            .toList();
    expect(constrainedBoxes, hasLength(1));
    expect(
      tester.getSize(find.byKey(const ValueKey('home-header'))).width,
      lessThanOrEqualTo(600),
    );
    expect(
      tester
          .getSize(find.byKey(const ValueKey('home-bottom-navigation')))
          .width,
      lessThanOrEqualTo(600),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('home uses two product columns on a wide phone', (tester) async {
    await _pumpHome(tester, size: const Size(430, 932));

    final firstCenter = tester.getCenter(
      find.byKey(const ValueKey('home-product-iced-coffee')),
    );
    final secondCenter = tester.getCenter(
      find.byKey(const ValueKey('home-product-croissant')),
    );

    expect(firstCenter.dy, closeTo(secondCenter.dy, 1));
    expect(firstCenter.dx, lessThan(secondCenter.dx));
    expect(tester.takeException(), isNull);
  });

  testWidgets('home is usable at a small viewport and large text', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      size: const Size(320, 568),
      textScaler: TextScaler.linear(2),
    );

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-header')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-promo-card')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('home-bottom-navigation')),
      findsOneWidget,
    );
  });
}
