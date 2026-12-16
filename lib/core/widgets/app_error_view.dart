import 'package:flutter/material.dart';

import '../localization/generated/app_localizations.dart';

final class AppErrorView extends StatelessWidget {
  const AppErrorView({
    required this.message,
    this.title,
    this.onRetry,
    super.key,
  });

  final String message;
  final String? title;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Theme.of(context).colorScheme.error,
                    size: 40,
                  ),
                  if (title != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      title!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                  const SizedBox(height: 12),
                  Semantics(
                    key: const ValueKey('app-error-message'),
                    liveRegion: true,
                    child: Text(message, textAlign: TextAlign.center),
                  ),
                  if (onRetry != null) ...[
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: onRetry,
                      child: Text(localizations.retry),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
