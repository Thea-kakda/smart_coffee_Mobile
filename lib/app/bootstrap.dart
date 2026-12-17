import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../core/logging/safe_logger.dart';
import 'app.dart';
import 'config/app_environment.dart';
import 'router/app_router.dart';
import '../features/session/application/session_coordinator.dart';
import '../features/session/application/session_lifecycle_controller.dart';
import '../features/session/data/native_refresh_session_adapter.dart';
import '../features/session/data/remote_auth_repository.dart';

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
  final configured = environment.environment;
  final session =
      configured == null
          ? null
          : SessionCoordinator(
            RemoteAuthRepository(
              environment: configured,
              refreshSession: NativeRefreshSessionAdapter(),
            ),
          );
  final router = createAppRouter(
    environment: environment,
    diagnosticsEnabled: kDebugMode,
    session: session,
  );
  runApp(SmartCoffeeApp(router: router));
  if (session != null) {
    unawaited(SessionLifecycleController(session).onAppStarted());
  }
}
