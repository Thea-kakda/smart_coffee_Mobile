import '../../session/application/session_coordinator.dart';
import '../../session/domain/session_state.dart';
import 'selected_store_context.dart';

final class SelectedStoreSessionGuard {
  SelectedStoreSessionGuard({
    required SessionCoordinator session,
    required SelectedStoreContext storeContext,
  }) : _session = session,
       _storeContext = storeContext {
    _onSessionChanged();
    _session.addListener(_onSessionChanged);
  }

  final SessionCoordinator _session;
  final SelectedStoreContext _storeContext;
  bool _sawAuthenticated = false;
  String? _lastAuthenticatedUserId;

  void dispose() {
    _session.removeListener(_onSessionChanged);
  }

  void _onSessionChanged() {
    final state = _session.state;
    final user = state.user;
    if (state.status == SessionStatus.authenticated && user != null) {
      if (_sawAuthenticated && _lastAuthenticatedUserId != user.userId) {
        _storeContext.resetForAccountChange();
      }
      _sawAuthenticated = true;
      _lastAuthenticatedUserId = user.userId;
      return;
    }
    if (state.status == SessionStatus.unauthenticated ||
        (state.status == SessionStatus.recoveryRequired && _sawAuthenticated)) {
      _storeContext.resetForAccountChange();
      _sawAuthenticated = false;
      _lastAuthenticatedUserId = null;
    }
  }
}
