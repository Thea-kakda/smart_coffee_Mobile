import 'package:flutter/material.dart';

abstract final class SmartCoffeeTokens {
  static const coffeeBrown = Color(0xFF1C1A19);
  static const caramel = Color(0xFFC48A56);
  static const warmSurface = Color(0xFFFBFBF9);
  static const success = Color(0xFF2E7552);
  static const error = Color(0xFFDC2626);
  static const textPrimary = Color(0xFF1C1A19);
  static const textSecondary = Color(0xFF6E5E4F);
  static const border = Color(0xFFE5E3DF);

  static const spacing4 = 4.0;
  static const spacing8 = 8.0;
  static const spacing12 = 12.0;
  static const spacing16 = 16.0;
  static const spacing24 = 24.0;
  static const spacing32 = 32.0;
  static const radius = 20.0;
  static const touchTarget = 48.0;
}

abstract final class SmartCoffeeTheme {
  static ThemeData get light {
    final colors = ColorScheme.fromSeed(
      seedColor: SmartCoffeeTokens.caramel,
      brightness: Brightness.light,
      surface: SmartCoffeeTokens.warmSurface,
    ).copyWith(
      primary: SmartCoffeeTokens.caramel,
      onPrimary: SmartCoffeeTokens.coffeeBrown,
      secondary: SmartCoffeeTokens.textSecondary,
      onSecondary: Colors.white,
      surface: SmartCoffeeTokens.warmSurface,
      onSurface: SmartCoffeeTokens.textPrimary,
      error: SmartCoffeeTokens.error,
      outline: SmartCoffeeTokens.border,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: SmartCoffeeTokens.warmSurface,
      appBarTheme: const AppBarTheme(
        backgroundColor: SmartCoffeeTokens.warmSurface,
        foregroundColor: SmartCoffeeTokens.coffeeBrown,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(
            SmartCoffeeTokens.touchTarget,
            SmartCoffeeTokens.touchTarget,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SmartCoffeeTokens.radius),
          ),
        ),
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SmartCoffeeTokens.radius),
          side: const BorderSide(color: SmartCoffeeTokens.border),
        ),
      ),
    );
  }
}
