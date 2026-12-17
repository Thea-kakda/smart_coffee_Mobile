import 'session_coordinator.dart';

/// App lifecycle bridge; callers may request restoration after returning online.
final class SessionLifecycleController {
  SessionLifecycleController(this._coordinator);

  final SessionCoordinator _coordinator;

  Future<void> onAppStarted() => _coordinator.restore();
}
