import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_coffee_mobile/core/localization/app_locale_resolution.dart';
import 'package:smart_coffee_mobile/core/localization/generated/app_localizations.dart';

Map<String, Object?> _readArb(String path) {
  final Object? decoded = jsonDecode(File(path).readAsStringSync());
  if (decoded is! Map<String, Object?>) {
    throw const FormatException('Expected a localization object.');
  }
  return decoded;
}

List<String> _localizedValues(AppLocalizations localizations) {
  return [
    localizations.appName,
    localizations.initializing,
    localizations.foundationReady,
    localizations.configurationError,
    localizations.retry,
    localizations.offlineNetworkUnavailable,
    localizations.sessionUnknown,
    localizations.sessionUnauthenticated,
    localizations.sessionAuthenticated,
    localizations.sessionRefreshing,
    localizations.sessionExpired,
    localizations.diagnosticsTitle,
    localizations.diagnosticsHidden,
    localizations.buildMode(localizations.debugBuild),
    localizations.debugBuild,
    localizations.profileBuild,
    localizations.releaseBuild,
    localizations.unknownRoute,
  ];
}

void main() {
  test('English and Khmer ARB files have exact key parity', () {
    final english = _readArb('lib/core/localization/l10n/app_en.arb');
    final khmer = _readArb('lib/core/localization/l10n/app_km.arb');
    final englishKeys =
        english.keys
            .where((key) => key != '@@locale' && !key.startsWith('@'))
            .toSet();
    final khmerKeys =
        khmer.keys
            .where((key) => key != '@@locale' && !key.startsWith('@'))
            .toSet();

    expect(khmerKeys, englishKeys);
  });

  testWidgets('English and Khmer foundation strings are non-empty', (
    tester,
  ) async {
    for (final locale in [
      AppLocaleResolution.english,
      AppLocaleResolution.khmer,
    ]) {
      late List<String> values;
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: const [
            AppLocaleResolution.english,
            AppLocaleResolution.khmer,
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Builder(
            builder: (context) {
              values = _localizedValues(AppLocalizations.of(context));
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(values, isNotEmpty);
      expect(values.every((value) => value.trim().isNotEmpty), isTrue);
    }
  });

  test('locale normalization supports en, en-US, km, and km-KH', () {
    expect(
      AppLocaleResolution.normalize(const Locale('en')),
      const Locale('en', 'US'),
    );
    expect(
      AppLocaleResolution.normalize(const Locale('en', 'US')),
      const Locale('en', 'US'),
    );
    expect(
      AppLocaleResolution.normalize(const Locale('km')),
      const Locale('km', 'KH'),
    );
    expect(
      AppLocaleResolution.normalize(const Locale('km', 'KH')),
      const Locale('km', 'KH'),
    );
    expect(AppLocaleResolution.resolve(null), const Locale('en', 'US'));
  });
}
