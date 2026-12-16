import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_km.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('km')
  ];

  /// Customer mobile app display name.
  ///
  /// In en, this message translates to:
  /// **'SMART Coffee & Bakery'**
  String get appName;

  /// Status shown while the local app foundation starts.
  ///
  /// In en, this message translates to:
  /// **'Initializing'**
  String get initializing;

  /// Local setup is ready; this does not assert backend availability.
  ///
  /// In en, this message translates to:
  /// **'Foundation ready'**
  String get foundationReady;

  /// Safe message shown for invalid local environment configuration.
  ///
  /// In en, this message translates to:
  /// **'App configuration needs attention.'**
  String get configurationError;

  /// Action to re-check local initialization.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Safe message for a future offline or transport failure state.
  ///
  /// In en, this message translates to:
  /// **'Network unavailable.'**
  String get offlineNetworkUnavailable;

  /// Session diagnostic state before session restoration is implemented.
  ///
  /// In en, this message translates to:
  /// **'Session status is unknown.'**
  String get sessionUnknown;

  /// Session diagnostic state for a signed-out user.
  ///
  /// In en, this message translates to:
  /// **'Not signed in.'**
  String get sessionUnauthenticated;

  /// Title for the development-only diagnostics screen.
  ///
  /// In en, this message translates to:
  /// **'Session diagnostics'**
  String get diagnosticsTitle;

  /// Message used if diagnostics are requested in a production build.
  ///
  /// In en, this message translates to:
  /// **'Technical diagnostics are hidden in production.'**
  String get diagnosticsHidden;

  /// Non-sensitive build configuration label.
  ///
  /// In en, this message translates to:
  /// **'Build mode: {mode}'**
  String buildMode(String mode);

  /// Safe message for an unknown application route.
  ///
  /// In en, this message translates to:
  /// **'This page is unavailable.'**
  String get unknownRoute;

  /// No description provided for @debugBuild.
  ///
  /// In en, this message translates to:
  /// **'Debug build'**
  String get debugBuild;

  /// No description provided for @profileBuild.
  ///
  /// In en, this message translates to:
  /// **'Profile build'**
  String get profileBuild;

  /// No description provided for @releaseBuild.
  ///
  /// In en, this message translates to:
  /// **'Release build'**
  String get releaseBuild;

  /// No description provided for @sessionAuthenticated.
  ///
  /// In en, this message translates to:
  /// **'Authenticated session'**
  String get sessionAuthenticated;

  /// No description provided for @sessionRefreshing.
  ///
  /// In en, this message translates to:
  /// **'Session refresh in progress'**
  String get sessionRefreshing;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired'**
  String get sessionExpired;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'km'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'km': return AppLocalizationsKm();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
