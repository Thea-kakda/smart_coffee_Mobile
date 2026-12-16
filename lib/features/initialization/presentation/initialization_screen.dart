import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../app/config/app_environment.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/app_error_view.dart';

final class InitializationScreen extends StatefulWidget {
  const InitializationScreen({
    required this.environment,
    required this.retryValidation,
    super.key,
  });

  final AppEnvironmentResult environment;
  final AppEnvironmentResult Function() retryValidation;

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
    if (!_environment.isValid) {
      return AppErrorView(
        title: localizations.appName,
        message: localizations.configurationError,
        onRetry: _retry,
      );
    }

    final buildMode =
        kReleaseMode
            ? localizations.releaseBuild
            : kProfileMode
            ? localizations.profileBuild
            : localizations.debugBuild;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(SmartCoffeeTokens.spacing24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.coffee_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: SmartCoffeeTokens.spacing16),
                  Text(
                    localizations.appName,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: SmartCoffeeTokens.spacing8),
                  Text(localizations.initializing),
                  const SizedBox(height: SmartCoffeeTokens.spacing16),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      localizations.foundationReady,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: SmartCoffeeTokens.spacing8),
                  Text(
                    localizations.buildMode(buildMode),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
