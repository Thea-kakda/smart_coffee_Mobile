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

  @override
  String get menuTitle => 'Menu';

  @override
  String get menuSubtitle => 'Explore coffee, bakery, and seasonal favorites.';

  @override
  String get menuCategoryAll => 'All';

  @override
  String get menuCategoryCoffee => 'Coffee';

  @override
  String get menuCategoryBakery => 'Bakery';

  @override
  String get menuCategoryTea => 'Tea';

  @override
  String get menuCategorySeasonal => 'Seasonal';

  @override
  String get productDetailTitle => 'Product details';

  @override
  String get productSizeLabel => 'Size';

  @override
  String get productSugarLabel => 'Sugar';

  @override
  String get productIceLabel => 'Ice';

  @override
  String get productAddToCart => 'Add to cart';

  @override
  String get productPreviewNotice => 'Preview only — product options and availability are not live.';

  @override
  String get storeLocationTitle => 'Store location';

  @override
  String get storeLocationSubtitle => 'Find a SMART Coffee branch near you.';

  @override
  String get storeOpenLabel => 'Preview hours';

  @override
  String get storeDirectionsAction => 'Directions preview';

  @override
  String get cartTitle => 'Cart';

  @override
  String get cartEmptyTitle => 'Your cart is empty';

  @override
  String get cartEmptyBody => 'Items you add will appear here when ordering is connected.';

  @override
  String get cartCheckoutAction => 'Review order';

  @override
  String get confirmOrderTitle => 'Confirm order';

  @override
  String get confirmOrderSubtitle => 'Review your pickup details before placing an order.';

  @override
  String get confirmOrderPlaceAction => 'Place order preview';

  @override
  String get deliveryTitle => 'Delivery';

  @override
  String get deliverySubtitle => 'Choose how you want to receive your order.';

  @override
  String get deliveryPickup => 'Pickup';

  @override
  String get deliveryDelivery => 'Delivery';

  @override
  String get paymentStatusTitle => 'Payment status';

  @override
  String get paymentStatusSuccess => 'Payment preview';

  @override
  String get paymentStatusPending => 'No real payment was processed.';

  @override
  String get paymentStatusBackHome => 'Back to home';

  @override
  String get topUpTitle => 'Top up';

  @override
  String get topUpSubtitle => 'Wallet top-up preview. No real balance or transaction is created.';

  @override
  String get topUpAmountLabel => 'Amount';

  @override
  String get topUpAction => 'Continue preview';

  @override
  String get couponsTitle => 'Coupons';

  @override
  String get couponsSubtitle => 'Available offers will appear here when promotions are connected.';

  @override
  String get couponsEmpty => 'No coupons available in this preview.';

  @override
  String get membershipTitle => 'Membership';

  @override
  String get membershipSubtitle => 'Loyalty benefits preview. No real points or tier data.';

  @override
  String get membershipPointsLabel => 'Points preview';

  @override
  String get membershipTierLabel => 'Tier preview';

  @override
  String get orderHistoryTitle => 'Order history';

  @override
  String get orderHistoryEmpty => 'No orders yet. Your order history will appear here.';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountProfile => 'My profile';

  @override
  String get accountSecurity => 'Security';

  @override
  String get accountHelp => 'Help center';

  @override
  String get accountFeedback => 'Feedback';

  @override
  String get accountAbout => 'About us';

  @override
  String get profileTitle => 'My profile';

  @override
  String get profileNameLabel => 'Name';

  @override
  String get profileEmailLabel => 'Email';

  @override
  String get profilePhoneLabel => 'Phone';

  @override
  String get profileSaveAction => 'Save';

  @override
  String get profileLoadError => 'We couldn\'t load your profile. Please try again.';

  @override
  String get profilePhoneHelper => 'Use +855 with 8 or 9 digits. Leave blank to keep your current number.';

  @override
  String get profilePhoneInvalid => 'Phone must match +855 followed by 8 or 9 digits.';

  @override
  String get profileLoyaltyNumberLabel => 'Loyalty number';

  @override
  String get profileBirthDateLabel => 'Date of birth';

  @override
  String get profileMarketingOptInLabel => 'Receive marketing updates';

  @override
  String get profileNotSet => 'Not set';

  @override
  String get profileCustomerEmpty => 'No customer details are available for this account yet.';

  @override
  String get profileUpdateError => 'We couldn\'t update your profile. Please try again.';

  @override
  String get profileSaveSuccess => 'Profile updated.';

  @override
  String get securityTitle => 'Security';

  @override
  String get securityChangePassword => 'Change password';

  @override
  String get securitySessions => 'Session management';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get changePasswordCurrent => 'Current password';

  @override
  String get changePasswordNew => 'New password';

  @override
  String get changePasswordConfirm => 'Confirm new password';

  @override
  String get changePasswordAction => 'Update preview';

  @override
  String get helpCenterTitle => 'Help center';

  @override
  String get helpCenterSubtitle => 'Find answers to common questions.';

  @override
  String get feedbackTitle => 'Feedback';

  @override
  String get feedbackSubtitle => 'Tell us about your experience.';

  @override
  String get feedbackMessageLabel => 'Message';

  @override
  String get feedbackSubmitAction => 'Send preview';

  @override
  String get aboutUsTitle => 'About us';

  @override
  String get aboutUsBody => 'SMART Coffee & Bakery brings handcrafted coffee and fresh bakery moments together.';

  @override
  String get previewActionUnavailable => 'This action is a design preview and is not connected yet.';

  @override
  String get previewDataNotice => 'Preview only — no live account, order, payment, or loyalty data.';

  @override
  String get previewActionLabel => 'Preview';

  @override
  String get couponPreviewCode => 'WELCOME10';

  @override
  String get cartIcedCoffeeOptions => 'Medium - 50% sugar';

  @override
  String get cartCroissantPreview => 'Bakery preview';

  @override
  String get orderTotalLabel => 'Total';

  @override
  String get membershipTierPreview => 'Gold preview';

  @override
  String get membershipPointsPreview => '--';

  @override
  String get storePreviewToulKork => 'SMART Coffee - Toul Kork';

  @override
  String get storePreviewBkk1 => 'SMART Coffee - BKK1';

  @override
  String get storePreviewSiemReap => 'SMART Coffee - Siem Reap';

  @override
  String get storeCityPhnomPenh => 'Phnom Penh';

  @override
  String get storeCitySiemReap => 'Siem Reap';

  @override
  String get storeHoursMorningEvening => '07:00 - 21:00';

  @override
  String get storeHoursLate => '07:00 - 22:00';

  @override
  String get storeHoursSiemReap => '08:00 - 20:00';

  @override
  String get helpFaqOrderQuestion => 'How do I place an order?';

  @override
  String get helpFaqOrderAnswer => 'Ordering will be available when connected to the live service.';

  @override
  String get helpFaqHoursQuestion => 'Where can I find store hours?';

  @override
  String get helpFaqHoursAnswer => 'Store hours are shown in the Store Location preview.';

  @override
  String get helpFaqSupportQuestion => 'How do I contact support?';

  @override
  String get helpFaqSupportAnswer => 'Support contact will be connected in a future release.';

  @override
  String get paymentStorePreview => 'SMART Coffee';

  @override
  String get productIceLess => 'Less';

  @override
  String get productIceNormal => 'Normal';

  @override
  String get productIceExtra => 'Extra';

  @override
  String get homeNotificationsTooltip => 'Notifications (preview)';

  @override
  String get catalogSelectStorePrompt => 'Select a store to browse products.';

  @override
  String get catalogEmpty => 'No products available at this store.';

  @override
  String get catalogLoadError => 'Unable to load catalog right now.';

  @override
  String get catalogRetry => 'Retry';

  @override
  String get catalogLoadMore => 'Load more';

  @override
  String get catalogUnavailable => 'Currently unavailable';

  @override
  String get catalogAvailable => 'Available';

  @override
  String get storeSelectAction => 'Select Store';

  @override
  String get storeChangeAction => 'Change Store';

  @override
  String get selectedStoreLabel => 'Selected Store';

  @override
  String get noStoreSelected => 'No Store Selected';

  @override
  String get storeUnavailable => 'Store Unavailable';

  @override
  String get storeSelectionFailed => 'Store Selection Failed';

  @override
  String get cartIntegrationUnavailable => 'Cart integration is not available yet.';
}
