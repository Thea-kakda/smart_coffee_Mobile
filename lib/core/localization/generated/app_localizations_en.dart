// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'SMART Coffee & Bakery';

  @override
  String get initializing => 'Initializing';

  @override
  String get foundationReady => 'Foundation ready';

  @override
  String get configurationError => 'App configuration needs attention.';

  @override
  String get retry => 'Retry';

  @override
  String get offlineNetworkUnavailable => 'Network unavailable.';

  @override
  String get sessionUnknown => 'Session status is unknown.';

  @override
  String get sessionUnauthenticated => 'Not signed in.';

  @override
  String get diagnosticsTitle => 'Session diagnostics';

  @override
  String get diagnosticsHidden => 'Technical diagnostics are hidden in production.';

  @override
  String buildMode(String mode) {
    return 'Build mode: $mode';
  }

  @override
  String get unknownRoute => 'This page is unavailable.';

  @override
  String get debugBuild => 'Debug build';

  @override
  String get profileBuild => 'Profile build';

  @override
  String get releaseBuild => 'Release build';

  @override
  String get sessionAuthenticated => 'Authenticated session';

  @override
  String get sessionRefreshing => 'Session refresh in progress';

  @override
  String get sessionExpired => 'Session expired';
}
