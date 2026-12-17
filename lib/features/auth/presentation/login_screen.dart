import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/smart_coffee_brand.dart';
import '../../session/domain/auth_failure.dart';
import '../../session/domain/auth_models.dart';
import '../../session/presentation/auth_failure_mapper.dart';
import 'auth_input_validators.dart';
import 'auth_screen_components.dart';

final class LoginScreen extends StatefulWidget {
  const LoginScreen({
    this.onSubmit,
    this.isLoading = false,
    this.errorMessage,
    super.key,
  });

  final Future<void> Function(LoginRequest request)? onSubmit;
  final bool isLoading;
  final String? errorMessage;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

final class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _passwordObscured = true;
  bool _submitting = false;
  String? _feedback;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppLocalizations localizations) async {
    if (_busy || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final submit = widget.onSubmit;
    if (submit == null) {
      setState(() => _feedback = localizations.loginNotConnected);
      return;
    }
    setState(() {
      _submitting = true;
      _feedback = null;
    });
    try {
      await submit(
        LoginRequest(
          email: _emailController.text.trim(),
          password: _passwordController.text,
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

    return AuthScreenLayout(
      backLabel: localizations.back,
      onBack: () => context.go('/onboarding'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SmartCoffeeBrand(compact: true),
          const SizedBox(height: SmartCoffeeTokens.spacing24),
          Semantics(
            header: true,
            child: Text(
              localizations.loginTitle,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  key: const ValueKey('login-email-field'),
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
                  key: const ValueKey('login-password-field'),
                  controller: _passwordController,
                  enabled: !_busy,
                  obscureText: _passwordObscured,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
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
                      (value) => validateLoginPassword(value, localizations),
                  onFieldSubmitted: (_) => _submit(localizations),
                ),
                if (feedback != null) ...[
                  AuthFeedback(
                    message: feedback,
                    isError: widget.errorMessage != null,
                  ),
                ],
                const SizedBox(height: SmartCoffeeTokens.spacing24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const ValueKey('login-submit-button'),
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
                            : Text(localizations.loginButton),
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
              Text(localizations.createAccountPrompt),
              TextButton(
                onPressed: _busy ? null : () => context.push('/register'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    SmartCoffeeTokens.touchTarget,
                    SmartCoffeeTokens.touchTarget,
                  ),
                ),
                child: Text(localizations.createAccountButton),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
