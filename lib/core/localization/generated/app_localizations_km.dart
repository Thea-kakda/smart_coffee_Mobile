// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Khmer Central Khmer (`km`).
class AppLocalizationsKm extends AppLocalizations {
  AppLocalizationsKm([String locale = 'km']) : super(locale);

  @override
  String get appName => 'SMART កាហ្វេ និងនំប៉័ង';

  @override
  String get initializing => 'កំពុងចាប់ផ្តើម';

  @override
  String get foundationReady => 'មូលដ្ឋានកម្មវិធីរួចរាល់';

  @override
  String get configurationError => 'សូមពិនិត្យការកំណត់កម្មវិធី។';

  @override
  String get retry => 'ព្យាយាមម្តងទៀត';

  @override
  String get offlineNetworkUnavailable => 'មិនមានការតភ្ជាប់បណ្តាញទេ។';

  @override
  String get sessionUnknown => 'មិនទាន់ដឹងស្ថានភាពសម័យប្រើប្រាស់ទេ។';

  @override
  String get sessionUnauthenticated => 'មិនទាន់បានចូលគណនីទេ។';

  @override
  String get diagnosticsTitle => 'ព័ត៌មានវិនិច្ឆ័យសម័យប្រើប្រាស់';

  @override
  String get diagnosticsHidden => 'ព័ត៌មានវិនិច្ឆ័យបច្ចេកទេសត្រូវបានលាក់នៅក្នុងកំណែផលិតកម្ម។';

  @override
  String buildMode(String mode) {
    return 'របៀបបង្កើត៖ $mode';
  }

  @override
  String get unknownRoute => 'មិនអាចបើកទំព័រនេះបានទេ។';

  @override
  String get debugBuild => 'កំណែសម្រាប់សាកល្បង';

  @override
  String get profileBuild => 'កំណែសម្រាប់វាស់ស្ទង់';

  @override
  String get releaseBuild => 'កំណែផលិតកម្ម';

  @override
  String get sessionAuthenticated => 'បានផ្ទៀងផ្ទាត់សម័យប្រើប្រាស់';

  @override
  String get sessionRefreshing => 'កំពុងធ្វើបច្ចុប្បន្នភាពសម័យប្រើប្រាស់';

  @override
  String get sessionExpired => 'សម័យប្រើប្រាស់ផុតកំណត់';

  @override
  String get brandTagline => 'កាហ្វេឆុងយ៉ាងយកចិត្តទុកដាក់ • នំដុតថ្មីរាល់ថ្ងៃ';

  @override
  String get splashContinue => 'ចាប់ផ្តើម';

  @override
  String get onboardingWelcomeTitle => 'សូមស្វាគមន៍មកកាន់ SMART COFFEE';

  @override
  String get onboardingWelcomeBody => 'ស្វែងយល់ពីកាហ្វេឆុងយ៉ាងយកចិត្តទុកដាក់ និងនំដុតថ្មីៗពី SMART Coffee & Bakery។';

  @override
  String get onboardingOrderingTitle => 'បញ្ជាទិញបានយ៉ាងងាយស្រួល';

  @override
  String get onboardingOrderingBody => 'មើលម៉ឺនុយ ជ្រើសរើសអ្វីដែលអ្នកចូលចិត្ត និងរៀបចំការបញ្ជាទិញសម្រាប់ទៅយក។';

  @override
  String get onboardingBenefitsTitle => 'អត្ថប្រយោជន៍សមាជិក';

  @override
  String get onboardingBenefitsBody => 'ស្វែងយល់ពីពិន្ទុភក្ដីភាព និងអត្ថប្រយោជន៍អតិថិជនដែលមានសម្រាប់អ្នក។';

  @override
  String onboardingPageIndicator(int page, int total) {
    return 'ទំព័រ $page នៃ $total';
  }

  @override
  String get skip => 'រំលង';

  @override
  String get homeTitle => 'ទំព័រដើម';

  @override
  String get homeGreeting => 'សូមស្វាគមន៍មកកាន់ SMART COFFEE';

  @override
  String get homeBody => 'រកមើល បញ្ជាទិញ និងគ្រប់គ្រងអ្វីដែលអ្នកចូលចិត្តនៅទីនេះ នៅពេលសេវាកម្មទាំងនោះត្រូវបានភ្ជាប់។';

  @override
  String get homeStatusLabel => 'ការមើលជាមុននៃមូលដ្ឋាន';

  @override
  String get homeStatusBody => 'អេក្រង់នេះមិនមានតម្លៃ ការបញ្ជាទិញ ពិន្ទុ ឬទិន្នន័យគណនីផ្ទាល់ទេ។';

  @override
  String get homeSearchHint => 'រកកាហ្វេ នំប៉័ង និងច្រើនទៀត';

  @override
  String get homePromoLabel => 'ការរចនាគំរូ';

  @override
  String get homePromoTitle => 'ភេសជ្ជៈដែលអ្នកចូលចិត្តកំពុងរង់ចាំ';

  @override
  String get homePromoBody => 'ការមើលជាមុនអេក្រង់ដើមរបស់ SMART Coffee។';

  @override
  String get homePromoAction => 'មើលម៉ឺនុយគំរូ';

  @override
  String get homeQuickCoffee => 'កាហ្វេ';

  @override
  String get homeQuickBakery => 'នំប៉័ង';

  @override
  String get homeQuickCoupon => 'គូប៉ុង';

  @override
  String get homeQuickMembership => 'សមាជិក';

  @override
  String get homeFeaturedTitle => 'ផលិតផលគំរូ';

  @override
  String get homePreviewNotice => 'គំរូតែប៉ុណ្ណោះ — គ្មានតម្លៃ ការបញ្ជាទិញ ពិន្ទុ ឬទិន្នន័យគណនីផ្ទាល់ទេ។';

  @override
  String get homeProductIcedCoffee => 'កាហ្វេត្រជាក់';

  @override
  String get homeProductCroissant => 'នំក្រូអាសុងស្រស់';

  @override
  String get homeNavHome => 'ទំព័រដើម';

  @override
  String get homeNavMenu => 'ម៉ឺនុយ';

  @override
  String get homeNavOrders => 'ការបញ្ជាទិញ';

  @override
  String get homeNavAccount => 'គណនី';

  @override
  String get back => 'ត្រឡប់ក្រោយ';

  @override
  String get next => 'បន្ទាប់';

  @override
  String get getStarted => 'ចាប់ផ្តើម';

  @override
  String get loginTitle => 'សូមស្វាគមន៍មកវិញ';

  @override
  String get registerTitle => 'បង្កើតគណនីរបស់អ្នក';

  @override
  String get fullNameLabel => 'ឈ្មោះពេញ';

  @override
  String get emailLabel => 'អ៊ីមែល';

  @override
  String get passwordLabel => 'ពាក្យសម្ងាត់';

  @override
  String get confirmPasswordLabel => 'បញ្ជាក់ពាក្យសម្ងាត់';

  @override
  String get preferredLanguageLabel => 'ភាសាដែលចូលចិត្ត';

  @override
  String get languageEnglish => 'ភាសាអង់គ្លេស';

  @override
  String get languageKhmer => 'ភាសាខ្មែរ';

  @override
  String get showPassword => 'បង្ហាញពាក្យសម្ងាត់';

  @override
  String get hidePassword => 'លាក់ពាក្យសម្ងាត់';

  @override
  String get loginButton => 'ចូលគណនី';

  @override
  String get createAccountPrompt => 'មិនទាន់មានគណនី SMART Coffee មែនទេ?';

  @override
  String get createAccountButton => 'បង្កើតគណនី';

  @override
  String get alreadyHaveAccount => 'មានគណនីរួចហើយមែនទេ?';

  @override
  String get loginLink => 'ចូលគណនី';

  @override
  String get loginNotConnected => 'មិនទាន់អាចចូលគណនីបានទេ។ ព័ត៌មានរបស់អ្នកមិនត្រូវបានផ្ញើទេ។';

  @override
  String get registrationNotConnected => 'មិនទាន់អាចបង្កើតគណនីបានទេ។ ព័ត៌មានរបស់អ្នកមិនត្រូវបានផ្ញើទេ។';

  @override
  String get fullNameRequired => 'សូមបញ្ចូលឈ្មោះពេញរបស់អ្នក។';

  @override
  String get fullNameTooLong => 'ឈ្មោះពេញត្រូវមានមិនលើសពី ១៥០ តួអក្សរ។';

  @override
  String get emailRequired => 'សូមបញ្ចូលអាសយដ្ឋានអ៊ីមែល។';

  @override
  String get emailInvalid => 'សូមបញ្ចូលអាសយដ្ឋានអ៊ីមែលត្រឹមត្រូវ។';

  @override
  String get emailTooLong => 'អ៊ីមែលត្រូវមានមិនលើសពី ៣២០ តួអក្សរ។';

  @override
  String get passwordRequired => 'សូមបញ្ចូលពាក្យសម្ងាត់។';

  @override
  String get passwordTooShort => 'ពាក្យសម្ងាត់ត្រូវមានយ៉ាងតិច ១០ តួអក្សរ។';

  @override
  String get passwordTooLong => 'ពាក្យសម្ងាត់ត្រូវមានមិនលើសពី ១២៨ តួអក្សរ។';

  @override
  String get passwordMismatch => 'ពាក្យសម្ងាត់មិនត្រូវគ្នាទេ។';

  @override
  String get loading => 'សូមរង់ចាំ។';

  @override
  String get genericError => 'មានបញ្ហាកើតឡើង។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get authInvalidCredentials => 'យើងមិនអាចចូលគណនីដោយព័ត៌មាននេះបានទេ។';

  @override
  String get authEmailAlreadyRegistered => 'មានគណនីប្រើអាសយដ្ឋានអ៊ីមែលនេះរួចហើយ។';

  @override
  String get authGenericFailure => 'យើងមិនអាចបំពេញសំណើនេះបានទេ។ សូមព្យាយាមម្ដងទៀត។';

  @override
  String get sessionRecoveryRequired => 'យើងមិនអាចបញ្ជាក់សម័យប្រើប្រាស់បានទេ។ សូមពិនិត្យការតភ្ជាប់ ហើយព្យាយាមម្ដងទៀត។';

  @override
  String get sessionRevocationUnconfirmed => 'បានចាកចេញពីឧបករណ៍នេះ ប៉ុន្តែមិនអាចបញ្ជាក់ការលុបសម័យនៅម៉ាស៊ីនមេបានទេ។';

  @override
  String get sessionScreenTitle => 'បានចូលគណនី';

  @override
  String get sessionAccountLabel => 'គណនី';

  @override
  String get logoutButton => 'ចាកចេញ';

  @override
  String get logoutAllButton => 'ចាកចេញពីគ្រប់ឧបករណ៍';

  @override
  String get switchAccountButton => 'ប្ដូរគណនី';

  @override
  String get sessionRestoreButton => 'ព្យាយាមម្ដងទៀត';

  @override
  String get sessionRecoveryTitle => 'សម័យប្រើប្រាស់ត្រូវការការយកចិត្តទុកដាក់';

  @override
  String get sessionRecoveryBody => 'យើងមិនអាចស្ដារសម័យប្រើប្រាស់មុនដោយសុវត្ថិភាពបានទេ។ សូមចូលគណនីម្ដងទៀត។';

  @override
  String get menuTitle => 'ម៉ឺនុយ';

  @override
  String get menuSubtitle => 'ស្វែងរកកាហ្វេ នំប៉័ង និងមុខម្ហូបពិសេសតាមរដូវ។';

  @override
  String get menuCategoryAll => 'ទាំងអស់';

  @override
  String get menuCategoryCoffee => 'កាហ្វេ';

  @override
  String get menuCategoryBakery => 'នំប៉័ង';

  @override
  String get menuCategoryTea => 'តែ';

  @override
  String get menuCategorySeasonal => 'តាមរដូវ';

  @override
  String get productDetailTitle => 'ព័ត៌មានផលិតផល';

  @override
  String get productSizeLabel => 'ទំហំ';

  @override
  String get productSugarLabel => 'ស្ករ';

  @override
  String get productIceLabel => 'ទឹកកក';

  @override
  String get productAddToCart => 'បន្ថែមទៅកន្ត្រក';

  @override
  String get productPreviewNotice => 'មើលជាមុនប៉ុណ្ណោះ — ជម្រើស និងភាពមានផលិតផលមិនទាន់ផ្ទាល់ទេ។';

  @override
  String get storeLocationTitle => 'ទីតាំងហាង';

  @override
  String get storeLocationSubtitle => 'ស្វែងរកសាខា SMART Coffee នៅជិតអ្នក។';

  @override
  String get storeOpenLabel => 'ម៉ោងសាកល្បង';

  @override
  String get storeDirectionsAction => 'មើលទិសដៅជាមុន';

  @override
  String get cartTitle => 'កន្ត្រក';

  @override
  String get cartEmptyTitle => 'កន្ត្រករបស់អ្នកទទេ';

  @override
  String get cartEmptyBody => 'ទំនិញដែលអ្នកបន្ថែមនឹងបង្ហាញនៅទីនេះ នៅពេលការកម្ម៉ង់តភ្ជាប់រួច។';

  @override
  String get cartCheckoutAction => 'ពិនិត្យការកម្ម៉ង់';

  @override
  String get confirmOrderTitle => 'បញ្ជាក់ការកម្ម៉ង់';

  @override
  String get confirmOrderSubtitle => 'ពិនិត្យព័ត៌មានទៅយកមុនពេលដាក់ការកម្ម៉ង់។';

  @override
  String get confirmOrderPlaceAction => 'ដាក់ការកម្ម៉ង់ជាមុន';

  @override
  String get deliveryTitle => 'ការដឹកជញ្ជូន';

  @override
  String get deliverySubtitle => 'ជ្រើសរើសរបៀបដែលអ្នកចង់ទទួលការកម្ម៉ង់។';

  @override
  String get deliveryPickup => 'ទៅយក';

  @override
  String get deliveryDelivery => 'ដឹកជញ្ជូន';

  @override
  String get paymentStatusTitle => 'ស្ថានភាពបង់ប្រាក់';

  @override
  String get paymentStatusSuccess => 'ការមើលជាមុនការបង់ប្រាក់';

  @override
  String get paymentStatusPending => 'មិនមានការបង់ប្រាក់ពិតប្រាកដត្រូវបានដំណើរការទេ។';

  @override
  String get paymentStatusBackHome => 'ត្រឡប់ទៅទំព័រដើម';

  @override
  String get topUpTitle => 'បញ្ចូលប្រាក់';

  @override
  String get topUpSubtitle => 'ការមើលជាមុនការបញ្ចូលប្រាក់កាបូប។ មិនមានសមតុល្យ ឬប្រតិបត្តិការពិតប្រាកដទេ។';

  @override
  String get topUpAmountLabel => 'ចំនួនទឹកប្រាក់';

  @override
  String get topUpAction => 'បន្តការមើលជាមុន';

  @override
  String get couponsTitle => 'គូប៉ុង';

  @override
  String get couponsSubtitle => 'ការផ្តល់ជូននឹងបង្ហាញនៅទីនេះ នៅពេលប្រូម៉ូសិនតភ្ជាប់រួច។';

  @override
  String get couponsEmpty => 'មិនមានគូប៉ុងក្នុងការមើលជាមុននេះទេ។';

  @override
  String get membershipTitle => 'សមាជិកភាព';

  @override
  String get membershipSubtitle => 'ការមើលជាមុនអត្ថប្រយោជន៍សមាជិក។ មិនមានពិន្ទុ ឬកម្រិតពិតប្រាកដទេ។';

  @override
  String get membershipPointsLabel => 'ពិន្ទុជាមុន';

  @override
  String get membershipTierLabel => 'កម្រិតជាមុន';

  @override
  String get orderHistoryTitle => 'ប្រវត្តិកម្ម៉ង់';

  @override
  String get orderHistoryEmpty => 'មិនទាន់មានការកម្ម៉ង់ទេ។ ប្រវត្តិកម្ម៉ង់របស់អ្នកនឹងបង្ហាញនៅទីនេះ។';

  @override
  String get accountTitle => 'គណនី';

  @override
  String get accountProfile => 'ប្រវត្តិរូបរបស់ខ្ញុំ';

  @override
  String get accountSecurity => 'សុវត្ថិភាព';

  @override
  String get accountHelp => 'មជ្ឈមណ្ឌលជំនួយ';

  @override
  String get accountFeedback => 'មតិកែលម្អ';

  @override
  String get accountAbout => 'អំពីយើង';

  @override
  String get profileTitle => 'ប្រវត្តិរូបរបស់ខ្ញុំ';

  @override
  String get profileNameLabel => 'ឈ្មោះ';

  @override
  String get profileEmailLabel => 'អ៊ីមែល';

  @override
  String get profilePhoneLabel => 'ទូរស័ព្ទ';

  @override
  String get profileSaveAction => 'រក្សាទុក';

  @override
  String get profileLoadError => 'មិនអាចផ្ទុកព័ត៌មានគណនីបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get profilePhoneHelper => 'បញ្ចូល +855 និងលេខ 8 ឬ 9 ខ្ទង់។ ទុកទំនេរដើម្បីរក្សាលេខចាស់។';

  @override
  String get profilePhoneInvalid => 'លេខទូរស័ព្ទត្រូវមាន +855 បន្ថែមដោយលេខ 8 ឬ 9 ខ្ទង់។';

  @override
  String get profileLoyaltyNumberLabel => 'លេខសមាជិកភាព';

  @override
  String get profileBirthDateLabel => 'ថ្ងៃខែឆ្នាំកំណើត';

  @override
  String get profileMarketingOptInLabel => 'ទទួលព័ត៌មានផ្សព្វផ្សាយ';

  @override
  String get profileNotSet => 'មិនទាន់កំណត់';

  @override
  String get profileCustomerEmpty => 'មិនទាន់មានព័ត៌មានអតិថិជនសម្រាប់គណនីនេះទេ។';

  @override
  String get profileUpdateError => 'មិនអាចធ្វើបច្ចុប្បន្នភាពព័ត៌មានបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get profileSaveSuccess => 'បានធ្វើបច្ចុប្បន្នភាពព័ត៌មានគណនី។';

  @override
  String get securityTitle => 'សុវត្ថិភាព';

  @override
  String get securityChangePassword => 'ប្តូរពាក្យសម្ងាត់';

  @override
  String get securitySessions => 'គ្រប់គ្រងសម័យប្រើប្រាស់';

  @override
  String get changePasswordTitle => 'ប្តូរពាក្យសម្ងាត់';

  @override
  String get changePasswordCurrent => 'ពាក្យសម្ងាត់បច្ចុប្បន្ន';

  @override
  String get changePasswordNew => 'ពាក្យសម្ងាត់ថ្មី';

  @override
  String get changePasswordConfirm => 'បញ្ជាក់ពាក្យសម្ងាត់ថ្មី';

  @override
  String get changePasswordAction => 'ធ្វើបច្ចុប្បន្នភាពជាមុន';

  @override
  String get helpCenterTitle => 'មជ្ឈមណ្ឌលជំនួយ';

  @override
  String get helpCenterSubtitle => 'ស្វែងរកចម្លើយសម្រាប់សំណួរទូទៅ។';

  @override
  String get feedbackTitle => 'មតិកែលម្អ';

  @override
  String get feedbackSubtitle => 'ប្រាប់យើងអំពីបទពិសោធន៍របស់អ្នក។';

  @override
  String get feedbackMessageLabel => 'សារ';

  @override
  String get feedbackSubmitAction => 'ផ្ញើជាមុន';

  @override
  String get aboutUsTitle => 'អំពីយើង';

  @override
  String get aboutUsBody => 'SMART Coffee & Bakery នាំមកនូវកាហ្វេឆ្ងាញ់ និងនំប៉័ងថ្មីៗសម្រាប់គ្រប់គ្រា។';

  @override
  String get previewActionUnavailable => 'សកម្មភាពនេះជាការមើលជាមុនរចនា ហើយមិនទាន់តភ្ជាប់ទេ។';

  @override
  String get previewDataNotice => 'មើលជាមុនប៉ុណ្ណោះ - មិនមានទិន្នន័យគណនី ការកម្ម៉ង់ ការបង់ប្រាក់ ឬសមាជិកភាពផ្ទាល់ទេ។';

  @override
  String get previewActionLabel => 'មើលជាមុន';

  @override
  String get couponPreviewCode => 'WELCOME10';

  @override
  String get cartIcedCoffeeOptions => 'មធ្យម - ស្ករ ៥០%';

  @override
  String get cartCroissantPreview => 'នំប៉័ងជាមុន';

  @override
  String get orderTotalLabel => 'សរុប';

  @override
  String get membershipTierPreview => 'កម្រិតមាសជាមុន';

  @override
  String get membershipPointsPreview => '--';

  @override
  String get storePreviewToulKork => 'SMART Coffee - ទួលគោក';

  @override
  String get storePreviewBkk1 => 'SMART Coffee - BKK1';

  @override
  String get storePreviewSiemReap => 'SMART Coffee - សៀមរាប';

  @override
  String get storeCityPhnomPenh => 'ភ្នំពេញ';

  @override
  String get storeCitySiemReap => 'សៀមរាប';

  @override
  String get storeHoursMorningEvening => '07:00 - 21:00';

  @override
  String get storeHoursLate => '07:00 - 22:00';

  @override
  String get storeHoursSiemReap => '08:00 - 20:00';

  @override
  String get helpFaqOrderQuestion => 'តើខ្ញុំដាក់ការកម្ម៉ង់យ៉ាងណា?';

  @override
  String get helpFaqOrderAnswer => 'ការកម្ម៉ង់នឹងមាននៅពេលភ្ជាប់ជាមួយសេវាផ្ទាល់។';

  @override
  String get helpFaqHoursQuestion => 'តើខ្ញុំអាចរកម៉ោងហាងនៅឯណា?';

  @override
  String get helpFaqHoursAnswer => 'ម៉ោងហាងបង្ហាញនៅក្នុងការមើលជាមុនទីតាំងហាង។';

  @override
  String get helpFaqSupportQuestion => 'តើខ្ញុំទាក់ទងជំនួយយ៉ាងណា?';

  @override
  String get helpFaqSupportAnswer => 'ការទាក់ទងជំនួយនឹងត្រូវភ្ជាប់នៅកំណែអភិវឌ្ឍន៍បន្ទាប់។';

  @override
  String get paymentStorePreview => 'SMART Coffee';

  @override
  String get productIceLess => 'តិច';

  @override
  String get productIceNormal => 'ធម្មតា';

  @override
  String get productIceExtra => 'បន្ថែម';

  @override
  String get homeNotificationsTooltip => 'ការជូនដំណឹង (មើលជាមុន)';

  @override
  String get catalogSelectStorePrompt => 'សូមជ្រើសរើសហាងដើម្បីមើលមុខទំនិញ។';

  @override
  String get catalogEmpty => 'មិនមានមុខទំនិញនៅហាងនេះទេ។';

  @override
  String get catalogLoadError => 'មិនអាចផ្ទុកមុខទំនិញបានទេនៅពេលនេះ។';

  @override
  String get catalogRetry => 'ព្យាយាមម្តងទៀត';

  @override
  String get catalogLoadMore => 'ផ្ទុកបន្ថែម';

  @override
  String get catalogUnavailable => 'មិនមាននៅពេលនេះ';

  @override
  String get catalogAvailable => 'មាន';

  @override
  String get storeSelectAction => 'ជ្រើសរើសហាង';

  @override
  String get storeChangeAction => 'ប្តូរហាង';

  @override
  String get selectedStoreLabel => 'ហាងដែលបានជ្រើសរើស';

  @override
  String get noStoreSelected => 'មិនបានជ្រើសរើសហាងទេ';

  @override
  String get storeUnavailable => 'ហាងមិនអាចប្រើបាន';

  @override
  String get storeSelectionFailed => 'ការជ្រើសរើសហាងបរាជ័យ';

  @override
  String get cartIntegrationUnavailable => 'ការបញ្ចូលទៅកន្ត្រកមិនទាន់អាចប្រើបានទេ។';
}
