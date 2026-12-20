import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_coffee_mobile/core/theme/smart_coffee_theme.dart';
import 'package:smart_coffee_mobile/features/onboarding/presentation/onboarding_artwork.dart';

Widget _host({
  required OnboardingArtworkType type,
  double height = 220,
  Size physicalSize = const Size(390, 844),
  double textScale = 1,
  bool disableAnimations = false,
  ThemeData? theme,
}) {
  return MaterialApp(
    theme: theme ?? SmartCoffeeTheme.light,
    home: MediaQuery(
      data: MediaQueryData(
        size: physicalSize,
        devicePixelRatio: 1,
        textScaler: TextScaler.linear(textScale),
        disableAnimations: disableAnimations,
      ),
      child: Scaffold(
        body: Center(
          child: SizedBox(
            width: physicalSize.width,
            child: OnboardingArtwork(type: type, height: height),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('renders each onboarding artwork type', (tester) async {
    for (final type in OnboardingArtworkType.values) {
      await tester.pumpWidget(_host(type: type));
      expect(find.byType(OnboardingArtwork), findsOneWidget);
      expect(find.byIcon(_heroIconFor(type)), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('accepts different heights without exceptions', (tester) async {
    for (final height in [120.0, 180.0, 260.0]) {
      await tester.pumpWidget(
        _host(type: OnboardingArtworkType.coffee, height: height),
      );
      final size = tester.getSize(find.byType(OnboardingArtwork));
      expect(size.height, height);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('switching artwork type updates hero icon', (tester) async {
    await tester.pumpWidget(_host(type: OnboardingArtworkType.coffee));
    expect(find.byIcon(Icons.local_cafe_outlined), findsWidgets);

    await tester.pumpWidget(_host(type: OnboardingArtworkType.ordering));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.shopping_bag_outlined), findsOneWidget);

    await tester.pumpWidget(_host(type: OnboardingArtworkType.benefits));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.stars_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('animation runs and disposes safely', (tester) async {
    await tester.pumpWidget(_host(type: OnboardingArtworkType.coffee));
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump(const Duration(milliseconds: 1300));
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion keeps artwork static and renders', (tester) async {
    await tester.pumpWidget(
      _host(type: OnboardingArtworkType.benefits, disableAnimations: true),
    );
    Transform transformAt() => tester.widget<Transform>(find.byType(Transform).first);
    double yOf(Transform t) => t.transform.getTranslation().y;

    final initialY = yOf(transformAt());
    await tester.pump(const Duration(milliseconds: 1300));
    final laterY = yOf(transformAt());

    expect(laterY, initialY);
    expect(tester.takeException(), isNull);
  });

  testWidgets('narrow screen and large text do not overflow', (tester) async {
    await tester.pumpWidget(
      _host(
        type: OnboardingArtworkType.ordering,
        height: 160,
        physicalSize: const Size(320, 568),
        textScale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(OnboardingArtwork), findsOneWidget);
  });

  testWidgets('works with dark theme data', (tester) async {
    final dark = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: SmartCoffeeTokens.caramel,
        brightness: Brightness.dark,
      ),
    );
    await tester.pumpWidget(
      _host(type: OnboardingArtworkType.coffee, theme: dark),
    );
    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.local_cafe_outlined), findsWidgets);
  });
}

IconData _heroIconFor(OnboardingArtworkType type) {
  return switch (type) {
    OnboardingArtworkType.coffee => Icons.local_cafe_outlined,
    OnboardingArtworkType.ordering => Icons.shopping_bag_outlined,
    OnboardingArtworkType.benefits => Icons.stars_outlined,
  };
}

