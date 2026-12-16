import 'session_state.dart';

abstract interface class SessionRepository {
  SessionState get current;

  Stream<SessionState> watch();

  Future<void> clear();
}
