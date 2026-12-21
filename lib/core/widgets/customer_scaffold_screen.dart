import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../localization/generated/app_localizations.dart';
import '../theme/smart_coffee_theme.dart';

final class CustomerScaffoldScreen extends StatelessWidget {
  const CustomerScaffoldScreen({
    required this.title,
    required this.body,
    this.subtitle,
    this.showBack = true,
    this.bottom,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final bool showBack;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: SmartCoffeeTokens.warmSurface,
      appBar: AppBar(
        title: Text(title),
        leading:
            showBack && Navigator.of(context).canPop()
                ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  tooltip: l10n.back,
                  onPressed: () => context.pop(),
                )
                : (showBack
                    ? IconButton(
                      icon: const Icon(Icons.arrow_back),
                      tooltip: l10n.back,
                      onPressed: () => context.go('/home'),
                    )
                    : null),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth =
                constraints.maxWidth > 760 ? 760.0 : constraints.maxWidth;
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Column(
                  children: [
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          SmartCoffeeTokens.spacing16,
                          0,
                          SmartCoffeeTokens.spacing16,
                          SmartCoffeeTokens.spacing8,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            subtitle!,
                            style: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.copyWith(
                              color: SmartCoffeeTokens.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    Expanded(child: body),
                    if (bottom != null)
                      Padding(
                        padding: const EdgeInsets.all(
                          SmartCoffeeTokens.spacing16,
                        ),
                        child: bottom!,
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
