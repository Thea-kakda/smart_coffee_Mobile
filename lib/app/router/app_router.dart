import 'package:go_router/go_router.dart';

import '../../app/config/app_environment.dart';
import '../../core/api/authenticated_api_client.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/widgets/app_error_view.dart';
import '../../features/about/presentation/about_us_screen.dart';
import '../../features/account/presentation/account_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/cart/presentation/cart_screen.dart';
import '../../features/coupons/presentation/coupons_screen.dart';
import '../../features/feedback/presentation/feedback_screen.dart';
import '../../features/help/presentation/help_center_screen.dart';
import '../../features/history/presentation/order_history_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/initialization/presentation/initialization_screen.dart';
import '../../features/membership/presentation/membership_screen.dart';
import '../../features/menu/data/remote_catalog_repository.dart';
import '../../features/menu/domain/catalog_repository.dart';
import '../../features/menu/presentation/menu_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/order/presentation/confirm_order_screen.dart';
import '../../features/order/presentation/delivery_screen.dart';
import '../../features/payment/presentation/payment_status_screen.dart';
import '../../features/product/presentation/product_detail_screen.dart';
import '../../features/profile/data/remote_profile_repository.dart';
import '../../features/profile/domain/profile_repository.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/security/presentation/change_password_screen.dart';
import '../../features/security/presentation/security_screen.dart';
import '../../features/session/application/session_coordinator.dart';
import '../../features/session/data/auth_api_service.dart';
import '../../features/session/data/native_refresh_session_adapter.dart';
import '../../features/session/domain/session_state.dart';
import '../../features/session/presentation/authenticated_session_screen.dart';
import '../../features/session/presentation/session_diagnostics_view.dart';
import '../../features/session/presentation/session_recovery_screen.dart';
import '../../features/store/application/selected_store_context.dart';
import '../../features/store/data/remote_store_repository.dart';
import '../../features/store/domain/store_repository.dart';
import '../../features/store/presentation/store_location_screen.dart';
import '../../features/topup/presentation/topup_screen.dart';

GoRouter createAppRouter({
  required AppEnvironmentResult environment,
  required bool diagnosticsEnabled,
  SessionCoordinator? session,
  ProfileRepository? profileRepository,
  SelectedStoreContext? storeContext,
  StoreRepository? storeRepository,
  CategoryRepository? categoryRepository,
  CatalogRepository? catalogRepository,
}) {
  AuthenticatedApiClient? sharedApiClient;
  AuthenticatedApiClient? apiClientForSession() {
    if (session == null) return null;
    if (sharedApiClient != null) return sharedApiClient;
    final env = environment.environment;
    if (env == null) return null;
    sharedApiClient = AuthenticatedApiClient(
      session: session,
      authApi: AuthApiService(
        environment: env,
        refreshSession: NativeRefreshSessionAdapter(),
      ),
    );
    return sharedApiClient;
  }

  ProfileRepository? resolvedProfileRepository = profileRepository;
  ProfileRepository? profileRepositoryForSession() {
    if (resolvedProfileRepository != null) return resolvedProfileRepository;
    final client = apiClientForSession();
    if (client == null) return null;
    resolvedProfileRepository = RemoteProfileRepository(apiClient: client);
    return resolvedProfileRepository;
  }

  final resolvedStoreContext = storeContext ?? SelectedStoreContext();
  StoreRepository? resolvedStoreRepository = storeRepository;
  StoreRepository? storeRepositoryForSession() {
    if (resolvedStoreRepository != null) return resolvedStoreRepository;
    final client = apiClientForSession();
    if (client == null) return null;
    resolvedStoreRepository = RemoteStoreRepository(apiClient: client);
    return resolvedStoreRepository;
  }

  CategoryRepository? resolvedCategoryRepository = categoryRepository;
  CategoryRepository? categoryRepositoryForSession() {
    if (resolvedCategoryRepository != null) return resolvedCategoryRepository;
    final client = apiClientForSession();
    if (client == null) return null;
    resolvedCategoryRepository = RemoteCategoryRepository(apiClient: client);
    return resolvedCategoryRepository;
  }

  CatalogRepository? resolvedCatalogRepository = catalogRepository;
  CatalogRepository? catalogRepositoryForSession() {
    if (resolvedCatalogRepository != null) return resolvedCatalogRepository;
    final client = apiClientForSession();
    if (client == null) return null;
    resolvedCatalogRepository = RemoteCatalogRepository(apiClient: client);
    return resolvedCatalogRepository;
  }

  return GoRouter(
    initialLocation: '/',
    refreshListenable: session,
    redirect: (context, state) {
      final path = state.uri.path;
      final status = session?.state.status;
      if (status == SessionStatus.recoveryRequired && path == '/') {
        return '/session-recovery';
      }
      const authenticatedAllowed = {
        '/session',
        '/session-diagnostics',
        '/home',
        '/menu',
        '/store-location',
        '/cart',
        '/confirm-order',
        '/delivery',
        '/payment-status',
        '/topup',
        '/coupons',
        '/membership',
        '/order-history',
        '/account',
        '/profile',
        '/security',
        '/change-password',
        '/help-center',
        '/feedback',
        '/about',
      };
      const protectedCustomerRoutes = {
        '/session',
        '/cart',
        '/confirm-order',
        '/payment-status',
        '/topup',
        '/coupons',
        '/membership',
        '/order-history',
        '/account',
        '/profile',
        '/security',
        '/change-password',
        '/feedback',
      };
      final isProduct = path.startsWith('/product/');
      if (status == SessionStatus.authenticated &&
          !authenticatedAllowed.contains(path) &&
          !isProduct) {
        return '/home';
      }
      if (protectedCustomerRoutes.contains(path)) {
        if (status == SessionStatus.unauthenticated) {
          return '/login';
        }
        if (status == SessionStatus.recoveryRequired) {
          return '/session-recovery';
        }
        if (status == SessionStatus.unknown) {
          return '/';
        }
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
      GoRoute(
        path: '/home',
        builder:
            (context, state) => HomeScreen(
              storeContext: resolvedStoreContext,
              storeRepository: storeRepositoryForSession(),
              catalogRepository: catalogRepositoryForSession(),
            ),
      ),
      GoRoute(
        path: '/menu',
        builder:
            (context, state) => MenuScreen(
              storeContext: resolvedStoreContext,
              storeRepository: storeRepositoryForSession(),
              categoryRepository: categoryRepositoryForSession(),
              catalogRepository: catalogRepositoryForSession(),
            ),
      ),
      GoRoute(
        path: '/product/:id',
        builder:
            (context, state) => ProductDetailScreen(
              productId: state.pathParameters['id'] ?? 'item',
              storeContext: resolvedStoreContext,
              catalogRepository: catalogRepositoryForSession(),
            ),
      ),
      GoRoute(
        path: '/store-location',
        builder:
            (context, state) => StoreLocationScreen(
              storeContext: resolvedStoreContext,
              storeRepository: storeRepositoryForSession(),
            ),
      ),
      GoRoute(path: '/cart', builder: (context, state) => const CartScreen()),
      GoRoute(
        path: '/confirm-order',
        builder: (context, state) => const ConfirmOrderScreen(),
      ),
      GoRoute(
        path: '/delivery',
        builder: (context, state) => const DeliveryScreen(),
      ),
      GoRoute(
        path: '/payment-status',
        builder: (context, state) => const PaymentStatusScreen(),
      ),
      GoRoute(path: '/topup', builder: (context, state) => const TopUpScreen()),
      GoRoute(
        path: '/coupons',
        builder: (context, state) => const CouponsScreen(),
      ),
      GoRoute(
        path: '/membership',
        builder: (context, state) => const MembershipScreen(),
      ),
      GoRoute(
        path: '/order-history',
        builder: (context, state) => const OrderHistoryScreen(),
      ),
      GoRoute(
        path: '/account',
        builder:
            (context, state) => AccountScreen(
              session: session,
              profileRepository: profileRepositoryForSession(),
            ),
      ),
      GoRoute(
        path: '/profile',
        builder:
            (context, state) => ProfileScreen(
              session: session,
              profileRepository: profileRepositoryForSession(),
            ),
      ),
      GoRoute(
        path: '/security',
        builder: (context, state) => const SecurityScreen(),
      ),
      GoRoute(
        path: '/change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/help-center',
        builder: (context, state) => const HelpCenterScreen(),
      ),
      GoRoute(
        path: '/feedback',
        builder: (context, state) => const FeedbackScreen(),
      ),
      GoRoute(
        path: '/about',
        builder: (context, state) => const AboutUsScreen(),
      ),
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
