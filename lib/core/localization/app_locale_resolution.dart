import 'package:flutter/widgets.dart';

abstract final class AppLocaleResolution {
  static const english = Locale('en', 'US');
  static const khmer = Locale('km', 'KH');

  static Locale normalize(Locale? locale) {
    return switch (locale?.languageCode.toLowerCase()) {
      'km' => khmer,
      'en' => english,
      _ => english,
    };
  }

  static Locale resolve(Iterable<Locale>? preferredLocales) {
    if (preferredLocales == null) {
      return english;
    }
    for (final locale in preferredLocales) {
      final languageCode = locale.languageCode.toLowerCase();
      if (languageCode == 'km' || languageCode == 'en') {
        return normalize(locale);
      }
    }
    return english;
  }
}
