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

  /// No description provided for @brandTagline.
  ///
  /// In en, this message translates to:
  /// **'CRAFT COFFEE • BAKED FRESH DAILY'**
  String get brandTagline;

  /// No description provided for @splashContinue.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get splashContinue;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'WELCOME TO SMART COFFEE'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Discover handcrafted coffee and fresh bakery products from SMART Coffee & Bakery.'**
  String get onboardingWelcomeBody;

  /// No description provided for @onboardingOrderingTitle.
  ///
  /// In en, this message translates to:
  /// **'ORDER WITH EASE'**
  String get onboardingOrderingTitle;

  /// No description provided for @onboardingOrderingBody.
  ///
  /// In en, this message translates to:
  /// **'Explore our menu, customize your favorites, and prepare your pickup order.'**
  String get onboardingOrderingBody;

  /// No description provided for @onboardingBenefitsTitle.
  ///
  /// In en, this message translates to:
  /// **'MEMBERSHIP BENEFITS'**
  String get onboardingBenefitsTitle;

  /// No description provided for @onboardingBenefitsBody.
  ///
  /// In en, this message translates to:
  /// **'Discover your available loyalty points and customer benefits.'**
  String get onboardingBenefitsBody;

  /// No description provided for @onboardingPageIndicator.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String onboardingPageIndicator(int page, int total);

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Welcome to SMART Coffee'**
  String get homeGreeting;

  /// No description provided for @homeBody.
  ///
  /// In en, this message translates to:
  /// **'Browse, order, and manage your favorites here when those services are connected.'**
  String get homeBody;

  /// No description provided for @homeStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Foundation preview'**
  String get homeStatusLabel;

  /// No description provided for @homeStatusBody.
  ///
  /// In en, this message translates to:
  /// **'This screen contains no live prices, orders, points, or account data.'**
  String get homeStatusBody;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Find coffee, bakery, and more'**
  String get homeSearchHint;

  /// No description provided for @homePromoLabel.
  ///
  /// In en, this message translates to:
  /// **'Design preview'**
  String get homePromoLabel;

  /// No description provided for @homePromoTitle.
  ///
  /// In en, this message translates to:
  /// **'Your next favorite is brewing'**
  String get homePromoTitle;

  /// No description provided for @homePromoBody.
  ///
  /// In en, this message translates to:
  /// **'A visual preview of the SMART Coffee home experience.'**
  String get homePromoBody;

  /// No description provided for @homePromoAction.
  ///
  /// In en, this message translates to:
  /// **'Preview menu'**
  String get homePromoAction;

  /// No description provided for @homeQuickCoffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get homeQuickCoffee;

  /// No description provided for @homeQuickBakery.
  ///
  /// In en, this message translates to:
  /// **'Bakery'**
  String get homeQuickBakery;

  /// No description provided for @homeQuickCoupon.
  ///
  /// In en, this message translates to:
  /// **'Coupon'**
  String get homeQuickCoupon;

  /// No description provided for @homeQuickMembership.
  ///
  /// In en, this message translates to:
  /// **'Membership'**
  String get homeQuickMembership;

  /// No description provided for @homeFeaturedTitle.
  ///
  /// In en, this message translates to:
  /// **'Featured preview'**
  String get homeFeaturedTitle;

  /// No description provided for @homePreviewNotice.
  ///
  /// In en, this message translates to:
  /// **'Preview only — no live prices, orders, points, or account data.'**
  String get homePreviewNotice;

  /// No description provided for @homeProductIcedCoffee.
  ///
  /// In en, this message translates to:
  /// **'Iced coffee'**
  String get homeProductIcedCoffee;

  /// No description provided for @homeProductCroissant.
  ///
  /// In en, this message translates to:
  /// **'Fresh croissant'**
  String get homeProductCroissant;

  /// No description provided for @homeNavHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeNavHome;

  /// No description provided for @homeNavMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get homeNavMenu;

  /// No description provided for @homeNavOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get homeNavOrders;

  /// No description provided for @homeNavAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get homeNavAccount;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get registerTitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// No description provided for @preferredLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Preferred language'**
  String get preferredLanguageLabel;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageKhmer.
  ///
  /// In en, this message translates to:
  /// **'Khmer'**
  String get languageKhmer;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginButton;

  /// No description provided for @createAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'New to SMART Coffee?'**
  String get createAccountPrompt;

  /// No description provided for @createAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccountButton;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @loginLink.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginLink;

  /// No description provided for @loginNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Sign-in isn\'t connected yet. Your information has not been sent.'**
  String get loginNotConnected;

  /// No description provided for @registrationNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Account creation isn\'t connected yet. Your information has not been sent.'**
  String get registrationNotConnected;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name.'**
  String get fullNameRequired;

  /// No description provided for @fullNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Full name must be 150 characters or fewer.'**
  String get fullNameTooLong;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @emailTooLong.
  ///
  /// In en, this message translates to:
  /// **'Email must be 320 characters or fewer.'**
  String get emailTooLong;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get passwordRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 10 characters.'**
  String get passwordTooShort;

  /// No description provided for @passwordTooLong.
  ///
  /// In en, this message translates to:
  /// **'Password must be 128 characters or fewer.'**
  String get passwordTooLong;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordMismatch;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Please wait.'**
  String get loading;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get genericError;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t sign you in with those details.'**
  String get authInvalidCredentials;

  /// No description provided for @authEmailAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'An account already uses this email address.'**
  String get authEmailAlreadyRegistered;

  /// No description provided for @authGenericFailure.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t complete that request. Please try again.'**
  String get authGenericFailure;

  /// No description provided for @sessionRecoveryRequired.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confirm your session. Check your connection and try again.'**
  String get sessionRecoveryRequired;

  /// No description provided for @sessionRevocationUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'This device signed out, but server revocation could not be confirmed.'**
  String get sessionRevocationUnconfirmed;

  /// No description provided for @sessionScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get sessionScreenTitle;

  /// No description provided for @sessionAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get sessionAccountLabel;

  /// No description provided for @logoutButton.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logoutButton;

  /// No description provided for @logoutAllButton.
  ///
  /// In en, this message translates to:
  /// **'Sign out all devices'**
  String get logoutAllButton;

  /// No description provided for @switchAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Switch account'**
  String get switchAccountButton;

  /// No description provided for @sessionRestoreButton.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get sessionRestoreButton;

  /// No description provided for @sessionRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Session needs attention'**
  String get sessionRecoveryTitle;

  /// No description provided for @sessionRecoveryBody.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t safely restore your previous session. Sign in again to continue.'**
  String get sessionRecoveryBody;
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
