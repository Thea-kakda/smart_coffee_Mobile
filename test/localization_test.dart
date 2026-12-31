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
    localizations.brandTagline,
    localizations.splashContinue,
    localizations.onboardingWelcomeTitle,
    localizations.onboardingWelcomeBody,
    localizations.onboardingOrderingTitle,
    localizations.onboardingOrderingBody,
    localizations.onboardingBenefitsTitle,
    localizations.onboardingBenefitsBody,
    localizations.onboardingPageIndicator(1, 3),
    localizations.skip,
    localizations.homeTitle,
    localizations.homeGreeting,
    localizations.homeBody,
    localizations.homeStatusLabel,
    localizations.homeStatusBody,
    localizations.back,
    localizations.next,
    localizations.getStarted,
    localizations.loginTitle,
    localizations.registerTitle,
    localizations.fullNameLabel,
    localizations.emailLabel,
    localizations.passwordLabel,
    localizations.confirmPasswordLabel,
    localizations.preferredLanguageLabel,
    localizations.languageEnglish,
    localizations.languageKhmer,
    localizations.showPassword,
    localizations.hidePassword,
    localizations.loginButton,
    localizations.createAccountPrompt,
    localizations.createAccountButton,
    localizations.alreadyHaveAccount,
    localizations.loginLink,
    localizations.loginNotConnected,
    localizations.registrationNotConnected,
    localizations.fullNameRequired,
    localizations.fullNameTooLong,
    localizations.emailRequired,
    localizations.emailInvalid,
    localizations.emailTooLong,
    localizations.passwordRequired,
    localizations.passwordTooShort,
    localizations.passwordTooLong,
    localizations.passwordMismatch,
    localizations.loading,
    localizations.genericError,
    localizations.menuTitle,
    localizations.menuSubtitle,
    localizations.menuCategoryAll,
    localizations.menuCategoryCoffee,
    localizations.menuCategoryBakery,
    localizations.menuCategoryTea,
    localizations.menuCategorySeasonal,
    localizations.productDetailTitle,
    localizations.productSizeLabel,
    localizations.productSugarLabel,
    localizations.productIceLabel,
    localizations.productAddToCart,
    localizations.productPreviewNotice,
    localizations.storeLocationTitle,
    localizations.storeLocationSubtitle,
    localizations.storeOpenLabel,
    localizations.storeDirectionsAction,
    localizations.cartTitle,
    localizations.cartEmptyTitle,
    localizations.cartEmptyBody,
    localizations.cartCheckoutAction,
    localizations.confirmOrderTitle,
    localizations.confirmOrderSubtitle,
    localizations.confirmOrderPlaceAction,
    localizations.deliveryTitle,
    localizations.deliverySubtitle,
    localizations.deliveryPickup,
    localizations.deliveryDelivery,
    localizations.paymentStatusTitle,
    localizations.paymentStatusSuccess,
    localizations.paymentStatusPending,
    localizations.paymentStatusBackHome,
    localizations.topUpTitle,
    localizations.topUpSubtitle,
    localizations.topUpAmountLabel,
    localizations.topUpAction,
    localizations.couponsTitle,
    localizations.couponsSubtitle,
    localizations.couponsEmpty,
    localizations.membershipTitle,
    localizations.membershipSubtitle,
    localizations.membershipPointsLabel,
    localizations.membershipTierLabel,
    localizations.orderHistoryTitle,
    localizations.orderHistoryEmpty,
    localizations.accountTitle,
    localizations.accountProfile,
    localizations.accountSecurity,
    localizations.accountHelp,
    localizations.accountFeedback,
    localizations.accountAbout,
    localizations.profileTitle,
    localizations.profileNameLabel,
    localizations.profileEmailLabel,
    localizations.profilePhoneLabel,
    localizations.profileSaveAction,
    localizations.securityTitle,
    localizations.securityChangePassword,
    localizations.securitySessions,
    localizations.changePasswordTitle,
    localizations.changePasswordCurrent,
    localizations.changePasswordNew,
    localizations.changePasswordConfirm,
    localizations.changePasswordAction,
    localizations.helpCenterTitle,
    localizations.helpCenterSubtitle,
    localizations.feedbackTitle,
    localizations.feedbackSubtitle,
    localizations.feedbackMessageLabel,
    localizations.feedbackSubmitAction,
    localizations.aboutUsTitle,
    localizations.aboutUsBody,
    localizations.previewActionUnavailable,
    localizations.previewDataNotice,
    localizations.previewActionLabel,
    localizations.couponPreviewCode,
    localizations.cartIcedCoffeeOptions,
    localizations.cartCroissantPreview,
    localizations.orderTotalLabel,
    localizations.membershipTierPreview,
    localizations.membershipPointsPreview,
    localizations.storePreviewToulKork,
    localizations.storePreviewBkk1,
    localizations.storePreviewSiemReap,
    localizations.storeCityPhnomPenh,
    localizations.storeCitySiemReap,
    localizations.storeHoursMorningEvening,
    localizations.storeHoursLate,
    localizations.storeHoursSiemReap,
    localizations.helpFaqOrderQuestion,
    localizations.helpFaqOrderAnswer,
    localizations.helpFaqHoursQuestion,
    localizations.helpFaqHoursAnswer,
    localizations.helpFaqSupportQuestion,
    localizations.helpFaqSupportAnswer,
    localizations.paymentStorePreview,
    localizations.productIceLess,
    localizations.productIceNormal,
    localizations.productIceExtra,
    localizations.homeNotificationsTooltip,
    localizations.catalogSelectStorePrompt,
    localizations.catalogEmpty,
    localizations.catalogLoadError,
    localizations.catalogRetry,
    localizations.catalogLoadMore,
    localizations.catalogUnavailable,
    localizations.catalogAvailable,
    localizations.storeSelectAction,
    localizations.storeChangeAction,
    localizations.selectedStoreLabel,
    localizations.noStoreSelected,
    localizations.storeUnavailable,
    localizations.storeSelectionFailed,
    localizations.cartIntegrationUnavailable,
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
              return Text(AppLocalizations.of(context).appName);
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(values, isNotEmpty);
      expect(values.every((value) => value.trim().isNotEmpty), isTrue);
      expect(
        find.text(
          locale == AppLocaleResolution.khmer
              ? 'SMART កាហ្វេ និងនំប៉័ង'
              : 'SMART Coffee & Bakery',
        ),
        findsOneWidget,
      );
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
