import 'package:flutter/material.dart';

import '../../../app/config/app_environment.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/smart_coffee_brand.dart';

final class InitializationScreen extends StatefulWidget {
  const InitializationScreen({
    required this.environment,
    required this.retryValidation,
    required this.onContinue,
    super.key,
  });

  final AppEnvironmentResult environment;
  final AppEnvironmentResult Function() retryValidation;
  final VoidCallback onContinue;

  @override
  State<InitializationScreen> createState() => _InitializationScreenState();
}

final class _InitializationScreenState extends State<InitializationScreen> {
  late AppEnvironmentResult _environment = widget.environment;

  void _retry() {
    setState(() {
      _environment = widget.retryValidation();
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(SmartCoffeeTokens.spacing24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 480,
                    minHeight:
                        (constraints.maxHeight -
                                SmartCoffeeTokens.spacing24 * 2)
                            .clamp(0.0, double.infinity)
                            .toDouble(),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SmartCoffeeBrand(),
                      const SizedBox(height: SmartCoffeeTokens.spacing32),
                      Text(
                        localizations.initializing,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: SmartCoffeeTokens.spacing8),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _environment.isValid
                              ? localizations.foundationReady
                              : localizations.configurationError,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      if (!_environment.isValid) ...[
                        const SizedBox(height: SmartCoffeeTokens.spacing8),
                        TextButton.icon(
                          onPressed: _retry,
                          icon: const Icon(Icons.refresh),
                          label: Text(localizations.retry),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(
                              SmartCoffeeTokens.touchTarget,
                              SmartCoffeeTokens.touchTarget,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: SmartCoffeeTokens.spacing24),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: widget.onContinue,
                          child: Text(localizations.splashContinue),
                        ),
                      ),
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
