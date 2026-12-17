import 'auth_models.dart';

enum SessionStatus {
  unknown,
  unauthenticated,
  authenticated,
  refreshing,
  recoveryRequired,
}

final class SessionState {
  const SessionState(this.status, {this.user});

  static const unknown = SessionState(SessionStatus.unknown);
  static const unauthenticated = SessionState(SessionStatus.unauthenticated);

  final SessionStatus status;
  final UserResponse? user;

  SessionState afterClear() => SessionState.unauthenticated;
}
