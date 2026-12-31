import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';
import '../../profile/domain/profile_repository.dart';
import '../../session/application/session_coordinator.dart';
import '../../session/domain/auth_failure.dart';
import '../../session/domain/auth_models.dart';
import '../../session/domain/session_state.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, this.session, this.profileRepository});

  final SessionCoordinator? session;
  final ProfileRepository? profileRepository;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  UserResponse? _user;
  String? _activeUserId;
  bool _loading = false;
  bool _loadFailed = false;
  bool _loggingOut = false;
  int _requestEpoch = 0;

  @override
  void initState() {
    super.initState();
    widget.session?.addListener(_handleSessionChanged);
    _syncFromSession();
  }

  @override
  void didUpdateWidget(covariant AccountScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.session, widget.session) ||
        !identical(oldWidget.profileRepository, widget.profileRepository)) {
      oldWidget.session?.removeListener(_handleSessionChanged);
      widget.session?.addListener(_handleSessionChanged);
      _resetIdentity();
      _syncFromSession();
    }
  }

  @override
  void dispose() {
    widget.session?.removeListener(_handleSessionChanged);
    super.dispose();
  }

  void _handleSessionChanged() => _syncFromSession();

  void _syncFromSession() {
    final session = widget.session;
    final status = session?.state.status;
    if (session == null ||
        widget.profileRepository == null ||
        status == null ||
        status == SessionStatus.unauthenticated ||
        status == SessionStatus.unknown ||
        status == SessionStatus.recoveryRequired) {
      if (_activeUserId != null || _user != null || _loading || _loadFailed) {
        _resetIdentity();
      }
      return;
    }
    if (status == SessionStatus.refreshing) {
      return;
    }
    final userId = session.state.user?.userId;
    if (userId == null) {
      if (_activeUserId != null || _user != null) _resetIdentity();
      return;
    }
    if (userId != _activeUserId ||
        (_user == null && !_loading && !_loadFailed)) {
      _loadForUser(userId);
    }
  }

  void _resetIdentity() {
    _requestEpoch++;
    void apply() {
      _user = null;
      _activeUserId = null;
      _loading = false;
      _loadFailed = false;
    }

    if (mounted) {
      setState(apply);
    } else {
      apply();
    }
  }

  bool _isRequestCurrent(int epoch, String userId) {
    final session = widget.session;
    final status = session?.state.status;
    if (!mounted ||
        epoch != _requestEpoch ||
        session == null ||
        status == SessionStatus.unauthenticated ||
        status == SessionStatus.unknown ||
        status == SessionStatus.recoveryRequired) {
      return false;
    }
    if (status == SessionStatus.authenticated &&
        session.state.user?.userId != null &&
        session.state.user!.userId != userId) {
      return false;
    }
    return _activeUserId == userId;
  }

  static bool _isUnauthorized(AuthFailure failure) =>
      failure.statusCode == 401 ||
      failure.code == 'AUTH_UNAUTHORIZED' ||
      failure.code == 'UNAUTHENTICATED';

  Future<void> _loadForUser(String userId) async {
    final repo = widget.profileRepository;
    if (repo == null) return;
    final epoch = ++_requestEpoch;
    setState(() {
      _activeUserId = userId;
      _user = null;
      _loading = true;
      _loadFailed = false;
    });
    try {
      final loaded = await repo.getCurrentUser();
      if (!_isRequestCurrent(epoch, userId)) return;
      if (loaded.userId != userId || loaded.status != 'ACTIVE') {
        setState(() {
          _loading = false;
          _loadFailed = true;
        });
        return;
      }
      setState(() {
        _user = loaded;
        _loading = false;
        _loadFailed = false;
      });
    } on AuthFailure catch (failure) {
      if (!_isRequestCurrent(epoch, userId)) return;
      if (_isUnauthorized(failure)) {
        setState(() {
          _user = null;
          _loading = false;
          _loadFailed = false;
        });
        await _endSessionForExpiration();
        return;
      }
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    } catch (_) {
      if (!_isRequestCurrent(epoch, userId)) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  void _retry() {
    final userId = _activeUserId ?? widget.session?.state.user?.userId;
    if (userId != null) {
      _loadForUser(userId);
    } else {
      _syncFromSession();
    }
  }

  Future<void> _endSessionForExpiration() async {
    final session = widget.session;
    if (session == null) return;
    if (session.state.status != SessionStatus.unauthenticated) {
      await session.logout();
    }
    if (!mounted) return;
    final path = GoRouter.maybeOf(
      context,
    )?.routerDelegate.currentConfiguration.uri.path;
    if (path != null && path != '/login') {
      context.go('/login');
    }
  }

  Future<void> _logout() async {
    final session = widget.session;
    if (session == null || _loggingOut) return;
    setState(() => _loggingOut = true);
    final confirmed = await session.logout();
    if (!mounted) return;
    setState(() => _loggingOut = false);
    if (!confirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).sessionRevocationUnconfirmed),
        ),
      );
    }
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget tile(String title, IconData icon, String route, {Key? key}) =>
        ListTile(
          key: key,
          contentPadding: EdgeInsets.zero,
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFF4F8F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF046D57)),
          ),
          title: Text(title),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(route),
        );

    final sessionStatus = widget.session?.state.status;
    final sessionActive =
        sessionStatus == SessionStatus.authenticated ||
        sessionStatus == SessionStatus.refreshing;
    final user =
        sessionActive && _user != null && _user!.userId == _activeUserId
            ? _user
            : null;

    return CustomerScaffoldScreen(
      title: l10n.accountTitle,
      body: ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          CustomerSectionCard(
            child: _buildIdentityContent(context, l10n, user),
          ),
          const SizedBox(height: 16),
          CustomerSectionCard(
            child: Column(
              children: [
                tile(
                  l10n.accountProfile,
                  Icons.person_outline,
                  '/profile',
                  key: const ValueKey('account-profile'),
                ),
                const Divider(height: 1),
                tile(
                  l10n.accountSecurity,
                  Icons.shield_outlined,
                  '/security',
                  key: const ValueKey('account-security'),
                ),
                const Divider(height: 1),
                tile(
                  l10n.accountHelp,
                  Icons.help_outline,
                  '/help-center',
                  key: const ValueKey('account-help'),
                ),
                const Divider(height: 1),
                tile(
                  l10n.accountFeedback,
                  Icons.feedback_outlined,
                  '/feedback',
                  key: const ValueKey('account-feedback'),
                ),
                const Divider(height: 1),
                tile(
                  l10n.accountAbout,
                  Icons.info_outline,
                  '/about',
                  key: const ValueKey('account-about'),
                ),
              ],
            ),
          ),
          if (widget.session != null) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              key: const ValueKey('account-logout'),
              onPressed: _loggingOut ? null : _logout,
              icon: const Icon(Icons.logout),
              label: Text(l10n.logoutButton),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildIdentityContent(
    BuildContext context,
    AppLocalizations l10n,
    UserResponse? user,
  ) {
    if (_loading) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircularProgressIndicator(
            key: ValueKey('account-identity-loading'),
          ),
          const SizedBox(height: 12),
          Text(l10n.loading),
        ],
      );
    }
    if (_loadFailed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.profileLoadError,
            key: const ValueKey('account-identity-error'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            key: const ValueKey('account-identity-retry'),
            onPressed: _retry,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.retry),
          ),
        ],
      );
    }
    if (user != null) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: Color(0xFFE7F2EE),
            child: Icon(Icons.person_outline, color: Color(0xFF046D57)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  key: const ValueKey('account-user-name'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  key: const ValueKey('account-user-email'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: SmartCoffeeTokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.profileTitle,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.sessionUnauthenticated,
          key: const ValueKey('account-identity-empty'),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: SmartCoffeeTokens.textSecondary,
          ),
        ),
      ],
    );
  }
}
