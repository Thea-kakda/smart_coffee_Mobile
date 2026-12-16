enum SessionStatus {
  unknown,
  unauthenticated,
  authenticated,
  refreshing,
  expired,
}

final class SessionState {
  const SessionState(this.status);

  static const unknown = SessionState(SessionStatus.unknown);
  static const unauthenticated = SessionState(SessionStatus.unauthenticated);

  final SessionStatus status;

  SessionState afterClear() => unauthenticated;
}
