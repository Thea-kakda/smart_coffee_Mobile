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

  @override
  String get brandTagline => 'CRAFT COFFEE • BAKED FRESH DAILY';

  @override
  String get splashContinue => 'Get started';

  @override
  String get onboardingWelcomeTitle => 'WELCOME TO SMART COFFEE';

  @override
  String get onboardingWelcomeBody => 'Discover handcrafted coffee and fresh bakery products from SMART Coffee & Bakery.';

  @override
  String get onboardingOrderingTitle => 'ORDER WITH EASE';

  @override
  String get onboardingOrderingBody => 'Explore our menu, customize your favorites, and prepare your pickup order.';

  @override
  String get onboardingBenefitsTitle => 'MEMBERSHIP BENEFITS';

  @override
  String get onboardingBenefitsBody => 'Discover your available loyalty points and customer benefits.';

  @override
  String onboardingPageIndicator(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get skip => 'Skip';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeGreeting => 'Welcome to SMART Coffee';

  @override
  String get homeBody => 'Browse, order, and manage your favorites here when those services are connected.';

  @override
  String get homeStatusLabel => 'Foundation preview';

  @override
  String get homeStatusBody => 'This screen contains no live prices, orders, points, or account data.';

  @override
  String get homeSearchHint => 'Find coffee, bakery, and more';

  @override
  String get homePromoLabel => 'Design preview';

  @override
  String get homePromoTitle => 'Your next favorite is brewing';

  @override
  String get homePromoBody => 'A visual preview of the SMART Coffee home experience.';

  @override
  String get homePromoAction => 'Preview menu';

  @override
  String get homeQuickCoffee => 'Coffee';

  @override
  String get homeQuickBakery => 'Bakery';

  @override
  String get homeQuickCoupon => 'Coupon';

  @override
  String get homeQuickMembership => 'Membership';

  @override
  String get homeFeaturedTitle => 'Featured preview';

  @override
  String get homePreviewNotice => 'Preview only — no live prices, orders, points, or account data.';

  @override
  String get homeProductIcedCoffee => 'Iced coffee';

  @override
  String get homeProductCroissant => 'Fresh croissant';

  @override
  String get homeNavHome => 'Home';

  @override
  String get homeNavMenu => 'Menu';

  @override
  String get homeNavOrders => 'Orders';

  @override
  String get homeNavAccount => 'Account';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get getStarted => 'Get started';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get registerTitle => 'Create your account';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get preferredLanguageLabel => 'Preferred language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKhmer => 'Khmer';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get loginButton => 'Log in';

  @override
  String get createAccountPrompt => 'New to SMART Coffee?';

  @override
  String get createAccountButton => 'Create account';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get loginLink => 'Log in';

  @override
  String get loginNotConnected => 'Sign-in isn\'t connected yet. Your information has not been sent.';

  @override
  String get registrationNotConnected => 'Account creation isn\'t connected yet. Your information has not been sent.';

  @override
  String get fullNameRequired => 'Enter your full name.';

  @override
  String get fullNameTooLong => 'Full name must be 150 characters or fewer.';

  @override
  String get emailRequired => 'Enter your email address.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get emailTooLong => 'Email must be 320 characters or fewer.';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String get passwordTooShort => 'Password must be at least 10 characters.';

  @override
  String get passwordTooLong => 'Password must be 128 characters or fewer.';

  @override
  String get passwordMismatch => 'Passwords do not match.';

  @override
  String get loading => 'Please wait.';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get authInvalidCredentials => 'We couldn\'t sign you in with those details.';

  @override
  String get authEmailAlreadyRegistered => 'An account already uses this email address.';

  @override
  String get authGenericFailure => 'We couldn\'t complete that request. Please try again.';

  @override
  String get sessionRecoveryRequired => 'We couldn\'t confirm your session. Check your connection and try again.';

  @override
  String get sessionRevocationUnconfirmed => 'This device signed out, but server revocation could not be confirmed.';

  @override
  String get sessionScreenTitle => 'Signed in';

  @override
  String get sessionAccountLabel => 'Account';

  @override
  String get logoutButton => 'Sign out';

  @override
  String get logoutAllButton => 'Sign out all devices';

  @override
  String get switchAccountButton => 'Switch account';

  @override
  String get sessionRestoreButton => 'Try again';

  @override
  String get sessionRecoveryTitle => 'Session needs attention';

  @override
  String get sessionRecoveryBody => 'We couldn\'t safely restore your previous session. Sign in again to continue.';
}
