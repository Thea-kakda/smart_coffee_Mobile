import 'package:flutter/foundation.dart';

import '../domain/auth_failure.dart';
import '../domain/auth_models.dart';
import '../domain/auth_repository.dart';
import '../domain/access_token_provider.dart';
import '../domain/session_state.dart';

/// Owns session generations, restoration, refresh coordination and local cleanup.
final class SessionCoordinator extends ChangeNotifier
    implements AccessTokenProvider {
  SessionCoordinator(this._authRepository);

  final AuthRepository _authRepository;
  SessionState _state = SessionState.unknown;
  String? _accessToken;
  Future<String>? _refreshFlight;
  Future<void>? _restoreFlight;
  int _generation = 0;
  bool _disposed = false;

  SessionState get state => _state;
  String? get accessToken => _accessToken;

  Future<void> restore() {
    if (_state.status != SessionStatus.unknown) return Future<void>.value();
    final current = _restoreFlight;
    if (current != null) return current;
    final flight = _performRestore();
    _restoreFlight = flight;
    return flight.whenComplete(() {
      if (identical(_restoreFlight, flight)) _restoreFlight = null;
    });
  }

  Future<void> _performRestore() async {
    final generation = _generation;
    try {
      await _authRepository.initialize();
      if (!await _authRepository.hasRefreshSession()) {
        _setState(SessionState.unauthenticated);
        return;
      }
      _setState(const SessionState(SessionStatus.refreshing));
      final auth = await _authRepository.refresh();
      final user = await _authRepository.currentUser(auth.accessToken);
      if (!_isCurrent(generation)) return;
      _accept(auth.accessToken, user);
    } on AuthFailure catch (failure) {
      if (!_isCurrent(generation)) return;
      if (failure.statusCode == 401 ||
          failure.code == 'UNAUTHENTICATED' ||
          failure.code == 'AUTH_UNAUTHORIZED') {
        await _clearLocal();
        _setState(SessionState.unauthenticated);
      } else {
        if (failure.isTransient) await _clearLocal();
        _accessToken = null;
        _setState(const SessionState(SessionStatus.recoveryRequired));
      }
    } catch (_) {
      if (!_isCurrent(generation)) return;
      _accessToken = null;
      _setState(const SessionState(SessionStatus.recoveryRequired));
    }
  }

  Future<void> login(LoginRequest request) async {
    await _prepareForNewAccount();
    final generation = _generation;
    try {
      final auth = await _authRepository.login(request);
      final user = await _authRepository.currentUser(auth.accessToken);
      if (!_isCurrent(generation)) return;
      _accept(auth.accessToken, user);
    } on AuthFailure catch (failure) {
      if (_isCurrent(generation)) {
        await _clearLocal();
        _accessToken = null;
        _setState(
          failure.isTransient
              ? const SessionState(SessionStatus.recoveryRequired)
              : SessionState.unauthenticated,
        );
      }
      rethrow;
    } catch (_) {
      if (_isCurrent(generation)) {
        await _clearLocal();
        _accessToken = null;
        _setState(const SessionState(SessionStatus.recoveryRequired));
      }
      throw const AuthFailure(code: 'AUTH_REQUEST_FAILED');
    }
  }

  Future<void> register(RegisterRequest request) async {
    await _prepareForNewAccount();
    final generation = _generation;
    try {
      final auth = await _authRepository.register(request);
      final user = await _authRepository.currentUser(auth.accessToken);
      if (_isCurrent(generation)) _accept(auth.accessToken, user);
    } on AuthFailure catch (failure) {
      if (_isCurrent(generation)) {
        await _clearLocal();
        _accessToken = null;
        _setState(
          failure.isTransient
              ? const SessionState(SessionStatus.recoveryRequired)
              : SessionState.unauthenticated,
        );
      }
      rethrow;
    } catch (_) {
      if (_isCurrent(generation)) {
        await _clearLocal();
        _accessToken = null;
        _setState(const SessionState(SessionStatus.recoveryRequired));
      }
      throw const AuthFailure(code: 'AUTH_REQUEST_FAILED');
    }
  }

  @override
  Future<T> withAccessToken<T>(
    Future<T> Function(String accessToken) request,
  ) async {
    final token = _accessToken;
    final generation = _generation;
    if (token == null ||
        (_state.status != SessionStatus.authenticated &&
            _state.status != SessionStatus.refreshing)) {
      throw const AuthFailure(code: 'UNAUTHENTICATED', statusCode: 401);
    }
    try {
      return await request(token);
    } on AuthFailure catch (failure) {
      if (failure.statusCode != 401) rethrow;
    }
    final replacement = await _singleFlightRefresh(generation);
    if (!_isCurrent(generation)) {
      throw const AuthFailure(code: 'SESSION_CHANGED');
    }
    // Exactly one replay. A 401 from this call is returned to the caller.
    return request(replacement);
  }

  Future<bool> logout() => _endSession(allDevices: false);

  Future<bool> logoutAll() => _endSession(allDevices: true);

  Future<bool> switchAccount() => _endSession(allDevices: false);

  void applyUpdatedUserProfile(UserResponse user) {
    if (_disposed ||
        _state.status != SessionStatus.authenticated ||
        user.status != 'ACTIVE' ||
        _state.user?.userId != user.userId) {
      return;
    }
    _setState(SessionState(SessionStatus.authenticated, user: user));
  }

  Future<bool> _endSession({required bool allDevices}) async {
    final restoreFlight = _restoreFlight;
    if (restoreFlight != null) {
      try {
        await restoreFlight;
      } catch (_) {
        // Continue with local cleanup if restoration fails.
      }
    }
    final oldToken = _accessToken;
    _generation++;
    final generation = _generation;
    _authRepository.cancelPrivateRequests();
    _accessToken = null;
    _setState(const SessionState(SessionStatus.refreshing));
    var revoked = false;
    try {
      final pendingRefresh = _refreshFlight;
      if (pendingRefresh != null) {
        try {
          await pendingRefresh;
        } on AuthFailure {
          // The generation has changed; ignore the stale refresh outcome.
        }
      }
      if (allDevices && oldToken != null) {
        await _authRepository.logoutAll(oldToken);
        revoked = true;
      } else {
        await _authRepository.logout();
        revoked = true;
      }
    } on AuthFailure {
      // Local cleanup still occurs; caller must not claim server revocation.
    } catch (_) {
      // Network/platform failure is intentionally represented by `false`.
    } finally {
      var localCleared = false;
      try {
        await _clearLocal();
        localCleared = true;
      } catch (_) {
        // Keep protected routes closed if native storage cannot be cleared.
      }
      if (_isCurrent(generation)) {
        _setState(
          localCleared
              ? SessionState.unauthenticated
              : const SessionState(SessionStatus.recoveryRequired),
        );
      }
      revoked = revoked && localCleared;
    }
    return revoked;
  }

  Future<void> _prepareForNewAccount() async {
    final restoreFlight = _restoreFlight;
    if (restoreFlight != null) await restoreFlight;
    if (_accessToken != null || await _authRepository.hasRefreshSession()) {
      if (!await switchAccount()) {
        throw const AuthFailure(
          code: 'PREVIOUS_SESSION_REVOCATION_UNCONFIRMED',
        );
      }
    } else {
      _generation++;
      _authRepository.cancelPrivateRequests();
      _accessToken = null;
      await _clearLocal();
      _setState(SessionState.unauthenticated);
    }
  }

  Future<String> _singleFlightRefresh(int generation) {
    final current = _refreshFlight;
    if (current != null) return current;
    final flight = _performRefresh(generation);
    _refreshFlight = flight;
    return flight.whenComplete(() {
      if (identical(_refreshFlight, flight)) _refreshFlight = null;
    });
  }

  Future<String> _performRefresh(int generation) async {
    _setState(const SessionState(SessionStatus.refreshing));
    try {
      final response = await _authRepository.refresh();
      if (!_isCurrent(generation)) {
        throw const AuthFailure(code: 'SESSION_CHANGED');
      }
      final user = await _authRepository.currentUser(response.accessToken);
      if (!_isCurrent(generation)) {
        throw const AuthFailure(code: 'SESSION_CHANGED');
      }
      _accept(response.accessToken, user);
      return response.accessToken;
    } on AuthFailure catch (failure) {
      if (!_isCurrent(generation)) rethrow;
      if (failure.statusCode == 401 || failure.code == 'UNAUTHENTICATED') {
        await _clearLocal();
        _accessToken = null;
        _setState(SessionState.unauthenticated);
      } else {
        if (failure.isTransient) await _clearLocal();
        _accessToken = null;
        _setState(const SessionState(SessionStatus.recoveryRequired));
      }
      rethrow;
    } catch (_) {
      if (_isCurrent(generation)) {
        await _clearLocal();
        _accessToken = null;
        _setState(const SessionState(SessionStatus.recoveryRequired));
      }
      throw const AuthFailure(code: 'RECOVERY_REQUIRED', isTransient: true);
    }
  }

  void _accept(String accessToken, UserResponse user) {
    if (user.status != 'ACTIVE') {
      throw const AuthFailure(code: 'AUTH_UNAUTHORIZED', statusCode: 401);
    }
    _accessToken = accessToken;
    _setState(SessionState(SessionStatus.authenticated, user: user));
  }

  Future<void> _clearLocal() async {
    _accessToken = null;
    await _authRepository.clearRefreshSession();
  }

  bool _isCurrent(int generation) => !_disposed && generation == _generation;

  void _setState(SessionState state) {
    _state = state;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _authRepository.cancelPrivateRequests();
    super.dispose();
  }
}
