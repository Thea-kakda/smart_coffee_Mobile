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
}
