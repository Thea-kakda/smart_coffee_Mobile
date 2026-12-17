import 'package:flutter/material.dart';

import '../../../core/theme/smart_coffee_theme.dart';

final class AuthScreenLayout extends StatelessWidget {
  const AuthScreenLayout({
    required this.backLabel,
    required this.onBack,
    required this.child,
    super.key,
  });

  final String backLabel;
  final VoidCallback onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 480,
                    minHeight:
                        (constraints.maxHeight - 32)
                            .clamp(0.0, double.infinity)
                            .toDouble(),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: onBack,
                          icon: const Icon(Icons.arrow_back),
                          label: Text(backLabel),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(
                              SmartCoffeeTokens.touchTarget,
                              SmartCoffeeTokens.touchTarget,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: SmartCoffeeTokens.spacing16),
                      child,
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

InputDecoration authInputDecoration(
  BuildContext context,
  String label, {
  Widget? suffixIcon,
}) {
  final borderRadius = BorderRadius.circular(SmartCoffeeTokens.radius / 2);
  return InputDecoration(
    labelText: label,
    suffixIcon: suffixIcon,
    border: OutlineInputBorder(borderRadius: borderRadius),
    enabledBorder: OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: const BorderSide(color: SmartCoffeeTokens.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.primary,
        width: 2,
      ),
    ),
  );
}

final class AuthFeedback extends StatelessWidget {
  const AuthFeedback({required this.message, this.isError = false, super.key});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color =
        isError
            ? Theme.of(context).colorScheme.error
            : SmartCoffeeTokens.textSecondary;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: SmartCoffeeTokens.spacing16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.info_outline,
              color: color,
            ),
            const SizedBox(width: SmartCoffeeTokens.spacing8),
            Expanded(
              child: Text(
                message,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
