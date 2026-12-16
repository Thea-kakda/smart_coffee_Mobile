import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../core/logging/safe_logger.dart';
import 'app.dart';
import 'config/app_environment.dart';
import 'router/app_router.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final logger = SafeLogger();
  FlutterError.onError = (details) {
    logger.error(
      'Flutter framework error',
      context: {'errorType': details.exception.runtimeType.toString()},
    );
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.error(
      'Unhandled asynchronous error',
      context: {'errorType': error.runtimeType.toString()},
    );
    return true;
  };

  final environment = AppEnvironment.fromEnvironment();
  final router = createAppRouter(
    environment: environment,
    diagnosticsEnabled: kDebugMode,
  );
  runApp(SmartCoffeeApp(router: router));
}
