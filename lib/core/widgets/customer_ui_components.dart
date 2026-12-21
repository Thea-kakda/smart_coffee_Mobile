import 'package:flutter/material.dart';

import '../localization/generated/app_localizations.dart';
import '../theme/smart_coffee_theme.dart';

final class PreviewNotice extends StatelessWidget {
  const PreviewNotice({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: key,
      padding: const EdgeInsets.all(SmartCoffeeTokens.spacing12),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F8F6),
        borderRadius: BorderRadius.circular(SmartCoffeeTokens.radius),
        border: Border.all(color: SmartCoffeeTokens.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: Color(0xFF046D57), size: 18),
          const SizedBox(width: SmartCoffeeTokens.spacing12),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: SmartCoffeeTokens.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class CustomerSectionCard extends StatelessWidget {
  const CustomerSectionCard({
    required this.child,
    this.padding = const EdgeInsets.all(SmartCoffeeTokens.spacing16),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(SmartCoffeeTokens.radius),
        border: Border.all(color: SmartCoffeeTokens.border),
      ),
      padding: padding,
      child: child,
    );
  }
}

final class ScreenHeroHeader extends StatelessWidget {
  const ScreenHeroHeader({
    required this.title,
    required this.subtitle,
    this.trailing,
    super.key,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        SmartCoffeeTokens.spacing16,
        SmartCoffeeTokens.spacing16,
        SmartCoffeeTokens.spacing16,
        SmartCoffeeTokens.spacing24,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0B715C), Color(0xFF046D57)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(SmartCoffeeTokens.radius),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: SmartCoffeeTokens.spacing8),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xE6FFFFFF),
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: SmartCoffeeTokens.spacing12),
            trailing!,
          ],
        ],
      ),
    );
  }
}

final class UnavailableActionMessage extends StatelessWidget {
  const UnavailableActionMessage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      child: Text(
        l10n.previewActionUnavailable,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: SmartCoffeeTokens.textSecondary),
      ),
    );
  }
}
