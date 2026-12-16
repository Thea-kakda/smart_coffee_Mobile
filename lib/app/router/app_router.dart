import 'package:go_router/go_router.dart';

import '../../app/config/app_environment.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/widgets/app_error_view.dart';
import '../../features/initialization/presentation/initialization_screen.dart';
import '../../features/session/domain/session_state.dart';
import '../../features/session/presentation/session_diagnostics_view.dart';

GoRouter createAppRouter({
  required AppEnvironmentResult environment,
  required bool diagnosticsEnabled,
}) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) {
          return InitializationScreen(
            environment: environment,
            retryValidation: AppEnvironment.fromEnvironment,
          );
        },
      ),
      if (diagnosticsEnabled)
        GoRoute(
          path: '/session-diagnostics',
          builder: (context, state) {
            return const SessionDiagnosticsView(session: SessionState.unknown);
          },
        ),
    ],
    errorBuilder: (context, state) {
      final localizations = AppLocalizations.of(context);
      final message =
          state.uri.path == '/session-diagnostics'
              ? localizations.diagnosticsHidden
              : localizations.unknownRoute;
      return AppErrorView(message: message);
    },
  );
}
