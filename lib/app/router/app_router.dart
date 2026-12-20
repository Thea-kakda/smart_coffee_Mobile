import 'package:go_router/go_router.dart';

import '../../app/config/app_environment.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/widgets/app_error_view.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/initialization/presentation/initialization_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/session/domain/session_state.dart';
import '../../features/session/presentation/session_diagnostics_view.dart';
import '../../features/session/application/session_coordinator.dart';
import '../../features/session/presentation/authenticated_session_screen.dart';
import '../../features/session/presentation/session_recovery_screen.dart';

GoRouter createAppRouter({
  required AppEnvironmentResult environment,
  required bool diagnosticsEnabled,
  SessionCoordinator? session,
}) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: session,
    redirect: (context, state) {
      final path = state.uri.path;
      final status = session?.state.status;
      if (status == SessionStatus.recoveryRequired && path == '/') {
        return '/session-recovery';
      }
      if (status == SessionStatus.authenticated &&
          path != '/session' &&
          path != '/session-diagnostics' &&
          path != '/home') {
        return '/session';
      }
      if (path == '/session' && status == SessionStatus.unauthenticated) {
        return '/login';
      }
      if (path == '/session' && status == SessionStatus.recoveryRequired) {
        return '/session-recovery';
      }
      if (path == '/session' && status == SessionStatus.unknown) {
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) {
          return InitializationScreen(
            environment: environment,
            retryValidation: AppEnvironment.fromEnvironment,
            onContinue: () => context.push('/onboarding'),
          );
        },
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginScreen(onSubmit: session?.login),
      ),
      GoRoute(
        path: '/register',
        builder:
            (context, state) => RegisterScreen(onSubmit: session?.register),
      ),
      if (session != null)
        GoRoute(
          path: '/session',
          builder:
              (context, state) => AuthenticatedSessionScreen(session: session),
        ),
      if (diagnosticsEnabled)
        GoRoute(
          path: '/session-diagnostics',
          builder: (context, state) {
            return SessionDiagnosticsView(
              session: session?.state ?? SessionState.unknown,
            );
          },
        ),
      if (session != null)
        GoRoute(
          path: '/session-recovery',
          builder: (context, state) => const SessionRecoveryScreen(),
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
