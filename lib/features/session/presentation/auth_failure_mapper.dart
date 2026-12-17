import '../../../core/localization/generated/app_localizations.dart';
import '../domain/auth_failure.dart';

final class AuthFailureMapper {
  const AuthFailureMapper._();

  static String message(AppLocalizations localizations, AuthFailure failure) {
    return switch (failure.code) {
      'AUTH_UNAUTHORIZED' ||
      'UNAUTHENTICATED' => localizations.authInvalidCredentials,
      'EMAIL_ALREADY_REGISTERED' => localizations.authEmailAlreadyRegistered,
      'NETWORK_TIMEOUT' ||
      'NETWORK_UNAVAILABLE' ||
      'RECOVERY_REQUIRED' => localizations.sessionRecoveryRequired,
      'SESSION_COOKIE_MISSING' ||
      'SESSION_COOKIE_REJECTED' ||
      'SESSION_STORAGE_FAILED' => localizations.sessionRecoveryRequired,
      'PREVIOUS_SESSION_REVOCATION_UNCONFIRMED' =>
        localizations.sessionRevocationUnconfirmed,
      _ => localizations.authGenericFailure,
    };
  }
}
