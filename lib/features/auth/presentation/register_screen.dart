import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_locale_resolution.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/smart_coffee_brand.dart';
import '../../session/domain/auth_failure.dart';
import '../../session/domain/auth_models.dart';
import '../../session/presentation/auth_failure_mapper.dart';
import 'auth_input_validators.dart';
import 'auth_screen_components.dart';

final class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    this.onSubmit,
    this.isLoading = false,
    this.errorMessage,
    super.key,
  });

  final Future<void> Function(RegisterRequest request)? onSubmit;
  final bool isLoading;
  final String? errorMessage;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

final class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _passwordObscured = true;
  bool _confirmPasswordObscured = true;
  bool _submitting = false;
  String? _preferredLanguage;
  String? _feedback;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppLocalizations localizations) async {
    if (_busy || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final submit = widget.onSubmit;
    if (submit == null) {
      setState(() => _feedback = localizations.registrationNotConnected);
      return;
    }
    setState(() {
      _submitting = true;
      _feedback = null;
    });
    try {
      final language =
          _preferredLanguage ??
          AppLocaleResolution.normalize(
            Localizations.localeOf(context),
          ).languageCode;
      await submit(
        RegisterRequest(
          fullName: _fullNameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          preferredLanguage: language,
        ),
      );
    } on AuthFailure catch (failure) {
      if (mounted) {
        setState(
          () => _feedback = AuthFailureMapper.message(localizations, failure),
        );
      }
    } catch (_) {
      if (mounted) setState(() => _feedback = localizations.authGenericFailure);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  bool get _busy => widget.isLoading || _submitting;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final feedback = widget.errorMessage ?? _feedback;
    final currentLanguage =
        _preferredLanguage ??
        AppLocaleResolution.normalize(
          Localizations.localeOf(context),
        ).languageCode;

    return AuthScreenLayout(
      backLabel: localizations.back,
      onBack: () => context.go('/login'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SmartCoffeeBrand(compact: true),
          const SizedBox(height: SmartCoffeeTokens.spacing24),
          Semantics(
            header: true,
            child: Text(
              localizations.registerTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: SmartCoffeeTokens.coffeeBrown,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: SmartCoffeeTokens.spacing24),
          Form(
            key: _formKey,
            onChanged: () {
              if (_feedback != null) {
                setState(() {
                  _feedback = null;
                });
              }
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  key: const ValueKey('register-full-name-field'),
                  controller: _fullNameController,
                  enabled: !_busy,
                  keyboardType: TextInputType.name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  decoration: authInputDecoration(
                    context,
                    localizations.fullNameLabel,
                  ),
                  validator: (value) => validateFullName(value, localizations),
                ),
                const SizedBox(height: SmartCoffeeTokens.spacing16),
                TextFormField(
                  key: const ValueKey('register-email-field'),
                  controller: _emailController,
                  enabled: !_busy,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  autocorrect: false,
                  decoration: authInputDecoration(
                    context,
                    localizations.emailLabel,
                  ),
                  validator: (value) => validateEmail(value, localizations),
                ),
                const SizedBox(height: SmartCoffeeTokens.spacing16),
                TextFormField(
                  key: const ValueKey('register-password-field'),
                  controller: _passwordController,
                  enabled: !_busy,
                  obscureText: _passwordObscured,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: authInputDecoration(
                    context,
                    localizations.passwordLabel,
                    suffixIcon: IconButton(
                      tooltip:
                          _passwordObscured
                              ? localizations.showPassword
                              : localizations.hidePassword,
                      onPressed:
                          _busy
                              ? null
                              : () {
                                setState(() {
                                  _passwordObscured = !_passwordObscured;
                                });
                              },
                      icon: Icon(
                        _passwordObscured
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator:
                      (value) =>
                          validateRegistrationPassword(value, localizations),
                ),
                const SizedBox(height: SmartCoffeeTokens.spacing16),
                TextFormField(
                  key: const ValueKey('register-confirm-password-field'),
                  controller: _confirmPasswordController,
                  enabled: !_busy,
                  obscureText: _confirmPasswordObscured,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: authInputDecoration(
                    context,
                    localizations.confirmPasswordLabel,
                    suffixIcon: IconButton(
                      tooltip:
                          _confirmPasswordObscured
                              ? localizations.showPassword
                              : localizations.hidePassword,
                      onPressed:
                          _busy
                              ? null
                              : () {
                                setState(() {
                                  _confirmPasswordObscured =
                                      !_confirmPasswordObscured;
                                });
                              },
                      icon: Icon(
                        _confirmPasswordObscured
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value != _passwordController.text) {
                      return localizations.passwordMismatch;
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _submit(localizations),
                ),
                const SizedBox(height: SmartCoffeeTokens.spacing16),
                DropdownButtonFormField<String>(
                  value: currentLanguage,
                  isExpanded: true,
                  decoration: authInputDecoration(
                    context,
                    localizations.preferredLanguageLabel,
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'en',
                      child: Text(localizations.languageEnglish),
                    ),
                    DropdownMenuItem(
                      value: 'km',
                      child: Text(localizations.languageKhmer),
                    ),
                  ],
                  onChanged:
                      _busy
                          ? null
                          : (language) {
                            if (language != null) {
                              setState(() {
                                _preferredLanguage = language;
                              });
                            }
                          },
                ),
                if (feedback != null)
                  AuthFeedback(
                    message: feedback,
                    isError: widget.errorMessage != null,
                  ),
                const SizedBox(height: SmartCoffeeTokens.spacing24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const ValueKey('register-submit-button'),
                    onPressed: _busy ? null : () => _submit(localizations),
                    child:
                        _busy
                            ? Semantics(
                              liveRegion: true,
                              label: localizations.loading,
                              child: const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                            : Text(localizations.createAccountButton),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: SmartCoffeeTokens.spacing16),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: SmartCoffeeTokens.spacing4,
            children: [
              Text(localizations.alreadyHaveAccount),
              TextButton(
                onPressed: _busy ? null : () => context.go('/login'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    SmartCoffeeTokens.touchTarget,
                    SmartCoffeeTokens.touchTarget,
                  ),
                ),
                child: Text(localizations.loginLink),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
