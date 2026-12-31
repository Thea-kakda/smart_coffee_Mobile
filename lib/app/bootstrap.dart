import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../core/api/authenticated_api_client.dart';
import '../core/logging/safe_logger.dart';
import 'app.dart';
import 'config/app_environment.dart';
import 'router/app_router.dart';
import '../features/profile/data/remote_profile_repository.dart';
import '../features/store/application/selected_store_context.dart';
import '../features/store/application/selected_store_session_guard.dart';
import '../features/store/data/native_selected_store_storage.dart';
import '../features/session/application/session_coordinator.dart';
import '../features/session/application/session_lifecycle_controller.dart';
import '../features/session/data/auth_api_service.dart';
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
  final refreshSession = NativeRefreshSessionAdapter();
  final authApi =
      configured == null
          ? null
          : AuthApiService(
            environment: configured,
            refreshSession: refreshSession,
          );
  final session =
      configured == null || authApi == null
          ? null
          : SessionCoordinator(
            RemoteAuthRepository(
              environment: configured,
              refreshSession: refreshSession,
              service: authApi,
            ),
          );
  final profileRepository =
      session == null || authApi == null
          ? null
          : RemoteProfileRepository(
            apiClient: AuthenticatedApiClient(
              session: session,
              authApi: authApi,
            ),
          );
  final storeContext = SelectedStoreContext(
    storage: NativeSelectedStoreStorage(),
  );
  if (session != null) {
    SelectedStoreSessionGuard(session: session, storeContext: storeContext);
  }
  final router = createAppRouter(
    environment: environment,
    diagnosticsEnabled: kDebugMode,
    session: session,
    profileRepository: profileRepository,
    storeContext: storeContext,
  );
  runApp(SmartCoffeeApp(router: router));
  if (session != null) {
    unawaited(SessionLifecycleController(session).onAppStarted());
  }
}
