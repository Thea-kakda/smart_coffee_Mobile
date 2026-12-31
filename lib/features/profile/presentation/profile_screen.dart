import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';
import '../../session/application/session_coordinator.dart';
import '../../session/domain/auth_failure.dart';
import '../../session/domain/auth_models.dart';
import '../../session/domain/session_state.dart';
import '../domain/profile_models.dart';
import '../domain/profile_repository.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.session, this.profileRepository});

  final SessionCoordinator? session;
  final ProfileRepository? profileRepository;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  UserResponse? _user;
  CustomerProfileResponse? _customerProfile;
  String? _activeUserId;
  bool _loading = false;
  bool _loadFailed = false;
  bool _saving = false;
  bool _marketingOptIn = false;
  String? _formError;
  String? _successMessage;
  int _requestEpoch = 0;

  @override
  void initState() {
    super.initState();
    widget.session?.addListener(_handleSessionChanged);
    _syncFromSession();
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.session, widget.session) ||
        !identical(oldWidget.profileRepository, widget.profileRepository)) {
      oldWidget.session?.removeListener(_handleSessionChanged);
      widget.session?.addListener(_handleSessionChanged);
      _resetProfile();
      _syncFromSession();
    }
  }

  @override
  void dispose() {
    widget.session?.removeListener(_handleSessionChanged);
    _nameController.dispose();
    _phoneController.dispose();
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
      if (_activeUserId != null ||
          _user != null ||
          _loading ||
          _loadFailed) {
        _resetProfile();
      }
      return;
    }
    if (status == SessionStatus.refreshing) {
      return;
    }
    final userId = session.state.user?.userId;
    if (userId == null) {
      if (_activeUserId != null || _user != null) _resetProfile();
      return;
    }
    if (userId != _activeUserId ||
        (_user == null && !_loading && !_loadFailed)) {
      _loadForUser(userId);
    }
  }

  void _resetProfile() {
    _requestEpoch++;
    void apply() {
      _user = null;
      _customerProfile = null;
      _activeUserId = null;
      _loading = false;
      _loadFailed = false;
      _saving = false;
      _marketingOptIn = false;
      _formError = null;
      _successMessage = null;
      _nameController.text = '';
      _phoneController.text = '';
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
      _customerProfile = null;
      _loading = true;
      _loadFailed = false;
      _saving = false;
      _marketingOptIn = false;
      _formError = null;
      _successMessage = null;
      _nameController.text = '';
      _phoneController.text = '';
    });

    try {
      final user = await repo.getCurrentUser();
      if (!_isRequestCurrent(epoch, userId)) return;
      if (user.userId != userId || user.status != 'ACTIVE') {
        setState(() {
          _loading = false;
          _loadFailed = true;
        });
        return;
      }

      CustomerProfileResponse? customer;
      try {
        final loadedCustomer = await repo.getCustomerProfile();
        if (loadedCustomer.userId == userId) {
          customer = loadedCustomer;
        }
      } on AuthFailure catch (failure) {
        if (!_isRequestCurrent(epoch, userId)) return;
        if (_isUnauthorized(failure)) {
          await _endSessionForExpiration();
          return;
        }
        if (failure.statusCode != 404 && failure.code != 'RESOURCE_NOT_FOUND') {
          setState(() {
            _loading = false;
            _loadFailed = true;
          });
          return;
        }
      }

      if (!_isRequestCurrent(epoch, userId)) return;
      setState(() {
        _user = user;
        _customerProfile = customer;
        _marketingOptIn = customer?.marketingOptIn ?? false;
        _nameController.text = user.fullName;
        _phoneController.text = '';
        _loading = false;
        _loadFailed = false;
      });
    } on AuthFailure catch (failure) {
      if (!_isRequestCurrent(epoch, userId)) return;
      if (_isUnauthorized(failure)) {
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

  void _retry() {
    final userId = _activeUserId ?? widget.session?.state.user?.userId;
    if (userId != null) {
      _loadForUser(userId);
    } else {
      _syncFromSession();
    }
  }

  String _saveErrorMessage(AuthFailure failure, AppLocalizations l10n) {
    if (failure.code == 'VALIDATION_ERROR') {
      final message = failure.message;
      if (message != null && message.trim().isNotEmpty) return message;
      return l10n.genericError;
    }
    if (failure.code == 'NETWORK_UNAVAILABLE' ||
        failure.code == 'NETWORK_TIMEOUT') {
      return l10n.offlineNetworkUnavailable;
    }
    return l10n.profileUpdateError;
  }

  Future<void> _save(AppLocalizations l10n) async {
    if (_saving) return;
    final repo = widget.profileRepository;
    final currentUser = _user;
    final userId = _activeUserId;
    if (repo == null ||
        currentUser == null ||
        userId == null ||
        currentUser.userId != userId) {
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final epoch = _requestEpoch;
    final fullName = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final existingCustomer = _customerProfile;

    setState(() {
      _saving = true;
      _formError = null;
      _successMessage = null;
    });

    try {
      final updatedUser = await repo.updateUserProfile(
        UpdateUserProfileRequest(
          fullName: fullName,
          phone: phone.isEmpty ? null : phone,
        ),
      );
      if (!_isRequestCurrent(epoch, userId)) return;
      if (updatedUser.userId != userId || updatedUser.status != 'ACTIVE') {
        setState(() {
          _saving = false;
          _formError = l10n.profileUpdateError;
        });
        return;
      }

      var updatedCustomer = existingCustomer;
      if (existingCustomer != null &&
          existingCustomer.userId == userId &&
          _marketingOptIn != existingCustomer.marketingOptIn) {
        final savedCustomer = await repo.updateCustomerProfile(
          UpdateCustomerProfileRequest(
            preferredStoreId: existingCustomer.preferredStoreId,
            birthDate: existingCustomer.birthDate,
            marketingOptIn: _marketingOptIn,
          ),
        );
        if (!_isRequestCurrent(epoch, userId)) return;
        if (savedCustomer.userId != userId) {
          setState(() {
            _saving = false;
            _formError = l10n.profileUpdateError;
          });
          return;
        }
        updatedCustomer = savedCustomer;
      }

      widget.session?.applyUpdatedUserProfile(updatedUser);
      if (!_isRequestCurrent(epoch, userId)) return;
      setState(() {
        _saving = false;
        _user = updatedUser;
        _customerProfile = updatedCustomer;
        _nameController.text = updatedUser.fullName;
        _phoneController.text = '';
        _formError = null;
        _successMessage = l10n.profileSaveSuccess;
      });
    } on AuthFailure catch (failure) {
      if (!_isRequestCurrent(epoch, userId)) return;
      if (_isUnauthorized(failure) || failure.code == 'SESSION_CHANGED') {
        setState(() {
          _saving = false;
          _formError = l10n.sessionExpired;
        });
        if (_isUnauthorized(failure)) {
          await _endSessionForExpiration();
        }
        return;
      }
      if (failure.code == 'REQUEST_CANCELLED') {
        setState(() => _saving = false);
        return;
      }
      setState(() {
        _saving = false;
        _formError = _saveErrorMessage(failure, l10n);
      });
    } catch (_) {
      if (!_isRequestCurrent(epoch, userId)) return;
      setState(() {
        _saving = false;
        _formError = l10n.profileUpdateError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sessionStatus = widget.session?.state.status;
    final sessionActive =
        sessionStatus == SessionStatus.authenticated ||
        sessionStatus == SessionStatus.refreshing;
    final user =
        sessionActive &&
                _user != null &&
                _user!.userId == _activeUserId &&
                (sessionStatus == SessionStatus.refreshing ||
                    _user!.userId == widget.session?.state.user?.userId)
            ? _user
            : null;
    final customer =
        user != null &&
                _customerProfile != null &&
                _customerProfile!.userId == user.userId
            ? _customerProfile
            : null;

    Widget bodyContent;
    if (_loading) {
      bodyContent = ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          const SizedBox(height: 32),
          const Center(
            child: CircularProgressIndicator(
              key: ValueKey('profile-loading'),
            ),
          ),
          const SizedBox(height: 12),
          Center(child: Text(l10n.loading)),
        ],
      );
    } else if (user == null && !_loadFailed) {
      bodyContent = ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          CustomerSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.sessionUnauthenticated,
                  key: const ValueKey('profile-empty'),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ],
      );
    } else if (_loadFailed || user == null) {
      bodyContent = ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          CustomerSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.profileLoadError,
                  key: const ValueKey('profile-load-error'),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  key: const ValueKey('profile-retry'),
                  onPressed: _retry,
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ],
      );
    } else {
      bodyContent = Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
          children: [
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: const Color(0xFFE7F2EE),
                child: Text(
                  user.fullName.trim().isEmpty
                      ? '?'
                      : user.fullName.trim()[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF046D57),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            CustomerSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    key: const ValueKey('profile-full-name-field'),
                    controller: _nameController,
                    enabled: !_saving,
                    maxLength: UpdateUserProfileRequest.maxFullNameLength,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: l10n.profileNameLabel,
                      border: const OutlineInputBorder(),
                    ),
                    validator:
                        (value) {
                          final text = value ?? '';
                          if (text.trim().isEmpty) {
                            return l10n.fullNameRequired;
                          }
                          if (text.length >
                              UpdateUserProfileRequest.maxFullNameLength) {
                            return l10n.fullNameTooLong;
                          }
                          return null;
                        },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.profileEmailLabel,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: SmartCoffeeTokens.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email,
                    key: const ValueKey('profile-email-value'),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const ValueKey('profile-phone-field'),
                    controller: _phoneController,
                    enabled: !_saving,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: l10n.profilePhoneLabel,
                      hintText: '+85512345678',
                      helperText: l10n.profilePhoneHelper,
                      border: const OutlineInputBorder(),
                    ),
                    validator:
                        (value) =>
                            UpdateUserProfileRequest.isValidPhone(
                                  (value ?? '').trim(),
                                )
                                ? null
                                : l10n.profilePhoneInvalid,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.preferredLanguageLabel,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: SmartCoffeeTokens.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.preferredLanguage,
                    key: const ValueKey('profile-language-value'),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            CustomerSectionCard(
              child:
                  customer != null
                      ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.profileLoyaltyNumberLabel,
                            style: Theme.of(
                              context,
                            ).textTheme.labelMedium?.copyWith(
                              color: SmartCoffeeTokens.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            customer.loyaltyNumber != null &&
                                    customer.loyaltyNumber!.isNotEmpty
                                ? customer.loyaltyNumber!
                                : l10n.profileNotSet,
                            key: const ValueKey('profile-loyalty-value'),
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.profileBirthDateLabel,
                            style: Theme.of(
                              context,
                            ).textTheme.labelMedium?.copyWith(
                              color: SmartCoffeeTokens.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            customer.birthDate ?? l10n.profileNotSet,
                            key: const ValueKey('profile-birth-date-value'),
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 8),
                          SwitchListTile(
                            key: const ValueKey(
                              'profile-marketing-switch',
                            ),
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.profileMarketingOptInLabel),
                            value: _marketingOptIn,
                            onChanged:
                                _saving
                                    ? null
                                    : (value) => setState(
                                      () => _marketingOptIn = value,
                                    ),
                          ),
                        ],
                      )
                      : Text(
                        l10n.profileCustomerEmpty,
                        key: const ValueKey('profile-customer-empty'),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
            ),
            const SizedBox(height: 16),
            if (_formError != null) ...[
              Semantics(
                liveRegion: true,
                child: Text(
                  _formError!,
                  key: const ValueKey('profile-save-error'),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (_successMessage != null) ...[
              Semantics(
                liveRegion: true,
                child: Text(
                  _successMessage!,
                  key: const ValueKey('profile-save-success'),
                  style: const TextStyle(
                    color: Color(0xFF046D57),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const ValueKey('profile-save'),
                onPressed: _saving ? null : () => _save(l10n),
                child:
                    _saving
                        ? Semantics(
                          liveRegion: true,
                          label: l10n.loading,
                          child: const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                        : Text(l10n.profileSaveAction),
              ),
            ),
          ],
        ),
      );
    }

    return CustomerScaffoldScreen(title: l10n.profileTitle, body: bodyContent);
  }
}
