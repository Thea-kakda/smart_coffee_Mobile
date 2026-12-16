import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import '../core/localization/app_locale_resolution.dart';
import '../core/localization/generated/app_localizations.dart';
import '../core/theme/smart_coffee_theme.dart';

final class SmartCoffeeApp extends StatelessWidget {
  const SmartCoffeeApp({required this.router, super.key});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      theme: SmartCoffeeTheme.light,
      routerConfig: router,
      supportedLocales: const [
        AppLocaleResolution.english,
        AppLocaleResolution.khmer,
      ],
      localeListResolutionCallback: (locales, supportedLocales) {
        return AppLocaleResolution.resolve(locales);
      },
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
