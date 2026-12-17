import 'package:flutter/material.dart';

import '../localization/generated/app_localizations.dart';
import '../theme/smart_coffee_theme.dart';

final class SmartCoffeeBrand extends StatelessWidget {
  const SmartCoffeeBrand({this.compact = false, super.key});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final markSize = compact ? 48.0 : 76.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: markSize,
          height: markSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: SmartCoffeeTokens.caramel,
              width: compact ? 1.5 : 2,
            ),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.local_cafe_outlined,
            size: compact ? 28 : 44,
            color: SmartCoffeeTokens.coffeeBrown,
          ),
        ),
        SizedBox(height: compact ? 8 : 16),
        Text(
          localizations.appName,
          textAlign: TextAlign.center,
          style:
              compact
                  ? theme.textTheme.titleLarge?.copyWith(
                    color: SmartCoffeeTokens.coffeeBrown,
                    fontWeight: FontWeight.w700,
                  )
                  : theme.textTheme.headlineSmall?.copyWith(
                    color: SmartCoffeeTokens.coffeeBrown,
                    fontWeight: FontWeight.w700,
                  ),
        ),
        const SizedBox(height: SmartCoffeeTokens.spacing8),
        Text(
          localizations.brandTagline,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelMedium?.copyWith(
            color: SmartCoffeeTokens.textSecondary,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }
}
